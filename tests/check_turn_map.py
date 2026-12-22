#!/usr/bin/env python3
"""Check the CarPlay maneuver-to-arrow table in the shipped DiPO delta.

`files/porter/delta/HKMC_DiPO.delta` is the fingerprint pack's patch, and its
`aheadIcon(IIII)I` block is the table the HUD uses for the current maneuver.  The
stock table maps the iAP2 types below; the change-highway type (51, 0x33) used to
draw the plain straight arrow, which is issue #135's on-ramp merge.

This pins the artifact, not the runtime path: it checks the sparse-switch and the
labels whose body is a single constant return, but does not model the branches
before the switch (`p0` 1..4, `p2 == 1`).  It also checks the `hudName`/`desc`
blocks that prefer the phone's instruction text on merge/ramp maneuvers.  Only
the DiPO delta has this table; `HKMC_Navi_ExSL.delta` and `Iap2ServerApp.delta`
have no maneuver-type map, and `HKMC_GPM.delta` maps Android Auto turn events to
its own icon codes.

Run from the package root: python3 tests/check_turn_map.py
"""
import re
import sys
import zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
DELTA = ROOT / "files/porter/delta/HKMC_DiPO.delta"
FP = ROOT / "files/porter/fp/HKMC_DiPO.zip"
STOCK = "com/daudio/app/dipo/e/u.smali"

# The complete ic_types table.  Any edit here must be deliberate.
TABLE = {
    0x05: ":ic_begin",
    0x06: ":ic_round",
    0x07: ":ic_round",
    0x08: ":ic_offramp",  # no side: the driving side's exit
    0x09: ":ic_ramp",
    0x0A: ":ic_arrive",
    0x0B: ":ic_dest",
    0x0C: ":ic_arrive",
    0x0D: ":ic_keepl",
    0x0E: ":ic_keepr",
    0x0F: ":ic_ferry",
    0x10: ":ic_ferry",
    0x11: ":ic_ferry",
    0x12: ":ic_uturn",
    0x13: ":ic_round",
    0x14: ":ic_endl",
    0x15: ":ic_endr",
    0x16: ":ic_exitl",
    0x17: ":ic_exitr",
    0x18: ":ic_arrl",
    0x19: ":ic_arrr",
    0x1A: ":ic_uturn",
    0x1B: ":ic_arrive",
    0x1C: ":ic_round",
    0x1D: ":ic_round",
    0x1E: ":ic_round",
    0x1F: ":ic_round",
    0x20: ":ic_round",
    0x21: ":ic_round",
    0x22: ":ic_round",
    0x23: ":ic_round",
    0x24: ":ic_round",
    0x25: ":ic_round",
    0x26: ":ic_round",
    0x27: ":ic_round",
    0x28: ":ic_round",
    0x29: ":ic_round",
    0x2A: ":ic_round",
    0x2B: ":ic_round",
    0x2C: ":ic_round",
    0x2D: ":ic_round",
    0x2E: ":ic_round",
    0x2F: ":ic_sharpl",
    0x30: ":ic_sharpr",
    0x31: ":ic_slightl",
    0x32: ":ic_slightr",
    0x33: ":ic_ramp",  # iAP2 51 CHANGE_HIGHWAY: ramp arrow, not straight (issue #135)
    0x34: ":ic_keepl",
    0x35: ":ic_keepr",
}

# On-ramp/change-highway maneuvers prefer the phone's instruction text
# (`mManeuverDescription`, e/v.DL) over the after-road name (e/v.DN).
TEXT_TYPES = {0x09, 0x33, 0x34, 0x35}

TEXT_VECTORS = [
    (0x33, "Merge onto 485 North", "NC-51", "Merge onto 485 North"),
    (0x33, "", "NC-51", "NC-51"),
    (0x09, "Merge onto I-485 N", "I-485", "Merge onto I-485 N"),
    (0x05, "Turn right onto X", "Y", "Y"),  # other maneuvers keep the road name
]

