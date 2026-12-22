/*
 * SPDX-License-Identifier: Apache-2.0
 */

package org.lineageos.xiaomistylus;

import android.content.Context;
import android.content.pm.ApplicationInfo;
import android.content.pm.PackageManager;
import android.os.SystemProperties;
import android.util.Log;

import java.util.Objects;
import java.util.Set;

/**
 * Like HyperOS, pick the piano-thermald profile from the app in front: the
 * game profile for apps that declare the game category, the camera profile
 * for camera apps, the normal one otherwise.
 */
class ThermalProfileSwitcher {

    private static final String TAG = "XiaomiStylus.ThermalProfile";
    private static final String PROP = "sys.piano.thermald.profile";
    private static final String GAME = "tgame";
    private static final String CAMERA = "camera";
    private static final Set<String> CAMERA_APPS = Set.of(
            "com.android.camera",
            "org.lineageos.aperture",
            "com.google.android.GoogleCamera");

    private final Context mContext;
    private String mFrontPackage;
    private String mProfile;

    ThermalProfileSwitcher(Context context) {
        mContext = context;
    }

    /** Called with the app in front, or null when it is unknown. */
    void update(String packageName) {
        if (mProfile != null && Objects.equals(packageName, mFrontPackage)) return;
        mFrontPackage = packageName;
        set(isGame(packageName) ? GAME
                : (packageName != null && CAMERA_APPS.contains(packageName)) ? CAMERA : "");
    }

    private boolean isGame(String packageName) {
        if (packageName == null) return false;
        try {
            ApplicationInfo info =
                    mContext.getPackageManager().getApplicationInfo(packageName, 0);
            return info.category == ApplicationInfo.CATEGORY_GAME;
        } catch (PackageManager.NameNotFoundException e) {
            return false;
        }
    }

    private void set(String profile) {
        if (profile.equals(mProfile)) return;
        try {
            SystemProperties.set(PROP, profile);
            mProfile = profile;
            Log.i(TAG, "Thermal profile " + (profile.isEmpty() ? "normal" : profile));
        } catch (RuntimeException e) {
            // piano-thermald is not in this build, or the property is denied.
            Log.w(TAG, "Cannot set " + PROP, e);
        }
    }
}
