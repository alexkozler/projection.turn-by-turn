package epp;

import com.hkmc.cluster.NavigationCluster;

import java.lang.reflect.Field;

/**
 * AR HUD translation for projected CarPlay and Android Auto turns, in each app it patches (DiPO, GPM).
 *
 * The car's AR HUD only animates the cluster's native Navigation.DisplayType values near a maneuver; projection
 * icon codes (64 and up) draw on the cluster and HUD turn list only. This wraps NavigationCluster.updateTBTInfo:
 * within 457 m a supported projection icon becomes the native type with its 45-degree angle, the junction roads
 * CarPlay supplied (sideStreet), the configured distance offset and the car's distance bar; everything else passes
 * through with all nine original arguments. Callers gate tbt().
 *
 * Native conversions are also re-sent at 4 Hz with an interpolated countdown so the cluster keeps animating between
 * the phone's one-per-second updates. A DiPO call into a(Object) remembers the current iAP2 maneuver, from which the
 * junction angles are read reflectively; Android Auto has no junction geometry and sends side streets 0.
 */
public final class ArHud {
    private static final float GUIDE_METERS = 457f;
    private static final long GLIDE_MS = 250L;
    private static final long MAX_AGE_MS = 1500L;
    private static final long DEDUPE_MS = 200L;
    private static final Object LOCK = new Object();

    private static Object lastManeuver;

    private static Thread worker;
    private static NavigationCluster gCluster;
    private static boolean gActive;
    private static int gType, gSide, gAngle, gCombi, gUnit;
    private static float gMeters, gRate;
    private static long gUpdateAt;

    private static NavigationCluster lCluster;
    private static int lType, lSide, lCombi, lUnit, lBar;
    private static float lDirection, lDistance;
    private static long lAt;

    private ArHud() {}

    /** Called by DiPO in place of e/v.a(v): remembers the current maneuver and returns its iAP2 type (DM). */
    public static int a(Object maneuver) {
        lastManeuver = maneuver;
        return intField(maneuver, "DM", 0);
    }

    public static void update(NavigationCluster cluster, int type, int sideStreet, float direction, float distance,
            int distanceError, int combiSideStreet, int unit, int bar, int barError) {
        long now = nowMs();
        float shown = distanceError == 0 ? Gate.adjustDistance(distance, unit) : distance;
        if (type >= 64 && distanceError == 0) {
            float meters = meters(distance, unit);
            if (meters >= 0f && meters <= GUIDE_METERS) {
                int kind = kind(type);
                if (kind >= 0) {
                    int nativeType = kind >> 16;
                    int angle = (kind >> 4) & 0x1ff;
                    int sides = nativeType == 13 ? sideStreets(lastManeuver) : 0;
                    float adjusted = meters + Gate.offsetMeters();
                    if (adjusted < 0f) adjusted = 0f;
                    int outBar = barFor(adjusted);
                    Gate.publishBar(outBar);
                    sendNative(cluster, nativeType, sides, angle, shown, combiSideStreet, unit, outBar, now);
                    startGlide(cluster, nativeType, sides, angle, combiSideStreet, unit, adjusted, now);
                    return;
                }
            }
        }
        stopGlide();
        Gate.publishBar(0);
        sendPass(cluster, type, sideStreet, direction, shown, distanceError, combiSideStreet, unit, bar, barError,
                now);
    }

    /** Cluster distance units: 0 metres, 1 km, 2 miles, 3 feet, 4 yards. */
    private static float meters(float distance, int unit) {
        if (Float.isNaN(distance) || Float.isInfinite(distance) || distance < 0f) return -1f;
        float meters;
        switch (unit) {
            case 0: meters = distance; break;
            case 1: meters = distance * 1000f; break;
            case 2: meters = distance * 1609.344f; break;
            case 3: meters = distance * 0.3048f; break;
            case 4: meters = distance * 0.9144f; break;
            default: return -1f;
        }
        return Float.isInfinite(meters) ? -1f : meters;
    }