# iAP2 ManeuverType -> the icon the cluster/HUD must get.
VECTORS = {
    0x05: 0x41,  # FOLLOW_ROAD: plain straight
    0x09: 0x56,  # ON_RAMP: ramp arrow
    0x33: 0x56,  # CHANGE_HIGHWAY (a merge with no side): ramp arrow (issue #135)
    0x34: 0x47,  # CHANGE_HIGHWAY_LEFT: slight left
    0x35: 0x42,  # CHANGE_HIGHWAY_RIGHT: slight right
}


# aheadIcon(maneuver type, driving side, junction type, exit angle) run end to end.  Driving side 1 is driving on the
# left: U-turns loop right, side-less off-ramps leave left and roundabouts take the clockwise 0xc0 set, as stock DiPO.
RUN_VECTORS = [
    ((1, 0, 0, -90), 0x46), ((2, 0, 0, 90), 0x43), ((1, 1, 0, -90), 0x46), ((3, 1, 0, 0), 0x41),
    ((4, 0, 0, 0), 0x48), ((4, 1, 0, 0), 0x49),
    ((0x12, 0, 0, 0), 0x48), ((0x12, 1, 0, 0), 0x49), ((0x1A, 0, 0, 0), 0x48), ((0x1A, 1, 0, 0), 0x49),
    ((0x08, 0, 0, 0), 0x51), ((0x08, 1, 0, 0), 0x52), ((0x17, 1, 0, 0), 0x51), ((0x16, 0, 0, 0), 0x52),
    ((0x06, 0, 1, 0), 0x60), ((0x06, 1, 1, 0), 0xC0), ((0x1C, 0, 1, 90), 0x63), ((0x1C, 1, 1, 90), 0xC3),
    ((0x1D, 1, 1, -90), 0xC9), ((0x1D, 1, 1, -120), 0xC8), ((0x1D, 1, 1, -30), 0xCB), ((0x1D, 1, 1, 180), 0xC6),
    ((0x13, 0, 1, 0), 0x66), ((0x13, 1, 1, 0), 0xC6), ((1, 1, 1, -90), 0xC9),
]


def run_ahead(body, args):
    """Execute the aheadIcon block: p0..p3 = args."""
    code = [l.strip() for l in body[1:] if l.strip() and not l.strip().startswith(("#", ".registers", ".end method"))]
    labels = {}
    for i, l in enumerate(code):
        if l.startswith(":") and l not in labels:
            labels[l] = i
    regs = {"p%d" % k: v for k, v in enumerate(args)}
    pc = 0
    for _ in range(500):
        op = code[pc]
        pc += 1
        if op.startswith(":"):
            continue
        name, _, rest = op.partition(" ")
        a = [x.strip() for x in rest.split(",")]
        if name in ("const/4", "const/16"):
            regs[a[0]] = int(a[1], 0)
        elif name == "add-int/lit16":
            regs[a[0]] = regs[a[1]] + int(a[2], 0)
        elif name in ("if-eq", "if-ne", "if-lt", "if-ge", "if-gt", "if-le"):
            x, y = regs[a[0]], regs[a[1]]
            if {"if-eq": x == y, "if-ne": x != y, "if-lt": x < y, "if-ge": x >= y,
                    "if-gt": x > y, "if-le": x <= y}[name]:
                pc = labels[a[2]]
        elif name in ("if-eqz", "if-nez"):
            if (regs[a[0]] == 0) == (name == "if-eqz"):
                pc = labels[a[1]]
        elif name == "goto":
            pc = labels[a[0]]
        elif name == "sparse-switch":
            i = labels[a[1]] + 2
            while code[i] != ".end sparse-switch":
                key, target = [x.strip() for x in code[i].split("->")]
                if int(key, 0) == regs[a[0]]:
                    pc = labels[target]
                    break
                i += 1
        elif name == "return":
            return regs[a[0]]
        else:
            raise ValueError("unmodelled instruction: " + op)
    raise ValueError("no return")


