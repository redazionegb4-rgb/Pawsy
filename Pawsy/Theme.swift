import SwiftUI

extension Color {
    static let pawsyPurple = Color(red: 0.47, green: 0.35, blue: 0.95)
    static let pawsyPink = Color(red: 0.96, green: 0.43, blue: 0.67)
    static let pawsyCream = Color(red: 1.0, green: 0.96, blue: 0.89)
    static let pawsyMint = Color(red: 0.42, green: 0.86, blue: 0.72)
}

struct PawsyBackground: View {
    var body: some View {
        LinearGradient(colors: [Color.pawsyCream, Color.pawsyPurple.opacity(0.12), Color.pawsyPink.opacity(0.10)], startPoint: .topLeading, endPoint: .bottomTrailing)
            .ignoresSafeArea()
    }
}

struct GlassCard<Content: View>: View {
    let content: Content
    init(@ViewBuilder content: () -> Content) { self.content = content() }
    var body: some View {
        content
            .padding(16)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 24).stroke(Color.white.opacity(0.45), lineWidth: 1))
            .shadow(color: Color.black.opacity(0.08), radius: 14, y: 8)
    }
}

struct CoinPill: View {
    let coins: Int
    var body: some View {
        HStack(spacing: 7) {
            Text("🪙")
            Text("\(coins)").font(.headline.bold()).monospacedDigit()
        }
        .padding(.horizontal, 13).padding(.vertical, 8)
        .background(.ultraThinMaterial, in: Capsule())
    }
}

struct PrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline.bold())
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 15)
            .background(LinearGradient(colors: [.pawsyPurple, .pawsyPink], startPoint: .leading, endPoint: .trailing), in: RoundedRectangle(cornerRadius: 18))
            .scaleEffect(configuration.isPressed ? 0.96 : 1)
            .animation(.spring(response: 0.25, dampingFraction: 0.7), value: configuration.isPressed)
    }
}
