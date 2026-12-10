package io.fluxora.app

import android.app.Application
import android.content.Context
import android.content.res.Configuration
import android.os.Build

import io.flutter.FlutterInjector
import io.flutter.embedding.engine.FlutterEngineGroup

class FluxoraApplication : Application() {
    companion object {
        private lateinit var instance: FluxoraApplication
        fun getAppContext(): Context = instance.applicationContext
    }

    lateinit var engineGroup: FlutterEngineGroup

    override fun onCreate() {
        super.onCreate()
        instance = this
        AppLocale.initialize(this)
        SessionLifecycle.initialize()
        FlutterInjector.instance().flutterLoader().startInitialization(this)
        engineGroup = FlutterEngineGroup(this)
    }

    override fun onConfigurationChanged(newConfig: Configuration) {
        super.onConfigurationChanged(newConfig)
        AppLocale.onConfigurationChanged(this)
    }
}
