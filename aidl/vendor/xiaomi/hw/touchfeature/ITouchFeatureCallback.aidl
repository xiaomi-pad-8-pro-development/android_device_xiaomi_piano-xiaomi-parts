/*
 * SPDX-License-Identifier: Apache-2.0
 *
 * Client copy of the callback interface referenced by
 * vendor.xiaomi.hw.touchfeature-V1-ndk.so (HyperOS OS4.0.6.0.XPYCNXM).
 */

package vendor.xiaomi.hw.touchfeature;

interface ITouchFeatureCallback {
    int callback(int touchId, int mode, int value, in int[] data, in String[] extra);
}
