"""Model A özellik tablosu (MIMARI §4.1) — zaman içinde nokta, vektörleştirilmiş.

`build_features(matches)` maç başına bir satır döndürür (oynanmış + planlanmış maçlar). Her maç için
takım özellikleri yalnızca `match_date < hedef tarih` olan OYNANMIŞ maçlardan hesaplanır; aynı gün oynanan
maçlar (hedef maçın kendisi dahil) hiçbir hesapta kullanılmaz.

Notlar:
* Dinlenme günü ve fikstür yoğunluğu yalnızca veri setindeki LİG maçlarından hesaplanır (kupa / Avrupa
  maçları kaynakta yok).
* xG pencereleri: o maçta gerçek xG varsa gerçek değer, yoksa şut tabanlı sxG (bkz. sxg.py). İstatistik
  yoksa (ek ligler) NaN.
* Lig ev avantajı / gol ortalaması: hedef katmandan ÖNCEKİ 3 katmanın maçlarından.
* Bu modül bahis piyasası verisine hiçbir şekilde erişmez (Model A yalıtımı).
"""
from __future__ import annotations

import json
import time
from pathlib import Path

import numpy as np
import pandas as pd

from ..config import get_settings
from ..fsutil import to_parquet_atomic, write_text_atomic
from ..leagues import ALL_LEAGUES
from .common import (
    ALLOWED_MATCH_COLUMNS,
    History,
    day_number,
    fold_of,
    played_mask,
    select_match_columns,
    team_long,
)
from .elo import EloParams, compute_elo, params_from_dict
from .sxg import match_xg

WINDOWS = (5, 10, 20)
VENUE_WINDOW = 10
H2H_N = 6
LEAGUE_PREV_FOLDS = 3
BASE_METRICS = ["pts", "gf", "ga", "gd", "sh", "sha", "sot", "sota", "xgf", "xga"]
EXTRA10_METRICS = ["cor", "cora", "foul", "foula"]
HIST_COLUMNS = BASE_METRICS + EXTRA10_METRICS + ["win", "draw", "loss", "xreal", "xany"]
LEAGUE_INDEX = {code: i for i, code in enumerate(ALL_LEAGUES)}

ID_COLUMNS = ["match_id", "match_date", "fold", "season", "league_code", "home_id", "away_id", "status"]
INFO_COLUMNS = ["h_xreal_10", "a_xreal_10", "h_xany_10", "a_xany_10", "h_n_total", "a_n_total"]
N_HIST_CAP = 60  # modelde geçmiş maç sayısı bu değerde kırpılır (takvim zamanını kodlamasın diye)


# --------------------------------------------------------------------------- yardımcılar

def _team_index(df: pd.DataFrame) -> tuple[np.ndarray, np.ndarray, np.ndarray]:
    codes, idx = np.unique(np.concatenate([df["home_id"].to_numpy(), df["away_id"].to_numpy()]),
                           return_inverse=True)
    n = len(df)
    return codes, idx[:n], idx[n:]


def _window_features(hist: History, group_q: np.ndarray, day_q: np.ndarray, prefix: str,
                     windows: tuple[int, ...], metrics: list[str], extra10: list[str],
                     out: dict[str, np.ndarray]) -> tuple[np.ndarray, np.ndarray]:
    start, end = hist.locate(group_q, day_q)
    col = {c: i for i, c in enumerate(hist.columns)}
    for w in windows:
        s, c, rows = hist.window(start, end, w)
        out[f"{prefix}_n_{w}"] = rows.astype(float)
        mets = metrics + (extra10 if w == 10 else [])
        for m in mets:
            j = col[m]
            with np.errstate(invalid="ignore", divide="ignore"):
                out[f"{prefix}_{m}_{w}"] = np.where(c[:, j] > 0, s[:, j] / np.maximum(c[:, j], 1), np.nan)
        if w == 10 and "xreal" in col:
            out[f"{prefix}_xreal_10"] = s[:, col["xreal"]]
            out[f"{prefix}_xany_10"] = s[:, col["xany"]]
    return start, end


