import SwiftUI

struct ProfileView: View {
    @EnvironmentObject private var game: GameStore
    @State private var showReset = false
    var body: some View {
        NavigationStack {
            ZStack {
                PawsyBackground()
                Form {
                    if let pet = game.selectedPet {
                        Section {
                            HStack(spacing: 18) {
                                PetAvatarView(pet: pet, size: 92, animated: false)
                                VStack(alignment: .leading, spacing: 5) {
                                    Text(pet.name).font(.title2.bold())
                                    Text("\(pet.kind.title) • Livello \(pet.level)").foregroundColor(.secondary)
                                    Text("Con te da \(pet.createdAt.formatted(date: .abbreviated, time: .omitted))").font(.caption).foregroundColor(.secondary)
                                }
                            }.padding(.vertical, 6)
                        }
                    }
                    Section("Premio giornaliero") {
                        Button {
                            game.claimDailyReward()
                        } label: {
                            HStack { Label(game.canClaimDailyReward ? "Ritira 150 monete" : "Già ritirato oggi", systemImage: "gift.fill"); Spacer(); Text("🎁") }
                        }.disabled(!game.canClaimDailyReward)
                    }
                    Section("Aspetto") {
                        Toggle(isOn: $game.useDarkMode) { Label("Modalità scura", systemImage: "moon.fill") }
                    }
                    Section("Informazioni") {
                        LabeledContent("Versione", value: "1.0")
                        LabeledContent("Animali adottati", value: "\(game.pets.count)")
                        LabeledContent("Monete", value: "\(game.coins)")
                    }
                    Section {
                        Button("Azzera tutti i progressi", role: .destructive) { showReset = true }
                    }
                }
                .scrollContentBackground(.hidden)
            }
            .navigationTitle("Profilo")
            .alert("Azzera Pawsy?", isPresented: $showReset) {
                Button("Annulla", role: .cancel) {}
                Button("Azzera", role: .destructive) { game.reset() }
            } message: { Text("Animali, monete e acquisti verranno eliminati dal dispositivo.") }
        }
    }
}
