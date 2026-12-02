import Flutter

enum PlatformErrorCode: String {
  case keychainError = "KEYCHAIN_ERROR"
  case permissionDenied = "PERMISSION_DENIED"
  case locationUnavailable = "LOCATION_UNAVAILABLE"
  case mapError = "MAP_ERROR"
  case pushError = "PUSH_ERROR"
  case invalidArguments = "INVALID_ARGUMENTS"
}

func makeFlutterError(_ code: PlatformErrorCode, message: String, details: Any? = nil) -> FlutterError {
  return FlutterError(code: code.rawValue, message: message, details: details)
}
