"""Komut satırı: python -m futbol_analiz <komut>."""
from __future__ import annotations

import argparse
import json
import logging
import sys


def _ingest(args: argparse.Namespace) -> None:
    from .ingest.football_data import ingest

    leagues = [x for x in (args.leagues or "").split(",") if x] or None
    st = ingest(leagues=leagues, first_year=args.first_year, include_extra=not args.no_extra,
                include_fixtures=not args.no_fixtures)
    print(json.dumps(st, ensure_ascii=False, indent=2, default=str))


def _init_db(args: argparse.Namespace) -> None:
    from .db.engine import init_db

    init_db()
    print("Veritabanı hazır.")


COMMANDS = {
    "init-db": (_init_db, "Tabloları oluştur"),
    "ingest": (_ingest, "football-data.co.uk verisini indir ve yükle"),
}


def build_parser() -> argparse.ArgumentParser:
    p = argparse.ArgumentParser(prog="futbol_analiz")
    p.add_argument("-v", "--verbose", action="store_true")
    sub = p.add_subparsers(dest="cmd", required=True)
    sub.add_parser("init-db", help=COMMANDS["init-db"][1])
    ing = sub.add_parser("ingest", help=COMMANDS["ingest"][1])
    ing.add_argument("--leagues", help="Virgülle lig kodları (ör. E0,T1)")
    ing.add_argument("--first-year", type=int, default=None)
    ing.add_argument("--no-extra", action="store_true")
    ing.add_argument("--no-fixtures", action="store_true")
    return p


def main(argv: list[str] | None = None) -> None:
    p = build_parser()
    args = p.parse_args(argv)
    logging.basicConfig(level=logging.INFO if args.verbose else logging.WARNING,
                        format="%(asctime)s %(levelname)s %(name)s: %(message)s")
    COMMANDS[args.cmd][0](args)


if __name__ == "__main__":
    main(sys.argv[1:])
