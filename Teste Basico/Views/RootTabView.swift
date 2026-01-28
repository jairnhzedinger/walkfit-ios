import SwiftUI

struct RootTabView: View {
    var body: some View {
        TabView {
            WalkHomeView()
                .tabItem {
                    Label("Atividade", systemImage: "figure.walk")
                }

            WalkHistoryView()
                .tabItem {
                    Label("Histórico", systemImage: "clock")
                }
        }
    }
}

#Preview {
    RootTabView()
}
