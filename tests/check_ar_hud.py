#!/usr/bin/env python3
"""Check the AR HUD native-turn translation added to the DiPO and GPM deltas.

Both deltas wrap NavigationCluster.updateTBTInfo with epp/ArHud.update: near a maneuver
(<= 457 m) a projection icon becomes the car's native DisplayType with its angle, side
streets 0 and distance bar; everything else passes through unchanged.  Compiles and runs
native/ar/ArHud.java and native/gate/Gate.java against stubs for the translation and
distance-rounding vectors, then checks the helper classes and roundDistance calls are
embedded in both deltas and wired into DiPO e/u.a, DiPO sendHudDist, GPM updateTBTInfo
and GPM sendHudDist.

Run from the package root: python3 tests/check_ar_hud.py
"""
import hashlib
import re
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
AR_HUD = ROOT / "native/ar/ArHud.java"
GATE = ROOT / "native/gate/Gate.java"
DELTAS = {
    "DiPO": (ROOT / "files/porter/delta/HKMC_DiPO.delta",
             "Lcom/daudio/app/dipo/e/u;", "a(Ljava/lang/Integer;Ljava/lang/Object;)V", 1,
             "A sendHudDist(FI)V"),
    "GPM": (ROOT / "files/porter/delta/HKMC_GPM.delta",
            "Lcom/google/android/projection/sink/navigation/GpmNaviTBTManager;", "updateTBTInfo()V", 2,
            "A sendHudDist()V"),
}
STATIC_CALL = "invoke-static/range {v0 .. v9}, Lepp/ArHud;->update(Lcom/hkmc/cluster/NavigationCluster;IIFFIIIII)V"
VIRTUAL_CALL_RE = re.compile(r"invoke-virtual/range \{v0 \.\. v9\}, Lcom/hkmc/cluster/NavigationCluster;->updateTBTInfo\(IIFFIIIII\)V")

# Increment when native/ar/ArHud.java or native/gate/Gate.java changes; rebuild both delta N blocks with the NEMESIS porter.
AR_HUD_SHA256 = "93d00cc75003260930f2645da406fb0400d97e8c2250127bf43ac1f8f6ee2348"
GATE_SHA256 = "7caf7c7a20648d7f61334af5217f0ba6917c744920b809e025bd04e3481d47d4"

JAVA_STUB = """package com.hkmc.cluster;
public class NavigationCluster {
    public int type, side, distErr, combi, unit, bar, barErr, calls;
    public float direction, distance;
    public void updateTBTInfo(int type, int sideStreet, float direction, float distance,
            int distanceError, int combiSideStreet, int unit, int bar, int barError) {
        this.type = type; this.side = sideStreet; this.direction = direction; this.distance = distance;
        this.distErr = distanceError; this.combi = combiSideStreet; this.unit = unit; this.bar = bar;
        this.barErr = barError; this.calls++;
    }
}
"""