def league_fold_stats(df: pd.DataFrame, prev_folds: int = LEAGUE_PREV_FOLDS) -> pd.DataFrame:
    """(lig, katman) başına, ÖNCEKİ `prev_folds` katmandan hesaplanan lig ortalamaları."""
    p = df[played_mask(df)].copy()
    p["fold"] = fold_of(p["match_date"])
    p["hw"] = (p["fthg"] > p["ftag"]).astype(float)
    p["dr"] = (p["fthg"] == p["ftag"]).astype(float)
    p["aw"] = (p["fthg"] < p["ftag"]).astype(float)
    p["o25"] = ((p["fthg"] + p["ftag"]) > 2.5).astype(float)
    p["bt"] = ((p["fthg"] > 0) & (p["ftag"] > 0)).astype(float)
    p["shots_sum"] = p["h_shots"] + p["a_shots"]
    p["shots_n"] = p["shots_sum"].notna().astype(float) * 2
    p["cor_sum"] = p["h_corners"] + p["a_corners"]
    p["cor_n"] = p["cor_sum"].notna().astype(float) * 2
    p["foul_sum"] = p["h_fouls"] + p["a_fouls"]
    p["foul_n"] = p["foul_sum"].notna().astype(float) * 2
    agg = p.groupby(["league_code", "fold"]).agg(
        n=("match_id", "size"), hw=("hw", "sum"), dr=("dr", "sum"), aw=("aw", "sum"),
        o25=("o25", "sum"), bt=("bt", "sum"), hg=("fthg", "sum"), ag=("ftag", "sum"), shots_sum=("shots_sum", "sum"), shots_n=("shots_n", "sum"),
        cor_sum=("cor_sum", "sum"), cor_n=("cor_n", "sum"), foul_sum=("foul_sum", "sum"), foul_n=("foul_n", "sum"))
    all_folds = np.arange(int(fold_of(df["match_date"]).min()), int(fold_of(df["match_date"]).max()) + 1)
    rows = []
    for lg, g in agg.groupby(level=0):
        g = g.droplevel(0).reindex(all_folds, fill_value=0.0)
        roll = g.rolling(prev_folds, min_periods=1).sum().shift(1)
        roll["league_code"] = lg
        roll["fold"] = all_folds
        rows.append(roll.reset_index(drop=True))
    if not rows:
        return pd.DataFrame(columns=["league_code", "fold"])
    r = pd.concat(rows, ignore_index=True)
    n = r["n"].where(r["n"] > 0)
    out = pd.DataFrame({
        "league_code": r["league_code"], "fold": r["fold"].astype(np.int64),
        "lg_n_prev": r["n"].fillna(0.0),
        "lg_home_rate": r["hw"] / n, "lg_draw_rate": r["dr"] / n, "lg_away_rate": r["aw"] / n,
        "lg_hg": r["hg"] / n, "lg_ag": r["ag"] / n, "lg_goals": (r["hg"] + r["ag"]) / n,
        "lg_over25_rate": r["o25"] / n, "lg_btts_rate": r["bt"] / n,
        "lg_shots": r["shots_sum"] / r["shots_n"].where(r["shots_n"] > 0),
        "lg_corners": r["cor_sum"] / r["cor_n"].where(r["cor_n"] > 0),
        "lg_fouls": r["foul_sum"] / r["foul_n"].where(r["foul_n"] > 0),
    })
    return out


