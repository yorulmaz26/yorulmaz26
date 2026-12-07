"""Özellik katmanının ortak yardımcıları (zaman içinde nokta, vektörleştirilmiş pencereler).

Temel fikir: "geçmiş" tablosu (yalnızca oynanmış maçlar, takım bakış açısından uzun biçim) (takım, tarih)
anahtarına göre sıralanır. Bir hedef (takım, tarih d) için `searchsorted(..., side='left')` ile
`tarih < d` olan son satır bulunur; böylece aynı gün oynanan maçlar (hedef maçın kendisi dahil) hiçbir
zaman görülmez. Son N maç toplamları kümülatif toplam farklarıyla hesaplanır.
"""
from __future__ import annotations

from dataclasses import dataclass

import numpy as np
import pandas as pd

from ..data.loader import MATCH_COLUMNS

# Model A / özellikler yalnızca bu sütunları okur (sonuçlar + maç istatistikleri). Başka sütunlar
# (ör. birleştirilmiş tablolardan gelenler) yok sayılır.
ALLOWED_MATCH_COLUMNS: list[str] = list(MATCH_COLUMNS)

DAY_KEY = 1_000_000  # anahtar = grup * DAY_KEY + gün numarası (1970'ten beri gün)


def select_match_columns(matches: pd.DataFrame) -> pd.DataFrame:
    """Yalnızca izinli maç sütunlarını alır ve tarih sırasına koyar (kopya)."""
    cols = [c for c in ALLOWED_MATCH_COLUMNS if c in matches.columns]
    df = matches[cols].copy()
    df["match_date"] = pd.to_datetime(df["match_date"]).astype("datetime64[ns]")
    if "kickoff_utc" not in df.columns:
        df["kickoff_utc"] = pd.NaT
    for c in ALLOWED_MATCH_COLUMNS:
        if c not in df.columns:
            df[c] = np.nan
    df = df.sort_values(["match_date", "match_id"], kind="mergesort").reset_index(drop=True)
    return df[ALLOWED_MATCH_COLUMNS]


def day_number(dates) -> np.ndarray:
    """Tarih(ler) -> 1970-01-01'den beri gün (int64)."""
    d = pd.to_datetime(pd.Series(dates) if not isinstance(dates, (pd.Series, pd.Index)) else dates)
    return d.to_numpy().astype("datetime64[D]").astype(np.int64)


def fold_of(dates) -> np.ndarray:
    """Walk-forward katmanı: Y = [Y-07-01, (Y+1)-07-01). Tarih -> Y."""
    d = pd.DatetimeIndex(pd.to_datetime(dates))
    y = d.year.to_numpy()
    return np.where(d.month.to_numpy() >= 7, y, y - 1).astype(np.int64)


def fold_start(fold: int) -> pd.Timestamp:
    return pd.Timestamp(year=int(fold), month=7, day=1)


def fold_label(fold: int) -> str:
    return f"{int(fold)}/{(int(fold) + 1) % 100:02d}"


def played_mask(df: pd.DataFrame) -> np.ndarray:
    return ((df["status"] == "played") & df["fthg"].notna() & df["ftag"].notna()).to_numpy()


def last_played_fold(matches: pd.DataFrame) -> int | None:
    """Girdideki en son OYNANMIŞ maçın katmanı (oynanmış maç yoksa None).

    Walk-forward hatlarının son katmanı sabit bir yıl yerine buradan türetilir (sezon geçişi): Y-07-01'den sonra
    yeni katmanın ilk maçı oynanınca sonraki tam hat o katmanı da kapsar. Yalnızca fikstürü olan (henüz oynanmamış)
    bir katman son katman sayılmaz."""
    if not len(matches):
        return None
    pm = played_mask(matches)
    if not pm.any():
        return None
    return int(fold_of([pd.to_datetime(matches.loc[pm, "match_date"]).max()])[0])


