import Flutter
import UIKit
import UserNotifications

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private let keychainService = KeychainService()
  private let locationService = LocationService()
  private var pushChannel: FlutterMethodChannel?
  private var pendingNotificationPayload: [String: Any]?
  private var pendingDeepLink: String?

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    UNUserNotificationCenter.current().delegate = self

    if let remoteNotification =
      launchOptions?[.remoteNotification] as? [AnyHashable: Any] {
      pendingNotificationPayload = Self.normalizePayload(remoteNotification)
    }

    if let url = launchOptions?[.url] as? URL {
      pendingDeepLink = url.absoluteString
    }

    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)

    let messenger = engineBridge.applicationRegistrar.messenger()
    keychainService.register(with: messenger)
    locationService.register(with: messenger)

    let mapFactory = NearbyMapViewFactory(messenger: messenger)
    engineBridge.applicationRegistrar.register(
      mapFactory,
      withId: "com.serveeasy/nearby_map"
    )

    let channel = FlutterMethodChannel(
      name: "com.serveeasy/push",
      binaryMessenger: messenger
    )
    self.pushChannel = channel
    channel.setMethodCallHandler { [weak self] call, result in
      guard let self = self else { return }
      Task { @MainActor in
        await self.handlePushMethod(call: call, result: result)
      }
    }
  }

  @MainActor
  private func handlePushMethod(call: FlutterMethodCall, result: @escaping FlutterResult) async {
    switch call.method {
    case "hasPermission":
      let settings = await UNUserNotificationCenter.current().notificationSettings()
      result(
        settings.authorizationStatus == .authorized ||
        settings.authorizationStatus == .provisional
      )

    case "requestPermission":
      do {
        let granted = try await UNUserNotificationCenter.current()
          .requestAuthorization(options: [.alert, .badge, .sound])
        if granted {
          UIApplication.shared.registerForRemoteNotifications()
        }
        result(granted)
      } catch {
        result(makeFlutterError(.pushError, message: error.localizedDescription))
      }

    case "consumeInitialNotification":
      let payload = pendingNotificationPayload
      pendingNotificationPayload = nil
      result(payload)

    case "consumeInitialDeepLink":
      let link = pendingDeepLink
      pendingDeepLink = nil
      result(link)

    case "openAppSettings":
      if let url = URL(string: UIApplication.openSettingsURLString) {
        UIApplication.shared.open(url)
      }
      result(nil)

    case "showNotification":
      guard let args = call.arguments as? [String: Any],
            let title = args["title"] as? String,
            let body = args["body"] as? String else {
        result(makeFlutterError(.invalidArguments, message: "Missing notification arguments"))
        return
      }
      let bookingId = args["booking_id"] as? String ?? ""
      let content = UNMutableNotificationContent()
      content.title = title
      content.body = body
      content.sound = .default
      if !bookingId.isEmpty {
        content.userInfo = [
          "booking_id": bookingId,
          "deep_link": "serveeasy://bookings/\(bookingId)"
        ]
      }
      let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 0.1, repeats: false)
      let request = UNNotificationRequest(
        identifier: "serveeasy_\(bookingId)_\(Date().timeIntervalSince1970)",
        content: content,
        trigger: trigger
      )
      do {
        try await UNUserNotificationCenter.current().add(request)
        result(nil)
      } catch {
        result(makeFlutterError(.pushError, message: error.localizedDescription))
      }

    default:
      result(FlutterMethodNotImplemented)
    }
  }

  // MARK: - APNs Token & Notifications

  override func application(
    _ application: UIApplication,
    didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data
  ) {
    let token = deviceToken.map { String(format: "%02.2hhx", $0) }.joined()
    pushChannel?.invokeMethod("onDeviceToken", arguments: ["token": token])
  }

  override func application(
    _ application: UIApplication,
    didFailToRegisterForRemoteNotificationsWithError error: Error
  ) {
    pushChannel?.invokeMethod(
      "onPushError",
      arguments: ["code": PlatformErrorCode.pushError.rawValue, "message": error.localizedDescription]
    )
  }

  override func application(
    _ app: UIApplication,
    open url: URL,
    options: [UIApplication.OpenURLOptionsKey: Any] = [:]
  ) -> Bool {
    if pushChannel != nil {
      pushChannel?.invokeMethod("onDeepLink", arguments: ["url": url.absoluteString])
    } else {
      pendingDeepLink = url.absoluteString
    }
    return true
  }

  // Foreground notification presentation
  override func userNotificationCenter(
    _ center: UNUserNotificationCenter,
    willPresent notification: UNNotification,
    withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
  ) {
    let payload = Self.normalizePayload(notification.request.content.userInfo)
    pushChannel?.invokeMethod("onForegroundNotification", arguments: payload)
    completionHandler([.banner, .sound, .badge])
  }

  // Notification tap (background or terminated)
  override func userNotificationCenter(
    _ center: UNUserNotificationCenter,
    didReceive response: UNNotificationResponse,
    withCompletionHandler completionHandler: @escaping () -> Void
  ) {
    let payload = Self.normalizePayload(response.notification.request.content.userInfo)
    if pushChannel != nil {
      pushChannel?.invokeMethod("onNotificationTapped", arguments: payload)
    } else {
      pendingNotificationPayload = payload
    }
    completionHandler()
  }

  private static func normalizePayload(_ userInfo: [AnyHashable: Any]) -> [String: Any] {
    var result: [String: Any] = [:]
    for (key, value) in userInfo {
      if let k = key as? String {
        result[k] = value
      }
    }
    return result
  }
}