JAVA_TEST = """import com.hkmc.cluster.NavigationCluster;
import epp.ArHud;
import epp.Gate;
import java.lang.reflect.Field;

public final class ArHudTest {
    static NavigationCluster c;
    static void reset() { c = new NavigationCluster(); }
    static void call(int type, int side, float dir, float dist, int distErr, int combi, int unit, int bar, int barErr) {
        reset();
        ArHud.update(c, type, side, dir, dist, distErr, combi, unit, bar, barErr);
    }
    static void converted(int icon, int type, int angle, float meters, int unit, float distance) {
        call(icon, 65535, 12.5f, distance, 0, 7, unit, 32, -2);
        if (c.type != type || c.side != 0 || c.direction != angle || c.distance != distance
                || c.distErr != 0 || c.combi != 7 || c.unit != unit || c.barErr != 0) {
            throw new AssertionError("icon " + icon + " -> type=" + c.type + " side=" + c.side
                    + " dir=" + c.direction + " dist=" + c.distance + " err=" + c.distErr
                    + " combi=" + c.combi + " unit=" + c.unit + " bar=" + c.bar + " barErr=" + c.barErr);
        }
        int want = Math.max(1, Math.min(9, (int) (meters * 10f / 457f))) * 10;
        if (c.bar != want) throw new AssertionError("icon " + icon + " bar=" + c.bar + " want " + want);
    }
    static void passed(int icon, int side, float dir, float dist, int distErr, int combi, int unit, int bar, int barErr) {
        call(icon, side, dir, dist, distErr, combi, unit, bar, barErr);
        if (c.type != icon || c.side != side || Float.compare(c.direction, dir) != 0
                || Float.compare(c.distance, dist) != 0 || c.distErr != distErr || c.combi != combi
                || c.unit != unit || c.bar != bar || c.barErr != barErr) {
            throw new AssertionError("pass-through changed icon " + icon);
        }
    }
    static void setStep(int step) throws Exception {
        Field f = Gate.class.getDeclaredField("ROUND_STEP");
        f.setAccessible(true);
        f.setInt(null, step);
    }
    static void same(float got, float want, String why) {
        if (Float.compare(got, want) != 0) throw new AssertionError(why + ": got " + got + " want " + want);
    }
    static void approx(float got, float want, String why) {
        if (Math.abs(got - want) > 0.001f) throw new AssertionError(why + ": got " + got + " want " + want);
    }
    static final class FakeManeuver {
        private int DM = 67, DS = 0, DU = -90;
        private int[] DT = {90};
    }
    static void rounding() throws Exception {
        setStep(0);
        call(67, 65535, 12.5f, 123f, 0, 7, 0, 32, -2);
        same(c.distance, 123f, "off");
        setStep(5);
        call(67, 65535, 12.5f, 123f, 0, 7, 0, 32, -2);
        same(c.distance, 125f, "metres nearest 5");
        call(67, 65535, 12.5f, 116f, 0, 7, 3, 32, -2);
        same(c.distance, 115f, "feet nearest 5");
        call(67, 65535, 12.5f, 102f, 0, 7, 0, 32, -2);
        same(c.distance, 100f, "metres 102 nearest 5");
        call(64, 65535, 12.5f, 123f, 0, 7, 0, 32, -2);
        same(c.distance, 125f, "pass-through nearest 5");
        setStep(10);
        call(67, 65535, 12.5f, 116f, 0, 7, 0, 32, -2);
        same(c.distance, 120f, "metres 116 nearest 10");
        call(67, 65535, 12.5f, 123f, 0, 7, 3, 32, -2);
        same(c.distance, 120f, "feet 123 nearest 10");
        call(67, 65535, 12.5f, 0.4f, 0, 7, 1, 32, -2);
        same(c.distance, 0.4f, "km untouched");
        call(67, 65535, 12.5f, 0.2f, 0, 7, 2, 32, -2);
        same(c.distance, 0.2f, "miles untouched");
        call(67, 65535, 12.5f, 300f, 0, 7, 4, 32, -2);
        same(c.distance, 300f, "yards untouched");
        setStep(5);
        call(67, 65535, 12.5f, 123f, -1, 7, 0, 32, -2);
        same(c.distance, 123f, "distance error untouched");
        call(67, 65535, 12.5f, Float.NaN, 0, 7, 0, 32, -2);
        if (!Float.isNaN(c.distance)) throw new AssertionError("NaN changed");
        call(67, 65535, 12.5f, -1f, 0, 7, 0, 32, -2);
        same(c.distance, -1f, "negative untouched");
        setStep(0);
    }
    public static void main(String[] args) {
        int[][] turns = {
            {65, 13, 0}, {66, 13, 45}, {67, 13, 90}, {68, 13, 135}, {69, 13, 225},
            {70, 13, 270}, {71, 13, 315}, {72, 31, 270}, {73, 31, 90}, {81, 17, 90},
            {82, 18, 270}, {173, 25, 90}, {174, 25, 270}, {144, 13, 45}, {145, 13, 315},
        };
        for (int[] t : turns) converted(t[0], t[1], t[2], 100f, 0, 100f);
        int[][] rounds = {
            {96, 32, 0}, {97, 32, 45}, {99, 32, 90}, {100, 32, 135},
            {102, 32, 180}, {104, 32, 225}, {105, 32, 270}, {107, 32, 315},
            {192, 33, 0}, {200, 33, 225}, {203, 33, 315},
        };
        for (int[] t : rounds) converted(t[0], t[1], t[2], 100f, 0, 100f);
        converted(67, 13, 90, 457f, 0, 457f);
        converted(67, 13, 90, 400f, 1, 0.4f);
        converted(67, 13, 90, 321.8688f, 2, 0.2f);
        converted(67, 13, 90, 304.8f, 3, 1000f);
        converted(67, 13, 90, 274.32f, 4, 300f);
        converted(67, 13, 90, 0f, 0, 0f);
        for (int icon : new int[] {64, 86, 98, 103, 106, 112, 113, 114, 176, 13, 2}) {
            passed(icon, 65535, 12.5f, 100f, 0, 7, 0, 32, -2);
        }
        passed(67, 65535, 12.5f, 457.1f, 0, 7, 0, 32, -2);
        passed(67, 1, 2f, 500f, 0, 7, 1, 32, -2);
        passed(67, 65535, 12.5f, 100f, -1, 7, 0, 32, -2);
        passed(67, 65535, 12.5f, Float.NaN, 0, 7, 0, 32, -2);
        passed(67, 65535, 12.5f, Float.POSITIVE_INFINITY, 0, 7, 0, 32, -2);
        passed(67, 65535, 12.5f, -1f, 0, 7, 0, 32, -2);
        passed(67, 65535, 12.5f, 100f, 0, 7, 5, 32, -2);
        try {
            rounding();
            Field off = Gate.class.getDeclaredField("OFFSET_M");
            off.setAccessible(true);
            off.setFloat(null, -15.24f);
            call(67, 65535, 12.5f, 100f, 0, 7, 0, 32, -2);
            approx(c.distance, 84.76f, "offset -50 ft");
            off.setFloat(null, 0f);
        } catch (Exception e) { throw new RuntimeException(e); }
        FakeManeuver m = new FakeManeuver();
        if (ArHud.a(m) != 67) throw new AssertionError("a(Maneuver) did not return DM");
        call(67, 65535, 12.5f, 100f, 0, 7, 0, 32, -2);
        if (c.side != ((1 << 4) | (1 << 11))) throw new AssertionError("sideStreets=" + c.side);
        ArHud.a(null);
        System.out.println("ArHudTest ok");
    }
}
"""


