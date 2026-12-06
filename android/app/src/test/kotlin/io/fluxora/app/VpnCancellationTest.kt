package io.fluxora.app

import android.app.Application
import android.content.Context
import io.fluxora.app.models.AccessControl
import io.fluxora.app.models.AccessControlMode
import io.fluxora.app.models.VpnOptions
import io.fluxora.app.plugins.VpnPlugin
import io.fluxora.app.services.BaseServiceInterface
import io.fluxora.core.Core
import kotlinx.coroutines.runBlocking
import kotlinx.coroutines.withTimeout
import kotlinx.coroutines.delay
import org.junit.Assert.*
import org.junit.Before
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.RuntimeEnvironment
import org.robolectric.annotation.Config
import org.robolectric.annotation.Implementation
import org.robolectric.annotation.Implements
import org.robolectric.util.ReflectionHelpers

/** Real VpnPlugin cancellation, with ONLY the native Core replaced. No JNI/TUN. */
@RunWith(RobolectricTestRunner::class)
@Config(sdk = [34], manifest = Config.NONE, application = Application::class,
    shadows = [NoNativeCore::class])
class VpnCancellationTest {
    private val options = VpnOptions(false, 7890,
        AccessControl(false, AccessControlMode.rejectSelected, emptyList(), emptyList()),
        false, false, emptyList(), emptyList(), "config", "172.19.0.1/30", "", "198.18.0.2")

    @Before
    fun setUp() {
        val app = FluxoraApplication()
        ReflectionHelpers.callInstanceMethod<Unit>(app, "attachBaseContext",
            ReflectionHelpers.ClassParameter.from(Context::class.java, RuntimeEnvironment.getApplication()))
        ReflectionHelpers.setStaticField(FluxoraApplication::class.java, "instance", app)
        GlobalState.updateIsStopping(false)
        GlobalState.flutterEngine = null
        ReflectionHelpers.setStaticField(VpnPlugin::class.java, "stopTask", null)
        ReflectionHelpers.setStaticField(VpnPlugin::class.java, "options", options)
        ReflectionHelpers.setStaticField(VpnPlugin::class.java, "isBind", false)
        ReflectionHelpers.setStaticField(GlobalState::class.java, "hasDeferredIntent", true)
        ReflectionHelpers.setStaticField(GlobalState::class.java, "requestedRunning", true)
        NoNativeCore.stops = 0
    }

    @Test
    fun stopClosesOwnedServiceAndRejectsLateSmartResume() = runBlocking {
        val service = TestService()
        ReflectionHelpers.setStaticField(VpnPlugin::class.java, "fluxoraService", service)
        ReflectionHelpers.setStaticField(GlobalState::class.java, "currentRunState", RunState.PENDING)
        GlobalState.isSmartStopped = true
        val stopped = VpnPlugin.handleStop()
        assertEquals(RunState.STOP, GlobalState.currentRunState)
        assertFalse(GlobalState.isSmartStopped)
        assertFalse(ReflectionHelpers.getStaticField<Boolean>(GlobalState::class.java, "hasDeferredIntent"))
        withTimeout(3000) { stopped.await() }
        assertEquals(1, NoNativeCore.stops)
        assertEquals(1, service.stops)
        assertFalse(VpnPlugin.isServiceConnected())
        assertFalse(VpnPlugin.getStatus())
        assertFalse(VpnPlugin.handleSmartResume(options))
    }

    @Test
    fun destroyedServiceOnlyStopsItsOwnSession() = runBlocking {
        val service = TestService()
        ReflectionHelpers.setStaticField(VpnPlugin::class.java, "fluxoraService", service)
        ReflectionHelpers.setStaticField(GlobalState::class.java, "currentRunState", RunState.START)
        VpnPlugin.onServiceDestroyed(TestService())
        assertTrue(VpnPlugin.getStatus())
        VpnPlugin.onServiceDestroyed(service)
        assertEquals(RunState.STOP, GlobalState.currentRunState)
        withTimeout(3000) { VpnPlugin.handleStop().await() }
        assertFalse(VpnPlugin.isServiceConnected())
    }

    @Test
    fun lateSmartStopDoesNotRearmAnExplicitlyStoppedSession() = runBlocking {
        ReflectionHelpers.setStaticField(VpnPlugin::class.java, "options", null)
        ReflectionHelpers.setStaticField(GlobalState::class.java, "currentRunState", RunState.STOP)
        GlobalState.isSmartStopped = false
        withTimeout(3000) { VpnPlugin.handleSmartStop().await() }
        assertFalse(GlobalState.isSmartStopped)
        assertEquals(0, NoNativeCore.stops)
    }

    @Test
    fun rejectedForegroundServiceNeverStartsATunnel() = runBlocking {
        val service = TestService(rejectForeground = true)
        ReflectionHelpers.setStaticField(VpnPlugin::class.java, "fluxoraService", service)
        ReflectionHelpers.setStaticField(GlobalState::class.java, "currentRunState", RunState.STOP)
        assertTrue(VpnPlugin.handleStart(options))
        withTimeout(3000) {
            while (GlobalState.currentRunState != RunState.STOP) delay(10)
            VpnPlugin.handleStop().await()
        }
        assertEquals(0, service.starts)
        assertFalse(VpnPlugin.getStatus())
    }
}

private class TestService(private val rejectForeground: Boolean = false) : BaseServiceInterface {
    var stops = 0
    var starts = 0
    override suspend fun start(options: VpnOptions): Int {
        starts++
        return -1
    }
    override fun stop() { stops++ }
    override suspend fun startForeground() {
        if (rejectForeground) throw SecurityException("fixture foreground rejected")
    }
    override suspend fun updateNotificationSpeed(speedInfo: String) = Unit
}

@Implements(Core::class, isInAndroidSdk = false)
class NoNativeCore {
    companion object {
        @Volatile var stops = 0
        @JvmStatic @Implementation
        fun __staticInitializer__() {
            ReflectionHelpers.setStaticField(Core::class.java, "INSTANCE",
                ReflectionHelpers.callConstructor(Core::class.java))
        }
    }
    @Implementation fun stopTun() { stops++ }
}
