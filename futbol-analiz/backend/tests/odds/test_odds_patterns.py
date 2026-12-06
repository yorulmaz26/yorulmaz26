"""Örüntü keşfi: durum mantığı, sıfır hipotezi verisinde sahte pozitif kontrolü (SENTETİK veri)."""
import numpy as np
import pandas as pd

from futbol_analiz.odds.patterns import (
    DimSpec,
    discover,
    null_check,
    null_outcomes,
    pattern_features,
)


def _synthetic(seed=0, n_per_year=6000, years=range(2010, 2016), plant=None):
    """plant: {(lig, yıllar): ev etkisi} — o lig ve yıllarda gerçek ev olasılığı market olasılığından yüksek."""
    rng = np.random.default_rng(seed)
    rows = []
    mid = 1
    for y in years:
        n = n_per_year
        d = pd.Timestamp(f"{y}-08-01") + pd.to_timedelta(rng.integers(0, 300, n), unit="D")
        lg = rng.choice(["L1", "L2", "L3", "L4"], n)
        tiny = rng.random(n) < 0.004
        lg = np.where(tiny, "L5", lg)  # çok az maçlı lig → yetersiz örnek
        pH = rng.uniform(0.2, 0.7, n)
        pD = np.full(n, 0.26)
        pA = 1 - pH - pD
        pA = np.clip(pA, 0.04, None)
        s = pH + pD + pA
        pH, pD, pA = pH / s, pD / s, pA / s
        true = np.c_[pH, pD, pA].copy()
        if plant:
            for (L, ys), eff in plant.items():
                m = (lg == L) & np.isin(y, list(ys))
                true[m, 0] += eff
                true[m, 2] -= eff
        u = rng.random(n)
        res = (u[:, None] > np.cumsum(true, axis=1)[:, :2]).sum(axis=1)
        po = rng.uniform(0.35, 0.65, n)
        o25 = (rng.random(n) < po).astype(float)
        for i in range(n):
            rows.append((mid, d[i], lg[i], pH[i], pD[i], pA[i], po[i], res[i], o25[i]))
            mid += 1
    df = pd.DataFrame(rows, columns=["match_id", "match_date", "league_code", "p_H", "p_D", "p_A", "p_O25", "y", "o25"])
    for i, s in enumerate("HDA"):
        df[f"hit_{s}"] = (df["y"] == i).astype(float)
    df["fav_prob"] = np.maximum(df["p_H"], df["p_A"])
    df["fav_home"] = (df["p_H"] >= df["p_A"]).astype(float)
    dt = pd.to_datetime(df["match_date"])
    df["fold"] = np.where(dt.dt.month >= 7, dt.dt.year, dt.dt.year - 1)
    return df.sort_values("match_date").reset_index(drop=True)


DIMS = [DimSpec("league_code", "lig", "cat", cats=["L1", "L2", "L3", "L4", "L5"]),
        DimSpec("fav_prob", "favori olasılığı", "num", edges=[0.45, 0.55, 0.62], decimals=2)]


def test_status_logic_validated_failed_insufficient():
    # L1: hem keşif hem holdout'ta gerçek etki → doğrulanmalı; L2: yalnızca keşifte → doğrulanamamalı
    df = _synthetic(plant={("L1", tuple(range(2010, 2016))): 0.08, ("L2", (2010, 2011, 2012, 2013)): 0.08})
    reg = discover(df, "early", "2014-07-01", "2016-07-01", dims=DIMS, pairs=True)
    t = reg.table
    key = lambda L, o: t[(t["combo"] == (0,)) & (t["cell"] == (DIMS[0].cats.index(L),)) & (t["outcome"] == o)].iloc[0]
    assert key("L1", "H")["status"] == "dogrulandi"
    assert key("L2", "H")["status"] == "dogrulanamadi"
    assert key("L5", "H")["status"] == "yetersiz_ornek"
    assert key("L3", "H")["status"] in ("anlamsiz", "dogrulanamadi")
    # doğrulama ölçütleri
    v = key("L1", "H")
    assert v["q_value"] < 0.05 and v["holdout_p"] < 0.05 and np.sign(v["holdout_effect"]) == np.sign(v["effect"])
    assert abs(v["holdout_effect"]) >= 0.5 * abs(v["effect"])
    # Bonferroni ve Holm raporlanır
    s = reg.summary()
    assert s["n_significant_bonferroni"] <= s["n_significant_discovery"]
    assert s["n_tests"] == int((t["n"] >= 150).sum())
    rec = reg.records(("dogrulandi",))
    assert rec and rec[0]["status_label"] == "Doğrulandı" and "lig" in rec[0]["description"].lower()


