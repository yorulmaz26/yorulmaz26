"""PostgreSQL şeması (SQLAlchemy Core). SQLite ile de çalışır (testler için).

Tasarım notları:
* Oranlar `odds_quotes` tablosunda piyasa başına tek satır (o1/ox/o2) olarak tutulur:
  1X2 -> (ev, beraberlik, deplasman); OU -> (üst, -, alt); AH -> (ev, -, deplasman); BTTS -> (var, -, yok).
* Her oran satırı hangi şirkete (bookmaker_id), hangi piyasaya (market, line) ve hangi zamana
  (phase + captured_at) ait olduğunu taşır. `snap_key` benzersizlik anahtarıdır.
* phase: 'early' (football-data erken oran), 'closing' (kapanış), 'collected' (sistem toplayıcısının
  zaman damgalı anlık görüntüsü), 'opening' (gerçek açılış oranı veren bir kaynak eklenirse).
"""
from __future__ import annotations

from sqlalchemy import (
    JSON,
    BigInteger,
    Boolean,
    Column,
    Date,
    DateTime,
    Float,
    ForeignKey,
    Index,
    Integer,
    MetaData,
    SmallInteger,
    String,
    Table,
    Text,
    UniqueConstraint,
)
from sqlalchemy.dialects.postgresql import JSONB

metadata = MetaData()

JSONType = JSON().with_variant(JSONB(), "postgresql")
BigId = BigInteger().with_variant(Integer(), "sqlite")

data_sources = Table(
    "data_sources", metadata,
    Column("id", Integer, primary_key=True),
    Column("code", String(40), nullable=False, unique=True),
    Column("name", String(200), nullable=False),
    Column("url", String(400)),
    Column("license_note", Text),
    Column("attribution", Text),
    Column("status", String(30), nullable=False, default="unknown"),  # active | unavailable | not_configured
    Column("status_detail", Text),
    Column("last_checked_at", DateTime(timezone=True)),
)

ingest_runs = Table(
    "ingest_runs", metadata,
    Column("id", BigId, primary_key=True, autoincrement=True),
    Column("source_code", String(40), nullable=False),
    Column("started_at", DateTime(timezone=True), nullable=False),
    Column("finished_at", DateTime(timezone=True)),
    Column("status", String(20), nullable=False),  # running | ok | partial | failed
    Column("params", JSONType),
    Column("stats", JSONType),
    Column("message", Text),
)

leagues = Table(
    "leagues", metadata,
    Column("id", Integer, primary_key=True),
    Column("code", String(10), nullable=False, unique=True),
    Column("name", String(100), nullable=False),
    Column("country", String(60), nullable=False),
    Column("tier", SmallInteger, nullable=False),
    Column("kind", String(10), nullable=False),
    Column("calendar_year", Boolean, nullable=False, default=False),
)

teams = Table(
    "teams", metadata,
    Column("id", Integer, primary_key=True),
    Column("name", String(120), nullable=False),
    Column("country", String(60), nullable=False),
    UniqueConstraint("country", "name", name="uq_team_country_name"),
)

team_aliases = Table(
    "team_aliases", metadata,
    Column("id", Integer, primary_key=True),
    Column("team_id", Integer, ForeignKey("teams.id", ondelete="CASCADE"), nullable=False),
    Column("source_code", String(40), nullable=False),
    Column("alias", String(160), nullable=False),
    Column("external_id", String(60)),
    UniqueConstraint("source_code", "alias", name="uq_alias_source"),
)

venues = Table(
    "venues", metadata,
    Column("team_id", Integer, ForeignKey("teams.id", ondelete="CASCADE"), primary_key=True),
    Column("stadium", String(160)),
    Column("latitude", Float),
    Column("longitude", Float),
    Column("source_code", String(40)),
)

matches = Table(
    "matches", metadata,
    Column("id", BigId, primary_key=True, autoincrement=True),
    Column("source_key", String(200), nullable=False, unique=True),
    Column("league_id", Integer, ForeignKey("leagues.id"), nullable=False),
    Column("season", String(10), nullable=False),
    Column("match_date", Date, nullable=False),
    Column("kickoff_local", String(5)),           # kaynaktaki saat (İngiltere saati) "HH:MM"
    Column("kickoff_utc", DateTime(timezone=True)),
    Column("home_team_id", Integer, ForeignKey("teams.id"), nullable=False),
    Column("away_team_id", Integer, ForeignKey("teams.id"), nullable=False),
    Column("status", String(12), nullable=False),  # played | scheduled
    Column("fthg", SmallInteger),
    Column("ftag", SmallInteger),
    Column("ftr", String(1)),
    Column("hthg", SmallInteger),
    Column("htag", SmallInteger),
    Column("htr", String(1)),
    Column("referee", String(80)),
    Column("source_code", String(40), nullable=False),
    Column("updated_at", DateTime(timezone=True)),
)
Index("ix_matches_league_date", matches.c.league_id, matches.c.match_date)
Index("ix_matches_date", matches.c.match_date)
Index("ix_matches_home", matches.c.home_team_id, matches.c.match_date)
Index("ix_matches_away", matches.c.away_team_id, matches.c.match_date)

