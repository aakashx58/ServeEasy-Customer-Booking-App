import Flutter
import Foundation
import Security

/// Native Keychain module using `kSecClassGenericPassword` to store JWT tokens securely.
final class KeychainService: NSObject {
  static let channelName = "com.serveeasy/keychain"
  private let service = "com.serveeasy.auth"
  private let account = "jwt_access_token"

  func register(with messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(name: Self.channelName, binaryMessenger: messenger)
    channel.setMethodCallHandler { [weak self] call, result in
      guard let self = self else { return }
      Task {
        await self.handle(call: call, result: result)
      }
    }
  }

  @MainActor
  private func handle(call: FlutterMethodCall, result: @escaping FlutterResult) async {
    switch call.method {
    case "saveToken":
      guard let args = call.arguments as? [String: Any],
            let token = args["token"] as? String else {
        result(makeFlutterError(.invalidArguments, message: "Missing 'token' argument"))
        return
      }
      do {
        try saveToken(token)
        result(nil)
      } catch {
        result(makeFlutterError(.keychainError, message: error.localizedDescription))
      }

    case "readToken":
      do {
        let token = try readToken()
        result(token)
      } catch {
        result(makeFlutterError(.keychainError, message: error.localizedDescription))
      }

    case "deleteToken":
      do {
        try deleteToken()
        result(nil)
      } catch {
        result(makeFlutterError(.keychainError, message: error.localizedDescription))
      }

    default:
      result(FlutterMethodNotImplemented)
    }
  }

  private func saveToken(_ token: String) throws {
    let data = Data(token.utf8)
    let query: [String: Any] = [
      kSecClass as String: kSecClassGenericPassword,
      kSecAttrService as String: service,
      kSecAttrAccount as String: account,
    ]
    SecItemDelete(query as CFDictionary)

    var attributes = query
    attributes[kSecValueData as String] = data
    attributes[kSecAttrAccessible as String] = kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly

    let status = SecItemAdd(attributes as CFDictionary, nil)
    guard status == errSecSuccess else {
      throw NSError(
        domain: NSOSStatusErrorDomain,
        code: Int(status),
        userInfo: [NSLocalizedDescriptionKey: "Keychain save failed with status \(status)"]
      )
    }
  }

  private func readToken() throws -> String? {
    let query: [String: Any] = [
      kSecClass as String: kSecClassGenericPassword,
      kSecAttrService as String: service,
      kSecAttrAccount as String: account,
      kSecReturnData as String: true,
      kSecMatchLimit as String: kSecMatchLimitOne,
    ]
    var item: CFTypeRef?
    let status = SecItemCopyMatching(query as CFDictionary, &item)
    if status == errSecItemNotFound {
      return nil
    }
    guard status == errSecSuccess, let data = item as? Data else {
      throw NSError(
        domain: NSOSStatusErrorDomain,
        code: Int(status),
        userInfo: [NSLocalizedDescriptionKey: "Keychain read failed with status \(status)"]
      )
    }
    return String(data: data, encoding: .utf8)
  }

  private func deleteToken() throws {
    let query: [String: Any] = [
      kSecClass as String: kSecClassGenericPassword,
      kSecAttrService as String: service,
      kSecAttrAccount as String: account,
    ]
    let status = SecItemDelete(query as CFDictionary)
    guard status == errSecSuccess || status == errSecItemNotFound else {
      throw NSError(
        domain: NSOSStatusErrorDomain,
        code: Int(status),
        userInfo: [NSLocalizedDescriptionKey: "Keychain delete failed with status \(status)"]
      )
    }
  }
}
