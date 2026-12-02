import Flutter
import MapKit
import UIKit

final class ProviderAnnotation: NSObject, MKAnnotation {
  let serviceId: String
  let coordinate: CLLocationCoordinate2D
  let title: String?
  let subtitle: String?

  init(serviceId: String, coordinate: CLLocationCoordinate2D, title: String?, subtitle: String?) {
    self.serviceId = serviceId
    self.coordinate = coordinate
    self.title = title
    self.subtitle = subtitle
  }
}

/// Native MapKit platform view (`UiKitView`) displaying nearby service providers.
@MainActor
final class NearbyMapView: NSObject, FlutterPlatformView, MKMapViewDelegate {
  private let mapView = MKMapView(frame: .zero)
  private let channel: FlutterMethodChannel

  init(frame: CGRect, viewIdentifier viewId: Int64, arguments args: Any?, messenger: FlutterBinaryMessenger) {
    self.channel = FlutterMethodChannel(
      name: "com.serveeasy/nearby_map_\(viewId)",
      binaryMessenger: messenger
    )
    super.init()

    mapView.frame = frame
    mapView.delegate = self
    mapView.showsUserLocation = true

    if let params = args as? [String: Any] {
      configure(with: params)
    }

    channel.setMethodCallHandler { [weak self] call, result in
      guard let self = self else { return }
      Task { @MainActor in
        if call.method == "updateProviders", let params = call.arguments as? [String: Any] {
          self.configure(with: params)
          result(nil)
        } else {
          result(FlutterMethodNotImplemented)
        }
      }
    }
  }

  nonisolated func view() -> UIView {
    return MainActor.assumeIsolated { mapView }
  }

  private func configure(with params: [String: Any]) {
    if let centerLat = params["centerLat"] as? Double,
       let centerLng = params["centerLng"] as? Double {
      let region = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: centerLat, longitude: centerLng),
        latitudinalMeters: 4000,
        longitudinalMeters: 4000
      )
      mapView.setRegion(region, animated: true)
    }

    if let providers = params["providers"] as? [[String: Any]] {
      mapView.removeAnnotations(mapView.annotations)
      let annotations: [ProviderAnnotation] = providers.compactMap { item in
        guard let id = item["id"] as? String,
              let lat = item["lat"] as? Double,
              let lng = item["lng"] as? Double else { return nil }
        return ProviderAnnotation(
          serviceId: id,
          coordinate: CLLocationCoordinate2D(latitude: lat, longitude: lng),
          title: item["title"] as? String,
          subtitle: item["subtitle"] as? String
        )
      }
      mapView.addAnnotations(annotations)
    }
  }

  nonisolated func mapView(_ mapView: MKMapView, didSelect view: MKAnnotationView) {
    guard let annotation = view.annotation as? ProviderAnnotation else { return }
    let serviceId = annotation.serviceId
    Task { @MainActor in
      self.channel.invokeMethod("onPinTapped", arguments: ["serviceId": serviceId])
    }
  }
}

final class NearbyMapViewFactory: NSObject, FlutterPlatformViewFactory {
  private let messenger: FlutterBinaryMessenger

  init(messenger: FlutterBinaryMessenger) {
    self.messenger = messenger
    super.init()
  }

  func createArgsCodec() -> FlutterMessageCodec & NSObjectProtocol {
    return FlutterStandardMessageCodec.sharedInstance()
  }

  func create(withFrame frame: CGRect, viewIdentifier viewId: Int64, arguments args: Any?) -> FlutterPlatformView {
    return MainActor.assumeIsolated {
      NearbyMapView(frame: frame, viewIdentifier: viewId, arguments: args, messenger: messenger)
    }
  }
}
