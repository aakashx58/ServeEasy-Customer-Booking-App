package com.example.customer_booking_app

import android.Manifest
import android.annotation.SuppressLint
import android.app.Activity
import android.content.Context
import android.content.pm.PackageManager
import android.location.Location
import android.location.LocationListener
import android.location.LocationManager
import android.os.Bundle
import android.os.Looper
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/// Android `LocationManager` module matching iOS `LocationService`.
class LocationService(private val activity: Activity) :
    MethodChannel.MethodCallHandler,
    EventChannel.StreamHandler {

    companion object {
        const val METHOD_CHANNEL_NAME = "com.serveeasy/location"
        const val EVENT_CHANNEL_NAME = "com.serveeasy/location_stream"
        const val REQUEST_LOCATION_PERMISSION = 4101
    }

    private val locationManager =
        activity.getSystemService(Context.LOCATION_SERVICE) as LocationManager

    private var pendingMethodResult: MethodChannel.Result? = null
    private var pendingStreamSink: EventChannel.EventSink? = null
    private var eventSink: EventChannel.EventSink? = null
    private var streamListener: LocationListener? = null

    fun register(messenger: BinaryMessenger) {
        MethodChannel(messenger, METHOD_CHANNEL_NAME).setMethodCallHandler(this)
        EventChannel(messenger, EVENT_CHANNEL_NAME).setStreamHandler(this)
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "hasPermission" -> {
                result.success(hasPermission())
            }
            "getCurrentLocation" -> {
                if (!hasPermission()) {
                    pendingMethodResult = result
                    requestPermission()
                    return
                }
                fetchOneShotLocation(result)
            }
            else -> result.notImplemented()
        }
    }

    override fun onListen(arguments: Any?, events: EventChannel.EventSink) {
        eventSink = events
        if (!hasPermission()) {
            pendingStreamSink = events
            requestPermission()
            return
        }
        startLocationUpdates()
    }

    override fun onCancel(arguments: Any?) {
        eventSink = null
        pendingStreamSink = null
        streamListener?.let { locationManager.removeUpdates(it) }
        streamListener = null
    }

    fun onRequestPermissionsResult(requestCode: Int, grantResults: IntArray) {
        if (requestCode != REQUEST_LOCATION_PERMISSION) return
        val granted = grantResults.isNotEmpty() &&
            grantResults.any { it == PackageManager.PERMISSION_GRANTED }

        pendingMethodResult?.let { result ->
            pendingMethodResult = null
            if (granted) {
                fetchOneShotLocation(result)
            } else {
                result.error(
                    "PERMISSION_DENIED",
                    "Location permission denied or restricted.",
                    null
                )
            }
        }

        pendingStreamSink?.let { sink ->
            pendingStreamSink = null
            if (granted) {
                startLocationUpdates()
            } else {
                sink.error(
                    "PERMISSION_DENIED",
                    "Location permission denied or restricted.",
                    null
                )
            }
        }
    }

    private fun hasPermission(): Boolean {
        val fine = ContextCompat.checkSelfPermission(
            activity,
            Manifest.permission.ACCESS_FINE_LOCATION
        ) == PackageManager.PERMISSION_GRANTED
        val coarse = ContextCompat.checkSelfPermission(
            activity,
            Manifest.permission.ACCESS_COARSE_LOCATION
        ) == PackageManager.PERMISSION_GRANTED
        return fine || coarse
    }

    private fun requestPermission() {
        ActivityCompat.requestPermissions(
            activity,
            arrayOf(
                Manifest.permission.ACCESS_FINE_LOCATION,
                Manifest.permission.ACCESS_COARSE_LOCATION
            ),
            REQUEST_LOCATION_PERMISSION
        )
    }

    @SuppressLint("MissingPermission")
    private fun fetchOneShotLocation(result: MethodChannel.Result) {
        val lastKnown = bestLastKnownLocation()
        if (lastKnown != null) {
            result.success(mapOf("lat" to lastKnown.latitude, "lng" to lastKnown.longitude))
            return
        }

        val provider = availableProvider()
        if (provider == null) {
            result.error("LOCATION_UNAVAILABLE", "No location provider enabled.", null)
            return
        }

        var completed = false
        val listener = object : LocationListener {
            override fun onLocationChanged(location: Location) {
                if (completed) return
                completed = true
                locationManager.removeUpdates(this)
                result.success(mapOf("lat" to location.latitude, "lng" to location.longitude))
            }

            @Deprecated("Deprecated in Java")
            override fun onStatusChanged(provider: String?, status: Int, extras: Bundle?) {}
        }

        try {
            locationManager.requestLocationUpdates(
                provider,
                0L,
                0f,
                listener,
                Looper.getMainLooper()
            )
        } catch (e: Exception) {
            result.error("LOCATION_UNAVAILABLE", e.message ?: "Location error", null)
        }
    }

    @SuppressLint("MissingPermission")
    private fun startLocationUpdates() {
        val provider = availableProvider()
        if (provider == null) {
            eventSink?.error("LOCATION_UNAVAILABLE", "No location provider enabled.", null)
            return
        }

        bestLastKnownLocation()?.let { loc ->
            eventSink?.success(mapOf("lat" to loc.latitude, "lng" to loc.longitude))
        }

        val listener = object : LocationListener {
            override fun onLocationChanged(location: Location) {
                eventSink?.success(
                    mapOf("lat" to location.latitude, "lng" to location.longitude)
                )
            }

            @Deprecated("Deprecated in Java")
            override fun onStatusChanged(provider: String?, status: Int, extras: Bundle?) {}
        }
        streamListener = listener
        locationManager.requestLocationUpdates(
            provider,
            5000L,
            10f,
            listener,
            Looper.getMainLooper()
        )
    }

    @SuppressLint("MissingPermission")
    private fun bestLastKnownLocation(): Location? {
        val gps = if (locationManager.isProviderEnabled(LocationManager.GPS_PROVIDER)) {
            locationManager.getLastKnownLocation(LocationManager.GPS_PROVIDER)
        } else null
        val net = if (locationManager.isProviderEnabled(LocationManager.NETWORK_PROVIDER)) {
            locationManager.getLastKnownLocation(LocationManager.NETWORK_PROVIDER)
        } else null
        return gps ?: net
    }

    private fun availableProvider(): String? {
        return when {
            locationManager.isProviderEnabled(LocationManager.GPS_PROVIDER) ->
                LocationManager.GPS_PROVIDER
            locationManager.isProviderEnabled(LocationManager.NETWORK_PROVIDER) ->
                LocationManager.NETWORK_PROVIDER
            else -> null
        }
    }
}
