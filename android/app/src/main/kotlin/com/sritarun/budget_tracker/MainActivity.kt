package com.sritarun.budget_tracker

import android.os.Build
import android.view.Display
import io.flutter.embedding.android.FlutterActivity

class MainActivity : FlutterActivity() {
    override fun onResume() {
        super.onResume()
        // Posted to the decor view so it runs once the window (and Flutter's
        // render surface) is attached, rather than mid-creation. Re-applied
        // on every resume: the active display can change (foldables,
        // external displays) and some OEMs reset the preference.
        window.decorView.post { requestHighestRefreshRate() }
    }

    /**
     * Many Android phones with 90/120/144 Hz panels keep apps at 60 Hz
     * unless the window explicitly asks for a faster mode. Flutter renders
     * at whatever rate the display runs, so picking the fastest mode at the
     * current resolution is all it takes for animations to run at 120 Hz.
     */
    private fun requestHighestRefreshRate() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.M) return
        @Suppress("DEPRECATION")
        val display: Display = (if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) display else windowManager.defaultDisplay)
            ?: return
        val current = display.mode
        val best = display.supportedModes
            .filter {
                it.physicalWidth == current.physicalWidth &&
                    it.physicalHeight == current.physicalHeight
            }
            .maxByOrNull { it.refreshRate }
            ?: return
        // Nothing faster available (e.g. a 60 Hz-only panel or emulator):
        // leave the window attributes untouched.
        if (best.refreshRate <= current.refreshRate + 0.5f) return
        val params = window.attributes
        if (params.preferredDisplayModeId != best.modeId) {
            params.preferredDisplayModeId = best.modeId
            window.attributes = params
        }
    }
}
