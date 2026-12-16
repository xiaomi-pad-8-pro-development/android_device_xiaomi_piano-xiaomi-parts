/* SPDX-License-Identifier: Apache-2.0 */
package org.lineageos.xiaomistylus;

import android.os.IBinder;
import android.os.RemoteException;
import android.os.ServiceManager;
import android.util.Log;

import vendor.xiaomi.hw.touchfeature.ITouchFeature;

/** Stylus client for the stock TouchFeature V1 AIDL HAL. */
final class PenTouchClient {
    private static final String TAG = "PianoStylus";
    private static final String SERVICE = "vendor.xiaomi.hw.touchfeature.ITouchFeature/default";
    private static final int TOUCH_ID = 0;
    private static final int MODE_PEN_FIRMWARE = 22;
    private static final int MODE_PEN_PRESSURE = 1088;

    private ITouchFeature service;

    synchronized boolean setMode(int mode, int value) {
        ITouchFeature hal = getService();
        if (hal == null) return false;
        try {
            if (hal.setModeValue(TOUCH_ID, mode, value) != 0) {
                Log.w(TAG, "Touch controller rejected mode " + mode);
                return false;
            }
            return true;
        } catch (RemoteException | RuntimeException exception) {
            service = null;
            Log.w(TAG, "Pen touch mode transaction failed", exception);
            return false;
        }
    }

    synchronized boolean setFirmware(String revision) {
        if (revision == null || revision.isEmpty()) return true;
        ITouchFeature hal = getService();
        if (hal == null) return false;
        try {
            // Stock ignores the package-name string result.
            hal.setModePackageName(TOUCH_ID, MODE_PEN_FIRMWARE, revision);
            return true;
        } catch (RemoteException | RuntimeException exception) {
            service = null;
            Log.w(TAG, "Pen firmware transaction failed", exception);
            return false;
        }
    }

    synchronized boolean setPressureReport(int[] report) {
        if (report == null || report.length != 15 || report[0] != 5) return false;
        ITouchFeature hal = getService();
        if (hal == null) return false;
        try {
            return hal.setModeLongValue(TOUCH_ID, MODE_PEN_PRESSURE, report.length, report) == 0;
        } catch (RemoteException | RuntimeException exception) {
            service = null;
            Log.w(TAG, "Pressure report transaction failed", exception);
            return false;
        }
    }

    private ITouchFeature getService() {
        if (service == null || !service.asBinder().isBinderAlive()) {
            IBinder binder = ServiceManager.checkService(SERVICE);
            service = binder != null ? ITouchFeature.Stub.asInterface(binder) : null;
        }
        return service;
    }
}
