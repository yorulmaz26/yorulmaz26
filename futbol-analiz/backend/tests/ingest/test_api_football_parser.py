"""API-Football yanıt ayrıştırıcıları. Örnekler API v3 belgelerindeki BİÇİME göre elle yazılmış
SENTETİK yanıtlardır (hesap askıda olduğundan canlı yanıt alınamadı)."""
from futbol_analiz.ingest.api_football import name_similarity, norm_name, parse_injuries, parse_lineups, parse_odds


def test_name_normalisation():
    assert norm_name("Fenerbahçe SK") == "fenerbahce"
    assert name_similarity("Galatasaray", "Galatasaray SK") == 1.0
    assert name_similarity("Besiktas", "Beşiktaş JK") == 1.0
    assert name_similarity("Arsenal", "Chelsea") < 0.6


def test_parse_odds_markets_and_lines():
    resp = [{"update": "2026-12-05T09:00:00+00:00", "bookmakers": [{"id": 8, "name": "Bet365", "bets": [
        {"id": 1, "name": "Match Winner", "values": [{"value": "Home", "odd": "2.10"}, {"value": "Draw", "odd": "3.40"},
                                                     {"value": "Away", "odd": "3.50"}]},
        {"id": 5, "name": "Goals Over/Under", "values": [{"value": "Over 2.5", "odd": "1.90"}, {"value": "Under 2.5", "odd": "1.95"},
                                                         {"value": "Over 1.5", "odd": "1.30"}, {"value": "Under 1.5", "odd": "3.40"}]},
        {"id": 8, "name": "Both Teams Score", "values": [{"value": "Yes", "odd": "1.80"}, {"value": "No", "odd": "2.00"}]},
        {"id": 99, "name": "Exotic", "values": []}]}]}]
    out = parse_odds(resp)
    kinds = {(o["market"], o["line"]) for o in out}
    assert kinds == {("1X2", 0.0), ("OU", 2.5), ("OU", 1.5), ("BTTS", 0.0)}
    assert all(o["captured_at"].year == 2026 for o in out)


def test_parse_injuries_kinds():
    resp = [{"player": {"id": 1, "name": "Oyuncu 1", "type": "Missing Fixture", "reason": "Red Card"},
             "team": {"id": 10, "name": "A"}, "fixture": {"id": 5}},
            {"player": {"id": 2, "name": "Oyuncu 2", "type": "Questionable", "reason": "Knock"},
             "team": {"id": 10, "name": "A"}, "fixture": {"id": 5}}]
    kinds = [i["kind"] for i in parse_injuries(resp)]
    assert kinds == ["suspension", "doubtful"]


def test_parse_lineups_with_ratings():
    resp = [{"team": {"id": 10, "name": "A"}, "formation": "4-3-3",
             "startXI": [{"player": {"id": 1, "name": "K", "pos": "G"}}],
             "substitutes": [{"player": {"id": 2, "name": "Y", "pos": "M"}}]}]
    players = [{"team": {"id": 10}, "players": [{"player": {"id": 1}, "statistics": [{"games": {"rating": "7.1"}}]}]}]
    out = parse_lineups(resp, players)
    assert out[0]["is_starting"] and out[0]["rating"] == 7.1 and out[1]["rating"] is None
