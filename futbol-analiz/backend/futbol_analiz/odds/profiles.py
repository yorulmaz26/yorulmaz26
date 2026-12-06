"""Maç başına oran profili (zaman içinde nokta).

İki mod:
* early  : yalnızca ERKEN oranlar. Kapanış sütunlarına ve hedef maçın sonucuna hiç dokunulmaz.
* closing: erken + kapanış oranları; analiz anı referansı kapanış olasılıklarıdır.

Katman Y'deki bir maç için kullanılan tüm "öğrenilmiş" parçalar (konsensüs şirket/yöntem seçimi,
lig gol ortalaması ve ev avantajı, ani hareket eşikleri) yalnızca Y-07-01'den önceki veriden gelir.
Elo, features.elo.compute_elo ile maç öncesi değerdir.

Sütunlar (her iki mod):
  match_id, match_date, fold, season, league_code, league_tier, league_kind, status, mode,
  p_H, p_D, p_A            analiz anı marjsız 1X2 (early: erken, closing: kapanış konsensüsü)
  mkt_bk, mkt_method, overround, p_O25, p_O25_bk, n_bk
  o_H, o_D, o_A            konsensüs için kullanılan şirketin ham oranları (analiz anı)
  avg_H, avg_D, avg_A      analiz anı piyasa ortalaması (AVG) ham oranları (yoksa NaN)
  (closing) oe_H, oe_D, oe_A  erken konsensüs şirketinin ham erken oranları
  fav_prob, fav_home, log_ha_ratio, draw_pos, margin, margin_src,
  disp_H, disp_D, disp_A, disp_mean, maxavg_H, maxavg_D, maxavg_A, maxavg_mean,
  ps_b365_H, ps_b365_D, ps_b365_A, elo_home, elo_away, elo_diff, elo_exp, mkt_exp, elo_gap,
  tier, lg_goals, lg_home_adv, lg_draw, lg_n
  (elo_exp = Elo beklenen skoru (ev avantajı dahil), mkt_exp = p_H + ½p_D, elo_gap = elo_exp − mkt_exp)
closing modunda ek:
  pe_H, pe_D, pe_A (erken konsensüs), pc_H, pc_D, pc_A (kapanış konsensüs),
  me_H, me_D, me_A / mc_H, mc_D, mc_A: hareket için AYNI şirketin erken / kapanış marjsız olasılıkları
  (mv_bk), mv_H, mv_D, mv_A (= mc − me), mv_abs (½Σ|mv|),
  sharp_H, sharp_D, sharp_A (+1: olasılık ani arttı / oran ani düştü, −1: ani azaldı, 0: değil),
  sharp_any (hareket büyüklüğü geçmiş dağılımın üst %5'inde).
  Kapanış aşamasında bulunmayan yayılım / en yüksek-ortalama / Pinnacle–Bet365 ölçüleri erken aşamadan
  alınır (erken oranlar kapanış anında da bilinir); kaynak `blk_src` sütunundadır.
"""
from __future__ import annotations

from dataclasses import dataclass, field

import numpy as np
import pandas as pd

from .common import fold_of, fold_start
from .margin import overround
from .market import (
    MarketConfig,
    MarketEvaluator,
    bk_odds,
    bk_probs,
    market_probs_pit,
    valid_quote,
)

ID_COLS = ["match_id", "match_date", "season", "league_code", "league_tier", "league_kind", "status"]
OUTCOME_COLS = ["y", "fthg", "ftag"]

# kNN özellikleri: zorunlu + isteğe bağlı gruplar (eksikse o grup olmadan aranır)
KNN_FEATURES = {
    "early": {"required": ["p_H", "p_D", "p_A", "margin", "elo_diff", "tier"],
              "optional": [["lg_goals", "lg_home_adv"], ["disp_mean"], ["p_O25"]]},
    "closing": {"required": ["p_H", "p_D", "p_A", "margin", "elo_diff", "tier"],
                "optional": [["lg_goals", "lg_home_adv"], ["disp_mean"], ["p_O25"], ["mv_H", "mv_D", "mv_A"]]},
}
PROB_FEATURES = ("p_H", "p_D", "p_A")
MOVE_FEATURES = ("mv_H", "mv_D", "mv_A")
CLUSTER_FEATURES = ["p_H", "p_D", "p_A", "p_O25"]

