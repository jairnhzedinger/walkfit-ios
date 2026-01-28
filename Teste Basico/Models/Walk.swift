import Foundation
import SwiftData
import CoreLocation

@Model
final class Walk {
    var id: UUID
    var startDate: Date
    var endDate: Date
    var duration: TimeInterval
    var distanceMeters: Double
    var steps: Int
    var routeJSON: Data

    init(
        id: UUID = UUID(),
        startDate: Date,
        endDate: Date,
        duration: TimeInterval,
        distanceMeters: Double,
        steps: Int,
        routeCoordinates: [CLLocationCoordinate2D]
    ) {
        self.id = id
        self.startDate = startDate
        self.endDate = endDate
        self.duration = duration
        self.distanceMeters = distanceMeters
        self.steps = steps
        self.routeJSON = Walk.encodeRoute(routeCoordinates)
    }

    var routeCoordinates: [CLLocationCoordinate2D] {
        Walk.decodeRoute(routeJSON)
    }

    // MARK: - Encoding

    private static func encodeRoute(_ coords: [CLLocationCoordinate2D]) -> Data {
        let arr = coords.map { [ $0.latitude, $0.longitude ] }
        return (try? JSONSerialization.data(withJSONObject: arr)) ?? Data()
    }

    private static func decodeRoute(_ data: Data) -> [CLLocationCoordinate2D] {
        guard
            let obj = try? JSONSerialization.jsonObject(with: data),
            let arr = obj as? [[Double]]
        else { return [] }

        return arr.compactMap { pair in
            guard pair.count == 2 else { return nil }
            return CLLocationCoordinate2D(latitude: pair[0], longitude: pair[1])
        }
    }
}
