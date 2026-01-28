import Foundation
import Combine
import CoreLocation

@MainActor
final class WalkTrackingViewModel: ObservableObject {
    // Persisted session dates
    private(set) var startDate: Date? = nil
    private(set) var endDate: Date? = nil
    @Published private(set) var isTracking: Bool = false
    @Published private(set) var elapsed: TimeInterval = 0
    @Published private(set) var distanceMeters: CLLocationDistance = 0
    @Published private(set) var paceSecondsPerKm: Double? = nil

    @Published private(set) var route: [CLLocationCoordinate2D] = []
    @Published private(set) var lastCoordinate: CLLocationCoordinate2D? = nil

    @Published private(set) var steps: Int = 0

    let location: LocationService
    let pedometer: PedometerService

    private var timer: Timer?

    init(location: LocationService = LocationService(), pedometer: PedometerService = PedometerService()) {
        self.location = location
        self.pedometer = pedometer

        // Bind services
        location.$track
            .receive(on: RunLoop.main)
            .sink { [weak self] locs in
                self?.recompute(from: locs)
            }
            .store(in: &cancellables)

        pedometer.$steps
            .receive(on: RunLoop.main)
            .assign(to: &$steps)
    }

    private var cancellables: Set<AnyCancellable> = []
}

extension WalkTrackingViewModel {
    func requestPermissionsIfNeeded() {
        if location.status == .notDetermined {
            location.requestAuthorization()
        }
        // Motion permission prompt will happen when starting pedometer updates.
    }

    func start() {
        requestPermissionsIfNeeded()
        isTracking = true
        let now = Date()
        startDate = now
        endDate = nil
        elapsed = 0
        distanceMeters = 0
        paceSecondsPerKm = nil
        route = []
        lastCoordinate = nil

        location.start()
        pedometer.start()

        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            guard let self else { return }
            Task { @MainActor in
                guard let startDate = self.startDate else { return }
                self.elapsed = Date().timeIntervalSince(startDate)
                self.updatePace()
            }
        }
    }

    func stop() {
        isTracking = false
        endDate = Date()
        timer?.invalidate()
        timer = nil
        location.stop()
        pedometer.stop()
    }

    private func recompute(from locs: [CLLocation]) {
        guard !locs.isEmpty else {
            distanceMeters = 0
            route = []
            lastCoordinate = nil
            return
        }

        route = locs.map { $0.coordinate }
        lastCoordinate = route.last

        // Distance: sum of segments
        var total: CLLocationDistance = 0
        for i in 1..<locs.count {
            total += locs[i].distance(from: locs[i-1])
        }
        distanceMeters = total
        updatePace()
    }

    private func updatePace() {
        guard distanceMeters > 50 else {
            paceSecondsPerKm = nil
            return
        }
        let km = distanceMeters / 1000
        guard km > 0 else { paceSecondsPerKm = nil; return }
        let pace = elapsed / km
        paceSecondsPerKm = pace
    }

    // MARK: - Formatting helpers

    var distanceText: String {
        if distanceMeters < 1000 {
            return String(format: "%.0f m", distanceMeters)
        }
        return String(format: "%.2f km", distanceMeters / 1000)
    }

    var elapsedText: String {
        let s = Int(elapsed)
        let h = s / 3600
        let m = (s % 3600) / 60
        let sec = s % 60
        if h > 0 {
            return String(format: "%d:%02d:%02d", h, m, sec)
        }
        return String(format: "%02d:%02d", m, sec)
    }

    var paceText: String {
        guard let paceSecondsPerKm else { return "—" }
        let p = Int(paceSecondsPerKm)
        let m = p / 60
        let s = p % 60
        return String(format: "%d:%02d min/km", m, s)
    }
}
