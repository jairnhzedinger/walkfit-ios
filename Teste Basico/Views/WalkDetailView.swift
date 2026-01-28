import SwiftUI
import MapKit

struct WalkDetailView: View {
    let walk: Walk

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                RouteMapView(coordinates: walk.routeCoordinates)
                    .frame(height: 300)

                VStack(alignment: .leading, spacing: 10) {
                    Text(walk.startDate.formatted(date: .abbreviated, time: .shortened))
                        .font(.title3.weight(.semibold))

                    HStack(spacing: 12) {
                        DashboardCard(title: "Tempo", value: Formatters.duration(walk.duration), subtitle: nil, systemImage: "timer", tint: .cyan)
                        DashboardCard(title: "Distância", value: Formatters.distance(walk.distanceMeters), subtitle: nil, systemImage: "location.fill", tint: .blue)
                    }

                    DashboardCard(title: "Passos", value: "\(walk.steps)", subtitle: nil, systemImage: "figure.walk", tint: .green)
                }
            }
            .padding(16)
        }
        .navigationTitle("Detalhe")
        .navigationBarTitleDisplayMode(.inline)
    }
}

private enum Formatters {
    static func duration(_ t: TimeInterval) -> String {
        let s = Int(t)
        let h = s / 3600
        let m = (s % 3600) / 60
        let sec = s % 60
        if h > 0 { return String(format: "%d:%02d:%02d", h, m, sec) }
        return String(format: "%02d:%02d", m, sec)
    }

    static func distance(_ meters: Double) -> String {
        if meters < 1000 { return String(format: "%.0f m", meters) }
        return String(format: "%.2f km", meters / 1000)
    }
}
