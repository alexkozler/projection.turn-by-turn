package epp;

import com.hkmc.cluster.NavigationCluster;
import com.hkmc.cluster.NavigationCluster.NaviTbtTrapInfo;

/**
 * Overlays the active AR bar onto native navigation's trap frame. Native navigation sends the trap only when
 * something changes (mostly the speed limit), so the cached frame is re-sent while the bar changes. Speed limit,
 * warnings and every other field stay the native app's.
 */
public final class Trap {
    private static final Object LOCK = new Object();
    private static Thread worker;
    private static NavigationCluster cluster;
    private static NaviTbtTrapInfo info;
    private static int originalBar;
    private static boolean legacy;
    private static int[] legacyArgs;
    private static int originalLegacyBar;
    private static int lastBar = -1;
    private static long lastSentAt;

    private Trap() {}

    /** Wraps HKMC_Navi_ExSL e/a.d([I)V -> NavigationCluster.updateTBTTrapInfoNew(NaviTbtTrapInfo). */
    public static void update(NavigationCluster c, NaviTbtTrapInfo trap) {
        int bar = Gate.barOverride();
        int orig = trap == null ? 0 : trap.barGraphLevel;
        if (bar >= 0 && trap != null) trap.barGraphLevel = bar;
        c.updateTBTTrapInfoNew(trap);
        synchronized (LOCK) {
            cluster = c; info = trap; originalBar = orig;
            legacy = false; legacyArgs = null;
            if (bar < 0) lastBar = -1;
            else {
                lastBar = bar;
                lastSentAt = System.nanoTime() / 1000000L;
            }
            ensureWorker();
        }
    }

    /** Wraps HKMC_Navi_ExSL message/a.i([B)V -> NavigationCluster.updateTBTTrapInfo(17 ints). */
    public static void legacy(NavigationCluster c, int a1, int a2, int a3, int a4, int a5, int a6, int a7,
            int a8, int a9, int a10, int a11, int a12, int a13, int a14, int a15, int a16, int a17) {
        int bar = Gate.barOverride();
        int out12 = bar >= 0 ? bar : a12;
        c.updateTBTTrapInfo(a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, out12, a13, a14, a15, a16, a17);
        synchronized (LOCK) {
            cluster = c; info = null; originalLegacyBar = a12;
            if (bar < 0) {
                legacy = false; legacyArgs = null; lastBar = -1;
            } else {
                legacy = true;
                legacyArgs = new int[] { a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12, a13, a14, a15, a16,
                        a17 };
                lastBar = bar; lastSentAt = System.nanoTime() / 1000000L;
            }
            ensureWorker();
        }
    }

    private static void ensureWorker() {
        if (worker != null) return;
        worker = new Thread(new Runnable() {
            public void run() {
                trapLoop();
            }
        }, "epp-trap");
        worker.setDaemon(true);
        worker.start();
    }

    private static void trapLoop() {
        while (true) {
            try {
                Thread.sleep(250L);
            } catch (InterruptedException e) {
                return;
            }
            tick();
        }
    }

    private static void tick() {
        int bar = Gate.barOverride();
        NavigationCluster c;
        NaviTbtTrapInfo trap;
        int[] args;
        boolean isLegacy;
        synchronized (LOCK) {
            c = cluster;
            if (c == null) return;
            trap = info;
            isLegacy = legacy;
            args = legacyArgs;
            if (bar < 0) {
                if (lastBar >= 0) {
                    // restore the native bar once after the AR lease expires
                    if (isLegacy && args != null) {
                        args[11] = originalLegacyBar;
                        c.updateTBTTrapInfo(args[0], args[1], args[2], args[3], args[4], args[5], args[6],
                                args[7], args[8], args[9], args[10], args[11], args[12], args[13], args[14],
                                args[15], args[16]);
                    } else if (trap != null) {
                        trap.barGraphLevel = originalBar;
                        c.updateTBTTrapInfoNew(trap);
                    }
                    lastBar = -1;
                }
                return;
            }
            long now = System.nanoTime() / 1000000L;
            if (bar == lastBar && now - lastSentAt < 2000L) return;
            if (isLegacy && args != null) {
                args[11] = bar;
                c.updateTBTTrapInfo(args[0], args[1], args[2], args[3], args[4], args[5], args[6], args[7],
                        args[8], args[9], args[10], args[11], args[12], args[13], args[14], args[15], args[16]);
                args[11] = originalLegacyBar;
            } else if (trap != null) {
                trap.barGraphLevel = bar;
                c.updateTBTTrapInfoNew(trap);
                trap.barGraphLevel = originalBar;
            }
            lastBar = bar;
            lastSentAt = now;
        }
    }
}
