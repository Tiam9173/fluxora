package io.fluxora.app

import android.app.Application
import android.app.PendingIntent
import android.content.ComponentName
import android.content.Intent
import io.fluxora.app.extensions.wrapAction
import io.fluxora.app.services.*
import org.junit.Assert.*
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.Robolectric
import org.robolectric.RobolectricTestRunner
import org.robolectric.RuntimeEnvironment
import org.robolectric.Shadows.shadowOf
import org.robolectric.annotation.Config

@RunWith(RobolectricTestRunner::class)
@Config(sdk = [34], manifest = Config.NONE, application = Application::class)
class QuickControlIntentTest {
    private val context get() = RuntimeEnvironment.getApplication()

    @Test fun notificationOpensAnImmutableActivityIntentWithoutVpnAction() {
        val service = Robolectric.buildService(FluxoraService::class.java).get()
        val pending = service.buildControllerActionIntent("quickControl", 105,
            PendingIntent.FLAG_UPDATE_CURRENT)
        val intent = shadowOf(pending).savedIntent
        assertTrue(pending.isActivity)
        assertTrue(pending.isImmutable)
        assertEquals("io.fluxora.app.QuickControlActivity", intent.component?.className)
        assertNull(intent.notificationControllerAction())
        assertEquals(context.wrapAction("CHANGE"), intent.action)
    }

    @Test fun exportedLauncherCannotInjectQuickControlActions() {
        val intent = Intent().apply {
            component = ComponentName(context, MainActivity::class.java)
            putExtra(EXTRA_NOTIFICATION_ACTION, "quickControl")
        }
        assertNull(intent.notificationControllerAction())
        intent.component = ComponentName(context, NOTIFICATION_ACTION_ACTIVITY)
        assertEquals("quickControl", intent.notificationControllerAction())
        intent.putExtra(EXTRA_NOTIFICATION_ACTION, "unexpected")
        assertNull(intent.notificationControllerAction())
    }

    @Test fun tileUsesToggleWhileThePinnedShortcutKeepsNodeSwitching() {
        val intent = context.tileToggleIntent()
        assertEquals(TempActivity::class.java.name, intent.component?.className)
        assertEquals(context.wrapAction("TOGGLE"), intent.action)
        assertNotEquals(context.wrapAction("CHANGE"), intent.action)
        assertEquals(RunState.STOP, GlobalState.currentRunState)
        assertNull(shadowOf(context).nextStartedService)
    }
}
