package io.fluxora.app

import android.graphics.Color
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivityLaunchConfigs.BackgroundMode

/** A user-opened control surface; never owns or stops the VPN session. */
class QuickControlActivity : MainActivity() {
    override val quickControlHost: Boolean = true

    // FlutterActivity uses a non-opaque TextureView for this mode. A translucent
    // Android window alone leaves the default SurfaceView opaque.
    public override fun getBackgroundMode(): BackgroundMode = BackgroundMode.transparent

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        window.setBackgroundDrawableResource(android.R.color.transparent)
        @Suppress("DEPRECATION")
        window.statusBarColor = Color.TRANSPARENT
        @Suppress("DEPRECATION")
        window.navigationBarColor = Color.TRANSPARENT
    }
}