def elo_ranks(df: pd.DataFrame, elo: pd.DataFrame, params: EloParams) -> pd.DataFrame:
    """Lig içi Elo sırası: hedef günün BAŞINDAKİ derecelere göre, lig-sezonun tüm takımları arasında."""
    e = df[["match_id", "match_date", "league_code", "season", "league_tier", "home_id", "away_id"]].merge(
        elo[["match_id", "elo_home_post", "elo_away_post"]], on="match_id", how="left")
    pm = played_mask(df)
    e_pl = e[pm]
    codes, hi, ai = _team_index(df)
    tix = pd.Series(np.arange(len(codes)), index=codes)
    hist = History.build(
        np.concatenate([tix[e_pl["home_id"]].to_numpy(), tix[e_pl["away_id"]].to_numpy()]),
        np.concatenate([day_number(e_pl["match_date"]), day_number(e_pl["match_date"])]),
        np.concatenate([e_pl["elo_home_post"].to_numpy(), e_pl["elo_away_post"].to_numpy()]).reshape(-1, 1),
        ["elo"])
    # lig-sezon takım kümeleri (sezon başında fikstürle bilinir)
    ts = pd.concat([
        df[["league_code", "season", "home_id", "league_tier"]].rename(columns={"home_id": "team_id"}),
        df[["league_code", "season", "away_id", "league_tier"]].rename(columns={"away_id": "team_id"}),
    ]).drop_duplicates(["league_code", "season", "team_id"])
    days = df[["league_code", "season", "match_date"]].drop_duplicates()
    grid = days.merge(ts, on=["league_code", "season"])
    gti = tix[grid["team_id"]].to_numpy()
    start, end = hist.locate(gti, day_number(grid["match_date"]))
    has = end > start
    last = hist.values[np.maximum(end - 1, 0), 0]
    init = params.base - params.tier_gap * (grid["league_tier"].to_numpy(float) - 1)
    grid["rating"] = np.where(has, last, init)
    grid["rank"] = grid.groupby(["league_code", "season", "match_date"])["rating"].rank(ascending=False, method="min")
    grid["n_teams"] = grid.groupby(["league_code", "season", "match_date"])["rating"].transform("size")
    key = ["league_code", "season", "match_date"]
    out = df[["match_id"] + key + ["home_id", "away_id"]].merge(
        grid[key + ["team_id", "rank", "n_teams"]].rename(columns={"team_id": "home_id", "rank": "elo_rank_h"}),
        on=key + ["home_id"], how="left")
    out = out.merge(grid[key + ["team_id", "rank"]].rename(columns={"team_id": "away_id", "rank": "elo_rank_a"}),
                    on=key + ["away_id"], how="left")
    return out[["match_id", "elo_rank_h", "elo_rank_a", "n_teams"]].rename(columns={"n_teams": "lg_n_teams"})


def h2h_features(df: pd.DataFrame, n: int = H2H_N) -> pd.DataFrame:
    """Son n kafa kafaya maç (yalnızca tarih < hedef tarih)."""
    h = df["home_id"].to_numpy(np.int64)
    a = df["away_id"].to_numpy(np.int64)
    lo, hi_ = np.minimum(h, a), np.maximum(h, a)
    pair_codes, pair_idx = np.unique(lo * 10_000_000 + hi_, return_inverse=True)
    pm = played_mask(df)
    hg = df["fthg"].to_numpy(float)
    ag = df["ftag"].to_numpy(float)
    home_is_lo = h == lo
    gf_lo = np.where(home_is_lo, hg, ag)
    ga_lo = np.where(home_is_lo, ag, hg)
    vals = np.column_stack([(gf_lo > ga_lo), (gf_lo == ga_lo), (gf_lo < ga_lo), gf_lo + ga_lo, gf_lo - ga_lo]).astype(float)
    days = day_number(df["match_date"])
    hist = History.build(pair_idx[pm], days[pm], vals[pm], ["lo_w", "d", "hi_w", "goals", "lo_gd"])
    start, end = hist.locate(pair_idx, days)
    s, c, rows = hist.window(start, end, n)
    lo_w, d, hi_w, goals, lo_gd = (s[:, i] for i in range(5))
    hw = np.where(home_is_lo, lo_w, hi_w)
    aw = np.where(home_is_lo, hi_w, lo_w)
    gd = np.where(home_is_lo, lo_gd, -lo_gd)
    with np.errstate(invalid="ignore", divide="ignore"):
        return pd.DataFrame({
            "match_id": df["match_id"].to_numpy(),
            "h2h_n": rows.astype(float),
            "h2h_hw": np.where(rows > 0, hw / np.maximum(rows, 1), np.nan),
            "h2h_d": np.where(rows > 0, d / np.maximum(rows, 1), np.nan),
            "h2h_aw": np.where(rows > 0, aw / np.maximum(rows, 1), np.nan),
            "h2h_goals": np.where(rows > 0, goals / np.maximum(rows, 1), np.nan),
            "h2h_gd": np.where(rows > 0, gd / np.maximum(rows, 1), np.nan),
        })