def simple_icons(lines):
    """label -> icon for labels whose body is `const v0, N` then `return v0`."""
    out = {}
    i = 0
    while i < len(lines):
        label = lines[i].strip()
        i += 1
        if not label.startswith(":") or label.startswith(":."):
            continue
        icon = None
        while i < len(lines):
            s = lines[i].strip()
            if s.startswith(":") or s.startswith(".end") or s.startswith(".method"):
                break
            if s and not s.startswith("#"):
                m = re.fullmatch(r"const/(?:4|16) v0, (0x[0-9a-fA-F]+|\d+)", s)
                if m and icon is None:
                    icon = int(m.group(1), 0)
                elif icon is not None and s == "return v0":
                    out[label] = icon
                    break
                elif icon is not None:
                    break  # more than a single constant return
            i += 1
    return out


def added_method(text, signature):
    """Return the lines of an `A <signature> <count>` block."""
    m = re.search(r"^A " + re.escape(signature) + r" (\d+)\n", text, re.M)
    if not m:
        return None
    count = int(m.group(1))
    lines = text[m.end():].split("\n")[:count]
    if len(lines) != count or lines[-1].strip() != ".end method":
        return None
    return lines


def run_hudname(lines, mtype, instruction, road):
    """Execute hudName's smali: a(v) returns mtype, desc(v) the instruction, e(v) the road."""
    code = [l.strip() for l in lines[1:] if l.strip() and not l.strip().startswith(".")]
    labels = {l: i for i, l in enumerate(code) if l.startswith(":")}
    calls = {"->a(": mtype, "->desc(": instruction, "->e(": road}
    regs, last, pc = {}, None, 0
    for _ in range(200):
        op = code[pc]
        pc += 1
        if op.startswith(":"):
            continue
        name, _, args = op.partition(" ")
        a = [x.strip(" {}") for x in args.split(",")] if args else []
        if name == "invoke-static":
            last = next(v for k, v in calls.items() if k in op)
        elif name == "invoke-virtual" and "Ljava/lang/String;->length()I" in op:
            last = len(regs[a[0]])
        elif name in ("move-result", "move-result-object"):
            regs[a[0]] = last
        elif name in ("const/4", "const/16"):
            regs[a[0]] = int(a[1], 0)
        elif name in ("if-eq", "if-ne"):
            if (regs[a[0]] == regs[a[1]]) == (name == "if-eq"):
                pc = labels[a[2]]
        elif name in ("if-eqz", "if-nez"):
            if (regs[a[0]] in (None, 0)) == (name == "if-eqz"):
                pc = labels[a[1]]
        elif name == "goto":
            pc = labels[a[0]]
        elif name == "return-object":
            return regs[a[0]]
        else:
            raise ValueError("unmodelled instruction: " + op)
    raise ValueError("no return")


