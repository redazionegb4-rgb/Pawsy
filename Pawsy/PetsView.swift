import SwiftUI

struct PetsView: View {
    @EnvironmentObject private var game: GameStore
    @State private var showAdopt = false
    var body: some View {
        NavigationStack {
            ZStack {
                PawsyBackground()
                ScrollView {
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 15) {
                        ForEach(game.pets) { pet in
                            Button { game.select(pet) } label: {
                                GlassCard {
                                    VStack(spacing: 8) {
                                        PetAvatarView(pet: pet, size: 125)
                                        Text(pet.name).font(.headline)
                                        Text("Livello \(pet.level)").font(.caption).foregroundColor(.secondary)
                                        if game.selectedPet?.id == pet.id { Label("Attivo", systemImage: "checkmark.circle.fill").font(.caption.bold()).foregroundColor(.pawsyPurple) }
                                    }
                                }
                            }.buttonStyle(.plain)
                        }
                        Button { showAdopt = true } label: {
                            GlassCard {
                                VStack(spacing: 12) {
                                    Image(systemName: "plus.circle.fill").font(.system(size: 48)).foregroundColor(.pawsyPurple)
                                    Text("Adotta un altro").font(.headline)
                                    Text("Scegli tra tutti gli animali").font(.caption).foregroundColor(.secondary).multilineTextAlignment(.center)
                                }.frame(minHeight: 190)
                            }
                        }.buttonStyle(.plain)
                    }.padding(18)
                }
            }
            .navigationTitle("I miei Pawsy")
            .sheet(isPresented: $showAdopt) { AdoptAnotherView() }
        }
    }
}

struct AdoptAnotherView: View {
    @EnvironmentObject private var game: GameStore
    @Environment(\.dismiss) private var dismiss
    @State private var kind: Pet.Kind = .cat
    @State private var name = ""
    var body: some View {
        NavigationStack {
            ZStack {
                PawsyBackground()
                VStack(spacing: 20) {
                    PetAvatarView(pet: .starter(kind: kind, name: name), size: 220)
                    Picker("Animale", selection: $kind) { ForEach(Pet.Kind.allCases) { Text("\($0.emoji) \($0.title)").tag($0) } }.pickerStyle(.segmented).padding(.horizontal)
                    TextField("Nome", text: $name).padding(16).background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16)).padding(.horizontal)
                    Button("Adotta") { game.adopt(kind: kind, name: name); dismiss() }.buttonStyle(PrimaryButtonStyle()).padding(.horizontal)
                    Spacer()
                }.padding(.top, 24)
            }.navigationTitle("Nuovo Pawsy").toolbar { ToolbarItem(placement: .navigationBarTrailing) { Button("Chiudi") { dismiss() } } }
        }
    }
}
