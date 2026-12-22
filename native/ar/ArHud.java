package epp;

import android.util.Log;

import com.hkmc.cluster.NavigationCluster;

import java.util.Arrays;

/**
 * AR HUD translation for projected CarPlay and Android Auto turns, in each app it patches (DiPO, GPM).
 *
 * The car's AR HUD only animates the cluster's native Navigation.DisplayType values near a maneuver; projection
 * icon codes (64 and up) draw on the cluster and HUD turn list only. update() wraps NavigationCluster.updateTBTInfo:
 * within 457 m a supported projection icon becomes the native type with its 45-degree angle, the junction roads
 * CarPlay supplied (sideStreet), the configured distance offset and the car's distance bar. Callers gate tbt().
 *
 * The frames follow the stock navigation's (docs/ar-hud-mapping.md section 13): its distance steps, a turn frame only
 * when something in it changed, no bar away from a turn, and the turn's angle in the sub-info frame. Android Auto has
 * no junction geometry and sends side streets 0.
 */
public final class ArHud {
    private static final float GUIDE_METERS = 457f;

    private static int junction, exit;
    private static int[] roads;

    /** The last native turn frame; turnOn is the cluster it went to, null while no native turn is shown. */
    private static NavigationCluster turnOn;
    private static int lType, lSide, lAngle, lCombi, lUnit, lBar;
    private static float lDistance;

    private ArHud() {}

    /**
     * The current iAP2 maneuver, from DiPO's e/v.eppRemember: junction type, the other roads' angles, exit angle.
     * The DiPO parser accumulates all item-10 angles for the maneuver before this is called.
     */
    public static synchronized void remember(int junctionType, int[] roadAngles, int exitAngle) {
        junction = junctionType;
        roads = roadAngles;
        exit = exitAngle;
    }

    public static synchronized void update(NavigationCluster cluster, int type, int sideStreet, float direction,
            float distance, int distanceError, int combiSideStreet, int unit, int bar, int barError) {
        float meters = distanceError == 0 ? meters(distance, unit) : -1f;
        float shown = meters >= 0f ? Gate.adjustDistance(distance, unit) : distance;
        int kind = type >= 64 && meters >= 0f && meters <= GUIDE_METERS ? kind(type) : -1;
        if (kind < 0) {
            if (turnOn != null) Gate.publishBar(0);
            turnOn = null;
            if (meters >= 0f && (unit == 1 || unit == 2)) shown = tenths(shown);
            cluster.updateTBTInfo(type, sideStreet, direction, shown, distanceError, combiSideStreet, unit, bar,
                    bar == 0 ? -1 : barError);
            return;
        }
        int nativeType = kind >> 16;
        int angle = (kind >> 4) & 0x1ff;
        int side = nativeType == 13 && Gate.sides() ? sideStreets(angle) : 0;
        int outBar = barFor(distance == 0f ? 0f : Math.max(0f, meters + Gate.offsetMeters()));
        shown = step(shown, unit);
        Gate.publishBar(outBar); // every phone update, sent or not: it keeps the trap overlay's lease fresh
        boolean sameTurn = cluster == turnOn && nativeType == lType && angle == lAngle && side == lSide;
        if (sameTurn && shown == lDistance && unit == lUnit && outBar == lBar && combiSideStreet == lCombi) return;
        if (!sameTurn)
            Log.i("EPP-TBT", "turn type=" + nativeType + " angle=" + angle + " sides=" + Gate.sides()
                    + " junction=" + junction + " roads=" + Arrays.toString(roads) + " exit=" + exit
                    + " mask=0x" + Integer.toHexString(side));
        cluster.updateTBTInfo(nativeType, side, angle, shown, 0, combiSideStreet, unit, outBar, 0);
        turnOn = cluster;
        lType = nativeType;
        lSide = side;
        lAngle = angle;
        lDistance = shown;
        lCombi = combiSideStreet;
        lUnit = unit;
        lBar = outBar;
    }

    /** Wraps NavigationCluster.updateTBTSubInfo: the stock navigation sends a shown turn's angle as the compass. */
    public static synchronized void subInfo(NavigationCluster cluster, float distance, int distanceError, int unit,
            int hours, int minutes, int timeType, int timeFormat, float compass, int compassError, int estPoint) {
        boolean turn = cluster == turnOn;
        cluster.updateTBTSubInfo(distance, distanceError, unit, hours, minutes, timeType, timeFormat,
                turn ? lAngle : compass, turn ? 0 : compassError, estPoint);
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

    /**
     * The stock navigation's display steps: nearest tenth of a mile or km; feet down to 50s, to 10s below 50.
     * Metres and yards go down to 10s, a guess: only a US car was captured.
     */
    private static float step(float distance, int unit) {
        if (unit == 1 || unit == 2) return tenths(distance);
        float step = unit == 3 && distance >= 50f ? 50f : 10f;
        return (float) Math.floor(distance / step) * step;
    }

    /** The cluster service cuts tenths off instead of rounding: 0.28 mi would go out as 0.2. */
    private static float tenths(float distance) {
        return Math.round(distance * 10f) / 10f;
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

    /** Exit bit follows the arrow's drawn slot; other roads use their slots, except within 16 degrees of the exit. */
    private static int sideStreets(int arrowAngle) {
        if (junction != 0 || (roads == null || roads.length == 0) && exit == 0) return 0;
        int mask = sideBit(arrowAngle);
        if (roads != null)
            for (int road : roads)
                if (!within16(road, exit)) mask |= sideBit(road);
        return mask;
    }

    private static boolean within16(int angle, int exitAngle) {
        int d = (angle - exitAngle) % 360;
        if (d > 180) d -= 360;
        if (d < -180) d += 360;
        return d > -16 && d < 16;
    }

    /**
     * One bit per 22.5-degree slot: slot = round(angle / 22.5) mod 16, slot 8 (180 deg, the approach) has no
     * bit and later slots shift down one. Implemented as bit 0 ahead (within 12 deg), 1..7 right (12..169 deg),
     * 8..14 left (192..349 deg); approach omitted.
     */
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
}