FEATURE_LABELS = {
    "p_H": "Ev sahibi olasılığı (marjsız)", "p_D": "Beraberlik olasılığı (marjsız)",
    "p_A": "Deplasman olasılığı (marjsız)", "fav_prob": "Favori olasılığı", "fav_home": "Ev sahibi favori mi",
    "log_ha_ratio": "Ev/deplasman oran oranı (log)", "draw_pos": "Beraberlik oranının H/A yayılımındaki konumu",
    "margin": "Marj (overround)", "overround": "Konsensüs şirketi marjı",
    "disp_mean": "Şirketler arası yayılım (ort. std)", "disp_H": "Şirketler arası yayılım (ev)",
    "disp_D": "Şirketler arası yayılım (beraberlik)", "disp_A": "Şirketler arası yayılım (deplasman)",
    "maxavg_mean": "En yüksek / ortalama oran oranı (ort.)", "maxavg_H": "En yüksek / ortalama oran (ev)",
    "maxavg_D": "En yüksek / ortalama oran (beraberlik)", "maxavg_A": "En yüksek / ortalama oran (deplasman)",
    "ps_b365_H": "Pinnacle − Bet365 farkı (ev olasılığı)", "ps_b365_D": "Pinnacle − Bet365 farkı (beraberlik)",
    "ps_b365_A": "Pinnacle − Bet365 farkı (deplasman)", "p_O25": "Üst 2.5 olasılığı (marjsız)",
    "elo_diff": "Elo farkı (ev − deplasman)", "tier": "Lig seviyesi", "lg_goals": "Lig gol ortalaması (geçmiş)",
    "lg_home_adv": "Lig ev avantajı (geçmiş, gol farkı)", "lg_draw": "Lig beraberlik oranı (geçmiş)",
    "elo_exp": "Elo beklenen skoru (ev)", "mkt_exp": "Piyasa beklenen skoru (ev)",
    "elo_gap": "Elo − piyasa beklenen skor farkı", "n_bk": "Şirket sayısı",
    "pe_H": "Erken ev olasılığı", "pe_D": "Erken beraberlik olasılığı",
    "pe_A": "Erken deplasman olasılığı", "pc_H": "Kapanış ev olasılığı", "pc_D": "Kapanış beraberlik olasılığı",
    "pc_A": "Kapanış deplasman olasılığı", "mv_H": "Erken→kapanış hareketi (ev olasılığı)",
    "mv_D": "Erken→kapanış hareketi (beraberlik)", "mv_A": "Erken→kapanış hareketi (deplasman)",
    "mv_abs": "Hareket büyüklüğü", "sharp_any": "Ani hareket bayrağı",
}


@dataclass
class ProfileInfo:
    mode: str
    market_configs: dict[str, dict[int, MarketConfig]] = field(default_factory=dict)
    sharp_thresholds: dict[int, dict[str, float]] = field(default_factory=dict)
    league_stats: pd.DataFrame | None = None


def league_history_stats(matches: pd.DataFrame, folds: list[int] | np.ndarray, lookback: int = 3,
                         min_n: int = 200) -> pd.DataFrame:
    """Katman Y için lig gol ortalaması / ev avantajı / beraberlik oranı: [Y−lookback, Y) katmanlarındaki
    oynanmış maçlar (yetersizse Y öncesi tüm maçlar; lig hiç yoksa tüm liglerin pencere ortalaması)."""
    pl = matches[(matches["status"] == "played") & matches["fthg"].notna() & matches["ftag"].notna()].copy()
    pl["fold"] = fold_of(pl["match_date"].to_numpy())
    pl["goals"] = pl["fthg"] + pl["ftag"]
    pl["gd"] = pl["fthg"] - pl["ftag"]
    pl["draw"] = (pl["fthg"] == pl["ftag"]).astype(float)
    agg = pl.groupby(["league_code", "fold"]).agg(n=("goals", "size"), goals=("goals", "sum"), gd=("gd", "sum"),
                                                  draw=("draw", "sum")).reset_index()
    leagues = sorted(matches["league_code"].dropna().unique())
    rows = []
    for y in sorted(set(int(v) for v in folds)):
        win = agg[(agg["fold"] < y) & (agg["fold"] >= y - lookback)]
        allp = agg[agg["fold"] < y]
        wl = win.groupby("league_code")[["n", "goals", "gd", "draw"]].sum()
        al = allp.groupby("league_code")[["n", "goals", "gd", "draw"]].sum()
        g_n = win["n"].sum()
        g_goals = win["goals"].sum() / g_n if g_n else np.nan
        g_gd = win["gd"].sum() / g_n if g_n else np.nan
        g_draw = win["draw"].sum() / g_n if g_n else np.nan
        for lg in leagues:
            src = None
            if lg in wl.index and wl.loc[lg, "n"] >= min_n:
                src = wl.loc[lg]
            elif lg in al.index and al.loc[lg, "n"] > 0:
                src = al.loc[lg]
            if src is not None:
                rows.append((y, lg, src["goals"] / src["n"], src["gd"] / src["n"], src["draw"] / src["n"],
                             int(src["n"])))
            else:
                rows.append((y, lg, g_goals, g_gd, g_draw, 0))
    return pd.DataFrame(rows, columns=["fold", "league_code", "lg_goals", "lg_home_adv", "lg_draw", "lg_n"])