# --------------------------------------------------------------------------- ana fonksiyon

def build_features(matches: pd.DataFrame, elo_params: EloParams | dict | None = None,
                   return_context: bool = False):
    """Maç başına özellik tablosu. Girdi: load_matches() çıktısı (yalnızca izinli sütunlar okunur).

    return_context=True ise (features, ctx) döner; ctx: {'match_xg', 'elo'} (rapor/snapshot için).
    """
    if elo_params is None:
        elo_params = load_elo_params()
    if isinstance(elo_params, dict):
        elo_params = params_from_dict(elo_params)
    df = select_match_columns(matches)
    n = len(df)
    pm = played_mask(df)
    days = day_number(df["match_date"])
    folds = fold_of(df["match_date"])

    xg = match_xg(df)
    elo = compute_elo(df, elo_params)

    codes, hi, ai = _team_index(df)
    long = team_long(df[pm], xg["h_xgv"].to_numpy()[pm], xg["a_xgv"].to_numpy()[pm],
                     xg["xg_real"].to_numpy()[pm].astype(float))
    tix = pd.Series(np.arange(len(codes)), index=codes)
    long_t = tix[long["team_id"]].to_numpy()
    long_d = day_number(long["match_date"])
    hist_all = History.build(long_t, long_d, long[HIST_COLUMNS].to_numpy(float), HIST_COLUMNS)
    is_home = long["is_home"].to_numpy() == 1
    hist_home = History.build(long_t[is_home], long_d[is_home], long.loc[is_home, HIST_COLUMNS].to_numpy(float),
                              HIST_COLUMNS)
    hist_away = History.build(long_t[~is_home], long_d[~is_home], long.loc[~is_home, HIST_COLUMNS].to_numpy(float),
                              HIST_COLUMNS)

    out: dict[str, np.ndarray] = {}
    starts = {}
    for side, tq in (("h", hi), ("a", ai)):
        st, en = _window_features(hist_all, tq, days, side, WINDOWS, BASE_METRICS, EXTRA10_METRICS, out)
        starts[side] = (st, en)
        out[f"{side}_trend"] = out[f"{side}_pts_5"] - out[f"{side}_pts_20"]
        out[f"{side}_n_total"] = (en - st).astype(float)
        out[f"{side}_n_hist"] = np.minimum(en - st, N_HIST_CAP).astype(float)
        prev_day = hist_all.day[np.maximum(en - 1, 0)]
        out[f"{side}_rest"] = np.where(en > st, days - prev_day, np.nan).astype(float)
        out[f"{side}_m14"] = hist_all.count_since(tq, days - 14, en).astype(float)
        out[f"{side}_m30"] = hist_all.count_since(tq, days - 30, en).astype(float)
    # iç saha takımının yalnızca iç saha, deplasman takımının yalnızca deplasman maçları
    tmp: dict[str, np.ndarray] = {}
    _window_features(hist_home, hi, days, "h_v", (VENUE_WINDOW,), BASE_METRICS, [], tmp)
    _window_features(hist_away, ai, days, "a_v", (VENUE_WINDOW,), BASE_METRICS, [], tmp)
    for k, v in tmp.items():
        if "xreal" in k or "xany" in k:
            continue
        out[k] = v

    # sezonda kaçıncı maç (lig-sezon içinde, oynanmış önceki maç sayısı + 1)
    ts_key = pd.Series([f"{a}|{b}" for a, b in zip(np.concatenate([hi, ai]),
                                                     np.concatenate([df["season"].to_numpy(), df["season"].to_numpy()]))])
    ts_codes, ts_idx = np.unique(ts_key.to_numpy(), return_inverse=True)
    ts_h, ts_a = ts_idx[:n], ts_idx[n:]
    ts_hist = History.build(np.concatenate([ts_h[pm], ts_a[pm]]), np.concatenate([days[pm], days[pm]]),
                            np.ones((2 * int(pm.sum()), 1)), ["one"])
    for side, q in (("h", ts_h), ("a", ts_a)):
        st, en = ts_hist.locate(q, days)
        out[f"{side}_season_no"] = (en - st + 1).astype(float)

    feats = pd.DataFrame(out)
    feats.insert(0, "match_id", df["match_id"].to_numpy())
    feats["match_date"] = df["match_date"].to_numpy()
    feats["fold"] = folds
    feats["season"] = df["season"].to_numpy()
    feats["league_code"] = df["league_code"].to_numpy()
    feats["home_id"] = df["home_id"].to_numpy()
    feats["away_id"] = df["away_id"].to_numpy()
    feats["status"] = df["status"].to_numpy()
    feats["rest_diff"] = feats["h_rest"] - feats["a_rest"]

    # Elo
    e = elo.set_index("match_id").loc[df["match_id"].to_numpy()]
    feats["elo_h"] = e["elo_home"].to_numpy()
    feats["elo_a"] = e["elo_away"].to_numpy()
    feats["elo_diff"] = e["elo_diff"].to_numpy()
    feats["elo_p_home"] = e["elo_p_home"].to_numpy()
    rk = elo_ranks(df, elo, elo_params).set_index("match_id").loc[df["match_id"].to_numpy()]
    feats["elo_rank_h"] = rk["elo_rank_h"].to_numpy(float)
    feats["elo_rank_a"] = rk["elo_rank_a"].to_numpy(float)
    feats["lg_n_teams"] = rk["lg_n_teams"].to_numpy(float)
    feats["elo_rank_diff"] = feats["elo_rank_h"] - feats["elo_rank_a"]

    # Lig bağlamı (önceki katmanlardan)
    ls = league_fold_stats(df)
    feats = feats.merge(ls, on=["league_code", "fold"], how="left")
    feats["league_tier"] = df["league_tier"].to_numpy(float)
    feats["league_main"] = (df["league_kind"].to_numpy() == "main").astype(float)
    feats["league_idx"] = df["league_code"].map(LEAGUE_INDEX).fillna(-1).astype(np.int64).to_numpy()

    # H2H
    feats = feats.merge(h2h_features(df), on="match_id", how="left")

    # Stil eşleşmesi (yaklaşık; gerçek taktik veri yok)
    with np.errstate(invalid="ignore", divide="ignore"):
        lsh = feats["lg_shots"]
        feats["style_shot_h"] = (feats["h_sh_10"] / lsh) * (feats["a_sha_10"] / lsh)
        feats["style_shot_a"] = (feats["a_sh_10"] / lsh) * (feats["h_sha_10"] / lsh)
        feats["acc_h"] = feats["h_sot_10"] / feats["h_sh_10"]
        feats["acc_a"] = feats["a_sot_10"] / feats["a_sh_10"]
        feats["acc_diff"] = feats["acc_h"] - feats["acc_a"]
        lc = feats["lg_corners"]
        feats["style_cor_h"] = (feats["h_cor_10"] / lc) * (feats["a_cora_10"] / lc)
        feats["style_cor_a"] = (feats["a_cor_10"] / lc) * (feats["h_cora_10"] / lc)
        feats["foul_sum"] = feats["h_foul_10"] + feats["a_foul_10"]
        feats["foul_diff"] = feats["h_foul_10"] - feats["a_foul_10"]
        feats["xg_diff_10"] = (feats["h_xgf_10"] - feats["h_xga_10"]) - (feats["a_xgf_10"] - feats["a_xga_10"])
        feats["gd_diff_10"] = feats["h_gd_10"] - feats["a_gd_10"]
        feats["pts_diff_10"] = feats["h_pts_10"] - feats["a_pts_10"]

    feats = feats.replace([np.inf, -np.inf], np.nan)
    feats = feats.sort_values(["match_date", "match_id"], kind="mergesort").reset_index(drop=True)
    if return_context:
        return feats, {"match_xg": xg, "elo": elo, "elo_params": elo_params}
    return feats


