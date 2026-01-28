import SwiftUI
import SwiftData

struct WalkHistoryView: View {
    @Query(sort: \Walk.startDate, order: .reverse) private var walks: [Walk]

    var body: some View {
        NavigationStack {
            List {
                if walks.isEmpty {
                    ContentUnavailableView(
                        "Sem caminhadas ainda",
                        systemImage: "figure.walk",
                        description: Text("Inicie uma caminhada na aba Atividade para aparecer aqui.")
                    )
                    .listRowBackground(Color.clear)
                } else {
                    ForEach(walks) { walk in
                        NavigationLink {
                            WalkDetailView(walk: walk)
                        } label: {
                            WalkRow(walk: walk)
                        }
                    }
                    .onDelete(perform: delete)
                }
            }
            .listStyle(.insetGrouped)
            .navigationTitle("Histórico")
            .toolbar {
                EditButton()
            }
        }
    }

    @Environment(\.modelContext) private var modelContext

    private func delete(_ indexSet: IndexSet) {
        for i in indexSet {
            modelContext.delete(walks[i])
        }
        try? modelContext.save()
    }
}

private struct WalkRow: View {
    let walk: Walk

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(walk.startDate, style: .date)
                .font(.headline)

            HStack(spacing: 14) {
                Label(Formatters.distance(walk.distanceMeters), systemImage: "location")
                Label(Formatters.duration(walk.duration), systemImage: "timer")
                Label("\(walk.steps)", systemImage: "figure.walk")
            }
            .font(.subheadline)
            .foregroundStyle(.secondary)
        }
        .padding(.vertical, 6)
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