def test_status_requires_half_effect_in_holdout():
    # holdout'ta etki keşfin %50'sinden küçük → doğrulanamadı (yön aynı olsa bile)
    df = _synthetic(seed=5, n_per_year=12000,
                    plant={("L1", (2010, 2011, 2012, 2013)): 0.10, ("L1", (2014, 2015)): 0.02})
    reg = discover(df, "early", "2014-07-01", "2016-07-01", dims=DIMS, pairs=False)
    t = reg.table
    r = t[(t["cell"] == (0,)) & (t["combo"] == (0,)) & (t["outcome"] == "H")].iloc[0]
    assert r["q_value"] < 0.05
    assert r["status"] == "dogrulanamadi"


def test_null_data_gives_no_validated_patterns():
    """Sahte pozitif kontrolü: sonuçlar maçların kendi olasılıklarından örneklendiğinde doğrulanan örüntü ~0."""
    df = _synthetic(seed=3)
    res = null_check(df, "early", "2014-07-01", "2016-07-01", kinds=("resample", "shuffle"), seed=11)
    for r in res:
        assert r["n_validated"] == 0
        assert r["n_significant_discovery"] <= 2
        assert r["n_validated_non_probability"] == 0
    assert [r["is_strict_null"] for r in res] == [True, False]


def test_null_outcomes_resample_keeps_calibration():
    df = _synthetic(seed=4)
    nd = null_outcomes(df, "resample", seed=1)
    assert abs(nd["hit_H"].mean() - nd["p_H"].mean()) < 0.01
    assert nd["hit_H"].notna().all()


def test_pattern_features_expected_deviation():
    df = _synthetic(plant={("L1", tuple(range(2010, 2016))): 0.08})
    reg = discover(df, "early", "2014-07-01", "2016-07-01", dims=DIMS, pairs=True)
    f = pattern_features(reg, df)
    v = reg.validated()
    assert len(v) >= 1
    inL1 = (df["league_code"] == "L1").to_numpy()
    assert (f.loc[inL1, "pat_H"] > 0).all()
    assert (f.loc[inL1, "n_active_patterns"] >= 1).all()
    assert set(f.columns) >= {"pat_H", "pat_D", "pat_A", "pat_O25", "n_active_patterns", "pat_sum_H", "n_active_H"}
    # pat_* = aktif örüntülerin beklenen sapma ORTALAMASI, pat_sum_* = TOPLAMI
    rows, M = reg.active_mask(df, v)
    sel = (rows["outcome"] == "H").to_numpy()
    dev = rows["exp_dev"].to_numpy(dtype=float)[sel]
    Ms = M[:, sel]
    cnt = Ms.sum(axis=1)
    tot = Ms.astype(float) @ dev
    assert np.allclose(f["pat_sum_H"], tot)
    assert np.allclose(f["pat_H"], np.where(cnt > 0, tot / np.maximum(cnt, 1), 0.0))
    assert (f["n_active_H"] == cnt).all()
    # ortalama, tek bir örüntünün sapmasını aşamaz (iç içe hücreler çift sayılmaz)
    assert (f["pat_H"].abs() <= np.abs(dev).max() + 1e-12).all()
    assert pattern_features(None, df)["n_active_patterns"].sum() == 0


def test_discovery_bins_use_only_discovery_data():
    df = _synthetic(seed=7)
    reg1 = discover(df, "early", "2013-07-01", "2015-07-01")
    df2 = df.copy()
    late = pd.to_datetime(df2["match_date"]) >= pd.Timestamp("2013-07-01")
    df2.loc[late, "fav_prob"] = df2.loc[late, "fav_prob"] * 0.5  # keşif sonrası veri bozulur
    reg2 = discover(df2, "early", "2013-07-01", "2015-07-01")
    e1 = {d.key: d.edges for d in reg1.dims}
    e2 = {d.key: d.edges for d in reg2.dims}
    assert e1 == e2
    t1 = reg1.table.set_index("key")
    t2 = reg2.table.set_index("key")
    common = t1.index.intersection(t2.index)
    assert np.allclose(t1.loc[common, "p_value"].to_numpy(dtype=float), t2.loc[common, "p_value"].to_numpy(dtype=float),
                       equal_nan=True)


