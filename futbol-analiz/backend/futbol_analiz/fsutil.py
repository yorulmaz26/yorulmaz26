"""Model/özellik dosyalarının atomik yazımı.

Çalışan API, `artifacts/` altındaki dosyaların değişim zamanını izleyip değişince yeniden yükler
(service/analysis.py). Dosyalar yerinde yazılırsa API yarım dosyayı okuyabilir; bu yüzden her artefakt aynı
dizindeki geçici bir dosyaya yazılır ve `os.replace` ile tek adımda yerine konur.
"""
from __future__ import annotations

import os
from contextlib import contextmanager
from pathlib import Path
from typing import Any, Iterator


@contextmanager
def atomic_path(path: str | os.PathLike) -> Iterator[Path]:
    """`with atomic_path(p) as tmp: yaz(tmp)` — blok hatasız biterse tmp → p (os.replace), yoksa tmp silinir."""
    path = Path(path)
    path.parent.mkdir(parents=True, exist_ok=True)
    tmp = path.with_name(f".{path.name}.tmp-{os.getpid()}")
    try:
        yield tmp
        os.replace(tmp, path)
    finally:
        if tmp.exists():
            try:
                tmp.unlink()
            except OSError:  # pragma: no cover
                pass


def write_text_atomic(path: str | os.PathLike, text: str, encoding: str = "utf-8") -> None:
    with atomic_path(path) as tmp:
        tmp.write_text(text, encoding=encoding)


def to_parquet_atomic(df: Any, path: str | os.PathLike, **kw: Any) -> None:
    with atomic_path(path) as tmp:
        df.to_parquet(tmp, **kw)


def joblib_dump_atomic(obj: Any, path: str | os.PathLike, **kw: Any) -> None:
    import joblib

    with atomic_path(path) as tmp:
        joblib.dump(obj, tmp, **kw)