    private static float fromMeters(float meters, int unit) {
        switch (unit) {
            case 0: return meters;
            case 1: return meters / 1000f;
            case 2: return meters / 1609.344f;
            case 3: return meters / 0.3048f;
            case 4: return meters / 0.9144f;
            default: return Float.NaN;
        }
    }

    private static int barFor(float meters) {
        int scale = (int) (meters * 10f / GUIDE_METERS);
        if (scale < 1) scale = 1;
        if (scale > 9) scale = 9;
        return scale * 10;
    }

    /** Encoded native type and angle, or -1 to keep the projection icon. */
    private static int kind(int icon) {
        int type, angle;
        switch (icon) {
            case 65: type = 13; angle = 0; break;
            case 66: case 144: type = 13; angle = 45; break;
            case 67: type = 13; angle = 90; break;
            case 68: type = 13; angle = 135; break;
            case 69: type = 13; angle = 225; break;
            case 70: type = 13; angle = 270; break;
            case 71: case 145: type = 13; angle = 315; break;
            case 72: type = 31; angle = 270; break;
            case 73: type = 31; angle = 90; break;
            case 81: type = 17; angle = 90; break;
            case 82: type = 18; angle = 270; break;
            case 173: type = 25; angle = 90; break;
            case 174: type = 25; angle = 270; break;
            default:
                int base = icon >= 192 && icon <= 203 ? icon - 96 : icon;
                switch (base) {
                    case 96: angle = 0; break;
                    case 97: angle = 45; break;
                    case 99: angle = 90; break;
                    case 100: angle = 135; break;
                    case 102: angle = 180; break;
                    case 104: angle = 225; break;
                    case 105: angle = 270; break;
                    case 107: angle = 315; break;
                    default: return -1;
                }
                type = icon >= 192 ? 33 : 32;
        }
        return (type << 16) | (angle << 4);
    }

    private static int sideStreets(Object maneuver) {
        if (maneuver == null || intField(maneuver, "DS", 0) != 0) return 0;
        int[] angles = intArrayField(maneuver, "DT");
        int exit = intField(maneuver, "DU", 0);
        if ((angles == null || angles.length == 0) && exit == 0) return 0;
        int mask = 0;
        if (angles != null)
            for (int angle : angles)
                mask |= sideBit(angle);
        mask |= sideBit(exit);
        return mask;
    }

    /** One bit per 22.5 degree road sector; bit 0 is ahead, 1..7 right, 8..14 left, approach omitted. */
    private static int sideBit(int angle) {
        int a = angle % 360;
        if (a > 180) a -= 360;
        if (a <= -180) a += 360;
        if (a >= -12 && a <= 12) return 1;
        if (a > 12 && a < 169) {
            int i = (int) ((a - 12f) / 22.5f);
            if (i > 6) i = 6;
            return 1 << (1 + i);
        }
        if (a < -12 && a > -169) {
            int shifted = 360 + a;
            int i = (int) ((shifted - 192f) / 22.5f);
            if (i < 0) i = 0;
            if (i > 6) i = 6;
            return 1 << (8 + i);
        }
        return 0;
    }

    private static Field field(Object o, String name) {
        if (o == null) return null;
        try {
            Field f = o.getClass().getDeclaredField(name);
            f.setAccessible(true);
            return f;
        } catch (Exception e) {
            return null;
        }
    }

    private static int intField(Object o, String name, int fallback) {
        Field f = field(o, name);
        if (f == null) return fallback;
        try {
            return f.getInt(o);
        } catch (Exception e) {
            return fallback;
        }
    }

    private static int[] intArrayField(Object o, String name) {
        Field f = field(o, name);
        if (f == null) return null;
        try {
            return (int[]) f.get(o);
        } catch (Exception e) {
            return null;
        }
    }

    private static long nowMs() {
        return System.nanoTime() / 1000000L;
    }

    private static boolean same(int t, int side, float dir, float dist, int unit, int bar) {
        return lAt != 0 && lType == t && lSide == side && lUnit == unit && lBar == bar
                && Float.compare(lDirection, dir) == 0 && Float.compare(lDistance, dist) == 0;
    }