def _used_odds(ow: pd.DataFrame, phase: str, used_bk: np.ndarray) -> np.ndarray:
    out = np.full((len(ow), 3), np.nan)
    for bk in pd.unique(used_bk[pd.notna(used_bk)]):
        sel = used_bk == bk
        out[sel] = bk_odds(ow.loc[sel], phase, bk)
    return out


def _phase_block(ow: pd.DataFrame, phase: str) -> dict[str, np.ndarray]:
    """Şirket yayılımı, en yüksek/ortalama ve Pinnacle–Bet365 farkı (yalnızca verilen aşamanın sütunları)."""
    n = len(ow)
    res: dict[str, np.ndarray] = {}
    nbk = ow[f"{phase}_n_bk"].to_numpy(dtype=float) if f"{phase}_n_bk" in ow else np.zeros(n)
    for s in ("H", "D", "A"):
        c = f"{phase}_disp_{s}"
        v = ow[c].to_numpy(dtype=float) if c in ow else np.full(n, np.nan)
        res[f"disp_{s}"] = np.where(nbk >= 2, v, np.nan)
        avg = ow[f"{phase}_AVG_{s}"].to_numpy(dtype=float) if f"{phase}_AVG_{s}" in ow else np.full(n, np.nan)
        mx = ow[f"{phase}_MAX_{s}"].to_numpy(dtype=float) if f"{phase}_MAX_{s}" in ow else np.full(n, np.nan)
        bkmax = ow[f"{phase}_bkmax_{s}"].to_numpy(dtype=float) if f"{phase}_bkmax_{s}" in ow else np.full(n, np.nan)
        mx = np.where(np.isfinite(mx), mx, bkmax)
        with np.errstate(invalid="ignore", divide="ignore"):
            res[f"maxavg_{s}"] = mx / avg
    dd = np.c_[res["disp_H"], res["disp_D"], res["disp_A"]]
    cnt = np.isfinite(dd).sum(axis=1)
    res["disp_mean"] = np.where(cnt > 0, np.nansum(dd, axis=1) / np.maximum(cnt, 1), np.nan)
    with np.errstate(invalid="ignore"):
        res["maxavg_mean"] = np.mean(np.c_[res["maxavg_H"], res["maxavg_D"], res["maxavg_A"]], axis=1)
    ps, _ = bk_probs(ow, phase, "PS", "multiplicative")
    b3, _ = bk_probs(ow, phase, "B365", "multiplicative")
    for i, s in enumerate(("H", "D", "A")):
        res[f"ps_b365_{s}"] = ps[:, i] - b3[:, i]
    avg_o = bk_odds(ow, phase, "AVG")
    res["avg_overround"] = np.where(valid_quote(avg_o), overround(avg_o), np.nan)
    res["n_bk"] = nbk
    return res


BLOCK_GROUPS = {
    "disp": ["disp_H", "disp_D", "disp_A", "disp_mean"],
    "maxavg": ["maxavg_H", "maxavg_D", "maxavg_A", "maxavg_mean"],
    "ps_b365": ["ps_b365_H", "ps_b365_D", "ps_b365_A"],
}
MOVE_ORDER = ("PS", "AVG", "B365", "MAX", "BFE")


