import SwiftUI

struct GamesView: View {
    var body: some View {
        NavigationStack {
            ZStack {
                PawsyBackground()
                ScrollView {
                    VStack(spacing: 18) {
                        NavigationLink { TreatRushGame() } label: { GameCard(title: "Treat Rush", subtitle: "Acchiappa più premietti possibile in 20 secondi", icon: "🍪", gradient: [.orange, .pink]) }.buttonStyle(.plain)
                        NavigationLink { PawMemoryGame() } label: { GameCard(title: "Paw Memory", subtitle: "Trova tutte le coppie prima che finisca il tempo", icon: "🧠", gradient: [.pawsyPurple, .blue]) }.buttonStyle(.plain)
                    }.padding(18)
                }
            }.navigationTitle("Mini-giochi")
        }
    }
}

struct GameCard: View {
    let title: String; let subtitle: String; let icon: String; let gradient: [Color]
    var body: some View {
        HStack(spacing: 18) {
            Text(icon).font(.system(size: 56)).frame(width: 88, height: 88).background(Color.white.opacity(0.28), in: RoundedRectangle(cornerRadius: 24))
            VStack(alignment: .leading, spacing: 7) { Text(title).font(.title2.bold()).foregroundColor(.white); Text(subtitle).font(.subheadline).foregroundColor(.white.opacity(0.9)); Label("Gioca", systemImage: "play.fill").font(.caption.bold()).foregroundColor(.white) }
            Spacer()
        }.padding(20).background(LinearGradient(colors: gradient, startPoint: .topLeading, endPoint: .bottomTrailing), in: RoundedRectangle(cornerRadius: 28)).shadow(color: gradient.first?.opacity(0.25) ?? .clear, radius: 16, y: 8)
    }
}

struct TreatRushGame: View {
    @EnvironmentObject private var game: GameStore
    @Environment(\.dismiss) private var dismiss
    @State private var score = 0
    @State private var timeLeft = 20
    @State private var target = CGPoint(x: 150, y: 250)
    @State private var playing = false
    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var body: some View {
        GeometryReader { geo in
            ZStack {
                LinearGradient(colors: [.pawsyCream, .orange.opacity(0.22)], startPoint: .top, endPoint: .bottom).ignoresSafeArea()
                VStack { HStack { Text("⏱ \(timeLeft)").font(.title2.bold()).monospacedDigit(); Spacer(); Text("⭐️ \(score)").font(.title2.bold()).monospacedDigit() }.padding(); Spacer() }
                if playing {
                    Button { score += 1; move(in: geo.size) } label: { Text(["🍪","🥕","🦴","🐟"].randomElement()!).font(.system(size: 62)).shadow(radius: 8) }
                        .buttonStyle(.plain).position(target).transition(.scale)
                } else {
                    VStack(spacing: 18) {
                        Text(timeLeft == 0 ? "Tempo scaduto!" : "Treat Rush").font(.largeTitle.weight(.black))
                        Text(timeLeft == 0 ? "Punti: \(score)" : "Tocca i premietti più velocemente che puoi.").multilineTextAlignment(.center).foregroundColor(.secondary)
                        Button(timeLeft == 0 ? "Rigioca" : "Inizia") { start(in: geo.size) }.buttonStyle(PrimaryButtonStyle()).frame(width: 240)
                        if timeLeft == 0 { Button("Torna ai giochi") { dismiss() }.font(.headline) }
                    }.padding(30).background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 28))
                }
            }
            .onReceive(timer) { _ in
                guard playing else { return }
                if timeLeft > 1 { timeLeft -= 1 } else { timeLeft = 0; playing = false; game.finishMiniGame(score: score) }
            }
        }.navigationBarTitleDisplayMode(.inline)
    }
    private func start(in size: CGSize) { score = 0; timeLeft = 20; playing = true; move(in: size) }
    private func move(in size: CGSize) { withAnimation(.spring(response: 0.25, dampingFraction: 0.65)) { target = CGPoint(x: CGFloat.random(in: 55...max(56, size.width-55)), y: CGFloat.random(in: 130...max(131, size.height-100))) } }
}

struct PawMemoryGame: View {
    @EnvironmentObject private var game: GameStore
    @State private var cards = ["🐶","🐱","🐰","🐹","🐶","🐱","🐰","🐹"].shuffled()
    @State private var flipped: Set<Int> = []
    @State private var matched: Set<Int> = []
    @State private var lock = false
    @State private var finished = false
    var body: some View {
        ZStack {
            PawsyBackground()
            VStack(spacing: 22) {
                Text("Paw Memory").font(.largeTitle.weight(.black))
                Text("Coppie trovate: \(matched.count / 2)/4").foregroundColor(.secondary)
                LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 14) {
                    ForEach(cards.indices, id: \.self) { i in
                        Button { flip(i) } label: {
                            ZStack {
                                RoundedRectangle(cornerRadius: 22).fill(flipped.contains(i) || matched.contains(i) ? Color.white : Color.pawsyPurple)
                                Text(flipped.contains(i) || matched.contains(i) ? cards[i] : "🐾").font(.system(size: 52))
                            }.frame(height: 125).rotation3DEffect(.degrees(flipped.contains(i) || matched.contains(i) ? 0 : 180), axis: (0,1,0)).animation(.spring(), value: flipped)
                        }.buttonStyle(.plain).disabled(lock || matched.contains(i))
                    }
                }.padding(.horizontal, 24)
                if finished { Button("Nuova partita") { cards.shuffle(); flipped=[]; matched=[]; finished=false }.buttonStyle(PrimaryButtonStyle()).padding(.horizontal, 28) }
                Spacer()
            }.padding(.top, 25)
        }
    }
    private func flip(_ index: Int) {
        guard !flipped.contains(index), flipped.count < 2 else { return }
        flipped.insert(index)
        if flipped.count == 2 {
            lock = true
            let pair = Array(flipped)
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.75) {
                if cards[pair[0]] == cards[pair[1]] { matched.formUnion(pair) }
                flipped.removeAll(); lock = false
                if matched.count == cards.count { finished = true; game.finishMiniGame(score: 40) }
            }
        }
    }
}
