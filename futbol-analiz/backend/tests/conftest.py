import os

import pytest
from sqlalchemy import create_engine, text

TEST_DB = os.environ.get("FA_TEST_DATABASE_URL", "postgresql+psycopg://postgres@localhost:5432/futbol_test")


@pytest.fixture()
def pg_engine(tmp_path):
    """Boş bir test veritabanı (PostgreSQL). Erişilemezse test atlanır."""
    try:
        eng = create_engine(TEST_DB, future=True)
        with eng.connect() as c:
            c.execute(text("select 1"))
    except Exception as e:  # pragma: no cover
        pytest.skip(f"PostgreSQL test veritabanı yok: {e}")
    from futbol_analiz.config import Settings, set_settings
    from futbol_analiz.db import schema as s
    from futbol_analiz.db.engine import init_db

    s.metadata.drop_all(eng)
    init_db(eng)
    st = Settings(database_url=TEST_DB, data_dir=tmp_path)
    set_settings(st)
    yield eng
    s.metadata.drop_all(eng)
    eng.dispose()
    set_settings(Settings())
