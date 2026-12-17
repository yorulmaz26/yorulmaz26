#!/usr/bin/env python3
"""Adds translation keys to all 6 ARB files and regenerates gen-l10n output.

Usage: python3 tool/add_l10n.py fragment.json
fragment.json: {"dotted.key": {"tr": "...", "en": "...", "it": "...",
                 "de": "...", "fr": "...", "es": "..."}, ...}
Placeholders are written as {name} and must match across languages.
Existing keys are overwritten (so a fragment can be re-applied).
Runs under an exclusive lock so parallel callers do not clobber each other.
"""
import fcntl, json, os, re, subprocess, sys

LANGS = ["tr", "en", "it", "de", "fr", "es"]
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ARB = os.path.join(ROOT, "lib", "l10n")


def ident(key):
    parts = [p for p in re.split(r"[._\-]", key) if p]
    return parts[0] + "".join(p[:1].upper() + p[1:] for p in parts[1:])


def main(path):
    frag = json.load(open(path, encoding="utf-8"))
    errors = []
    for k, v in frag.items():
        missing = [l for l in LANGS if not (v.get(l) or "").strip()]
        if missing:
            errors.append(f"{k}: missing {missing}")
            continue
        ph = {l: sorted(set(re.findall(r"\{(\w+)\}", v[l]))) for l in LANGS}
        if len({tuple(p) for p in ph.values()}) != 1:
            errors.append(f"{k}: placeholder mismatch {ph}")
    if errors:
        sys.exit("\n".join(errors))
    lock = open("/tmp/closetnexa_l10n.lock", "w")
    fcntl.flock(lock, fcntl.LOCK_EX)
    try:
        en = json.load(open(os.path.join(ARB, "app_en.arb"), encoding="utf-8"))
        clash = []
        for k in frag:
            meta = en.get("@" + ident(k))
            if meta and meta.get("description") != f"key: {k}":
                clash.append(f"{k} -> {ident(k)} already used by {meta.get('description')}")
        if clash:
            sys.exit("\n".join(clash))
        for lang in LANGS:
            f = os.path.join(ARB, f"app_{lang}.arb")
            data = json.load(open(f, encoding="utf-8"))
            for k, v in frag.items():
                i = ident(k)
                data[i] = v[lang]
                if lang == "en":
                    meta = {"description": f"key: {k}"}
                    phs = sorted(set(re.findall(r"\{(\w+)\}", v["en"])))
                    if phs:
                        meta["placeholders"] = {p: {"type": "Object"} for p in phs}
                    data["@" + i] = meta
            head = {"@@locale": data.pop("@@locale")}
            keys = sorted(k for k in data if not k.startswith("@"))
            out = dict(head)
            for k in keys:
                out[k] = data[k]
                if ("@" + k) in data:
                    out["@" + k] = data["@" + k]
            with open(f, "w", encoding="utf-8") as fh:
                json.dump(out, fh, ensure_ascii=False, indent=2)
                fh.write("\n")
        env = dict(os.environ)
        env["PATH"] = "/opt/flutter-sdk/flutter/bin:" + env.get("PATH", "")
        subprocess.run(["flutter", "gen-l10n"], cwd=ROOT, check=True, env=env,
                       stdout=subprocess.DEVNULL)
        subprocess.run(["dart", "run", "tool/gen_l10n_lookup.dart"], cwd=ROOT,
                       check=True, env=env, stdout=subprocess.DEVNULL)
        print(f"added/updated {len(frag)} keys")
    finally:
        fcntl.flock(lock, fcntl.LOCK_UN)


if __name__ == "__main__":
    main(sys.argv[1])
