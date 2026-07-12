import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var game: GameStore
    @State private var showFeed = false
    @State private var heartBurst = false

    var body: some View {
        NavigationStack {
            ZStack {
                PawsyBackground()
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 18) {
                        header
                        if let pet = game.selectedPet {
                            petCard(pet)
                            needsGrid(pet)
                            actions
                            missions
                        }
                    }.padding(18).padding(.bottom, 20)
                }
            }
            .sheet(isPresented: $showFeed) { FoodSheet() }
        }
    }

    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: 3) {
                Text("Ciao! 👋").font(.title2.bold())
                Text("Il tuo Pawsy ti aspettava").font(.subheadline).foregroundColor(.secondary)
            }
            Spacer(); CoinPill(coins: game.coins)
        }
    }

    private func petCard(_ pet: Pet) -> some View {
        GlassCard {
            VStack(spacing: 8) {
                HStack {
                    VStack(alignment: .leading, spacing: 3) {
                        Text(pet.name).font(.title.bold())
                        Text("Livello \(pet.level) • \(pet.personality.rawValue)").font(.subheadline).foregroundColor(.secondary)
                    }
                    Spacer()
                    Text("XP \(pet.xp)/\(pet.level * 100)").font(.caption.bold()).foregroundColor(.pawsyPurple)
                }
                PetAvatarView(pet: pet, size: 245)
                    .onTapGesture {
                        heartBurst = true; game.cuddle()
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.7) { heartBurst = false }
                    }
                    .overlay(alignment: .topTrailing) {
                        if heartBurst { Text("💛").font(.system(size: 44)).transition(.scale.combined(with: .opacity)).offset(x: -20, y: 35) }
                    }
                ProgressView(value: Double(pet.xp), total: Double(pet.level * 100)).tint(.pawsyPurple)
                Text("Tocca \(pet.name) per coccolarlo").font(.caption).foregroundColor(.secondary)
            }
        }
    }

    private func needsGrid(_ pet: Pet) -> some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
            NeedCard(title: "Fame", icon: "fork.knife", value: pet.hunger, tint: .orange)
            NeedCard(title: "Felicità", icon: "heart.fill", value: pet.happiness, tint: .pink)
            NeedCard(title: "Pulizia", icon: "sparkles", value: pet.cleanliness, tint: .blue)
            NeedCard(title: "Energia", icon: "moon.stars.fill", value: pet.energy, tint: .purple)
        }
    }

    private var actions: some View {
        HStack(spacing: 10) {
            ActionButton(title: "Mangia", icon: "fork.knife", color: .orange) { showFeed = true }
            ActionButton(title: "Lava", icon: "drop.fill", color: .blue) { game.wash() }
            ActionButton(title: "Dormi", icon: "moon.fill", color: .purple) { game.sleep() }
        }
    }

    private var missions: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Missioni di oggi").font(.title3.bold())
            ForEach(game.missions) { mission in
                GlassCard {
                    HStack(spacing: 12) {
                        Image(systemName: mission.icon).font(.title3).foregroundColor(.pawsyPurple).frame(width: 38, height: 38).background(Color.pawsyPurple.opacity(0.12), in: Circle())
                        VStack(alignment: .leading, spacing: 5) {
                            Text(mission.title).font(.subheadline.bold())
                            ProgressView(value: Double(mission.progress), total: Double(mission.target)).tint(.pawsyPurple)
                            Text("\(mission.progress)/\(mission.target) • +\(mission.reward) monete").font(.caption).foregroundColor(.secondary)
                        }
                        Spacer()
                        if mission.isClaimed { Image(systemName: "checkmark.circle.fill").foregroundColor(.green) }
                        else if mission.progress >= mission.target { Button("Ritira") { game.claimMission(mission) }.font(.caption.bold()).buttonStyle(.borderedProminent).tint(.pawsyPurple) }
                    }
                }
            }
        }
    }
}

struct NeedCard: View {
    let title: String; let icon: String; let value: Double; let tint: Color
    var body: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 9) {
                HStack { Image(systemName: icon).foregroundColor(tint); Spacer(); Text("\(Int(value))%").font(.caption.bold()).monospacedDigit() }
                Text(title).font(.subheadline.bold())
                ProgressView(value: value, total: 100).tint(tint)
            }
        }
    }
}

struct ActionButton: View {
    let title: String; let icon: String; let color: Color; let action: () -> Void
    var body: some View {
        Button(action: action) {
            VStack(spacing: 7) { Image(systemName: icon).font(.title2); Text(title).font(.caption.bold()) }
                .foregroundColor(color).frame(maxWidth: .infinity).padding(.vertical, 14)
                .background(color.opacity(0.12), in: RoundedRectangle(cornerRadius: 18))
        }.buttonStyle(.plain)
    }
}

struct FoodSheet: View {
    @EnvironmentObject private var game: GameStore
    @Environment(\.dismiss) private var dismiss
    var foods: [ShopItem] { GameStore.shopItems.filter { $0.category == .food } }
    var body: some View {
        NavigationStack {
            List(foods) { item in
                Button {
                    game.feed(item: item); dismiss()
                } label: {
                    HStack(spacing: 14) {
                        Text(item.icon).font(.system(size: 36))
                        VStack(alignment: .leading) { Text(item.name).font(.headline); Text("+\(Int(item.effect)) fame").font(.caption).foregroundColor(.secondary) }
                        Spacer(); Text("🪙 \(item.price)").font(.subheadline.bold())
                    }.padding(.vertical, 5)
                }.buttonStyle(.plain)
            }
            .navigationTitle("Cosa mangiamo?")
            .toolbar { ToolbarItem(placement: .navigationBarTrailing) { Button("Chiudi") { dismiss() } } }
        }
    }
}
