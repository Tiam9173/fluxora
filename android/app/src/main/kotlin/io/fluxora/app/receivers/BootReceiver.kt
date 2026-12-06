package io.fluxora.app.receivers

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.util.Log
import io.fluxora.app.GlobalState
import io.fluxora.app.SessionLifecycle

class BootReceiver : BroadcastReceiver() {
    companion object {
        private const val TAG = "BootReceiver"
        private const val PREFS_NAME = "FlutterSharedPreferences"
        private const val AUTO_LAUNCH_KEY = "flutter.autoLaunch"
    }

    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action != Intent.ACTION_BOOT_COMPLETED) return

        Log.d(TAG, "Device boot completed, checking autoLaunch setting")

        runCatching {
            val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            val autoLaunch = prefs.getBoolean(AUTO_LAUNCH_KEY, false)

            if (autoLaunch && SessionLifecycle.automaticStartAllowed()) {
                Log.d(TAG, "AutoLaunch enabled, triggering silent background boot")
                GlobalState.initServiceEngine(listOf("boot"))
            } else {
                Log.d(TAG, "AutoLaunch disabled, skipping background boot")
            }
        }.onFailure { Log.e(TAG, "Error in BootReceiver", it) }
    }
}
