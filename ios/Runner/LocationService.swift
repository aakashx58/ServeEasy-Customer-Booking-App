import CoreLocation
import Flutter
import Foundation

/// Native Core Location module supporting one-shot location requests and EventChannel streaming.
@MainActor
final class LocationService: NSObject, CLLocationManagerDelegate, FlutterStreamHandler {
  static let methodChannelName = "com.serveeasy/location"
  static let eventChannelName = "com.serveeasy/location_stream"

  private let manager = CLLocationManager()
  private var oneShotContinuation: CheckedContinuation<[String: Double], Error>?
  private var authContinuation: CheckedContinuation<CLAuthorizationStatus, Never>?
  private var eventSink: FlutterEventSink?

  override init() {
    super.init()
    manager.delegate = self
    manager.desiredAccuracy = kCLLocationAccuracyNearestTenMeters
  }

  func register(with messenger: FlutterBinaryMessenger) {
    let methodChannel = FlutterMethodChannel(name: Self.methodChannelName, binaryMessenger: messenger)
    methodChannel.setMethodCallHandler { [weak self] call, result in
      guard let self = self else { return }
      Task { @MainActor in
        await self.handle(call: call, result: result)
      }
    }

    let eventChannel = FlutterEventChannel(name: Self.eventChannelName, binaryMessenger: messenger)
    eventChannel.setStreamHandler(self)
  }

  private func handle(call: FlutterMethodCall, result: @escaping FlutterResult) async {
    switch call.method {
    case "hasPermission":
      let status = manager.authorizationStatus
      result(status == .authorizedWhenInUse || status == .authorizedAlways)

    case "getCurrentLocation":
      do {
        let coords = try await fetchCurrentLocation()
        result(coords)
      } catch let error as NSError {
        let code: PlatformErrorCode =
          error.domain == PlatformErrorCode.permissionDenied.rawValue
            ? .permissionDenied
            : .locationUnavailable
        result(makeFlutterError(code, message: error.localizedDescription))
      }
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  private func ensureWhenInUsePermission() async -> Bool {
    var status = manager.authorizationStatus
    if status == .notDetermined {
      status = await withCheckedContinuation { continuation in
        self.authContinuation = continuation
        self.manager.requestWhenInUseAuthorization()
      }
    }
    return status == .authorizedWhenInUse || status == .authorizedAlways
  }

  private func fetchCurrentLocation() async throws -> [String: Double] {
    let granted = await ensureWhenInUsePermission()
    guard granted else {
      throw NSError(
        domain: PlatformErrorCode.permissionDenied.rawValue,
        code: 1,
        userInfo: [NSLocalizedDescriptionKey: "Location permission denied or restricted."]
      )
    }

    if let cached = manager.location {
      return ["lat": cached.coordinate.latitude, "lng": cached.coordinate.longitude]
    }

    return try await withCheckedThrowingContinuation { continuation in
      self.oneShotContinuation = continuation
      self.manager.requestLocation()
    }
  }

  // MARK: - FlutterStreamHandler

  nonisolated func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink) -> FlutterError? {
    Task { @MainActor in
      self.eventSink = events
      let granted = await self.ensureWhenInUsePermission()
      if granted {
        self.manager.startUpdatingLocation()
      } else {
        events(makeFlutterError(.permissionDenied, message: "Location permission denied or restricted."))
      }
    }
    return nil
  }

  nonisolated func onCancel(withArguments arguments: Any?) -> FlutterError? {
    Task { @MainActor in
      self.eventSink = nil
      // Stop updates immediately when the map screen closes to save battery.
      self.manager.stopUpdatingLocation()
    }
    return nil
  }

  // MARK: - CLLocationManagerDelegate

  nonisolated func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
    let status = manager.authorizationStatus
    Task { @MainActor in
      if let continuation = self.authContinuation {
        self.authContinuation = nil
        continuation.resume(returning: status)
      }
    }
  }

  nonisolated func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
    guard let latest = locations.last else { return }
    let payload: [String: Double] = [
      "lat": latest.coordinate.latitude,
      "lng": latest.coordinate.longitude,
    ]
    Task { @MainActor in
      if let continuation = self.oneShotContinuation {
        self.oneShotContinuation = nil
        continuation.resume(returning: payload)
      }
      self.eventSink?(payload)
    }
  }

  nonisolated func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
    Task { @MainActor in
      if let continuation = self.oneShotContinuation {
        self.oneShotContinuation = nil
        continuation.resume(throwing: error)
      }
      self.eventSink?(makeFlutterError(.locationUnavailable, message: error.localizedDescription))
    }
  }
}
