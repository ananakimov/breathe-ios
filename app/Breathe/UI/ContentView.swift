import SwiftUI

/// Общий градиент приложения.
let calmGradient = LinearGradient(
    colors: [.teal, .indigo],
    startPoint: .topLeading,
    endPoint: .bottomTrailing
)

/// Главный экран: две вкладки внизу.
struct ContentView: View {
    var body: some View {
        TabView {
            ModesView()
                .tabItem { Label("Дыхание", systemImage: "wind") }

            HistoryView()
                .tabItem { Label("История", systemImage: "chart.bar") }
        }
        .tint(.teal)
    }
}

#Preview {
    ContentView()
        .environment(Store(storage: MemoryStorage()))
}