match_stats = Table(
    "match_stats", metadata,
    Column("match_id", BigId, ForeignKey("matches.id", ondelete="CASCADE"), primary_key=True),
    Column("h_shots", SmallInteger), Column("a_shots", SmallInteger),
    Column("h_sot", SmallInteger), Column("a_sot", SmallInteger),
    Column("h_fouls", SmallInteger), Column("a_fouls", SmallInteger),
    Column("h_corners", SmallInteger), Column("a_corners", SmallInteger),
    Column("h_yellow", SmallInteger), Column("a_yellow", SmallInteger),
    Column("h_red", SmallInteger), Column("a_red", SmallInteger),
    Column("h_xg", Float), Column("a_xg", Float),   # yalnızca kaynakta gerçek xG varsa
    Column("attendance", Integer),
)

bookmakers = Table(
    "bookmakers", metadata,
    Column("id", Integer, primary_key=True),
    Column("code", String(12), nullable=False, unique=True),
    Column("name", String(80), nullable=False),
    Column("kind", String(12), nullable=False),  # bookmaker | exchange | aggregate
)

odds_quotes = Table(
    "odds_quotes", metadata,
    Column("id", BigId, primary_key=True, autoincrement=True),
    Column("match_id", BigId, ForeignKey("matches.id", ondelete="CASCADE"), nullable=False),
    Column("bookmaker_id", Integer, ForeignKey("bookmakers.id"), nullable=False),
    Column("market", String(8), nullable=False),     # 1X2 | OU | AH | BTTS
    Column("line", Float, nullable=False, default=0.0),
    Column("phase", String(10), nullable=False),     # early | closing | collected | opening
    Column("captured_at", DateTime(timezone=True)),  # bilinen toplama zamanı (yoksa NULL)
    Column("snap_key", String(40), nullable=False),  # phase veya phase@ISO-zaman
    Column("o1", Float), Column("ox", Float), Column("o2", Float),
    Column("source_code", String(40), nullable=False),
    UniqueConstraint("match_id", "bookmaker_id", "market", "line", "snap_key", name="uq_odds_quote"),
)
Index("ix_odds_match", odds_quotes.c.match_id)

injuries = Table(
    "injuries", metadata,
    Column("id", BigId, primary_key=True, autoincrement=True),
    Column("match_id", BigId, ForeignKey("matches.id", ondelete="CASCADE")),
    Column("team_id", Integer, ForeignKey("teams.id"), nullable=False),
    Column("player_name", String(120), nullable=False),
    Column("kind", String(40)),      # injury | suspension | doubtful
    Column("reason", String(200)),
    Column("reported_at", DateTime(timezone=True)),
    Column("source_code", String(40), nullable=False),
)

lineups = Table(
    "lineups", metadata,
    Column("id", BigId, primary_key=True, autoincrement=True),
    Column("match_id", BigId, ForeignKey("matches.id", ondelete="CASCADE"), nullable=False),
    Column("team_id", Integer, ForeignKey("teams.id"), nullable=False),
    Column("formation", String(20)),
    Column("player_name", String(120), nullable=False),
    Column("position", String(10)),
    Column("is_starting", Boolean, nullable=False),
    Column("rating", Float),
    Column("source_code", String(40), nullable=False),
)

weather = Table(
    "weather", metadata,
    Column("match_id", BigId, ForeignKey("matches.id", ondelete="CASCADE"), primary_key=True),
    Column("temperature_c", Float),
    Column("precipitation_mm", Float),
    Column("wind_kmh", Float),
    Column("humidity", Float),
    Column("weather_code", Integer),
    Column("fetched_at", DateTime(timezone=True)),
    Column("source_code", String(40), nullable=False),
)

