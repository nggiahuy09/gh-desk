package com.gh.deck

import com.gh.deck.battery.BatteryApiImpl
import com.gh.deck.hotspot.HotspotApiImpl
import com.gh.deck.keepalive.KeepAliveApiImpl
import com.gh.deck.network.NetworkApiImpl
import com.gh.deck.pigeon.AppSettingsApi
import com.gh.deck.pigeon.BatteryApi
import com.gh.deck.pigeon.HotspotApi
import com.gh.deck.pigeon.KeepAliveApi
import com.gh.deck.pigeon.NetworkApi
import com.gh.deck.pigeon.PingApi
import com.gh.deck.ping.PingApiImpl
import com.gh.deck.settings.AppSettingsApiImpl
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val messenger = flutterEngine.dartExecutor.binaryMessenger
        KeepAliveApi.setUp(messenger, KeepAliveApiImpl(applicationContext))
        PingApi.setUp(messenger, PingApiImpl())
        BatteryApi.setUp(messenger, BatteryApiImpl(applicationContext))
        NetworkApi.setUp(messenger, NetworkApiImpl(applicationContext))
        HotspotApi.setUp(messenger, HotspotApiImpl(applicationContext))
        AppSettingsApi.setUp(messenger, AppSettingsApiImpl(applicationContext))
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        val messenger = flutterEngine.dartExecutor.binaryMessenger
        KeepAliveApi.setUp(messenger, null)
        PingApi.setUp(messenger, null)
        BatteryApi.setUp(messenger, null)
        NetworkApi.setUp(messenger, null)
        HotspotApi.setUp(messenger, null)
        AppSettingsApi.setUp(messenger, null)
        super.cleanUpFlutterEngine(flutterEngine)
    }
}
