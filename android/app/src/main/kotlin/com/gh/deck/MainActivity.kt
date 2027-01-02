package com.gh.deck

import android.content.Intent
import android.os.Bundle
import com.gh.deck.apps.AppsApiImpl
import com.gh.deck.battery.BatteryApiImpl
import com.gh.deck.hotspot.HotspotApiImpl
import com.gh.deck.keepalive.KeepAliveApiImpl
import com.gh.deck.kiosk.KioskApiImpl
import com.gh.deck.network.NetworkApiImpl
import com.gh.deck.pigeon.AppSettingsApi
import com.gh.deck.pigeon.AppsApi
import com.gh.deck.pigeon.BatteryApi
import com.gh.deck.pigeon.HotspotApi
import com.gh.deck.pigeon.KeepAliveApi
import com.gh.deck.pigeon.KioskApi
import com.gh.deck.pigeon.NetworkApi
import com.gh.deck.pigeon.PingApi
import com.gh.deck.ping.PingApiImpl
import com.gh.deck.settings.AppSettingsApiImpl
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import java.lang.ref.WeakReference

class MainActivity : FlutterActivity() {
    // Started or last reached by the Home button, not only opened as a normal app.
    private val isHome get() = intent.hasCategory(Intent.CATEGORY_HOME)

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        // Android keeps the launcher in a task of its own, so an app opened before it became the launcher would go on running beside it.
        // A destroyed one is this same activity recreated by Android, and closing it would close this one.
        current.get()?.takeUnless { it.isDestroyed }?.finishAndRemoveTask()
        current = WeakReference(this)
        if (isHome) setFrameworkHandlesBack(true)
    }

    // Home pressed with the app already on top lands here, not in onCreate; from then on it is the launcher's screen too.
    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        if (!intent.hasCategory(Intent.CATEGORY_HOME)) return
        setIntent(intent)
        setFrameworkHandlesBack(true)
        // Like any launcher, Home goes back to the first screen: the router takes it as go('/').
        flutterEngine?.navigationChannel?.pushRouteInformation("/")
    }

    // Back at the launcher's root has nowhere to go: Android would close the activity and start it again. So Flutter always gets it, then popSystemNavigator().
    override fun setFrameworkHandlesBack(frameworkHandlesBack: Boolean) = super.setFrameworkHandlesBack(frameworkHandlesBack || isHome)

    override fun popSystemNavigator() = isHome && KioskApiImpl(applicationContext).isDefaultLauncher()

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val messenger = flutterEngine.dartExecutor.binaryMessenger
        KeepAliveApi.setUp(messenger, KeepAliveApiImpl(applicationContext))
        PingApi.setUp(messenger, PingApiImpl())
        BatteryApi.setUp(messenger, BatteryApiImpl(applicationContext))
        NetworkApi.setUp(messenger, NetworkApiImpl(applicationContext))
        HotspotApi.setUp(messenger, HotspotApiImpl(applicationContext))
        AppSettingsApi.setUp(messenger, AppSettingsApiImpl(applicationContext))
        KioskApi.setUp(messenger, KioskApiImpl(applicationContext))
        AppsApi.setUp(messenger, AppsApiImpl(applicationContext))
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        val messenger = flutterEngine.dartExecutor.binaryMessenger
        KeepAliveApi.setUp(messenger, null)
        PingApi.setUp(messenger, null)
        BatteryApi.setUp(messenger, null)
        NetworkApi.setUp(messenger, null)
        HotspotApi.setUp(messenger, null)
        AppSettingsApi.setUp(messenger, null)
        KioskApi.setUp(messenger, null)
        AppsApi.setUp(messenger, null)
        super.cleanUpFlutterEngine(flutterEngine)
    }

    private companion object {
        var current = WeakReference<MainActivity>(null)
    }
}
