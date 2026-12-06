package io.fluxora.app.services

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.util.Log
import io.fluxora.app.GlobalState
import io.flutter.plugin.common.MethodChannel

/// Receives the notification's action buttons.
///
/// `PendingIntent.getService` never reached `onStartCommand`, so the actions are
/// delivered as broadcasts (what ownbox does too). The Dart call goes through a
/// channel built from the cached engine rather than through the plugin
/// instance: the plugin lookup came back empty on device, which is why the taps
/// arrived here and then went nowhere.
class NotificationActionReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context?, intent: Intent?) {
        val action = intent?.action ?: return
        Log.i(TAG, "received $action")

        // Native cancellation owns the tunnel; Dart receives the same stop to
        // close its listener. Do not tear the service out from under that work.
        if (action == FluxoraService.ACTION_STOP) {
            GlobalState.handleStop(skipDebounce = true)
            return
        }

        // Legacy notification broadcasts can still arrive until refreshed.
        // Never start a second service merely to flash a notification.
        val method = when (action) {
            FluxoraService.ACTION_RESET -> "notificationReset"
            FluxoraService.ACTION_SPEED_TEST -> "notificationSpeedTest"
            else -> return
        }
        val delivered = invokeDart(method)
        Log.i(TAG, "$action -> $method delivered=$delivered")
    }

    private fun invokeDart(method: String): Boolean {
        val engine = GlobalState.flutterEngine ?: return false
        return runCatching {
            MethodChannel(engine.dartExecutor.binaryMessenger, CHANNEL)
                .invokeMethod(method, null)
            true
        }.getOrElse {
            Log.e(TAG, "$method: invoke failed: ${it.message}")
            false
        }
    }

    companion object {
        private const val TAG = "NotificationAction"
        private const val CHANNEL = "vpn"
    }
}