# Ham maç tablosu sütunları (sonuçlar ve maç İÇİ istatistikler) ve hedefler hiçbir zaman model girdisi olamaz.
FORBIDDEN_COLUMNS = ({"fthg", "ftag", "ftr", "y", "hthg", "htag", "over25", "btts", "goals", "result"}
                     | {c for c in ALLOWED_MATCH_COLUMNS if c.startswith(("h_", "a_"))})


def model_feature_columns(features: pd.DataFrame) -> list[str]:
    """Modelde kullanılabilecek sütunlar (kimlikler, bilgi amaçlı sayımlar, ham sonuç/istatistik sütunları hariç).

    Tabloya sonradan sonuç sütunları eklenmiş olsa bile (ör. y, fthg) bunlar listeye girmez."""
    skip = set(ID_COLUMNS) | set(INFO_COLUMNS) | FORBIDDEN_COLUMNS
    return [c for c in features.columns if c not in skip and pd.api.types.is_numeric_dtype(features[c])
            and not pd.api.types.is_bool_dtype(features[c])]


# --------------------------------------------------------------------------- önbellek

def artifacts_dir() -> Path:
    d = get_settings().artifacts_dir
    d.mkdir(parents=True, exist_ok=True)
    return d


def elo_params_path() -> Path:
    return artifacts_dir() / "elo_params.json"


