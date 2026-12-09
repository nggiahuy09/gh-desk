package com.gh.deck

import com.gh.deck.pigeon.PingApi
import com.gh.deck.ping.PingApiImpl
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        PingApi.setUp(flutterEngine.dartExecutor.binaryMessenger, PingApiImpl())
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        PingApi.setUp(flutterEngine.dartExecutor.binaryMessenger, null)
        super.cleanUpFlutterEngine(flutterEngine)
    }
}
