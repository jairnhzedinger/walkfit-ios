import CoreLocation

struct TrackPoint: Identifiable {
    let id = UUID()
    let coordinate: CLLocationCoordinate2D
    let timestamp: Date
    let altitude: CLLocationDistance?
    let horizontalAccuracy: CLLocationAccuracy?
    let speed: CLLocationSpeed?
}
