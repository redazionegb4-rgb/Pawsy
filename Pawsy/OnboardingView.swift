import SwiftUI

struct OnboardingView: View {
    @EnvironmentObject private var game: GameStore
    @State private var selectedKind: Pet.Kind = .dog
    @State private var petName = ""

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.97, green: 0.92, blue: 1.0),
                    Color(red: 0.88, green: 0.96, blue: 1.0),
                    Color(red: 1.0, green: 0.94, blue: 0.84)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            VStack(spacing: 18) {
                HStack {
                    Text("PAWSY 3D")
                        .font(.system(size: 22, weight: .black, design: .rounded))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.pawsyPurple, .pawsyPink],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                    Spacer()
                }
                .padding(.horizontal, 24)
                .padding(.top, 10)

                VStack(spacing: 5) {
                    Text("Scegli il tuo nuovo amico")
                        .font(.system(size: 31, weight: .black, design: .rounded))
                        .multilineTextAlignment(.center)
                    Text("Guardalo in 3D prima di adottarlo")
                        .foregroundStyle(.secondary)
                }

                Pet3DView(
                    pet: Pet.starter(kind: selectedKind, name: petName),
                    action: Pet3DAction.idle
                )
                .frame(height: 400)

                HStack(spacing: 9) {
                    ForEach(Pet.Kind.allCases) { kind in
                        Button {
                            selectedKind = kind
                        } label: {
                            VStack(spacing: 5) {
                                Image(systemName: icon(for: kind))
                                    .font(.system(size: 24, weight: .bold))
                                Text(kind.title)
                                    .font(.caption2.weight(.bold))
                                    .lineLimit(1)
                            }
                            .foregroundStyle(selectedKind == kind ? Color.white : Color.primary)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 11)
                            .background(selectedKind == kind ? Color.pawsyPurple : Color.white.opacity(0.58))
                            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 18)

                TextField("Come si chiama?", text: $petName)
                    .textInputAutocapitalization(.words)
                    .font(.headline)
                    .padding(16)
                    .background(.ultraThinMaterial)
                    .clipShape(RoundedRectangle(cornerRadius: 17, style: .continuous))
                    .padding(.horizontal, 24)

                Button {
                    game.adopt(kind: selectedKind, name: petName)
                } label: {
                    Text("Adotta \(petName.isEmpty ? selectedKind.title : petName)")
                        .font(.headline.weight(.bold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .foregroundStyle(.white)
                        .background(
                            LinearGradient(
                                colors: [.pawsyPurple, .pawsyPink],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 19, style: .continuous))
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 12)
            }
        }
    }

    private func icon(for kind: Pet.Kind) -> String {
        switch kind {
        case .dog: return "dog.fill"
        case .cat: return "cat.fill"
        case .rabbit: return "hare.fill"
        case .hamster: return "circle.grid.2x2.fill"
        }
    }
}
