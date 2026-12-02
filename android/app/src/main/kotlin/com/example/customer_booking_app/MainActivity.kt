package com.example.customer_booking_app

import android.content.Intent
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterActivity() {
    private var locationService: LocationService? = null
    private var pushService: PushService? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val messenger = flutterEngine.dartExecutor.binaryMessenger

        KeychainService(applicationContext).register(messenger)

        locationService = LocationService(this).also {
            it.register(messenger)
        }
        pushService = PushService(this).also {
            it.register(messenger, intent)
        }
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        pushService?.handleIntent(intent)
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        locationService?.onRequestPermissionsResult(requestCode, grantResults)
        pushService?.onRequestPermissionsResult(requestCode, grantResults)
    }
}
