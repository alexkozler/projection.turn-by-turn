#!/usr/bin/env python3
"""Check the AR HUD native-turn translation added to the DiPO and GPM deltas.

Both deltas wrap NavigationCluster.updateTBTInfo with epp/ArHud.update: near a maneuver
(<= 457 m) a projection icon becomes the car's native DisplayType with its angle and
distance bar, in the stock navigation's distance steps and only when the frame changed;
updateTBTSubInfo goes through epp/ArHud.subInfo.  Compiles and runs native/ar/ArHud.java
and native/gate/Gate.java against stubs, including one approach captured on the car, then
checks the helper classes and roundDistance calls are embedded in both deltas and wired
into DiPO e/u.a, DiPO sendHudDist, GPM updateTBTInfo and GPM sendHudDist.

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
SUB_INFO_CALLS = {"DiPO": 2, "GPM": 3}
STATIC_CALL = "invoke-static/range {v0 .. v9}, Lepp/ArHud;->update(Lcom/hkmc/cluster/NavigationCluster;IIFFIIIII)V"
VIRTUAL_CALL_RE = re.compile(r"invoke-virtual/range \{v0 \.\. v9\}, Lcom/hkmc/cluster/NavigationCluster;->updateTBTInfo\(IIFFIIIII\)V")

# Increment when native/ar/ArHud.java or native/gate/Gate.java changes; rebuild both delta N blocks with the NEMESIS porter.
AR_HUD_SHA256 = "2c9cef62b182050f0ad3d2119f409c6eb1f606d15904128a5b0390d393b41a09"
GATE_SHA256 = "24db94bdc258500475503958a2d8f043a6d24d858e685037bdd487c69ad6ff95"

JAVA_STUB = """package com.hkmc.cluster;
public class NavigationCluster {
    public int type, side, distErr, combi, unit, bar, barErr, calls, compassErr;
    public float direction, distance, compass;
    public void updateTBTInfo(int type, int sideStreet, float direction, float distance,
            int distanceError, int combiSideStreet, int unit, int bar, int barError) {
        this.type = type; this.side = sideStreet; this.direction = direction; this.distance = distance;
        this.distErr = distanceError; this.combi = combiSideStreet; this.unit = unit; this.bar = bar;
        this.barErr = barError; this.calls++;
    }
    public void updateTBTSubInfo(float distance, int distanceErr, int unit, int hours, int minutes, int timeType,
            int timeFormat, float compassDegree, int compassDegreeErr, int estPointType) {
        this.compass = compassDegree; this.compassErr = compassDegreeErr;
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
    static void same(float got, float want, String why) {
        if (Float.compare(got, want) != 0) throw new AssertionError(why + ": got " + got + " want " + want);
    }
    /** Feet and metres go to the nearest 5 on a frame that keeps its icon; native turn frames use the stock navigation's steps. */
    static void rounding() {
        call(64, 65535, 12.5f, 123f, 0, 7, 0, 32, -2);
        same(c.distance, 125f, "metres nearest 5");
        call(64, 65535, 12.5f, 116f, 0, 7, 3, 32, -2);
        same(c.distance, 115f, "feet nearest 5");
        call(64, 65535, 12.5f, 2.4f, 0, 7, 0, 32, -2);
        same(c.distance, 0f, "below half a step");
        call(64, 65535, 12.5f, 2.5f, 0, 7, 0, 32, -2);
        same(c.distance, 5f, "half a step goes up");
        call(67, 65535, 12.5f, 457.1f, 0, 7, 0, 32, -2);
        same(c.distance, 455f, "a turn icon outside the turn window");
        if (c.type != 67) throw new AssertionError("457.1 m converted");
        call(67, 65535, 12.5f, 446f, 0, 7, 3, 32, -2);
        same(c.distance, 400f, "rounding does not leak into turn steps");
        call(64, 65535, 12.5f, 0.4f, 0, 7, 1, 32, -2);
        same(c.distance, 0.4f, "km untouched");
        call(64, 65535, 12.5f, 300f, 0, 7, 4, 32, -2);
        same(c.distance, 300f, "yards untouched");
        call(67, 65535, 12.5f, 123f, -1, 7, 0, 32, -2);
        same(c.distance, 123f, "distance error untouched");
        call(67, 65535, 12.5f, Float.NaN, 0, 7, 0, 32, -2);
        if (!Float.isNaN(c.distance)) throw new AssertionError("NaN changed");
        call(67, 65535, 12.5f, -1f, 0, 7, 0, 32, -2);
        same(c.distance, -1f, "negative untouched");
    }
    /** Metres on the wire: the cluster service cuts the tenths off (ClusterService$NaviCluster.updateTBTInfo). */
    static float wireMeters() {
        float d = (int) c.distance + (int) ((10f * c.distance) % 10f) / 10f;
        return d * (c.unit == 2 ? 1609.344f : 0.3048f);
    }
    /** The metres Apple Maps sent on one approach (2026-12-21, 17:03:01-17:03:42): miles down to 290 m, then feet. */
    static void approach() {
        int[] phone = {464, 452, 439, 426, 414, 403, 393, 386, 372, 360, 349, 337, 326, 313, 301, 288, 275, 263, 251,
            239, 227, 216, 204, 192, 180, 168, 156, 143, 131, 119, 107, 96, 84, 73, 61, 49, 38, 27, 18, 10, 3, 0};
        reset();
        float last = Float.MAX_VALUE;
        for (int m : phone) {
            int unit = m > 290 ? 2 : 3;
            float d = unit == 2 ? m / 1609.344f : m / 0.3048f;
            ArHud.update(c, 67, 0, 0f, d, 0, 0, unit, 0, 0);
            if (c.type != (m > 457 ? 67 : 13)) throw new AssertionError(m + " m: type " + c.type);
            if (m > 450) same(c.distance, 0.3f, m + " m");
            if (wireMeters() > last) throw new AssertionError(m + " m: distance rose to " + wireMeters());
            last = wireMeters();
            int calls = c.calls;
            ArHud.update(c, 67, 0, 0f, d, 0, 0, unit, 0, 0);
            if (m <= 457 && c.calls != calls) throw new AssertionError(m + " m: unchanged turn frame sent again");
        }
        same(c.distance, 0f, "end of the approach");
        if (c.calls > 30) throw new AssertionError(c.calls + " frames for one approach");
    }
    static void compass(float want, int err, String why) {
        ArHud.subInfo(c, 1f, 0, 2, 17, 4, 0, 1, 0f, -1, 0);
        if (c.compass != want || c.compassErr != err)
            throw new AssertionError(why + ": compass " + c.compass + " err " + c.compassErr);
    }
    public static void main(String[] args) {
        int[][] turns = {
            {65, 13, 0}, {66, 25, 90}, {67, 13, 90}, {68, 13, 135}, {69, 13, 225},
            {70, 13, 270}, {71, 25, 270}, {72, 31, 270}, {73, 31, 90}, {81, 17, 90},
            {82, 18, 270}, {173, 25, 90}, {174, 25, 270}, {144, 25, 90}, {145, 25, 270},
        };
        for (int[] t : turns) converted(t[0], t[1], t[2], 100f, 0, 100f);
        int[][] rounds = {
            {96, 32, 0}, {97, 32, 45}, {99, 32, 90}, {100, 32, 135},
            {102, 32, 180}, {104, 32, 225}, {105, 32, 270}, {107, 32, 315},
            {192, 33, 0}, {200, 33, 225}, {203, 33, 315},
        };
        for (int[] t : rounds) converted(t[0], t[1], t[2], 100f, 0, 100f);
        call(67, 65535, 12.5f, 457f, 0, 7, 0, 32, -2);
        if (c.type != 13) throw new AssertionError("457 m not converted");
        same(c.distance, 450f, "metres step");
        converted(67, 13, 90, 400f, 1, 0.4f);
        converted(67, 13, 90, 321.8688f, 2, 0.2f);
        converted(67, 13, 90, 304.8f, 3, 1000f);
        converted(67, 13, 90, 274.32f, 4, 300f);
        converted(67, 13, 90, 0f, 0, 0f);
        for (int icon : new int[] {64, 86, 98, 103, 106, 112, 113, 114, 176, 13, 2}) {
            passed(icon, 65535, 12.5f, 100f, 0, 7, 0, 32, -2);
        }
        passed(67, 1, 2f, 500f, 0, 7, 1, 32, -2);
        passed(67, 65535, 12.5f, 100f, -1, 7, 0, 32, -2);
        passed(67, 65535, 12.5f, Float.NaN, 0, 7, 0, 32, -2);
        passed(67, 65535, 12.5f, Float.POSITIVE_INFINITY, 0, 7, 0, 32, -2);
        passed(67, 65535, 12.5f, -1f, 0, 7, 0, 32, -2);
        passed(67, 65535, 12.5f, 100f, 0, 7, 5, 32, -2);
        rounding();
        try {
            Field off = Gate.class.getDeclaredField("OFFSET_M");
            off.setAccessible(true);
            off.setFloat(null, -15.24f);
            call(64, 65535, 12.5f, 100f, 0, 7, 0, 32, -2);
            same(c.distance, 85f, "offset -50 ft, then the nearest 5");
            call(67, 65535, 12.5f, 100f, 0, 7, 0, 32, -2);
            same(c.distance, 80f, "offset on a turn frame");
            off.setFloat(null, 0f);
        } catch (Exception e) { throw new RuntimeException(e); }
        approach();
        compass(90f, 0, "during a turn");
        ArHud.update(c, 67, 0, 0f, 0.5f, 0, 0, 2, 0, 0);
        compass(0f, -1, "away from a turn");
        if (c.type != 67 || c.barErr != -1) throw new AssertionError("far frame: type " + c.type + " barErr " + c.barErr);
        ArHud.remember(0, new int[] {90}, -90);
        call(67, 65535, 12.5f, 100f, 0, 7, 0, 32, -2);
        if (c.side != 0x0810) throw new AssertionError("junction roads not always on: " + Integer.toHexString(c.side));
        ArHud.remember(0, new int[] {-90, 0}, 90);
        call(67, 65535, 12.5f, 100f, 0, 7, 0, 32, -2);
        if (c.side != 0x0811) throw new AssertionError("west sideStreets=" + Integer.toHexString(c.side));
        ArHud.remember(0, new int[] {0, 90}, -90);
        call(70, 65535, 12.5f, 100f, 0, 7, 0, 32, -2);
        if (c.side != 0x0811) throw new AssertionError("left sideStreets=" + Integer.toHexString(c.side));
        ArHud.remember(0, new int[] {80}, 90);
        call(67, 65535, 12.5f, 100f, 0, 7, 0, 32, -2);
        if (c.side != 0x0018) throw new AssertionError("native collision 80=" + Integer.toHexString(c.side));
        ArHud.remember(0, new int[] {100}, 90);
        call(67, 65535, 12.5f, 100f, 0, 7, 0, 32, -2);
        if (c.side != 0x0030) throw new AssertionError("native collision 100=" + Integer.toHexString(c.side));
        ArHud.remember(0, new int[] {168, 169, 179, 180, 192, 193}, 90);
        call(67, 65535, 12.5f, 100f, 0, 7, 0, 32, -2);
        if (c.side != 0x0110) throw new AssertionError("native 180-window=" + Integer.toHexString(c.side));
        ArHud.remember(0, new int[] {0, 90}, 20, true);
        call(65, 65535, 12.5f, 100f, 0, 7, 0, 32, -2);
        if (c.side != 0x4011) throw new AssertionError("straight exit normalization=" + Integer.toHexString(c.side));
        ArHud.remember(0, new int[] {0}, 45, true);
        call(66, 65535, 12.5f, 100f, 0, 7, 0, 32, -2);
        if (c.type != 25 || c.side != 0) throw new AssertionError("lean right fork=" + c.type + "/" + Integer.toHexString(c.side));
        ArHud.remember(0, new int[] {90}, 0, true);
        call(66, 65535, 12.5f, 100f, 0, 7, 0, 32, -2);
        if (c.type != 25 || c.side != 0) throw new AssertionError("keep right fork=" + c.type + "/" + Integer.toHexString(c.side));
        call(71, 65535, 12.5f, 100f, 0, 7, 0, 32, -2);
        if (c.type != 25 || c.side != 0) throw new AssertionError("lean/keep left fork=" + c.type + "/" + Integer.toHexString(c.side));
        ArHud.remember(0, new int[] {5, 11, 12, 349, 350}, 0, true);
        call(65, 65535, 12.5f, 100f, 0, 7, 0, 32, -2);
        if (c.side != 0x4003) throw new AssertionError("native wrap=" + Integer.toHexString(c.side));
        ArHud.remember(0, new int[] {90}, 0, true);
        call(67, 65535, 12.5f, 100f, 0, 7, 0, 32, -2);
        if (c.side != 0x0011) throw new AssertionError("present zero exit=" + Integer.toHexString(c.side));
        ArHud.remember(0, new int[] {90}, 0, false);
        call(67, 65535, 12.5f, 100f, 0, 7, 0, 32, -2);
        if (c.side != 0x0018) throw new AssertionError("absent exit fallback=" + Integer.toHexString(c.side));
        ArHud.remember(0, null, 0, false);
        call(67, 65535, 12.5f, 100f, 0, 7, 0, 32, -2);
        if (c.side != 0) throw new AssertionError("empty geometry=" + c.side);
        ArHud.remember(0, null, 0, true);
        call(67, 65535, 12.5f, 100f, 0, 7, 0, 32, -2);
        if (c.side != 0x0001) throw new AssertionError("present exit-only=" + Integer.toHexString(c.side));
        int[] shared = {90};
        ArHud.remember(0, shared, 90);
        shared[0] = 0;
        call(67, 65535, 12.5f, 100f, 0, 7, 0, 32, -2);
        if (c.side != 0x0018) throw new AssertionError("remember did not copy roads: " + Integer.toHexString(c.side));
        ArHud.remember(0, new int[] {-90, 0}, 90);
        call(81, 65535, 12.5f, 100f, 0, 7, 0, 32, -2);
        if (c.type != 17 || c.side != 0) throw new AssertionError("exit-right side mask=" + c.type + "/" + Integer.toHexString(c.side));
        call(173, 65535, 12.5f, 100f, 0, 7, 0, 32, -2);
        if (c.type != 25 || c.side != 0) throw new AssertionError("fork side mask=" + c.type + "/" + Integer.toHexString(c.side));
        call(72, 65535, 12.5f, 100f, 0, 7, 0, 32, -2);
        if (c.type != 31 || c.side != 0) throw new AssertionError("u-turn side mask=" + c.type + "/" + Integer.toHexString(c.side));
        ArHud.remember(1, new int[] {-90, 0}, 90);
        call(67, 65535, 12.5f, 100f, 0, 7, 0, 32, -2);
        if (c.side != 0) throw new AssertionError("roundabout roads: " + c.side);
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
            if " update(Lcom/hkmc/cluster/NavigationCluster;IIFFIIIII)V" not in block:
                failed = True
                print("FAIL %s Lepp/ArHud lacks update(NavigationCluster, IIFFIIIII)V" % name)
            direct = text.replace(block, "").count("NavigationCluster;->updateTBTSubInfo(F")
            wrapped = text.count("Lepp/ArHud;->subInfo(")
            if direct or wrapped != SUB_INFO_CALLS[name]:
                failed = True
                print("FAIL %s updateTBTSubInfo: %d direct and %d ArHud calls, want 0 and %d"
                      % (name, direct, wrapped, SUB_INFO_CALLS[name]))
            else:
                print("ok   %s sends the sub-info frame through Lepp/ArHud" % name)
        gblock = added_class(text, "Lepp/Gate;", "epp/Gate.smali")
        if gblock is None or ".method public static roundDistance(FI)F" not in gblock:
            failed = True
            print("FAIL %s delta has no Lepp/Gate roundDistance" % name)
        elif ('"tbt_round"' in gblock or "ROUND_STEP" in gblock
              or not re.search(r"\.method public static roundDistance\(FI\)F(?:(?!\.end method).)*# 5\.0f\n"
                               r"(?:(?!\.end method).)*mul-float", gblock, re.S)):
            failed = True
            print("FAIL %s Lepp/Gate does not always round to the nearest 5" % name)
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
            gb = [l.strip() for l in added_method(text, "A gpsBearing()F") if l.strip()]
            north = ["const v1, 0x43b22000", "cmpl-float v1, v0, v1", "if-ltz v1, :gb_ok",  # 356.25f
                     "const/4 v0, 0x0", ":gb_ok", "return v0"]
            if not any(gb[i:i + len(north)] == north for i in range(len(gb))) or gb[-1] != ".end method":
                failed = True
                print("FAIL %s gpsBearing does not send 356.25 degrees and up as north" % name)
            else:
                print("ok   %s gpsBearing stays within the cluster's 0..47 heading steps" % name)
        except ValueError as e:
            failed = True
            print("FAIL %s added method gpsBearing: %s" % (name, e))
        try:
            mb =method_block(text, cls, key)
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
    # Trap frames carry the speed limit other apps send; re-sending Navi's cached one blanked it (1.4.0/1.4.1).
    if "Lepp/Trap" in navi or "barOverride" in navi or "publishBar" in navi:
        failed = True
        print("FAIL Navi delta touches trap frames; they carry other apps' speed limits")
    else:
        print("ok   Navi leaves trap frames alone")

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
    dipo = (ROOT / "files/porter/delta/HKMC_DiPO.delta").read_text(encoding="utf-8")
    try:
        er = "\n".join(added_method(dipo, "A eppRemember(Lcom/daudio/app/dipo/e/v;)I"))
        if "Lepp/ArHud;->remember(I[IIZ)V" not in er or "eppHasExit:Z" not in er:
            failed = True
            print("FAIL DiPO eppRemember does not pass exit presence")
        else:
            print("ok   DiPO eppRemember passes exit presence")
    except ValueError as e:
        failed = True
        print("FAIL DiPO eppRemember block: %s" % e)
    if ("K a(IILjava/lang/Object;)V" not in dipo or "if-eqz v2, :new_only" not in dipo
            or "if-nez v2, :new_only" in dipo or "move-object v2, v9" not in dipo
            or "move v2, v9" in dipo or "if-nez v11, :epp_keep_dt" not in dipo
            or "const/4 v11, 0x0" not in dipo or "eppHasExit:Z" not in dipo
            or "remember(I[IIZ)V" not in dipo):
        failed = True
        print("FAIL DiPO e/v DT accumulation/exit-presence hunk is missing or malformed")
    else:
        try:
            ev = method_block(dipo, "Lcom/daudio/app/dipo/e/v;", "a(IILjava/lang/Object;)V")
            mline = next(l for l in ev if l.startswith("M "))
            if mline.split()[2] != "1":
                failed = True
                print("FAIL DiPO e/v method does not raise .registers by 1 for free v11: " + mline)
            else:
                print("ok   DiPO e/v method adds the free v11 register")
        except (ValueError, StopIteration) as e:
            failed = True
            print("FAIL DiPO e/v method block: %s" % e)
    for path in (ROOT / "files/porter/delta/HKMC_DiPO.delta",
                 ROOT / "files/porter/delta/HKMC_GPM.delta",
                 ROOT / "files/porter/delta/HKMC_Navi_ExSL.delta"):
        text = path.read_text(encoding="utf-8")
        if "tbt_sides" in text or "Lepp/Gate;->sides()Z" in text:
            failed = True
            print("FAIL %s still contains the removed tbt_sides option" % path.name)
            break
    else:
        print("ok   no tbt_sides option remains in the deltas")
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main())
