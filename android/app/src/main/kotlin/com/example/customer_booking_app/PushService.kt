package com.example.customer_booking_app

import android.Manifest
import android.app.Activity
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/// Android push-permission and `serveeasy://` deep-link bridge matching iOS `AppDelegate`.
class PushService(private val activity: Activity) : MethodChannel.MethodCallHandler {
    companion object {
        const val CHANNEL_NAME = "com.serveeasy/push"
        const val REQUEST_NOTIFICATION_PERMISSION = 4102
    }

    private var channel: MethodChannel? = null
    private var pendingDeepLink: String? = null
    private var pendingPermissionResult: MethodChannel.Result? = null

    fun register(messenger: BinaryMessenger, initialIntent: Intent?) {
        handleIntent(initialIntent)
        channel = MethodChannel(messenger, CHANNEL_NAME).apply {
            setMethodCallHandler(this@PushService)
        }
    }

    fun handleIntent(intent: Intent?) {
        val data = intent?.data ?: return
        if (data.scheme == "serveeasy") {
            val url = data.toString()
            if (channel != null) {
                channel?.invokeMethod("onDeepLink", mapOf("url" to url))
            } else {
                pendingDeepLink = url
            }
        }
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "requestPermission" -> {
                if (Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU) {
                    result.success(true)
                    return
                }
                val granted = ContextCompat.checkSelfPermission(
                    activity,
                    Manifest.permission.POST_NOTIFICATIONS
                ) == PackageManager.PERMISSION_GRANTED
                if (granted) {
                    result.success(true)
                } else {
                    pendingPermissionResult = result
                    ActivityCompat.requestPermissions(
                        activity,
                        arrayOf(Manifest.permission.POST_NOTIFICATIONS),
                        REQUEST_NOTIFICATION_PERMISSION
                    )
                }
            }
            "consumeInitialDeepLink" -> {
                val link = pendingDeepLink
                pendingDeepLink = null
                result.success(link)
            }
            "consumeInitialNotification" -> {
                result.success(null)
            }
            else -> result.notImplemented()
        }
    }

    fun onRequestPermissionsResult(requestCode: Int, grantResults: IntArray) {
        if (requestCode != REQUEST_NOTIFICATION_PERMISSION) return
        val granted = grantResults.isNotEmpty() &&
            grantResults[0] == PackageManager.PERMISSION_GRANTED
        pendingPermissionResult?.success(granted)
        pendingPermissionResult = null
    }
}
