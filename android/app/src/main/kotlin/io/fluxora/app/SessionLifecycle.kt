package io.fluxora.app

import android.app.ActivityManager
import android.app.Application
import android.app.ApplicationExitInfo
import android.content.Context
import android.os.Build
import android.os.SystemClock
import android.util.Log

/** Process-exit evidence is advisory; it is never permission to resurrect a VPN. */
object SessionLifecycle {
    private var initialized = false
    private val sessionId = "${android.os.Process.myPid()}-${SystemClock.elapsedRealtime()}"
    private val preferences get() = FluxoraApplication.getAppContext()
        .getSharedPreferences("vpn_state", Context.MODE_PRIVATE)

    @Synchronized
    fun initialize() {
        if (initialized) return
        initialized = true
        val context = FluxoraApplication.getAppContext()
        // The documents provider has its own process. It must not consume the
        // main process's exit evidence or change its recovery decision.
        if (Build.VERSION.SDK_INT >= 28 && Application.getProcessName() != context.packageName) return
        event("process_created")
        if (Build.VERSION.SDK_INT < 30) return
        runCatching {
            val manager = context.getSystemService(ActivityManager::class.java)
            val exit = manager?.getHistoricalProcessExitReasons(context.packageName, 0, 10)
                ?.filter { it.processName == context.packageName }
                ?.maxByOrNull { it.timestamp } ?: return
            val lastSeen = preferences.getLong("last_exit_observed", 0L)
            if (exit.timestamp <= lastSeen) return
            val editor = preferences.edit().putLong("last_exit_observed", exit.timestamp)
            if (exit.reason == ApplicationExitInfo.REASON_USER_REQUESTED ||
                exit.reason == ApplicationExitInfo.REASON_USER_STOPPED) {
                editor.putBoolean("automatic_start_blocked", true).putBoolean("was_running", false)
            }
            editor.apply()
            // Do not log description/trace: they may contain user data. Some
            // ROMs also classify task cleanup as USER_REQUESTED, so this is a
            // conservative recovery decision, not proof of a Force Stop.
            event("previous_exit", "reason=${exit.reason} status=${exit.status} timestamp=${exit.timestamp}")
        }.onFailure { event("exit_reason_unavailable", it.javaClass.simpleName) }
    }

    fun automaticStartAllowed(): Boolean {
        initialize()
        return !preferences.getBoolean("automatic_start_blocked", false)
    }

    fun explicitStart() {
        initialize()
        preferences.edit().putBoolean("automatic_start_blocked", false).apply()
        event("start_requested")
    }

    fun explicitStop(reason: String) {
        initialize()
        preferences.edit().putBoolean("automatic_start_blocked", true)
            .putBoolean("was_running", false).apply()
        event("stop_requested", reason)
    }

    // Callers supply only fixed lifecycle labels and state/reason codes.
    fun event(name: String, detail: String = "") {
        Log.i("FluxoraLifecycle", "session=$sessionId event=$name $detail")
    }
}