def test_redundant_tier_league_pairs_not_tested():
    """Lig seviyesi ligin fonksiyonudur: (seviye × lig) ikili hücreleri tekli lig hücresinin kopyası olacağından
    test edilmez (SENTETİK)."""
    df = _synthetic(seed=9)
    df["tier"] = df["league_code"].map({"L1": 1, "L2": 1, "L3": 2, "L4": 2, "L5": 3}).astype(float)
    dims = DIMS + [DimSpec("tier", "lig seviyesi", "cat", cats=[1, 2, 3])]
    reg = discover(df, "early", "2014-07-01", "2016-07-01", dims=dims, pairs=True)
    combos = set(reg.table["combo"])
    assert (0, 2) not in combos and (2, 0) not in combos
    assert (0, 1) in combos and (1, 2) in combos and (2,) in combos


def test_holdout_stage_uses_multiple_testing_correction():
    """Holdout aşaması da çoklu test: keşifte gerçek etki olup holdout'ta etkisi olmayan (küresel sıfır) çok sayıda
    aday taşındığında, BH düzeltmesiyle doğrulanan ~0 olmalı; düzeltmesiz p < 0,05 sayısı şans düzeyinde kalır."""
    plant = {(L, (2010, 2011, 2012, 2013)): 0.08 for L in ("L1", "L2", "L3", "L4")}
    df = _synthetic(seed=7, n_per_year=8000, plant=plant)
    reg = discover(df, "early", "2014-07-01", "2016-07-01", dims=DIMS, pairs=True)
    t = reg.table
    carried = t[t["holdout_p"].notna()]
    assert len(carried) >= 8
    assert "holdout_q" in t.columns and carried["holdout_q"].notna().all()
    assert (carried["holdout_q"] >= carried["holdout_p"] - 1e-12).all()
    assert int((t["status"] == "dogrulandi").sum()) == 0
    s = reg.summary()
    assert s["holdout_corrected"] is True
    assert s["n_holdout_tested"] == len(carried)
    assert abs(s["expected_chance_holdout"] - 0.05 * len(carried)) < 1e-9
    assert s["n_holdout_bh"] == 0
    rec = reg.records(("dogrulanamadi",), limit=1)
    assert rec and rec[0]["holdout"]["q_value"] is not None and rec[0]["holdout_corrected"] is True


def test_validated_patterns_pass_corrected_holdout():
    df = _synthetic(plant={("L1", tuple(range(2010, 2016))): 0.08})
    reg = discover(df, "early", "2014-07-01", "2016-07-01", dims=DIMS, pairs=True)
    v = reg.validated()
    assert len(v) >= 1 and (v["holdout_q"] < 0.05).all()


def test_research_payload_adds_holdout_chance_summary_for_old_files():
    """Eski (holdout düzeltmesiz) araştırma dosyası: holdout şans karşılaştırması örüntü listesinden hesaplanır
    ve örüntüler `holdout_corrected: false` ile işaretlenir (SENTETİK kayıtlar)."""
    from futbol_analiz.odds.report import research_payload

    pats = [{"key": f"k{i}", "effect": -0.02, "status": "dogrulanamadi",
             "holdout": {"n": 500, "effect": (-0.01 if i % 2 else 0.01), "p_value": p}}
            for i, p in enumerate([0.01, 0.04, 0.2, 0.5, 0.7, 0.9, 0.3, 0.6])]
    old = {"multiple_testing": {"alpha": 0.05, "n_tests": 100}, "patterns": pats}
    d = research_payload(old)
    mt = d["multiple_testing"]
    assert mt["holdout_corrected"] is False and mt["n_tests"] == 100
    assert mt["n_holdout_tested"] == 8 and mt["n_holdout_p05"] == 2
    assert abs(mt["expected_chance_holdout"] - 0.4) < 1e-12
    assert mt["n_holdout_bh"] == 0 and mt["holdout_same_direction"] == 4
    assert all(p["holdout_corrected"] is False for p in d["patterns"])
    assert "n_holdout_tested" not in old["multiple_testing"]  # girdi değiştirilmez
    new = {"multiple_testing": {"n_holdout_tested": 3, "holdout_corrected": True}, "patterns": []}
    assert research_payload(new)["multiple_testing"] == new["multiple_testing"]