def main():
    text = DELTA.read_text(encoding="utf-8")
    m = re.search(r"^A aheadIcon\(IIII\)I (\d+)\n", text, re.M)
    if not m:
        print("FAIL no aheadIcon added-method block in " + str(DELTA))
        return 1
    count = int(m.group(1))
    body = text[m.end():].split("\n")[:count]
    if len(body) != count or body[-1].strip() != ".end method":
        print("FAIL aheadIcon block declares %d lines but does not end at .end method" % count)
        return 1

    labels = [l.strip().split()[0] for l in body if l.strip().startswith(":") and not l.strip().startswith(":.")]
    dupes = sorted({l for l in labels if labels.count(l) > 1})
    if dupes:
        print("FAIL duplicate labels in aheadIcon: " + ", ".join(dupes))
        return 1

    try:
        with zipfile.ZipFile(FP) as pack:
            stock = pack.read(STOCK).decode("utf-8")
    except (OSError, KeyError) as e:
        print("FAIL cannot read %s from %s: %s" % (STOCK, FP, e))
        return 1
    if ".method private static aheadIcon(IIII)I" in stock:
        print("FAIL %s already has aheadIcon; the delta's A block would duplicate it" % STOCK)
        return 1

    icons = simple_icons(body)
    try:
        start = next(i for i, l in enumerate(body) if l.strip() == ":ic_types")
        end = next(i for i in range(start + 1, len(body)) if body[i].strip() == ".end sparse-switch")
    except StopIteration:
        print("FAIL no ic_types sparse-switch")
        return 1

    table = {}
    for line in body[start + 1:end]:
        sm = re.match(r"\s*(0x[0-9a-fA-F]+)\s*->\s*(:\w+)", line)
        if sm:
            table[int(sm.group(1), 0)] = sm.group(2)

    failed = False
    for mtype in sorted(set(TABLE) | set(table)):
        want = TABLE.get(mtype)
        got = table.get(mtype)
        if got != want:
            failed = True
            print("FAIL type %d (0x%02x) -> %s, want %s"
                  % (mtype, mtype, got or "missing", want or "missing"))

    hud = added_method(text, "hudName(Lcom/daudio/app/dipo/e/v;)Ljava/lang/String;")
    desc = added_method(text, "desc(Lcom/daudio/app/dipo/e/v;)Ljava/lang/String;")
    send = added_method(text, "sendHud(ILjava/lang/Integer;Lcom/daudio/app/dipo/e/c;)V")
    if hud is None or desc is None or send is None:
        failed = True
        print("FAIL missing hudName, desc or sendHud block")
    else:
        hud_text = "\n".join(hud)
        if ".registers 4" not in hud_text:
            failed = True
            print("FAIL hudName must use .registers 4 (p0 = v3)")
        if "->hudName(" not in "\n".join(send):
            failed = True
            print("FAIL sendHud does not call hudName")
        if "->desc(" not in hud_text or "->e(" not in hud_text:
            failed = True
            print("FAIL hudName does not use desc and e")
        if not re.search(r"iget-object v0, p0, Lcom/daudio/app/dipo/e/v;->DL:", "\n".join(desc)):
            failed = True
            print("FAIL desc does not read e/v.DL")
        consts = {int(c, 16) for c in re.findall(r"const/16 v1, (0x[0-9a-fA-F]+)", hud_text)}
        if consts != TEXT_TYPES:
            failed = True
            print("FAIL hudName types %s, want %s"
                  % (sorted(hex(c) for c in consts), sorted(hex(c) for c in TEXT_TYPES)))
        for mtype, instruction, road, want in TEXT_VECTORS:
            try:
                got = run_hudname(hud, mtype, instruction, road)
            except (ValueError, KeyError, IndexError, StopIteration) as e:
                got = "error: %s" % e
            if got != want:
                failed = True
                print("FAIL text type %d (0x%02x) -> %r, want %r" % (mtype, mtype, got, want))
            else:
                print("ok   text type %d (0x%02x) -> %r" % (mtype, mtype, got))

    for mtype, want in sorted(VECTORS.items()):
        label = table.get(mtype)
        if label is None:
            failed = True
            print("FAIL type %d (0x%02x): not in ic_types" % (mtype, mtype))
            continue
        got = icons.get(label)
        if got is None:
            failed = True
            print("FAIL type %d (0x%02x): %s body is not a single constant return"
                  % (mtype, mtype, label))
        elif got != want:
            failed = True
            print("FAIL type %d (0x%02x) -> %s = 0x%02x, want 0x%02x"
                  % (mtype, mtype, label, got, want))
        else:
            print("ok   type %d (0x%02x) -> %s = 0x%02x" % (mtype, mtype, label, got))

    for args, want in RUN_VECTORS:
        try:
            got = run_ahead(body, args)
        except (ValueError, KeyError, IndexError) as e:
            got = "error: %s" % e
        if got != want:
            failed = True
            print("FAIL aheadIcon%s -> %s, want 0x%02x" % (args, got if isinstance(got, str) else hex(got), want))
        else:
            print("ok   aheadIcon%s -> 0x%02x" % (args, got))
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main())
