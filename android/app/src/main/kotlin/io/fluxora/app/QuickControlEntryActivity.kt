package io.fluxora.app

import android.app.Activity
import android.content.Context
import android.os.Bundle
import io.fluxora.app.extensions.getActionIntent
import io.fluxora.app.extensions.getApplicationIntent

/**
 * Routes the Android QS tile's long-press preference intent using the saved
 * user choice. It has no Flutter engine and never changes VPN state.
 */
class QuickControlEntryActivity : Activity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        val target = if (opensQuickControl(this)) {
            getActionIntent("CHANGE")
        } else {
            getApplicationIntent()
        }
        startActivity(target)
        finish()
    }

    companion object {
        const val PREFERENCES = "quick_control"
        const val OPEN_CONTROL_ON_LONG_PRESS = "open_control_on_long_press"

        fun opensQuickControl(context: Context): Boolean =
            context.getSharedPreferences(PREFERENCES, MODE_PRIVATE)
                .getBoolean(OPEN_CONTROL_ON_LONG_PRESS, true)
    }
}
