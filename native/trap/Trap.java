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
        synchronized (LOCK) {
            int bar = Gate.barOverride();
            int orig = trap == null ? 0 : trap.barGraphLevel;
            if (bar >= 0 && trap != null) trap.barGraphLevel = bar;
            c.updateTBTTrapInfoNew(trap);
            if (bar >= 0 && trap != null) trap.barGraphLevel = orig;
            cluster = c;
            info = trap;
            originalBar = orig;
            legacy = false;
            legacyArgs = null;
            if (bar >= 0) {
                lastBar = bar;
                lastSentAt = now();
            } else {
                lastBar = -1;
            }
            ensureWorker();
        }
    }

    /** Wraps HKMC_Navi_ExSL message/a.i([B)V -> NavigationCluster.updateTBTTrapInfo(17 ints). */
    public static void legacy(NavigationCluster c, int a1, int a2, int a3, int a4, int a5, int a6, int a7,
            int a8, int a9, int a10, int a11, int a12, int a13, int a14, int a15, int a16, int a17) {
        synchronized (LOCK) {
            int bar = Gate.barOverride();
            int out12 = bar >= 0 ? bar : a12;
            c.updateTBTTrapInfo(a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, out12, a13, a14, a15, a16, a17);
            cluster = c;
            info = null;
            originalLegacyBar = a12;
            legacy = true;
            legacyArgs = new int[] { a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12, a13, a14, a15, a16, a17 };
            if (bar >= 0) {
                lastBar = bar;
                lastSentAt = now();
            } else {
                lastBar = -1;
            }
            ensureWorker();
        }
    }

    private static long now() {
        return System.nanoTime() / 1000000L;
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
            try {
                tick();
            } catch (Exception e) {
                // keep the worker alive across a transient binder failure
            }
        }
    }

    private static void tick() {
        synchronized (LOCK) {
            NavigationCluster c = cluster;
            if (c == null) return;
            int bar = Gate.barOverride();
            if (bar < 0) {
                if (lastBar >= 0) {
                    if (legacy && legacyArgs != null) {
                        int saved = legacyArgs[11];
                        legacyArgs[11] = originalLegacyBar;
                        c.updateTBTTrapInfo(legacyArgs[0], legacyArgs[1], legacyArgs[2], legacyArgs[3],
                                legacyArgs[4], legacyArgs[5], legacyArgs[6], legacyArgs[7], legacyArgs[8],
                                legacyArgs[9], legacyArgs[10], legacyArgs[11], legacyArgs[12], legacyArgs[13],
                                legacyArgs[14], legacyArgs[15], legacyArgs[16]);
                        legacyArgs[11] = saved;
                    } else if (info != null) {
                        info.barGraphLevel = originalBar;
                        c.updateTBTTrapInfoNew(info);
                    }
                    lastBar = -1;
                }
                return;
            }
            long now = now();
            if (bar == lastBar && now - lastSentAt < 2000L) return;
            if (legacy && legacyArgs != null) {
                int saved = legacyArgs[11];
                legacyArgs[11] = bar;
                c.updateTBTTrapInfo(legacyArgs[0], legacyArgs[1], legacyArgs[2], legacyArgs[3], legacyArgs[4],
                        legacyArgs[5], legacyArgs[6], legacyArgs[7], legacyArgs[8], legacyArgs[9],
                        legacyArgs[10], legacyArgs[11], legacyArgs[12], legacyArgs[13], legacyArgs[14],
                        legacyArgs[15], legacyArgs[16]);
                legacyArgs[11] = saved;
            } else if (info != null) {
                info.barGraphLevel = bar;
                c.updateTBTTrapInfoNew(info);
                info.barGraphLevel = originalBar;
            }
            lastBar = bar;
            lastSentAt = now;
        }
    }
}
