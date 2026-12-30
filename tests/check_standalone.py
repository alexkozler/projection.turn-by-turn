#!/usr/bin/env python3
"""Check that the package works without other packages.

Every app member the packs use must be in the stock app (`files/porter/fp/<app>.zip`) or be added by the same pack:
the porter does not report a member that only another package adds, and the app then crashes where it is used.

Run from the package root: python3 tests/check_standalone.py
"""
import re
import sys
import zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent


def missing(delta, stock):
    declared, supers, cur = set(), {}, None
    for text in stock:
        cur = re.match(r"\.class .*?(L\S+;)", text).group(1)
        supers[cur] = re.search(r"^\.super (L\S+;)", text, re.M).group(1)
        declared |= {(cur, m) for m in re.findall(r"^\.field (?:\S+ )*?(\S+:\S+)", text, re.M)}
        declared |= {(cur, m) for m in re.findall(r"^\.method .*?(\S+\(\S*\)\S+)$", text, re.M)}
    for line in delta.splitlines():
        m = re.match(r"([CN]) (L\S+;)", line)
        if m:
            cur = m.group(2)
            continue
        m = re.match(r"\.super (L\S+;)", line)
        if m:
            supers.setdefault(cur, m.group(1))
        m = re.match(r"\.field (?:\S+ )*?(\S+:\S+)", line) or re.match(r"\.method .*?(\S+\(\S*\)\S+)$", line)
        if m:
            declared.add((cur, m.group(1)))
    bad = []
    for cls, member in re.findall(r"^R (L\S+;) (\S+)$", delta, re.M):
        c = cls
        while c in supers and (c, member) not in declared:
            c = supers[c]
        # c is outside the app (the framework) or declares the member
        if cls in supers and (c, member) not in declared:
            bad.append("%s->%s" % (cls, member))
    return bad


def main():
    failed = "projection.carplay-aa" in re.search(r"^depends=(.*)$", (ROOT / "NEMESIS.data").read_text(), re.M).group(1)
    if failed:
        print("FAIL NEMESIS.data depends on projection.carplay-aa")
    for p in sorted((ROOT / "files/porter/delta").glob("*.delta")):
        with zipfile.ZipFile(ROOT / "files/porter/fp" / (p.stem + ".zip")) as z:
            stock = [z.read(n).decode() for n in z.namelist() if n.endswith(".smali")]
        bad = missing(p.read_text(), stock)
        print("\n".join("FAIL %s: neither stock nor added here: %s" % (p.stem, b) for b in bad) or "ok   %s" % p.stem)
        failed = failed or bool(bad)
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main())
