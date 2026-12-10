package io.fluxora.app

import android.app.Application
import android.app.PendingIntent
import android.content.Intent
import android.view.View
import android.widget.TextView
import io.fluxora.app.extensions.getActionIntent
import io.fluxora.app.extensions.wrapAction
import io.fluxora.app.services.FluxoraService
import io.fluxora.app.services.buildSwitchCardIntent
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
class SwitchShortcutTest {
    private val context get() = RuntimeEnvironment.getApplication()

    @Test
    fun switchShortcutOpensTheFloatingCardInsteadOfTogglingVpn() {
        val intent = context.getActionIntent("CHANGE")
        assertEquals("io.fluxora.app.QuickControlActivity", intent.component?.className)
        assertEquals(context.wrapAction("CHANGE"), intent.action)
        assertTrue(intent.flags and Intent.FLAG_ACTIVITY_NEW_TASK != 0)
        assertEquals(0, intent.flags and Intent.FLAG_ACTIVITY_MULTIPLE_TASK)
    }

    @Test
    fun startAndStopStillUseTheirExplicitServiceActions() {
        for (action in listOf("START", "STOP")) {
            val intent = context.getActionIntent(action)
            assertEquals(TempActivity::class.java.name, intent.component?.className)
            assertEquals(context.wrapAction(action), intent.action)
        }
    }

    @Test
    fun notificationAndLauncherUseTheSameFloatingCardIntent() {
        val service = Robolectric.buildService(FluxoraService::class.java).get()
        val pending = service.buildSwitchCardIntent(
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
        )
        val notification = shadowOf(pending).savedIntent
        val shortcut = context.getActionIntent("CHANGE")
        assertEquals(shortcut.component, notification.component)
        assertEquals(shortcut.action, notification.action)
    }

    @Test
    fun anOldPinnedToggleShortcutAlsoOpensTheCard() {
        // A pinned shortcut can retain its old TempActivity component after upgrade.
        val controller = Robolectric.buildActivity(TempActivity::class.java,
            Intent(context, TempActivity::class.java).setAction(context.wrapAction("CHANGE")))
        controller.create()
        val activity = controller.get()
        assertEquals("io.fluxora.app.QuickControlActivity",
            shadowOf(activity).nextStartedActivity?.component?.className)
        assertTrue(activity.isFinishing)
        controller.destroy()
    }

    @Test
    fun anOldPinnedNativePickerAlsoOpensQuickControl() {
        val controller = Robolectric.buildActivity(SwitchCardActivity::class.java,
            Intent(context, SwitchCardActivity::class.java).setAction(context.wrapAction("CHANGE")))
        controller.create()
        val activity = controller.get()
        assertEquals(QuickControlActivity::class.java.name,
            shadowOf(activity).nextStartedActivity?.component?.className)
        assertTrue(activity.isFinishing)
        assertNull(shadowOf(context).nextStartedService)
        controller.destroy()
    }

    @Test
    fun stoppedShortcutShowsAnActionWithoutStartingTheService() {
        assertFalse(GlobalState.isServiceEngineRunning())
        val controller = Robolectric.buildActivity(SwitchCardActivity::class.java,
            Intent(context, SwitchCardActivity::class.java))
        controller.get().setTheme(R.style.SwitchCardTheme)
        controller.create().start().resume().visible()
        val activity = controller.get()
        assertEquals(View.GONE, activity.findViewById<View>(R.id.node_list).visibility)
        assertEquals(View.VISIBLE, activity.findViewById<View>(R.id.btn_open_app).visibility)
        assertFalse(activity.findViewById<View>(R.id.btn_test).isEnabled)
        assertFalse(activity.findViewById<View>(R.id.btn_locate).isEnabled)
        assertEquals(activity.getString(R.string.switch_card_service_stopped),
            activity.findViewById<TextView>(R.id.card_status).text.toString())
        assertEquals(RunState.STOP, GlobalState.currentRunState)
        assertFalse(GlobalState.isServiceEngineRunning())
        assertNull(shadowOf(context).nextStartedService)
        activity.findViewById<View>(R.id.btn_close).performClick()
        assertTrue(activity.isFinishing)
        controller.pause().stop().destroy()
    }
}
