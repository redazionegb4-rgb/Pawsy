import SwiftUI

struct OnboardingView: View {
    @EnvironmentObject private var game: GameStore
    @State private var page = 0
    @State private var selectedKind: Pet.Kind = .dog
    @State private var name = ""
    @State private var pulse = false

    var body: some View {
        ZStack {
            PawsyBackground()
            VStack(spacing: 22) {
                HStack { Text("PAWSY").font(.title2.weight(.black)).foregroundStyle(LinearGradient(colors: [.pawsyPurple, .pawsyPink], startPoint: .leading, endPoint: .trailing)); Spacer() }
                    .padding(.horizontal, 24).padding(.top, 12)
                Spacer()
                if page == 0 { welcome } else { adoption }
                Spacer()
            }
        }
    }

    private var welcome: some View {
        VStack(spacing: 24) {
            ZStack {
                Circle().fill(Color.pawsyPurple.opacity(0.12)).frame(width: 270, height: 270).scaleEffect(pulse ? 1.05 : 0.95)
                PetAvatarView(pet: .starter(kind: .dog, name: "Pawsy"), size: 245).rotationEffect(.degrees(pulse ? 8 : -8))
            }.onAppear { withAnimation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true)) { pulse = true } }
            VStack(spacing: 10) {
                Text("Il tuo nuovo migliore amico").font(.largeTitle.weight(.black)).multilineTextAlignment(.center)
                Text("Scegli il tuo cucciolo, dagli un nome e prenditi cura di lui ogni giorno.").foregroundColor(.secondary).multilineTextAlignment(.center)
            }.padding(.horizontal, 28)
            Button("Inizia l’avventura") { withAnimation(.spring()) { page = 1 } }.buttonStyle(PrimaryButtonStyle()).padding(.horizontal, 28)
        }
    }

    private var adoption: some View {
        VStack(spacing: 20) {
            Text("Scegli il tuo nuovo amico").font(.largeTitle.weight(.black)).multilineTextAlignment(.center)
            Text("Potrai adottarne altri quando vuoi.").foregroundColor(.secondary)
            PetAvatarView(pet: .starter(kind: selectedKind, name: name), size: 220)
            HStack(spacing: 12) {
                ForEach(Pet.Kind.allCases) { kind in
                    Button { withAnimation(.spring()) { selectedKind = kind } } label: {
                        VStack(spacing: 5) { Text(kind.emoji).font(.system(size: 34)); Text(kind.title).font(.caption.bold()) }
                            .frame(maxWidth: .infinity).padding(.vertical, 10)
                            .background(selectedKind == kind ? Color.pawsyPurple.opacity(0.18) : Color.white.opacity(0.45), in: RoundedRectangle(cornerRadius: 16))
                            .overlay(RoundedRectangle(cornerRadius: 16).stroke(selectedKind == kind ? Color.pawsyPurple : Color.clear, lineWidth: 2))
                    }.buttonStyle(.plain)
                }
            }.padding(.horizontal, 18)
            TextField("Come si chiama?", text: $name)
                .textInputAutocapitalization(.words).padding(16).background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16)).padding(.horizontal, 28)
            Button("Adotta \(name.isEmpty ? selectedKind.title : name)") { game.adopt(kind: selectedKind, name: name) }
                .buttonStyle(PrimaryButtonStyle()).padding(.horizontal, 28)
        }
    }
}
