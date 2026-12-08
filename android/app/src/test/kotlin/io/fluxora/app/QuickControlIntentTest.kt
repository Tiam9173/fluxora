package io.fluxora.app

import android.app.Application
import android.app.PendingIntent
import android.content.ComponentName
import android.content.Intent
import io.fluxora.app.extensions.wrapAction
import io.fluxora.app.services.*
import kotlinx.coroutines.runBlocking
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

    @Test fun notificationBodyOpensTheAppWhileSwitchOpensQuickControl() = runBlocking {
        val service = Robolectric.buildService(FluxoraService::class.java).get()
        for (suspended in listOf(false, true)) {
            val notification = service.createFluxoraNotificationBuilder(isSuspended = suspended).build()
            val pending = notification.contentIntent
            val intent = shadowOf(pending).savedIntent
            assertTrue(pending.isActivity)
            assertTrue(pending.isImmutable)
            assertEquals(NOTIFICATION_ACTION_ACTIVITY, intent.component?.className)
            assertNull(intent.notificationControllerAction())
            assertFalse(intent.getBooleanExtra(EXTRA_SHOW_SWITCH_CARD, false))
            assertNotEquals(context.wrapAction("CHANGE"), intent.action)
            val switch = notification.actions.first { it.title.toString() ==
                service.getString(io.fluxora.app.R.string.action_switch) }.actionIntent
            assertNotEquals(pending, switch)
            assertTrue(switch.isActivity)
            assertTrue(switch.isImmutable)
            assertEquals(QuickControlActivity::class.java.name, shadowOf(switch).savedIntent.component?.className)
            assertEquals(context.wrapAction("CHANGE"), shadowOf(switch).savedIntent.action)
        }
        assertNull(shadowOf(context).nextStartedService)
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