def method_block(text, cls, key):
    """Return the lines of one C/K/M block from a fingerprint delta."""
    lines = text.splitlines()
    start = None
    for i, line in enumerate(lines):
        if line == "C " + cls:
            start = i
            break
    if start is None:
        raise ValueError("class not found: " + cls)
    for i in range(start + 1, len(lines)):
        if lines[i] == "K " + key:
            j = i + 1
            if j >= len(lines) or not lines[j].startswith("M "):
                raise ValueError("missing M line for " + key)
            count = int(lines[j].split()[3])
            j += 1
            for _ in range(count):
                h = lines[j].split()
                if h[0] != "H":
                    raise ValueError("missing H line for " + key)
                j += 1 + int(h[6])
            return lines[i:j]
        if lines[i] == "E":
            break
    raise ValueError("method not found: " + key)


def added_class(text, cls, path):
    m = re.search(r"^N " + re.escape(cls) + r" " + re.escape(path) + r" (\d+)\n", text, re.M)
    if not m:
        return None
    count = int(m.group(1))
    lines = text[m.end():].split("\n")[:count]
    if len(lines) != count:
        return None
    return "\n".join(lines)


def added_method(text, sig):
    m = re.search(r"^" + re.escape(sig) + r" (\d+)\n", text, re.M)
    if not m:
        raise ValueError("missing " + sig)
    count = int(m.group(1))
    lines = text[m.end():].split("\n")[:count]
    if len(lines) != count:
        raise ValueError("short block for " + sig)
    return lines


def run_java_vectors():
    javac = shutil.which("javac")
    java = shutil.which("java")
    if not javac or not java:
        raise RuntimeError("javac and java are required for the AR HUD translation vectors")
    with tempfile.TemporaryDirectory() as d:
        d = Path(d)
        (d / "src/com/hkmc/cluster").mkdir(parents=True)
        (d / "src/android/util").mkdir(parents=True)
        (d / "src/epp").mkdir(parents=True)
        (d / "src/com/hkmc/cluster/NavigationCluster.java").write_text(JAVA_STUB)
        (d / "src/android/util/Log.java").write_text("package android.util; public final class Log { public static int i(String t, String m) { return 0; } }")
        (d / "src/epp/ArHud.java").write_text(AR_HUD.read_text(encoding="utf-8"))
        (d / "src/epp/Gate.java").write_text(GATE.read_text(encoding="utf-8"))
        (d / "src/ArHudTest.java").write_text(JAVA_TEST)
        srcs = [str(p) for p in (d / "src").rglob("*.java")]
        subprocess.run([javac, "-d", str(d / "cls"), *srcs], check=True)
        r = subprocess.run([java, "-cp", str(d / "cls"), "ArHudTest"],
                           capture_output=True, text=True)
        if r.returncode != 0 or "ArHudTest ok" not in r.stdout:
            raise RuntimeError("unexpected ArHudTest output: " + r.stdout + r.stderr)


