import SwiftUI

@main
struct PawsyApp: App {
    @StateObject private var game = GameStore()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(game)
                .preferredColorScheme(game.useDarkMode ? .dark : .light)
        }
    }
}
