package io.fluxora.app

import android.app.Activity
import android.os.Bundle
import io.fluxora.app.extensions.wrapAction
import io.fluxora.app.extensions.getActionIntent

class TempActivity : Activity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        when (intent.action) {
            wrapAction("START") -> GlobalState.handleStart()
            wrapAction("STOP") -> GlobalState.handleStop()
            wrapAction("TOGGLE") -> GlobalState.handleToggle()
            // Older pinned shortcuts retain TempActivity as their component.
            wrapAction("CHANGE") -> startActivity(getActionIntent("CHANGE"))
        }
        finishAndRemoveTask()
    }
}
