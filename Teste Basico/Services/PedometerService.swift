import Foundation
import Combine
import CoreMotion

final class PedometerService: ObservableObject {
    @Published private(set) var isAvailable: Bool = CMPedometer.isStepCountingAvailable()
    @Published private(set) var steps: Int = 0

    private let pedometer = CMPedometer()
    private var isTracking = false
    private var startDate: Date?

    func start() {
        guard isAvailable else { return }
        isTracking = true
        steps = 0
        startDate = Date()

        guard let startDate else { return }
        pedometer.startUpdates(from: startDate) { [weak self] data, _ in
            guard let self else { return }
            DispatchQueue.main.async {
                guard self.isTracking else { return }
                if let data {
                    self.steps = data.numberOfSteps.intValue
                }
            }
        }
    }

    func stop() {
        isTracking = false
        pedometer.stopUpdates()
    }
}
