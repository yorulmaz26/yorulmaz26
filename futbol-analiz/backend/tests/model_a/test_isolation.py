"""Model A yalıtımı: model_a ve features modülleri bahis oranlarını hiçbir aşamada kullanmamalı (MIMARI §0.5)."""
from __future__ import annotations

import ast
import subprocess
import sys
from pathlib import Path

import futbol_analiz

PKG = Path(futbol_analiz.__file__).resolve().parent
CHECKED_DIRS = [PKG / "model_a", PKG / "features"]
FORBIDDEN_NAMES = {"load_odds_wide", "load_odds_long", "load_dataset", "odds_quotes", "bookmakers"}
# data.loader'dan yalnızca maç tablosu yardımcıları alınabilir (Dataset / load_dataset oranları içerir)
ALLOWED_LOADER_NAMES = {"load_matches", "MATCH_COLUMNS", "RESULT_CODE"}
FORBIDDEN_MODULE_PARTS = {"odds", "model_b"}
FORBIDDEN_TEXT = ("odds_quotes", "load_odds", "odds_wide", "early_AVG", "closing_PS", "closing_AVG", "B365")


def _py_files():
    for d in CHECKED_DIRS:
        yield from sorted(d.rglob("*.py"))


def test_no_odds_imports_or_names():
    problems = []
    for f in _py_files():
        tree = ast.parse(f.read_text(encoding="utf-8"))
        for node in ast.walk(tree):
            if isinstance(node, ast.ImportFrom):
                mod = node.module or ""
                parts = set(mod.split("."))
                if parts & FORBIDDEN_MODULE_PARTS:
                    problems.append(f"{f.name}: from {mod} import ...")
                for a in node.names:
                    if a.name in FORBIDDEN_NAMES or a.name in FORBIDDEN_MODULE_PARTS:
                        problems.append(f"{f.name}: import {a.name}")
                    if mod.endswith("loader") and a.name not in ALLOWED_LOADER_NAMES:
                        problems.append(f"{f.name}: from {mod} import {a.name}")
            elif isinstance(node, ast.Import):
                for a in node.names:
                    if set(a.name.split(".")) & FORBIDDEN_MODULE_PARTS:
                        problems.append(f"{f.name}: import {a.name}")
            elif isinstance(node, ast.Attribute) and node.attr in FORBIDDEN_NAMES:
                problems.append(f"{f.name}: .{node.attr}")
            elif isinstance(node, ast.Name) and node.id in FORBIDDEN_NAMES:
                problems.append(f"{f.name}: {node.id}")
    assert not problems, problems


def test_no_odds_text_in_sources():
    for f in _py_files():
        txt = f.read_text(encoding="utf-8")
        for t in FORBIDDEN_TEXT:
            assert t not in txt, f"{f.name} içinde '{t}'"


def test_importing_model_a_does_not_load_odds_modules():
    code = ("import sys; import futbol_analiz.model_a.pipeline, futbol_analiz.model_a.report, "
            "futbol_analiz.features.builder; "
            "bad=[m for m in sys.modules if m.startswith('futbol_analiz.odds') or m.startswith('futbol_analiz.model_b')]; "
            "print(','.join(bad))")
    out = subprocess.run([sys.executable, "-c", code], capture_output=True, text=True, cwd=str(PKG.parent),
                         timeout=120)
    assert out.returncode == 0, out.stderr
    assert out.stdout.strip() == ""


def test_select_match_columns_drops_odds_columns():
    import pandas as pd

    from futbol_analiz.features.common import select_match_columns
    from tests.model_a.synth import make_matches

    m = make_matches(seasons=(2005,), n_teams=6)
    m["early_AVG_H"] = 2.0
    m["closing_PS_H"] = 1.9
    out = select_match_columns(m)
    assert not [c for c in out.columns if "AVG" in c or "PS_" in c]
    assert isinstance(out, pd.DataFrame)
