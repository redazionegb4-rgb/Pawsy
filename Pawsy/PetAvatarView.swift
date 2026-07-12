import SwiftUI

struct PetAvatarView: View {
    let pet: Pet
    var size: CGFloat = 220
    var animated = true
    @State private var bob = false
    @State private var blink = false

    private var baseColor: Color {
        switch pet.kind {
        case .dog: return Color(red: 0.86, green: 0.58, blue: 0.27)
        case .cat: return Color(red: 0.55, green: 0.48, blue: 0.75)
        case .rabbit: return Color(red: 0.93, green: 0.76, blue: 0.80)
        case .hamster: return Color(red: 0.94, green: 0.72, blue: 0.34)
        }
    }

    var body: some View {
        ZStack {
            Circle().fill(Color.white.opacity(0.35)).frame(width: size, height: size)
            Circle().fill(baseColor.opacity(0.20)).frame(width: size * 0.88, height: size * 0.88)
                .blur(radius: 2)

            if pet.kind == .rabbit {
                ear(x: -0.20, rotation: -8)
                ear(x: 0.20, rotation: 8)
            } else if pet.kind == .cat {
                catEar(x: -0.25, rotation: -15)
                catEar(x: 0.25, rotation: 15)
            } else if pet.kind == .dog {
                dogEar(x: -0.29, rotation: 15)
                dogEar(x: 0.29, rotation: -15)
            } else {
                hamsterEar(x: -0.28)
                hamsterEar(x: 0.28)
            }

            Circle().fill(baseColor).frame(width: size * 0.62, height: size * 0.58)
                .overlay(face)
                .shadow(color: baseColor.opacity(0.28), radius: 12, y: 8)

            accessory
                .offset(y: -size * 0.28)
        }
        .frame(width: size, height: size)
        .offset(y: bob ? -5 : 5)
        .rotationEffect(.degrees(bob ? 1.4 : -1.4))
        .onAppear {
            guard animated else { return }
            withAnimation(.easeInOut(duration: 1.7).repeatForever(autoreverses: true)) { bob = true }
            blinkLoop()
        }
    }

    private var face: some View {
        VStack(spacing: size * 0.035) {
            HStack(spacing: size * 0.15) {
                eye
                eye
            }
            ZStack {
                Circle().fill(Color.black.opacity(0.78)).frame(width: size * 0.055, height: size * 0.045)
                Capsule().stroke(Color.black.opacity(0.65), lineWidth: 2).frame(width: size * 0.15, height: size * 0.07).offset(y: size * 0.045)
            }
        }
        .offset(y: size * 0.03)
    }

    private var eye: some View {
        Capsule().fill(Color.black.opacity(0.82)).frame(width: size * 0.055, height: blink ? 2 : size * 0.075)
            .animation(.easeOut(duration: 0.12), value: blink)
    }

    private func blinkLoop() {
        Task {
            while animated {
                try? await Task.sleep(nanoseconds: UInt64(Double.random(in: 2.2...4.2) * 1_000_000_000))
                blink = true
                try? await Task.sleep(nanoseconds: 140_000_000)
                blink = false
            }
        }
    }

    private func ear(x: CGFloat, rotation: Double) -> some View {
        Capsule().fill(baseColor).frame(width: size * 0.20, height: size * 0.48)
            .overlay(Capsule().fill(Color.pink.opacity(0.45)).padding(size * 0.055))
            .offset(x: size * x, y: -size * 0.28).rotationEffect(.degrees(rotation))
    }
    private func catEar(x: CGFloat, rotation: Double) -> some View {
        Triangle().fill(baseColor).frame(width: size * 0.28, height: size * 0.28)
            .offset(x: size * x, y: -size * 0.19).rotationEffect(.degrees(rotation))
    }
    private func dogEar(x: CGFloat, rotation: Double) -> some View {
        Capsule().fill(baseColor.opacity(0.95)).frame(width: size * 0.22, height: size * 0.36)
            .offset(x: size * x, y: -size * 0.10).rotationEffect(.degrees(rotation))
    }
    private func hamsterEar(x: CGFloat) -> some View {
        Circle().fill(baseColor).frame(width: size * 0.23, height: size * 0.23)
            .overlay(Circle().fill(Color.pink.opacity(0.35)).padding(size * 0.035))
            .offset(x: size * x, y: -size * 0.16)
    }

    @ViewBuilder private var accessory: some View {
        switch pet.selectedAccessory {
        case "acc_bow": Text("🎀").font(.system(size: size * 0.20))
        case "acc_crown": Text("👑").font(.system(size: size * 0.22))
        case "acc_glasses": Text("🕶️").font(.system(size: size * 0.20)).offset(y: size * 0.31)
        default: EmptyView()
        }
    }
}

struct Triangle: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path(); path.move(to: CGPoint(x: rect.midX, y: rect.minY)); path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY)); path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY)); path.closeSubpath(); return path
    }
}
