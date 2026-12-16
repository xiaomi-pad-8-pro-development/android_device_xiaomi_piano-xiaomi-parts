/*
 * SPDX-License-Identifier: Apache-2.0
 *
 * Client copy of vendor.xiaomi.hw.touchfeature-V1-ndk.so
 * (HyperOS OS4.0.6.0.XPYCNXM), keeping exact transaction order 1..14.
 */

package vendor.xiaomi.hw.touchfeature;

import vendor.xiaomi.hw.touchfeature.ITouchFeatureCallback;

interface ITouchFeature {
    int getModeCurValue(int touchId, int mode);
    int getModeDefaultValue(int touchId, int mode);
    int getModeMaxValue(int touchId, int mode);
    int getModeMinValue(int touchId, int mode);
    int[] getModeValue(int touchId, int mode);
    String getTouchEvent();
    int modeReset(int touchId, int mode);
    int setModeLongValue(int touchId, int mode, int length, in int[] value);
    int setModeValue(int touchId, int mode, int value);
    String getModeCurValueString(int touchId, int mode);
    String getModeWhiteList(int mode, in int[] list);
    int registerCallback(int touchId, ITouchFeatureCallback cb, String name);
    int unregisterCallback(int touchId, ITouchFeatureCallback cb, String name);
    String setModePackageName(int touchId, int mode, String packageName);
}
