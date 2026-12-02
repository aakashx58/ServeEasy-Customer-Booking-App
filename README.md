# ServeEasy iOS — Customer Booking App

Customer mobile application for **Fourteen Zones Technology PL**, built with **Flutter 3.x (Dart 3)** and **native Swift 5.9+** modules for Keychain Services, Core Location, MapKit (`UiKitView`), and APNs Push Notifications.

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
- `lib/core/`: Environment config (`--dart-define`), redacted `AppLogger`, Hive `LocalCache`, `DioClient` (Auth + 401 + Mock interceptors), `BookingWsClient`, `GoRouter` deep-link router, and typed Dart platform channels.
- `lib/data/`: Immutable `Equatable` models (`UserModel`, `ServiceModel`, `TimeSlotModel`, `BookingModel`), `MockApiInterceptor`, and repositories (`AuthRepository`, `ServiceRepository`, `BookingRepository`).
- `lib/features/`: Feature-scoped BLoCs/Cubits (`AuthBloc`, `ServiceBloc`, `BookingsBloc`, `ConnectivityCubit`).
- `lib/presentation/`: 10 responsive screens, `AdaptiveSplitLayout` (list-and-detail split view on iPad in portrait & landscape), `NativeNearbyMap` (`UiKitView`), and standard Loading/Empty/Error/Offline views.
- `ios/Runner/`: Native Swift modules (`KeychainService.swift`, `LocationService.swift`, `NearbyMapView.swift`, `AppDelegate.swift`, `PlatformErrors.swift`).

### State Management Choice (`flutter_bloc`)
`flutter_bloc` provides explicit `Event -> State` transitions, immutable `Equatable` states, and clean separation from UI and transport layers. To scale to 30+ screens, only cross-cutting global state (`AuthBloc`, `ConnectivityCubit`) is provided at the app root, while screen-specific flows are route-scoped and depend strictly on repository interfaces.

### Offline Cache & WebSocket Design
- **Offline:** Services and bookings are cached locally in Hive (JWT tokens are **never** cached in Hive—only in iOS Keychain). `ConnectivityCubit` monitors network state, displays a persistent `OfflineBanner`, disables server mutations offline, and auto-refreshes when connectivity returns.
- **WebSocket:** `BookingWsClient` streams `{ booking_id, status, updated_at }` into `BookingsBloc` to update both list and timeline views in real time, with exponential backoff reconnection (`1s -> 2s -> 4s ... max 30s`).

### Platform Channels & MapKit Platform View
All Swift modules use `async/await` and `@MainActor` for UI/CoreLocation operations and return typed `FlutterError` codes (`KEYCHAIN_ERROR`, `PERMISSION_DENIED`, `LOCATION_UNAVAILABLE`, `PUSH_ERROR`). `LocationService` stops `CLLocationManager` updates in `EventChannel.onCancel` when the Nearby Map closes to preserve battery. `NearbyMapView` embeds `MKMapView` via `UiKitView` and forwards pin taps over a view-scoped `MethodChannel`.

---

## 4. Verification Commands

```bash
dart format .
flutter analyze
flutter test
```
