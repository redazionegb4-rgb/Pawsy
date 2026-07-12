import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var game: GameStore
    @State private var action: Pet3DAction = Pet3DAction.idle
    @State private var actionMessage = "Tocca il tuo Pawsy per coccolarlo"
    @State private var resetTask: Task<Void, Never>?

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient(
                    colors: [
                        Color(red: 0.98, green: 0.90, blue: 0.83),
                        Color(red: 0.92, green: 0.90, blue: 1.0)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()

                VStack(spacing: 10) {
                    header

                    if let pet = game.selectedPet {
                        Pet3DView(pet: pet, action: action)
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                            .contentShape(Rectangle())
                            .onTapGesture {
                                perform(Pet3DAction.cuddling, message: "\(pet.name) adora le coccole!")
                                game.cuddle()
                            }

                        Text(actionMessage)
                            .font(.headline.weight(.bold))
                            .padding(.horizontal, 18)
                            .padding(.vertical, 10)
                            .background(.ultraThinMaterial)
                            .clipShape(Capsule())

                        needs(pet)
                        actionBar
                    }
                }
                .padding(.horizontal, 14)
                .padding(.top, 8)
                .padding(.bottom, 8)
            }
        }
    }

    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(game.selectedPet?.name ?? "Pawsy")
                    .font(.system(size: 28, weight: .black, design: .rounded))
                Text("Il tuo amico virtuale 3D")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
            }
            Spacer()
            CoinPill(coins: game.coins)
        }
        .padding(13)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
    }

    private func needs(_ pet: Pet) -> some View {
        HStack(spacing: 7) {
            miniNeed("fork.knife", pet.hunger, .orange)
            miniNeed("heart.fill", pet.happiness, .pink)
            miniNeed("sparkles", pet.cleanliness, .blue)
            miniNeed("moon.fill", pet.energy, .purple)
        }
    }

    private func miniNeed(_ icon: String, _ value: Double, _ color: Color) -> some View {
        VStack(spacing: 5) {
            Image(systemName: icon).foregroundStyle(color)
            ProgressView(value: value, total: 100).tint(color)
            Text("\(Int(value))%").font(.caption2.weight(.bold))
        }
        .padding(8)
        .frame(maxWidth: .infinity)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    private var actionBar: some View {
        HStack(spacing: 8) {
            actionButton("Mangia", "fork.knife", .orange) {
                perform(Pet3DAction.eating, message: "Sta mangiando: il cibo diminuisce davvero")
                game.feed(item: GameStore.shopItems[0])
            }
            actionButton("Doccia", "shower.fill", .blue) {
                perform(Pet3DAction.showering, message: "Doccia in corso: acqua animata")
                game.wash()
            }
            actionButton("Gioca", "tennisball.fill", .green) {
                perform(Pet3DAction.playing, message: "Sta rincorrendo la pallina")
                game.finishMiniGame(score: 5)
            }
            actionButton("Dormi", "moon.fill", .purple) {
                perform(Pet3DAction.sleeping, message: "Si è addormentato nella cuccia")
                game.sleep()
            }
        }
    }

    private func actionButton(
        _ title: String,
        _ icon: String,
        _ color: Color,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            VStack(spacing: 6) {
                Image(systemName: icon).font(.title2.weight(.bold))
                Text(title).font(.caption.weight(.bold))
            }
            .foregroundStyle(color)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 11)
            .background(color.opacity(0.12))
            .clipShape(RoundedRectangle(cornerRadius: 17, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    private func perform(_ newAction: Pet3DAction, message: String) {
        resetTask?.cancel()
        action = Pet3DAction.idle
        actionMessage = message

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.08) {
            action = newAction
        }

        resetTask = Task {
            try? await Task.sleep(nanoseconds: 4_600_000_000)
            guard !Task.isCancelled else { return }
            await MainActor.run {
                action = Pet3DAction.idle
                actionMessage = "Tocca il tuo Pawsy per coccolarlo"
            }
        }
    }
}
