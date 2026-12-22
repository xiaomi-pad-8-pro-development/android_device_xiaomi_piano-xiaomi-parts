/* SPDX-License-Identifier: Apache-2.0 */
import org.lineageos.xiaomistylus.PencilEnginePosturePolicy;
public final class PencilEnginePosturePolicyTest {
    private static void expect(int expected, int actual) {
        if (expected != actual) throw new AssertionError(expected + " != " + actual);
    }
    private static void beat(boolean expected, boolean pen, boolean interactive,
            boolean requested, boolean notes) {
        if (PencilEnginePosturePolicy.needsHeartbeat(pen, interactive, requested, notes)
                != expected) throw new AssertionError("heartbeat");
    }
    public static void main(String[] args) {
        PencilEnginePosturePolicy p = new PencilEnginePosturePolicy();
        expect(0, p.transition(true, true, false));
        expect(-1, p.transition(true, true, false));
        expect(1, p.transition(true, true, true));
        expect(-1, p.transition(true, true, true));
        expect(0, p.transition(true, true, false));
        expect(-1, p.transition(false, true, true));
        expect(-1, p.transition(true, false, true));
        expect(1, p.transition(true, true, true));
        expect(0, p.transition(true, false, true));
        p.invalidate();
        expect(0, p.transition(false, true, false));
        beat(false, false, true, false, false); // no pen, Notes closed
        beat(true, true, true, false, false);
        beat(false, true, false, false, false); // screen off
        beat(true, false, true, false, true); // Notes starts before the pen
        beat(true, true, false, true, true); // a request outlives the screen
        System.out.println("15 posture aggregate/lifecycle policy checks passed");
    }
}