def _movement(ow: pd.DataFrame, pref_bk: np.ndarray, method: np.ndarray) -> dict[str, np.ndarray]:
    """Erken→kapanış hareketi AYNI şirketin iki aşamadaki marjsız olasılıklarıyla hesaplanır.
    Şirket önceliği: satırın kapanış konsensüs şirketi, sonra MOVE_ORDER. Yöntem satırın kapanış yöntemi."""
    n = len(ow)
    me = np.full((n, 3), np.nan)
    mc = np.full((n, 3), np.nan)
    used = np.full(n, None, dtype=object)
    methods = [m for m in pd.unique(method) if isinstance(m, str)]
    cand: dict[tuple[str, str], tuple[np.ndarray, np.ndarray, np.ndarray]] = {}
    for m in methods:
        for bk in MOVE_ORDER:
            e, _ = bk_probs(ow, "early", bk, m)
            c, _ = bk_probs(ow, "closing", bk, m)
            cand[(bk, m)] = (e, c, np.isfinite(e[:, 0]) & np.isfinite(c[:, 0]))
    for pass_ in (0, 1):
        for m in methods:
            for bk in MOVE_ORDER:
                e, c, ok = cand[(bk, m)]
                sel = ok & (method == m) & pd.isna(used)
                if pass_ == 0:
                    sel &= (pref_bk == bk)
                if sel.any():
                    me[sel] = e[sel]
                    mc[sel] = c[sel]
                    used[sel] = bk
    return {"me": me, "mc": mc, "mv_bk": used}


