import Foundation
import Combine
import CoreLocation

final class LocationService: NSObject, ObservableObject {
    enum Status {
        case idle
        case denied
        case authorized
        case restricted
        case notDetermined
    }

    @Published private(set) var status: Status = .idle
    @Published private(set) var lastLocation: CLLocation?
    @Published private(set) var track: [CLLocation] = []

    private let manager = CLLocationManager()
    private var isTracking = false

    override init() {
        super.init()
        manager.delegate = self
        manager.activityType = .fitness
        manager.desiredAccuracy = kCLLocationAccuracyBest
        manager.distanceFilter = 5 // meters
        manager.allowsBackgroundLocationUpdates = false
        manager.pausesLocationUpdatesAutomatically = true
        refreshAuthorization()
    }

    func requestAuthorization() {
        manager.requestWhenInUseAuthorization()
    }

    func start() {
        isTracking = true
        track.removeAll()
        lastLocation = nil
        manager.startUpdatingLocation()
    }

    func stop() {
        isTracking = false
        manager.stopUpdatingLocation()
    }

    private func refreshAuthorization() {
        switch manager.authorizationStatus {
        case .authorizedAlways, .authorizedWhenInUse:
            status = .authorized
        case .denied:
            status = .denied
        case .restricted:
            status = .restricted
        case .notDetermined:
            status = .notDetermined
        @unknown default:
            status = .idle
        }
    }
}

extension LocationService: CLLocationManagerDelegate {
    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        refreshAuthorization()
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        DispatchQueue.main.async {
            guard self.isTracking else {
                self.lastLocation = locations.last
                return
            }
            for loc in locations {
                // Filter out low-quality points
                if loc.horizontalAccuracy < 0 { continue }
                if loc.horizontalAccuracy > 50 { continue }
                if let last = self.track.last {
                    // Ignore points that are too close in time (noise)
                    if loc.timestamp.timeIntervalSince(last.timestamp) < 0.5 { continue }
                }
                self.track.append(loc)
                self.lastLocation = loc
            }
        }
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        // Keep it simple for now; UI can show status.
        // In practice you would surface this.
    }
}
