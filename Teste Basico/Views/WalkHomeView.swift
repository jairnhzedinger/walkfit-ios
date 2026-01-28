import SwiftUI
import SwiftData

struct WalkHomeView: View {
    @Environment(\.modelContext) private var modelContext
    @StateObject private var vm = WalkTrackingViewModel()

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color.black, Color.blue.opacity(0.25), Color.black],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    header

                    RouteMapView(coordinates: vm.route)
                        .frame(height: 280)

                    metricsGrid

                    controls

                    permissionHint
                }
                .padding(.horizontal, 16)
                .padding(.top, 16)
                .padding(.bottom, 28)
            }
        }
        .onAppear {
            vm.requestPermissionsIfNeeded()
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Caminhada")
                .font(.system(size: 34, weight: .bold, design: .rounded))
                .foregroundStyle(.white)

            Text(vm.isTracking ? "Gravando rota e passos" : "Pronto pra começar")
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.75))
        }
        .padding(.horizontal, 4)
    }

    private var metricsGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
            DashboardCard(
                title: "Tempo",
                value: vm.elapsedText,
                subtitle: "desde o início",
                systemImage: "timer",
                tint: .cyan
            )

            DashboardCard(
                title: "Distância",
                value: vm.distanceText,
                subtitle: "rota GPS",
                systemImage: "location.fill",
                tint: .blue
            )

            DashboardCard(
                title: "Ritmo",
                value: vm.paceText,
                subtitle: "média",
                systemImage: "speedometer",
                tint: .purple
            )

            DashboardCard(
                title: "Passos",
                value: String(vm.steps),
                subtitle: "estimado",
                systemImage: "figure.walk",
                tint: .green
            )
        }
    }

    private var controls: some View {
        HStack(spacing: 12) {
            Button {
                if vm.isTracking {
                    vm.stop()
                    persistIfPossible()
                } else {
                    vm.start()
                }
            } label: {
                HStack(spacing: 10) {
                    Image(systemName: vm.isTracking ? "stop.fill" : "play.fill")
                    Text(vm.isTracking ? "Parar" : "Iniciar")
                        .fontWeight(.semibold)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .foregroundStyle(.white)
                .background(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(vm.isTracking ? Color.red.opacity(0.85) : Color.green.opacity(0.85))
                )
            }

            Button {
                vm.stop()
            } label: {
                Image(systemName: "arrow.counterclockwise")
                    .frame(width: 48, height: 48)
                    .foregroundStyle(.white)
                    .background(.white.opacity(0.12), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            }
            .disabled(!vm.isTracking && vm.elapsed == 0)
            .opacity((!vm.isTracking && vm.elapsed == 0) ? 0.4 : 1)
        }
    }

    private var permissionHint: some View {
        Group {
            switch vm.location.status {
            case .denied:
                Text("Permissão de Localização negada. Vá em Ajustes → Privacidade → Localização e habilite para este app.")
                    .font(.footnote)
                    .foregroundStyle(.orange)
            case .restricted:
                Text("Localização restrita neste dispositivo.")
                    .font(.footnote)
                    .foregroundStyle(.orange)
            case .notDetermined:
                Text("O app vai pedir permissão de Localização/Motion na primeira vez que você iniciar a caminhada.")
                    .font(.footnote)
                    .foregroundStyle(.white.opacity(0.7))
            default:
                EmptyView()
            }
        }
        .padding(.top, 4)
    }

    private func persistIfPossible() {
        guard let start = vm.startDate else { return }
        let end = vm.endDate ?? Date()
        let walk = Walk(
            startDate: start,
            endDate: end,
            duration: vm.elapsed,
            distanceMeters: vm.distanceMeters,
            steps: vm.steps,
            routeCoordinates: vm.route
        )
        modelContext.insert(walk)
        try? modelContext.save()
    }
}

#Preview {
    WalkHomeView()
}
