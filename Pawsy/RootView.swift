import SwiftUI

struct RootView: View {
    @EnvironmentObject private var game: GameStore
    var body: some View {
        ZStack(alignment: .top) {
            if game.pets.isEmpty { OnboardingView() } else { MainTabView() }
            if let toast = game.toast {
                Text(toast).font(.subheadline.bold()).foregroundColor(.white)
                    .padding(.horizontal, 18).padding(.vertical, 12)
                    .background(Color.black.opacity(0.78), in: Capsule())
                    .padding(.top, 12)
                    .transition(.move(edge: .top).combined(with: .opacity)).zIndex(99)
            }
        }
        .animation(.spring(response: 0.45, dampingFraction: 0.8), value: game.toast)
    }
}

struct MainTabView: View {
    var body: some View {
        TabView {
            HomeView().tabItem { Label("Casa", systemImage: "house.fill") }
            PetsView().tabItem { Label("Pawsy", systemImage: "pawprint.fill") }
            GamesView().tabItem { Label("Giochi", systemImage: "gamecontroller.fill") }
            ShopView().tabItem { Label("Negozio", systemImage: "bag.fill") }
            ProfileView().tabItem { Label("Profilo", systemImage: "person.crop.circle.fill") }
        }
        .tint(.pawsyPurple)
    }
}
