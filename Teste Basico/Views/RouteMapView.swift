import SwiftUI
import MapKit

struct RouteMapView: View {
    let coordinates: [CLLocationCoordinate2D]

    @State private var camera: MapCameraPosition = .automatic

    var body: some View {
        let polyline: MKPolyline? = {
            guard coordinates.count >= 2 else { return nil }
            return MKPolyline(coordinates: coordinates, count: coordinates.count)
        }()

        Map(position: $camera) {
            if let polyline {
                MapPolyline(polyline)
                    .stroke(.blue, lineWidth: 6)
            }
            if let first = coordinates.first {
                Annotation("Início", coordinate: first) {
                    Circle().fill(.green).frame(width: 10, height: 10)
                }
            }
            if let last = coordinates.last {
                Annotation("Agora", coordinate: last) {
                    Circle().fill(.red).frame(width: 10, height: 10)
                }
            }
        }
        .mapStyle(.standard(elevation: .realistic))
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(.white.opacity(0.15), lineWidth: 1)
        )
        .onChange(of: coordinates.count) { _, _ in
            recenter()
        }
        .onAppear {
            recenter()
        }
    }

    private func recenter() {
        guard !coordinates.isEmpty else { return }
        // A simple camera update: center on last point.
        if let last = coordinates.last {
            camera = .region(
                MKCoordinateRegion(
                    center: last,
                    span: MKCoordinateSpan(latitudeDelta: 0.01, longitudeDelta: 0.01)
                )
            )
        }
    }
}
