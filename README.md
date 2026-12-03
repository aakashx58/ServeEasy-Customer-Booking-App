# ServeEasy iOS — Customer Booking App

Customer mobile application for **Fourteen Zones Technology PL**, built with **Flutter 3.x (Dart 3)** and **native Swift 5.9+** modules for Keychain Services, Core Location, MapKit (`UiKitView`), and APNs Push Notifications.

## Screenshots

<img width="1344" height="2992" alt="Screenshot_1796280344" src="https://github.com/user-attachments/assets/dd041181-1d41-4d7b-9c2a-17ed46b74388" />
<img width="1344" height="2992" alt="Screenshot_1796280455" src="https://github.com/user-attachments/assets/13c87ac0-06e0-4484-93ef-8d3931694d0a" />

| | | | |
| :---: | :---: | :---: | :---: |
| <img src="https://github.com/user-attachments/assets/ccfb8b1a-3fa5-42fb-9fc8-1fabed7190a0" width="220" alt="Screen 1" /> | <img src="https://github.com/user-attachments/assets/42573990-3b80-4dfc-8eaa-32a06039eab8" width="220" alt="Screen 2" /> | <img src="https://github.com/user-attachments/assets/514e0daf-a50e-4432-862e-8d1fbaccce91" width="220" alt="Screen 3" /> | <img src="https://github.com/user-attachments/assets/07ef4a89-e0e7-4b11-b695-45d7942c928b" width="220" alt="Screen 4" /> |
| <img src="https://github.com/user-attachments/assets/bb5df7e2-d60b-45df-b733-4e70aa9cf68d" width="220" alt="Screen 5" /> | <img src="https://github.com/user-attachments/assets/b9fb1798-0db7-46e1-be28-4dbe10686731" width="220" alt="Screen 6" /> | <img src="https://github.com/user-attachments/assets/1d9a8560-495f-4942-81fe-4e20f7de29da" width="220" alt="Screen 7" /> | <img src="https://github.com/user-attachments/assets/c4230301-92cd-4b03-a441-5a4e056fa2a5" width="220" alt="Screen 8" /> |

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
