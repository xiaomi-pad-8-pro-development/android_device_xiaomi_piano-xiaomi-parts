/* SPDX-License-Identifier: Apache-2.0 */
package org.lineageos.xiaomistylus;

/** Owns stock posture requests from live PencilEngine clients, never app lists. */
public final class PencilEnginePosturePolicy {
    public static final int TOUCH_MODE = 20036;
    public static final int UNCHANGED = -1;
    private Boolean lastRequested;

    public int transition(boolean penReady, boolean interactive, boolean clientRequested) {
        boolean wanted = penReady && interactive && clientRequested;
        if (lastRequested != null && lastRequested == wanted) return UNCHANGED;
        lastRequested = wanted;
        return wanted ? 1 : 0;
    }

    /**
     * Whether the engine must see this backend as alive. Notes drops posture
     * for good when a beat is missing during a request, so a request keeps it
     * going even with the screen off.
     */
    public static boolean needsHeartbeat(boolean penReady, boolean interactive,
            boolean clientRequested, boolean notesInFront) {
        return clientRequested || (interactive && (penReady || notesInFront));
    }

    public void invalidate() {
        lastRequested = null;
    }
}
