package epp;

import java.io.BufferedReader;
import java.io.FileReader;

/**
 * Turn-by-Turn Navigation Projection's settings, in each app it patches (DiPO, GPM, Navi). Read once, the first
 * time the app's process asks: a change takes effect at the next head unit start (the EPP app says so).
 * /data/nemesis/epp/settings holds key=value lines: tbt=0 turns it off (a missing file or key means on),
 * tbt_units=1|2 shows distances in kilometres or miles whatever the car's unit setting says (0 or missing: the car's),
 * tbt_roundabouts=1|2 draws Android Auto roundabouts anticlockwise or clockwise (0 or missing: the car's region),
 * and tbt_round=1|2 rounds shown metre/feet distances to the nearest 5 or 10 metres/feet (0 or missing: off).
 */
public final class Gate {
    private static final boolean TBT = !"0".equals(read("tbt"));
    private static final int UNITS = units(read("tbt_units"));
    private static final String ROUND = read("tbt_roundabouts");
    private static int ROUND_STEP = roundStep(read("tbt_round"));

    private Gate() {}

    /**
     * Whether an Android Auto roundabout turns clockwise (cars drive on the left): tbt_roundabouts=1 anticlockwise,
     * 2 clockwise, else the car's region (au: an Australian head unit). Logs what Android Auto sent, to check its angles.
     */
    public static boolean cw(boolean au, int side, int angle, int exit) {
        boolean cw = "2".equals(ROUND) || !"1".equals(ROUND) && au;
        android.util.Log.i("EPP-TBT", "roundabout side=" + side + " angle=" + angle + " exit=" + exit
                + (cw ? " clockwise" : " anticlockwise"));
        return cw;
    }

    public static boolean tbt() {
        return TBT;
    }

    /** USMManager.getDistanceSpeedUnit()'s answer (0 km, 1 miles, anything else unknown), after the EPP app's choice */
    public static int units(int car) {
        return UNITS < 0 ? car : UNITS;
    }

    /**
     * Round a distance the cluster or HUD will display in metres (0) or feet (3) to the nearest
     * tbt_round step (0 off, 5 or 10). Other units and invalid distances pass through.
     */
    public static float roundDistance(float distance, int unit) {
        int step = ROUND_STEP;
        if (step == 0 || unit != 0 && unit != 3) return distance;
        if (Float.isNaN(distance) || Float.isInfinite(distance) || distance < 0f) return distance;
        return (float) (Math.round(distance / step) * step);
    }

    private static int roundStep(String v) {
        return "1".equals(v) ? 5 : "2".equals(v) ? 10 : 0;
    }

    private static int units(String v) {
        return "1".equals(v) ? 0 : "2".equals(v) ? 1 : -1;
    }

    /** the key's value, or null without one */
    private static String read(String key) {
        BufferedReader r = null;
        try {
            r = new BufferedReader(new FileReader("/data/nemesis/epp/settings"));
            for (String l; (l = r.readLine()) != null;)
                if (l.startsWith(key + "="))
                    return l.substring(key.length() + 1).trim();
        } catch (Exception e) {
            // no file yet, or unreadable: the default
        } finally {
            if (r != null)
                try {
                    r.close();
                } catch (Exception e) {
                }
        }
        return null;
    }
}