def load_elo_params() -> EloParams:
    p = elo_params_path()
    if p.exists():
        try:
            return params_from_dict(json.loads(p.read_text())["params"])
        except Exception:  # bozuk dosya -> varsayılan
            return EloParams()
    return EloParams()


def features_path() -> Path:
    return artifacts_dir() / "features.parquet"


def cache_features(matches: pd.DataFrame | None = None, *, tune: bool = True, path: Path | None = None) -> dict:
    """Elo'yu (yalnızca 2008 öncesi veriyle) ayarlar, özellikleri üretir ve parquet'e yazar."""
    from threadpoolctl import threadpool_limits

    from ..data.loader import load_matches
    from .elo import tune_elo
    from .sxg import compare_designs

    t0 = time.time()
    if matches is None:
        matches = load_matches()
    info: dict = {"n_matches": len(matches)}
    limiter = threadpool_limits(limits=2)
    if tune:
        t = time.time()
        res = tune_elo(select_match_columns(matches))
        res["sxg_design_comparison"] = compare_designs(select_match_columns(matches))
        write_text_atomic(elo_params_path(), json.dumps(res, ensure_ascii=False, indent=1, default=str))
        info["elo_tuning"] = {"params": res["params"], "logloss": res["logloss"], "seconds": time.time() - t}
    t = time.time()
    feats = build_features(matches)
    info["build_seconds"] = time.time() - t
    path = path or features_path()
    to_parquet_atomic(feats, path, index=False)  # API çalışırken yarım dosya okunmasın
    info.update({"path": str(path), "n_rows": len(feats), "n_columns": int(feats.shape[1]),
                 "n_model_features": len(model_feature_columns(feats)), "total_seconds": time.time() - t0})
    limiter.restore_original_limits()
    return info


def load_features(path: Path | None = None) -> pd.DataFrame:
    return pd.read_parquet(path or features_path())


def run_features() -> dict:
    """CLI girişi: özellikleri üret ve önbelleğe al."""
    return cache_features()


# Sözlük biçimli yardımcılar (API.md §5) — snapshot modülünden yeniden dışa aktarılır.
from .availability import availability  # noqa: F401
from .snapshot import h2h, style_matchup, team_snapshot  # noqa: F401