@dataclass
class History:
    """(grup, tarih) sıralı geçmiş ve GRUP İÇİ kümülatif toplamlar.

    Toplamlar her grup içinde ayrı biriktirilir (grup başında sıfırlanır). Böylece bir satırın pencere toplamı
    yalnızca aynı gruptaki ÖNCEKİ satırlara bağlıdır; başka grupların ya da gelecekteki satırların değerleri
    kayan nokta yuvarlaması düzeyinde bile sonucu etkilemez (sızıntı testleri birebir eşitlik ister).
    """

    key: np.ndarray            # int64 sıralı anahtar
    group: np.ndarray          # grup indeksi (sıralı)
    day: np.ndarray            # gün numarası (sıralı)
    cinc: np.ndarray           # (n, m) grup içi kapsayıcı kümülatif toplam (NaN -> 0)
    ccnt: np.ndarray           # (n, m) grup içi kapsayıcı NaN olmayan sayısı
    columns: list[str]
    values: np.ndarray         # (n, m) sıralı ham değerler

    @classmethod
    def build(cls, group: np.ndarray, day: np.ndarray, values: np.ndarray, columns: list[str]) -> History:
        group = np.asarray(group, dtype=np.int64)
        day = np.asarray(day, dtype=np.int64)
        values = np.asarray(values, dtype=float).reshape(len(group), -1)
        key = group * DAY_KEY + day
        order = np.argsort(key, kind="mergesort")
        key, group, day, values = key[order], group[order], day[order], values[order]
        finite = ~np.isnan(values)
        if len(group):
            g = pd.Series(group)
            cinc = pd.DataFrame(np.where(finite, values, 0.0)).groupby(g.to_numpy(), sort=False).cumsum().to_numpy()
            ccnt = pd.DataFrame(finite.astype(np.int64)).groupby(g.to_numpy(), sort=False).cumsum().to_numpy()
        else:
            cinc = np.zeros((0, values.shape[1]))
            ccnt = np.zeros((0, values.shape[1]), dtype=np.int64)
        return cls(key, group, day, cinc.astype(float), ccnt.astype(float), list(columns), values)

    def locate(self, group_q: np.ndarray, day_q: np.ndarray) -> tuple[np.ndarray, np.ndarray]:
        """Her sorgu için [grup başlangıcı, tarih < d olan son satır + 1) indeksleri."""
        group_q = np.asarray(group_q, dtype=np.int64)
        day_q = np.asarray(day_q, dtype=np.int64)
        start = np.searchsorted(self.key, group_q * DAY_KEY, side="left")
        end = np.searchsorted(self.key, group_q * DAY_KEY + day_q, side="left")
        return start, end

    def _prefix(self, arr: np.ndarray, idx: np.ndarray, start: np.ndarray) -> np.ndarray:
        """Grup başından idx'e kadar (idx hariç) toplam; idx == start ise 0."""
        safe = np.maximum(idx - 1, 0)
        v = arr[safe] if len(arr) else np.zeros((len(idx), self.values.shape[1]))
        return np.where((idx > start)[:, None], v, 0.0)

    def window(self, start: np.ndarray, end: np.ndarray, n: int | None) -> tuple[np.ndarray, np.ndarray, np.ndarray]:
        """Son n satırın (None = hepsi) toplamları, NaN olmayan sayıları ve satır sayısı."""
        lo = start if n is None else np.maximum(end - n, start)
        s = self._prefix(self.cinc, end, start) - self._prefix(self.cinc, lo, start)
        c = self._prefix(self.ccnt, end, start) - self._prefix(self.ccnt, lo, start)
        return s, c, (end - lo)

    def mean(self, start: np.ndarray, end: np.ndarray, n: int | None) -> tuple[np.ndarray, np.ndarray]:
        s, c, rows = self.window(start, end, n)
        with np.errstate(invalid="ignore", divide="ignore"):
            m = np.where(c > 0, s / np.maximum(c, 1), np.nan)
        return m, rows

    def count_since(self, group_q: np.ndarray, day_lo: np.ndarray, end: np.ndarray) -> np.ndarray:
        """[day_lo, d) aralığındaki satır sayısı (end = locate'in ikinci çıktısı)."""
        lo = np.searchsorted(self.key, np.asarray(group_q, dtype=np.int64) * DAY_KEY + np.asarray(day_lo), side="left")
        return np.maximum(end - lo, 0)


def team_long(df: pd.DataFrame, xg_for: np.ndarray | None = None, xg_against: np.ndarray | None = None,
              xg_real: np.ndarray | None = None) -> pd.DataFrame:
    """Oynanmış maçlardan takım bakış açısıyla uzun tablo (her maç iki satır).

    df: select_match_columns çıktısı (yalnızca oynanmış satırlar verilmeli).
    xg_*: df ile hizalı ev/deplasman xG değerleri (gerçek ya da sxG) ve gerçek xG bayrağı (ev/dep aynı).
    """
    n = len(df)
    if xg_for is None:
        xg_for = np.full(n, np.nan)
        xg_against = np.full(n, np.nan)
        xg_real = np.zeros(n)
    hg = df["fthg"].to_numpy(float)
    ag = df["ftag"].to_numpy(float)

    def side(is_home: bool) -> dict[str, np.ndarray]:
        p = "h" if is_home else "a"
        o = "a" if is_home else "h"
        gf, ga = (hg, ag) if is_home else (ag, hg)
        pts = np.where(gf > ga, 3.0, np.where(gf == ga, 1.0, 0.0))
        return {
            "match_id": df["match_id"].to_numpy(),
            "team_id": df[f"{'home' if is_home else 'away'}_id"].to_numpy(),
            "opp_id": df[f"{'away' if is_home else 'home'}_id"].to_numpy(),
            "match_date": df["match_date"].to_numpy(),
            "league_code": df["league_code"].to_numpy(),
            "season": df["season"].to_numpy(),
            "is_home": np.full(n, 1 if is_home else 0),
            "pts": pts, "gf": gf, "ga": ga, "gd": gf - ga,
            "win": (gf > ga).astype(float), "draw": (gf == ga).astype(float), "loss": (gf < ga).astype(float),
            "sh": df[f"{p}_shots"].to_numpy(float), "sha": df[f"{o}_shots"].to_numpy(float),
            "sot": df[f"{p}_sot"].to_numpy(float), "sota": df[f"{o}_sot"].to_numpy(float),
            "cor": df[f"{p}_corners"].to_numpy(float), "cora": df[f"{o}_corners"].to_numpy(float),
            "foul": df[f"{p}_fouls"].to_numpy(float), "foula": df[f"{o}_fouls"].to_numpy(float),
            "xgf": (xg_for if is_home else xg_against).astype(float),
            "xga": (xg_against if is_home else xg_for).astype(float),
            "xreal": np.asarray(xg_real, dtype=float),
        }

    out = pd.concat([pd.DataFrame(side(True)), pd.DataFrame(side(False))], ignore_index=True)
    out["xany"] = out["xgf"].notna().astype(float)
    return out
