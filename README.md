# ServeEasy iOS — Customer Booking App

Customer mobile application for **Fourteen Zones Technology PL**, built with **Flutter 3.x (Dart 3)** and **native Swift 5.9+** modules for Keychain Services, Core Location, MapKit (`UiKitView`), and APNs Push Notifications.

## Screenshots

| | | | | |
| :---: | :---: | :---: | :---: | :---: |
| <img src="https://github.com/user-attachments/assets/dd041181-1d41-4d7b-9c2a-17ed46b74388" width="185" alt="Screen 1" /> | <img src="https://github.com/user-attachments/assets/13c87ac0-06e0-4484-93ef-8d3931694d0a" width="185" alt="Screen 2" /> | <img src="https://github.com/user-attachments/assets/ccfb8b1a-3fa5-42fb-9fc8-1fabed7190a0" width="185" alt="Screen 3" /> | <img src="https://github.com/user-attachments/assets/42573990-3b80-4dfc-8eaa-32a06039eab8" width="185" alt="Screen 4" /> | <img src="https://github.com/user-attachments/assets/514e0daf-a50e-4432-862e-8d1fbaccce91" width="185" alt="Screen 5" /> |
| <img src="https://github.com/user-attachments/assets/07ef4a89-e0e7-4b11-b695-45d7942c928b" width="185" alt="Screen 6" /> | <img src="https://github.com/user-attachments/assets/bb5df7e2-d60b-45df-b733-4e70aa9cf68d" width="185" alt="Screen 7" /> | <img src="https://github.com/user-attachments/assets/b9fb1798-0db7-46e1-be28-4dbe10686731" width="185" alt="Screen 8" /> | <img src="https://github.com/user-attachments/assets/1d9a8560-495f-4942-81fe-4e20f7de29da" width="185" alt="Screen 9" /> | <img src="https://github.com/user-attachments/assets/c4230301-92cd-4b03-a441-5a4e056fa2a5" width="185" alt="Screen 10" /> |

---

## 1. Environment & Setup

- **Flutter:** 3.x stable (Dart SDK `^3.12.2`)
- **Xcode:** 15+ (Swift 5.9+, iOS 15+ deployment target)
- **State Management:** `flutter_bloc` + `equatable`

### Install Dependencies
```bash
flutter pub get
cd ios && pod install && cd ..
```

### Run on iOS Simulator (iPhone & iPad)
```bash
# List available simulators
xcrun simctl list devices

# Run with Dev / Mock API (default)
flutter run -d "<IPHONE_OR_IPAD_SIMULATOR_ID>"

# Run against Stage or Prod environments
flutter run --dart-define-from-file=env/stage.json
flutter run --dart-define-from-file=env/prod.json

# Or override via --dart-define
flutter run --dart-define=ENV=prod --dart-define=USE_MOCK_API=false --dart-define=API_BASE_URL=https://api.serveeasy.example.com --dart-define=WS_BASE_URL=wss://api.serveeasy.example.com
```

### Demo / Mock Credentials
- **Email:** `customer@serveeasy.app`
- **Password:** `password123` (or tap **Use Demo Credentials** on the Login screen)

---

## 2. Testing Push Notifications & Deep Links on iOS Simulator

### Push Notification (`.apns` payload)
Sample payload included at [docs/sample_booking_push.apns](docs/sample_booking_push.apns):
```bash
xcrun simctl push booted com.example.customerBookingApp docs/sample_booking_push.apns
```

### Deep Link (`serveeasy://bookings/{id}`)
```bash
xcrun simctl openurl booted "serveeasy://bookings/bk-101"
```

---

## 3. Architecture Write-Up

### Folder Structure
- `lib/core/`: `dev`/`stage`/`prod` environment config (`--dart-define` / `--dart-define-from-file`), `AppLabel` constants, `AppLogger` + `LogSanitizer`, `ResponsiveUtils`, Hive `LocalCache`, `DioClient` (Auth + 401 + Mock interceptors), `BookingWsClient`, `GoRouter` (`serveeasy://` deep links), and typed Dart platform channels.
- `lib/data/`: Immutable `Equatable` models (`UserModel`, `ServiceModel`, `TimeSlotModel`, `BookingModel`), `MockApiInterceptor`, and repositories (`AuthRepository`, `ServiceRepository`, `BookingRepository`).
- `lib/features/`: Feature-scoped BLoCs/Cubits (`AuthBloc`, `ServiceBloc`, `BookingsBloc`, `ConnectivityCubit`, `ThemeCubit`).
- `lib/presentation/`: Responsive screens (`DashboardScreen`, `ServicesScreen`, `NearbyMapScreen`, `BookingsScreen`, `BookingDetailScreen`, `CreateBookingScreen`, `ProvidersScreen`, `NotificationsScreen`, `ProfileScreen`, `LoginScreen`, `RegisterScreen`, `SplashScreen`), `FloatingDockNav`, `AdaptiveSplitLayout` (iPad split-view), `NativeNearbyMap` (`UiKitView` on iOS, OpenStreetMap `FlutterMap` on Android), `BookingStatusBadge`, and `StateViews`.
- `ios/Runner/`: Native Swift modules (`KeychainService.swift`, `LocationService.swift`, `NearbyMapView.swift`, `AppDelegate.swift`, `PlatformErrors.swift`).
- `android/app/src/main/kotlin/`: Native Kotlin modules (`KeychainService.kt`, `LocationService.kt`, `PushService.kt`, `MainActivity.kt`) with matching channel and typed-error contracts.

### State Management Choice (`flutter_bloc`)
`flutter_bloc` provides explicit `Event -> State` transitions, immutable `Equatable` states, and clean separation from UI and transport layers. To scale to 30+ screens, only cross-cutting global state (`AuthBloc`, `ConnectivityCubit`, `ThemeCubit`) is provided at the app root, while screen-specific flows are route-scoped and depend strictly on repository interfaces.

### Offline Cache & WebSocket Design
- **Offline:** Services, bookings, theme mode, and permission preferences are cached locally in Hive (JWT tokens are **never** cached in Hive—only in iOS Keychain / Android Keystore). `ConnectivityCubit` monitors network state, displays a persistent `OfflineBanner`, disables server mutations offline, and auto-refreshes when connectivity returns.
- **WebSocket:** `BookingWsClient` streams `{ booking_id, status, updated_at }` into `BookingsBloc` to update list, timeline, and native notification popups in real time, with exponential backoff reconnection (`1s -> 2s -> 4s ... max 30s`).

### Platform Channels & MapKit Platform View
All Swift modules use `async/await` and `@MainActor` for UI/CoreLocation operations and return typed `FlutterError` codes (`KEYCHAIN_ERROR`, `PERMISSION_DENIED`, `LOCATION_UNAVAILABLE`, `PUSH_ERROR`). Android mirrors the same channel contracts in Kotlin (`AndroidKeyStore`, `LocationManager`, `NotificationManager`, and System Settings intents). `LocationService` stops updates in `EventChannel.onCancel` when the Nearby Map closes to preserve battery. `NearbyMapView` embeds `MKMapView` via `UiKitView` on iOS and `FlutterMap` on Android, forwarding pin taps back to Flutter.

---

## 4. Verification Commands

```bash
dart format .
flutter analyze
flutter test
```