    private static boolean duplicate(NavigationCluster c, int t, int side, float dir, float dist, int unit, int bar,
            long now) {
        synchronized (LOCK) {
            return lCluster == c && lAt != 0 && now - lAt < DEDUPE_MS && same(t, side, dir, dist, unit, bar);
        }
    }

    private static void noteSent(NavigationCluster c, int t, int side, float dir, float dist, int unit, int bar,
            long now) {
        synchronized (LOCK) {
            lCluster = c; lType = t; lSide = side; lDirection = dir; lDistance = dist; lUnit = unit; lBar = bar;
            lAt = now;
        }
    }

    private static void sendNative(NavigationCluster c, int type, int side, int angle, float distance, int combi,
            int unit, int bar, long now) {
        if (duplicate(c, type, side, angle, distance, unit, bar, now)) return;
        c.updateTBTInfo(type, side, angle, distance, 0, combi, unit, bar, 0);
        noteSent(c, type, side, angle, distance, unit, bar, now);
    }

    private static void sendPass(NavigationCluster c, int type, int side, float direction, float distance,
            int distanceError, int combi, int unit, int bar, int barError, long now) {
        if (duplicate(c, type, side, direction, distance, unit, bar, now)) return;
        c.updateTBTInfo(type, side, direction, distance, distanceError, combi, unit, bar, barError);
        noteSent(c, type, side, direction, distance, unit, bar, now);
    }

    private static void startGlide(NavigationCluster c, int type, int side, int angle, int combi, int unit,
            float meters, long now) {
        synchronized (LOCK) {
            if (gActive && gType == type && gAngle == angle && gSide == side && gCombi == combi && gUnit == unit) {
                float dt = (now - gUpdateAt) / 1000f;
                if (dt >= 0.15f) {
                    float rate = (gMeters - meters) / dt;
                    if (rate >= 0f && rate <= 90f) gRate = gRate == 0f ? rate : gRate * 0.5f + rate * 0.5f;
                    else gRate = rate > 90f ? 90f : 0f;
                }
            } else {
                gRate = 0f;
            }
            gCluster = c; gType = type; gSide = side; gAngle = angle; gCombi = combi; gUnit = unit;
            gMeters = meters; gUpdateAt = now; gActive = true;
            if (worker == null) {
                worker = new Thread(new Runnable() {
                    public void run() {
                        glideLoop();
                    }
                }, "epp-glide");
                worker.setDaemon(true);
                worker.start();
            }
        }
    }

    private static void stopGlide() {
        synchronized (LOCK) {
            gActive = false;
            gRate = 0f;
        }
    }

    private static void glideLoop() {
        while (true) {
            try {
                Thread.sleep(GLIDE_MS);
            } catch (InterruptedException e) {
                return;
            }
            glideTick();
        }
    }

    private static void glideTick() {
        long now = nowMs();
        NavigationCluster c;
        int type, side, angle, combi, unit, outBar;
        float distance;
        synchronized (LOCK) {
            if (!gActive) return;
            long age = now - gUpdateAt;
            if (age > MAX_AGE_MS) {
                gActive = false;
                Gate.publishBar(0);
                return;
            }
            if (gRate <= 0f) return;
            float dt = Math.min(age / 1000f, 1.5f);
            float m = gMeters - gRate * dt;
            if (m < 0f) m = 0f;
            distance = Gate.roundDistance(fromMeters(m, gUnit), gUnit);
            outBar = barFor(m);
            if (Float.isNaN(distance)) return;
            c = gCluster;
            if (c == lCluster && same(gType, gSide, gAngle, distance, gUnit, outBar)) return;
            type = gType; side = gSide; angle = gAngle; combi = gCombi; unit = gUnit;
            // serialized under LOCK so a clear/pass-through cannot interleave
            c.updateTBTInfo(type, side, angle, distance, 0, combi, unit, outBar, 0);
            noteSent(c, type, side, angle, distance, unit, outBar, now);
            Gate.publishBar(outBar);
        }
    }
}
