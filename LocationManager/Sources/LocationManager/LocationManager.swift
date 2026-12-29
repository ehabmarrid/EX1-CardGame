import CoreLocation

public enum LocationError: Error {
    case denied
    case restricted
    case unavailable
}

public protocol LocationManagerDelegate: AnyObject {
    func didReceiveLongitude(_ longitude: Double)
    func didFailToLocate(_ error: LocationError)
}

/// Request a single position. The client never needs to handle Core Location permissions.
public final class LocationManager: NSObject, CLLocationManagerDelegate {
    public weak var delegate: LocationManagerDelegate?

    private let manager = CLLocationManager()
    private enum State { case idle, authorizing, locating }
    private var state = State.idle

    public override init() {
        super.init()
        manager.desiredAccuracy = kCLLocationAccuracyHundredMeters
        manager.delegate = self
    }

    public func requestLocation() {
        guard state == .idle else { return }
        state = .authorizing
        if manager.authorizationStatus == .notDetermined {
            manager.requestWhenInUseAuthorization()
        } else {
            locationManagerDidChangeAuthorization(manager)
        }
    }

    public func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        guard state != .idle else { return }
        switch manager.authorizationStatus {
        case .authorizedWhenInUse, .authorizedAlways:
            guard state == .authorizing else { return }
            state = .locating
            manager.requestLocation()
        case .denied:
            fail(.denied)
        case .restricted:
            fail(.restricted)
        case .notDetermined:
            break
        @unknown default:
            fail(.unavailable)
        }
    }

    public func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard state == .locating else { return }
        guard let location = locations.last,
              location.horizontalAccuracy >= 0,
              CLLocationCoordinate2DIsValid(location.coordinate) else {
            fail(.unavailable)
            return
        }
        stop()
        delegate?.didReceiveLongitude(location.coordinate.longitude)
    }

    public func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        guard state == .locating else { return }
        fail((error as? CLError)?.code == .denied ? .denied : .unavailable)
    }

    private func fail(_ error: LocationError) {
        stop()
        delegate?.didFailToLocate(error)
    }

    private func stop() {
        manager.stopUpdatingLocation()
        state = .idle
    }
}