def main():
    failed = False
    actual = hashlib.sha256(AR_HUD.read_bytes().replace(b"\r\n", b"\n")).hexdigest()
    if actual != AR_HUD_SHA256:
        failed = True
        print("FAIL native/ar/ArHud.java changed (sha256 %s); rebuild both delta Lepp/ArHud blocks and update AR_HUD_SHA256" % actual)
    actual = hashlib.sha256(GATE.read_bytes().replace(b"\r\n", b"\n")).hexdigest()
    if actual != GATE_SHA256:
        failed = True
        print("FAIL native/gate/Gate.java changed (sha256 %s); rebuild both delta Lepp/Gate blocks and update GATE_SHA256" % actual)
    try:
        run_java_vectors()
        print("ok   ArHud.java translation vectors")
    except (OSError, RuntimeError, subprocess.CalledProcessError) as e:
        failed = True
        print("FAIL ArHud.java translation vectors: %s" % e)

    blocks = {}
    gate_blocks = {}
    for name, (path, cls, key, calls, hud_sig) in DELTAS.items():
        text = path.read_text(encoding="utf-8")
        block = added_class(text, "Lepp/ArHud;", "epp/ArHud.smali")
        if block is None:
            failed = True
            print("FAIL %s delta has no Lepp/ArHud class block" % name)
        else:
            blocks[name] = block
            if ".method public static update(Lcom/hkmc/cluster/NavigationCluster;IIFFIIIII)V" not in block:
                failed = True
                print("FAIL %s Lepp/ArHud lacks update(NavigationCluster, IIFFIIIII)V" % name)
        gblock = added_class(text, "Lepp/Gate;", "epp/Gate.smali")
        if gblock is None or ".method public static roundDistance(FI)F" not in gblock:
            failed = True
            print("FAIL %s delta has no Lepp/Gate roundDistance" % name)
        else:
            gate_blocks[name] = gblock
        try:
            hb = added_method(text, hud_sig)
            hjoined = "\n".join(hb)
            if hjoined.count("Lepp/Gate;->adjustDistance(FI)F") != 1 or "updateTBTSubInfo2C" not in hjoined:
                failed = True
                print("FAIL %s %s does not round its distance" % (name, hud_sig))
            else:
                print("ok   %s rounds sendHudDist distance" % name)
        except ValueError as e:
            failed = True
            print("FAIL %s added method %s: %s" % (name, hud_sig, e))
        try:
            mb = method_block(text, cls, key)
            joined = "\n".join(mb)
            got = joined.count(STATIC_CALL)
            if got != calls:
                failed = True
                print("FAIL %s %s has %d static ArHud calls, want %d" % (name, key, got, calls))
            elif VIRTUAL_CALL_RE.search(joined):
                failed = True
                print("FAIL %s %s still calls updateTBTInfo directly" % (name, key))
            else:
                print("ok   %s wraps updateTBTInfo with Lepp/ArHud" % name)
        except ValueError as e:
            failed = True
            print("FAIL %s delta method block: %s" % (name, e))

    navi = (ROOT / "files/porter/delta/HKMC_Navi_ExSL.delta").read_text(encoding="utf-8")
    if "N Lepp/Trap; epp/Trap.smali " not in navi or "Lepp/Trap;->update(Lcom/hkmc/cluster/NavigationCluster;Lcom/hkmc/cluster/NavigationCluster$NaviTbtTrapInfo;)V" not in navi:
        failed = True
        print("FAIL Navi delta lacks the trap-frame overlay wrapper")
    else:
        print("ok   Navi wraps trap frames with Lepp/Trap")

    if len(blocks) == 2 and blocks["DiPO"] != blocks["GPM"]:
        failed = True
        print("FAIL DiPO and GPM Lepp/ArHud blocks differ")
    elif len(blocks) == 2:
        print("ok   DiPO and GPM Lepp/ArHud blocks match")
    if len(gate_blocks) == 2 and gate_blocks["DiPO"] != gate_blocks["GPM"]:
        failed = True
        print("FAIL DiPO and GPM Lepp/Gate blocks differ")
    elif len(gate_blocks) == 2:
        print("ok   DiPO and GPM Lepp/Gate blocks match")
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main())
