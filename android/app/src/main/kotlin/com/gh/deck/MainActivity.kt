package com.gh.deck

import com.gh.deck.battery.BatteryApiImpl
import com.gh.deck.pigeon.BatteryApi
import com.gh.deck.pigeon.PingApi
import com.gh.deck.ping.PingApiImpl
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val messenger = flutterEngine.dartExecutor.binaryMessenger
        PingApi.setUp(messenger, PingApiImpl())
        BatteryApi.setUp(messenger, BatteryApiImpl(applicationContext))
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        val messenger = flutterEngine.dartExecutor.binaryMessenger
        PingApi.setUp(messenger, null)
        BatteryApi.setUp(messenger, null)
        super.cleanUpFlutterEngine(flutterEngine)
    }
}
