"""football-data CSV ayrıştırıcı testleri.

Not: Buradaki CSV satırları kaynağın SÜTUN BİÇİMİNİ sınamak için elle yazılmış SENTETİK örneklerdir;
gerçek maç verisi değildir.
"""
from datetime import date, datetime, timezone

from futbol_analiz.ingest.football_data import (
    ParseReport, extract_odds, parse_date, parse_extra_csv, parse_fixtures_csv, parse_main_csv, read_rows, to_utc,
)
from futbol_analiz.leagues import ALL_LEAGUES

HEADER = ("Div,Date,Time,HomeTeam,AwayTeam,FTHG,FTAG,FTR,HTHG,HTAG,HTR,HxG,AxG,HS,AS,HST,AST,HF,AF,HC,AC,"
          "HY,AY,HR,AR,B365H,B365D,B365A,PSH,PSD,PSA,MaxH,MaxD,MaxA,AvgH,AvgD,AvgA,B365>2.5,B365<2.5,"
          "Avg>2.5,Avg<2.5,AHh,AvgAHH,AvgAHA,B365CH,B365CD,B365CA,AvgCH,AvgCD,AvgCA,AvgC>2.5,AvgC<2.5,AHCh,AvgCAHH,AvgCAHA")
ROW = ("T1,09/08/2026,17:00,Takim A,Takim B,2,1,H,1,0,H,1.8,0.9,15,8,6,3,12,10,7,2,2,3,0,1,"
       "1.9,3.5,4.2,1.95,3.6,4.3,2.0,3.7,4.5,1.92,3.5,4.1,1.8,2.0,1.85,1.95,-0.5,1.9,1.95,"
       "1.8,3.6,4.6,1.82,3.6,4.5,1.75,2.1,-0.75,2.0,1.85")


def _csv(*rows: str) -> bytes:
    return ("﻿" + HEADER + "\n" + "\n".join(rows) + "\n").encode("utf-8")


def test_parse_date_formats():
    assert parse_date("09/08/2026") == date(2026, 8, 9)
    assert parse_date("09/08/06") == date(2006, 8, 9)
    assert parse_date("") is None


def test_to_utc_london_summer_time():
    assert to_utc(date(2026, 8, 9), "17:00") == datetime(2026, 8, 9, 16, 0, tzinfo=timezone.utc)
    assert to_utc(date(2026, 12, 5), "15:00") == datetime(2026, 12, 5, 15, 0, tzinfo=timezone.utc)


def test_main_row_parsed_with_stats_xg_and_odds():
    rep = ParseReport()
    ms = parse_main_csv(_csv(ROW), ALL_LEAGUES["T1"], "2026/27", rep)
    assert len(ms) == 1 and rep.skipped == 0
    m = ms[0]
    assert (m.fthg, m.ftag, m.ftr, m.status) == (2, 1, "H", "played")
    assert m.stats["h_xg"] == 1.8 and m.stats["a_shots"] == 8 and m.stats["a_red"] == 1
    keys = {(o["bk"], o["market"], o["phase"]) for o in m.odds}
    assert ("B365", "1X2", "early") in keys and ("PS", "1X2", "early") in keys
    assert ("AVG", "1X2", "closing") in keys and ("B365", "1X2", "closing") in keys
    assert ("AVG", "OU", "early") in keys and ("AVG", "OU", "closing") in keys
    ah = [o for o in m.odds if o["market"] == "AH"]
    assert {(o["phase"], o["line"]) for o in ah} == {("early", -0.5), ("closing", -0.75)}
    assert m.source_key == "fd:T1:2026-08-09:Takim A:Takim B"


def test_invalid_odds_are_dropped():
    odds = extract_odds({"B365H": "1.0", "B365D": "3", "B365A": "4", "AvgH": "", "AvgD": "3", "AvgA": "4"})
    assert odds == []


def test_trailing_empty_columns_and_bad_rows():
    rep = ParseReport()
    rows = read_rows((HEADER + ",,\n" + ROW + ",,\n" + ROW + ",x\n").encode(), rep)
    assert len(rows) == 1 and rep.reasons.get("fazla_sutun") == 1


def test_unplayed_row_skipped_in_results_file():
    rep = ParseReport()
    row = ROW.replace(",2,1,H,", ",,,,", 1)
    assert parse_main_csv(_csv(row), ALL_LEAGUES["T1"], "2026/27", rep) == []
    assert rep.reasons.get("sonuc_yok") == 1


def test_fixtures_file_gives_scheduled_matches_with_early_odds():
    head = "Div,Date,Time,HomeTeam,AwayTeam,Referee,B365H,B365D,B365A,AvgH,AvgD,AvgA"
    row = "E0,12/12/2026,15:00,Takim X,Takim Y,,2.1,3.4,3.5,2.05,3.4,3.6"
    rep = ParseReport()
    ms = parse_fixtures_csv((head + "\n" + row + "\n").encode(), rep)
    assert len(ms) == 1 and ms[0].status == "scheduled" and ms[0].season == "2026/27"
    assert {o["phase"] for o in ms[0].odds} == {"early"}


def test_extra_league_closing_only_and_season():
    head = "Country,League,Season,Date,Time,Home,Away,HG,AG,Res,PSCH,PSCD,PSCA,AvgCH,AvgCD,AvgCA"
    row = "Brazil,Serie A,2025,10/05/2025,22:30,Time A,Time B,0,0,D,2.5,3.2,3.0,2.4,3.1,2.9"
    rep = ParseReport()
    ms = parse_extra_csv((head + "\n" + row + "\n").encode(), rep)
    assert len(ms) == 1 and ms[0].league_code == "BRA" and ms[0].season == "2025"
    assert {(o["bk"], o["phase"]) for o in ms[0].odds} == {("PS", "closing"), ("AVG", "closing")}