def build_profiles(matches: pd.DataFrame, odds_wide: pd.DataFrame, elo_df: pd.DataFrame | None,
                   mode: str = "early", *, market_configs: dict[str, dict[int, MarketConfig]] | None = None,
                   evaluators: dict[str, MarketEvaluator] | None = None, lookback: int = 3,
                   return_info: bool = False):
    """Oran profillerini üretir (bkz. modül belgesi). `return_info=True` ise (profiles, ProfileInfo)."""
    if mode not in ("early", "closing"):
        raise ValueError("mode early|closing olmalı")
    market_configs = dict(market_configs or {})
    evaluators = evaluators if evaluators is not None else {}
    info = ProfileInfo(mode=mode)
    # early modunda kapanış sütunları baştan atılır (sızıntıyı imkânsız kılar)
    if mode == "early":
        ow = odds_wide[[c for c in odds_wide.columns if not c.startswith("closing_")]].copy()
    else:
        ow = odds_wide.copy()
    sel_matches = matches[["match_id", "match_date", "y"]]

    def phase_probs(phase: str) -> pd.DataFrame:
        ev = evaluators.get(phase) or MarketEvaluator(ow, sel_matches, phase)
        evaluators[phase] = ev
        res, cfgs = market_probs_pit(ow, sel_matches, phase, ev, market_configs.get(phase))
        info.market_configs[phase] = cfgs
        return res

    pe = phase_probs("early")
    base = matches[ID_COLS].copy()
    base["match_date"] = pd.to_datetime(base["match_date"])
    pe = pe.rename(columns={"mkt_H": "pe_H", "mkt_D": "pe_D", "mkt_A": "pe_A", "mkt_overround": "pe_overround",
                            "mkt_bk": "pe_bk", "mkt_method": "pe_method", "mkt_O25": "pe_O25",
                            "mkt_O25_bk": "pe_O25_bk", "mkt_n_bk": "pe_n_bk"}).drop(columns=["fold"])
    df = base.merge(pe, on="match_id", how="left")
    if mode == "closing":
        pc = phase_probs("closing").rename(columns={
            "mkt_H": "pc_H", "mkt_D": "pc_D", "mkt_A": "pc_A", "mkt_overround": "pc_overround", "mkt_bk": "pc_bk",
            "mkt_method": "pc_method", "mkt_O25": "pc_O25", "mkt_O25_bk": "pc_O25_bk", "mkt_n_bk": "pc_n_bk"}
        ).drop(columns=["fold"])
        df = df.merge(pc, on="match_id", how="left")
        df = df[df["pc_H"].notna()].copy()
        ref, phase = "pc", "closing"
    else:
        df = df[df["pe_H"].notna()].copy()
        ref, phase = "pe", "early"
    df = df.sort_values(["match_date", "match_id"]).reset_index(drop=True)
    df["fold"] = fold_of(df["match_date"].to_numpy())
    df["mode"] = mode
    ow_al = df[["match_id"]].merge(ow, on="match_id", how="left")

    for s in ("H", "D", "A"):
        df[f"p_{s}"] = df[f"{ref}_{s}"]
    df["mkt_bk"] = df[f"{ref}_bk"]
    df["mkt_method"] = df[f"{ref}_method"]
    df["overround"] = df[f"{ref}_overround"]
    df["n_bk"] = df[f"{ref}_n_bk"]
    if mode == "closing":
        df["p_O25"] = df["pc_O25"].where(df["pc_O25"].notna(), df["pe_O25"])
        df["p_O25_bk"] = np.where(df["pc_O25"].notna(), df["pc_O25_bk"],
                                  np.where(df["pe_O25"].notna(), "early:" + df["pe_O25_bk"].astype(str), None))
    else:
        df["p_O25"] = df["pe_O25"]
        df["p_O25_bk"] = df["pe_O25_bk"]

    o = _used_odds(ow_al, phase, df["mkt_bk"].to_numpy())
    df["o_H"], df["o_D"], df["o_A"] = o[:, 0], o[:, 1], o[:, 2]
    avg = bk_odds(ow_al, phase, "AVG")
    avg[~valid_quote(avg)] = np.nan
    df["avg_H"], df["avg_D"], df["avg_A"] = avg[:, 0], avg[:, 1], avg[:, 2]
    if mode == "closing":  # erken konsensüs şirketinin ham erken oranları (gösterim için)
        oe = _used_odds(ow_al, "early", df["pe_bk"].to_numpy(dtype=object))
        df["oe_H"], df["oe_D"], df["oe_A"] = oe[:, 0], oe[:, 1], oe[:, 2]
    df["fav_prob"] = np.maximum(df["p_H"], df["p_A"])
    df["fav_home"] = (df["p_H"] >= df["p_A"]).astype(float)
    with np.errstate(invalid="ignore", divide="ignore"):
        lo = np.log(o)
        df["log_ha_ratio"] = lo[:, 0] - lo[:, 2]
        omin = np.minimum(lo[:, 0], lo[:, 2])
        omax = np.maximum(lo[:, 0], lo[:, 2])
        df["draw_pos"] = np.clip((lo[:, 1] - omin) / np.maximum(omax - omin, 0.05), -2.0, 10.0)
    blk = _phase_block(ow_al, phase)
    if mode == "closing":
        blk_e = _phase_block(ow_al, "early")
        src = np.full(len(df), "closing", dtype=object)
        for grp, cols in BLOCK_GROUPS.items():
            key = cols[-1] if grp != "ps_b365" else cols[0]
            use_e = ~np.isfinite(blk[key]) & np.isfinite(blk_e[key])
            for c in cols:
                blk[c] = np.where(use_e, blk_e[c], blk[c])
            if grp == "disp":
                src = np.where(use_e, "early", src)
        df["blk_src"] = src
        avg_ov = np.where(np.isfinite(blk["avg_overround"]), blk["avg_overround"], blk_e["avg_overround"])
        avg_src = np.where(np.isfinite(blk["avg_overround"]), "AVG", np.where(np.isfinite(blk_e["avg_overround"]),
                                                                              "AVG_early", None))
    else:
        df["blk_src"] = "early"
        avg_ov = blk["avg_overround"]
        avg_src = np.where(np.isfinite(avg_ov), "AVG", None)
    df["margin"] = np.where(np.isfinite(avg_ov), avg_ov, df["overround"])
    df["margin_src"] = np.where(pd.notna(avg_src), avg_src, df["mkt_bk"])
    for k, v in blk.items():
        if k in ("avg_overround", "n_bk"):
            continue
        df[k] = v

    if elo_df is not None and len(elo_df):
        ecols = [c for c in ("elo_home", "elo_away", "elo_diff", "elo_p_home") if c in elo_df.columns]
        df = df.merge(elo_df[["match_id"] + ecols], on="match_id", how="left")
        if "elo_p_home" not in df:
            df["elo_p_home"] = np.nan
    else:
        for c in ("elo_home", "elo_away", "elo_diff", "elo_p_home"):
            df[c] = np.nan
    df = df.rename(columns={"elo_p_home": "elo_exp"})
    df["mkt_exp"] = df["p_H"] + 0.5 * df["p_D"]
    df["elo_gap"] = df["elo_exp"] - df["mkt_exp"]
    df["tier"] = df["league_tier"].astype(float)
    ls = league_history_stats(matches, df["fold"].unique(), lookback=lookback)
    info.league_stats = ls
    df = df.merge(ls, on=["fold", "league_code"], how="left")

    if mode == "closing":
        ow_al2 = df[["match_id"]].merge(ow, on="match_id", how="left")
        mv = _movement(ow_al2, df["pc_bk"].to_numpy(dtype=object), df["pc_method"].to_numpy(dtype=object))
        for i, s in enumerate(("H", "D", "A")):
            df[f"me_{s}"] = mv["me"][:, i]
            df[f"mc_{s}"] = mv["mc"][:, i]
            df[f"mv_{s}"] = mv["mc"][:, i] - mv["me"][:, i]
        df["mv_bk"] = mv["mv_bk"]
        df["mv_abs"] = 0.5 * (df["mv_H"].abs() + df["mv_D"].abs() + df["mv_A"].abs())
        df = _sharp_flags(df, info)
    df = df.sort_values(["match_date", "match_id"]).reset_index(drop=True)
    if return_info:
        return df, info
    return df