model_runs = Table(
    "model_runs", metadata,
    Column("id", BigId, primary_key=True, autoincrement=True),
    Column("model", String(20), nullable=False),     # A | B | MARKET | KNN | RESEARCH
    Column("version", String(40), nullable=False),
    Column("created_at", DateTime(timezone=True), nullable=False),
    Column("train_start", Date), Column("train_end", Date),
    Column("params", JSONType),
    Column("metrics", JSONType),
    Column("artifact_path", String(400)),
)

predictions = Table(
    "predictions", metadata,
    Column("id", BigId, primary_key=True, autoincrement=True),
    Column("match_id", BigId, ForeignKey("matches.id", ondelete="CASCADE"), nullable=False),
    Column("model", String(10), nullable=False),     # A | B | MARKET
    Column("mode", String(10), nullable=False),      # early | closing
    Column("model_run_id", BigId, ForeignKey("model_runs.id")),
    Column("backtest_run_id", BigId),
    Column("created_at", DateTime(timezone=True), nullable=False),
    Column("data_cutoff", Date),
    Column("p_home", Float), Column("p_draw", Float), Column("p_away", Float),
    Column("p_over25", Float), Column("p_btts", Float),
    Column("exp_home_goals", Float), Column("exp_away_goals", Float),
    Column("payload", JSONType),
)
Index("ix_pred_match", predictions.c.match_id, predictions.c.model, predictions.c.mode)
Index("ix_pred_bt", predictions.c.backtest_run_id)

backtest_runs = Table(
    "backtest_runs", metadata,
    Column("id", BigId, primary_key=True, autoincrement=True),
    Column("created_at", DateTime(timezone=True), nullable=False),
    Column("status", String(20), nullable=False),
    Column("config", JSONType),
    Column("summary", JSONType),
)

research_runs = Table(
    "research_runs", metadata,
    Column("id", BigId, primary_key=True, autoincrement=True),
    Column("created_at", DateTime(timezone=True), nullable=False),
    Column("config", JSONType),
    Column("summary", JSONType),
)

odds_patterns = Table(
    "odds_patterns", metadata,
    Column("id", BigId, primary_key=True, autoincrement=True),
    Column("research_run_id", BigId, ForeignKey("research_runs.id", ondelete="CASCADE"), nullable=False),
    Column("pattern_key", String(200), nullable=False),
    Column("mode", String(10), nullable=False),
    Column("outcome", String(4), nullable=False),
    Column("description", Text),
    Column("definition", JSONType),
    Column("discovery_start", Date), Column("discovery_end", Date),
    Column("n_discovery", Integer), Column("observed", Float), Column("expected", Float),
    Column("effect", Float), Column("p_value", Float), Column("q_value", Float),
    Column("holdout_start", Date), Column("holdout_end", Date),
    Column("n_holdout", Integer), Column("holdout_effect", Float), Column("holdout_p", Float),
    Column("status", String(20), nullable=False),
)
Index("ix_patterns_run", odds_patterns.c.research_run_id, odds_patterns.c.status)


BOOKMAKERS: list[tuple[str, str, str]] = [
    ("B365", "Bet365", "bookmaker"),
    ("PS", "Pinnacle", "bookmaker"),
    ("BW", "Bwin (Bet&Win)", "bookmaker"),
    ("IW", "Interwetten", "bookmaker"),
    ("WH", "William Hill", "bookmaker"),
    ("VC", "VC Bet / BetVictor", "bookmaker"),
    ("BV", "BetVictor", "bookmaker"),
    ("LB", "Ladbrokes", "bookmaker"),
    ("CL", "Coral", "bookmaker"),
    ("BFD", "Betfred", "bookmaker"),
    ("BMGM", "BetMGM", "bookmaker"),
    ("PP", "Paddy Power", "bookmaker"),
    ("SKB", "Skybet", "bookmaker"),
    ("SK", "Skybet (eski)", "bookmaker"),
    ("1XB", "1XBet", "bookmaker"),
    ("GB", "Gamebookers", "bookmaker"),
    ("SB", "Sportingbet", "bookmaker"),
    ("SJ", "Stan James", "bookmaker"),
    ("SY", "Stanleybet", "bookmaker"),
    ("SO", "Sporting Odds", "bookmaker"),
    ("BS", "Blue Square", "bookmaker"),
    ("BF", "Betfair (bahis)", "bookmaker"),
    ("BFE", "Betfair Exchange", "exchange"),
    ("AVG", "Piyasa ortalaması", "aggregate"),
    ("MAX", "Piyasa en yükseği", "aggregate"),
    ("APIF", "API-Football (çoklu şirket)", "aggregate"),
]
