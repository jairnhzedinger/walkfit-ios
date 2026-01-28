import SwiftUI
import SwiftData

@main
struct Teste_BasicoApp: App {
    var body: some Scene {
        WindowGroup {
            RootTabView()
        }
        .modelContainer(for: [Walk.self])
    }
}
