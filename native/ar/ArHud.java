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
}