def _sharp_flags(df: pd.DataFrame, info: ProfileInfo, min_rows: int = 500) -> pd.DataFrame:
    """Ani hareket bayrakları: eşikler katman başlangıcından ÖNCEKİ hareket dağılımının uç %5'i."""
    for c in ("sharp_H", "sharp_D", "sharp_A", "sharp_any"):
        df[c] = np.nan
    dates = df["match_date"].to_numpy()
    has = df["mv_H"].notna().to_numpy()
    for y in sorted(df["fold"].unique()):
        past = has & (dates < np.datetime64(fold_start(int(y))))
        if past.sum() < min_rows:
            continue
        th = {}
        for s in ("H", "D", "A"):
            v = df.loc[past, f"mv_{s}"].to_numpy()
            th[f"q05_{s}"] = float(np.quantile(v, 0.05))
            th[f"q95_{s}"] = float(np.quantile(v, 0.95))
        th["q95_abs"] = float(np.quantile(df.loc[past, "mv_abs"].to_numpy(), 0.95))
        th["n"] = int(past.sum())
        info.sharp_thresholds[int(y)] = th
        sel = (df["fold"].to_numpy() == y) & has
        for s in ("H", "D", "A"):
            v = df.loc[sel, f"mv_{s}"].to_numpy()
            df.loc[sel, f"sharp_{s}"] = np.where(v >= th[f"q95_{s}"], 1.0, np.where(v <= th[f"q05_{s}"], -1.0, 0.0))
        df.loc[sel, "sharp_any"] = (df.loc[sel, "mv_abs"].to_numpy() >= th["q95_abs"]).astype(float)
    return df


def attach_outcomes(profiles: pd.DataFrame, matches: pd.DataFrame) -> pd.DataFrame:
    """Sonuç sütunlarını ekler (yalnızca değerlendirme/araştırma için; profil özelliği DEĞİLDİR):
    y, fthg, ftag, hit_H, hit_D, hit_A, o25 (toplam gol > 2.5), btts."""
    out = profiles.drop(columns=[c for c in ("y", "fthg", "ftag", "hit_H", "hit_D", "hit_A", "o25", "btts")
                                 if c in profiles.columns])
    m = matches[["match_id", "y", "fthg", "ftag"]].copy()
    m["y"] = pd.to_numeric(m["y"], errors="coerce").astype(float)
    out = out.merge(m, on="match_id", how="left")
    ok = out["y"].notna()
    for i, s in enumerate(("H", "D", "A")):
        out[f"hit_{s}"] = np.where(ok, (out["y"] == i).astype(float), np.nan)
    g = out["fthg"] + out["ftag"]
    out["o25"] = np.where(g.notna(), (g > 2.5).astype(float), np.nan)
    out["btts"] = np.where(g.notna(), ((out["fthg"] > 0) & (out["ftag"] > 0)).astype(float), np.nan)
    return out
