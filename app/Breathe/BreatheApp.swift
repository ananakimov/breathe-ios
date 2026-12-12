import SwiftUI

/// Точка входа в приложение.
@main
struct BreatheApp: App {
    // Одно общее состояние на всё приложение.
    @State private var store = Store()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(store) // передаём состояние всем экранам
        }
    }
}
