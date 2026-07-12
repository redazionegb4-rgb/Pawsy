import SwiftUI

enum PetAction {
    case idle, eating, washing, playing, sleeping, cuddling
}

struct PetAvatarView: View {
    let pet: Pet
    var size: CGFloat = 220
    var animated = true
    var action: PetAction = .idle
    @State private var bounce=false
    @State private var blink=false
    private var fur:Color { switch pet.kind {case .dog:return Color(red:0.78,green:0.48,blue:0.22);case .cat:return Color(red:0.52,green:0.50,blue:0.68);case .rabbit:return Color(red:0.94,green:0.80,blue:0.83);case .hamster:return Color(red:0.88,green:0.64,blue:0.28)}}
    var body:some View {
        ZStack {
            if pet.kind == .dog { Capsule().fill(fur.opacity(0.8)).frame(width:size*0.18,height:size*0.42).rotationEffect(.degrees(-38)).offset(x:size*0.35,y:size*0.18) }
            if pet.kind == .cat { Capsule().fill(fur).frame(width:size*0.12,height:size*0.48).rotationEffect(.degrees(30)).offset(x:size*0.38,y:size*0.10) }
            bodyShape
            legs
            head
            accessory
        }.frame(width:size,height:size)
        .scaleEffect(action == .eating ? 0.98 : 1)
        .rotationEffect(.degrees(action == .playing ? (bounce ? 5:-5):0))
        .offset(y: bounce ? -7:4)
        .onAppear{ if animated {withAnimation(.easeInOut(duration:0.75).repeatForever(autoreverses:true)){bounce=true}; blinkLoop()}}
    }
    private var bodyShape:some View { Ellipse().fill(fur).frame(width:size*0.58,height:size*0.56).offset(y:size*0.18).shadow(color:.black.opacity(0.14),radius:8,y:8) }
    private var legs:some View { HStack(spacing:size*0.20){Capsule().fill(fur).frame(width:size*0.16,height:size*0.28);Capsule().fill(fur).frame(width:size*0.16,height:size*0.28)}.offset(y:size*0.37) }
    private var head:some View {
        ZStack {
            ears
            Circle().fill(fur).frame(width:size*0.62,height:size*0.60)
            if pet.kind == .hamster { HStack(spacing:size*0.28){Circle().fill(Color.white.opacity(0.55)).frame(width:size * 0.16);Circle().fill(Color.white.opacity(0.55)).frame(width:size * 0.16)}.offset(y:size * 0.08)}
            VStack(spacing:size * 0.035){
                HStack(spacing:size * 0.18){eye;eye}
                Circle().fill(Color.black.opacity(0.8)).frame(width:size * 0.055,height:size * 0.045)
                if action == .eating { Text("〰").font(.system(size:size * 0.11,weight:.bold)) }
                else if action == .sleeping { Text("﹏").font(.system(size:size * 0.10,weight:.bold)) }
                else { Capsule().stroke(Color.black.opacity(0.65),lineWidth:2).frame(width:size * 0.15,height:size * 0.07) }
            }.offset(y:size * 0.035)
        }.offset(y:-size * 0.09)
    }
    @ViewBuilder private var ears:some View {
        if pet.kind == .rabbit { HStack(spacing:size * 0.18){ear;ear}.offset(y:-size * 0.27) }
        else if pet.kind == .cat { HStack(spacing:size * 0.19){Triangle().fill(fur).frame(width:size * 0.25,height:size * 0.27);Triangle().fill(fur).frame(width:size * 0.25,height:size * 0.27)}.offset(y:-size * 0.20)}
        else if pet.kind == .dog { HStack(spacing:size * 0.37){Capsule().fill(fur.opacity(0.85)).frame(width:size * 0.20,height:size * 0.38).rotationEffect(.degrees(20));Capsule().fill(fur.opacity(0.85)).frame(width:size * 0.20,height:size * 0.38).rotationEffect(.degrees(-20))}.offset(y:-size * 0.04)}
        else { HStack(spacing:size * 0.30){Circle().fill(fur).frame(width:size * 0.22);Circle().fill(fur).frame(width:size * 0.22)}.offset(y:-size * 0.17)}
    }
    private var ear:some View { Capsule().fill(fur).frame(width:size * 0.17,height:size * 0.48).overlay(Capsule().fill(.pink.opacity(0.35)).padding(size * 0.045)) }
    private var eye:some View { Capsule().fill(.black.opacity(0.82)).frame(width:size * 0.06,height:(blink || action == .sleeping) ? CGFloat(3) : size * 0.08) }
    @ViewBuilder private var accessory:some View { switch pet.selectedAccessory {case "acc_bow":Text("🎀").font(.system(size:size * 0.18)).offset(x:size * 0.24,y:-size * 0.30);case "acc_crown":Text("👑").font(.system(size:size * 0.22)).offset(y:-size * 0.39);case "acc_glasses":Text("🕶️").font(.system(size:size * 0.19)).offset(y:-size * 0.10);default:EmptyView()} }
    private func blinkLoop(){Task{while animated{try? await Task.sleep(nanoseconds:2_500_000_000);blink=true;try? await Task.sleep(nanoseconds:150_000_000);blink=false}}}
}
struct Triangle:Shape{func path(in r:CGRect)->Path{var p=Path();p.move(to:CGPoint(x:r.midX,y:r.minY));p.addLine(to:CGPoint(x:r.maxX,y:r.maxY));p.addLine(to:CGPoint(x:r.minX,y:r.maxY));p.closeSubpath();return p}}
