import SwiftUI

enum PetAction { case idle, eating, washing, playing, sleeping, cuddling }

struct HomeView: View {
    @EnvironmentObject private var game: GameStore
    @State private var action: PetAction = .idle
    @State private var bubbles = false
    @State private var toyX: CGFloat = -100

    var body: some View {
        ZStack {
            roomBackground
            VStack(spacing: 8) {
                topBar
                Spacer()
                if let pet = game.selectedPet {
                    ZStack {
                        roomObjects
                        PetAvatarView(pet: pet, size: 285, action: action)
                            .offset(y: action == .sleeping ? 45 : 5)
                            .onTapGesture { perform(.cuddling) }
                        effects
                    }.frame(maxWidth: .infinity, maxHeight: .infinity)
                    Text(message(for: action, pet: pet)).font(.headline).padding(.vertical,8).padding(.horizontal,18)
                        .background(.ultraThinMaterial, in: Capsule())
                    needs(pet)
                    actionBar
                }
            }.padding(.top,8).padding(.horizontal,14).padding(.bottom,8)
        }.ignoresSafeArea(edges:.bottom)
    }

    private var roomBackground: some View {
        ZStack {
            LinearGradient(colors:[Color(red:0.99,green:0.91,blue:0.80),Color(red:0.93,green:0.86,blue:0.99)],startPoint:.top,endPoint:.bottom)
            VStack(spacing:0) {
                Color.white.opacity(0.18)
                LinearGradient(colors:[Color(red:0.82,green:0.62,blue:0.42),Color(red:0.69,green:0.47,blue:0.30)],startPoint:.top,endPoint:.bottom).frame(height:145)
            }
            VStack { HStack { Spacer(); RoundedRectangle(cornerRadius:22).fill(Color.cyan.opacity(0.25)).frame(width:120,height:145)
                .overlay(Image(systemName:"cloud.sun.fill").font(.system(size:48)).foregroundStyle(.white,.yellow)).overlay(RoundedRectangle(cornerRadius:22).stroke(.white,lineWidth:8)); Spacer() }; Spacer() }.padding(.top,95)
        }
    }
    private var topBar: some View {
        HStack {
            VStack(alignment:.leading){ Text("La casa di \(game.selectedPet?.name ?? "Pawsy")").font(.title2.weight(.black)); Text("Il tuo amico ti aspettava!").font(.caption).foregroundColor(.secondary)}
            Spacer(); CoinPill(coins:game.coins)
        }.padding(12).background(.ultraThinMaterial,in:RoundedRectangle(cornerRadius:22))
    }
    private var roomObjects: some View {
        ZStack {
            Ellipse().fill(Color.white.opacity(0.45)).frame(width:320,height:95).offset(y:125)
            HStack { VStack{Text("🪴").font(.system(size:70)); Spacer()}; Spacer(); VStack{Text("🧸").font(.system(size:58)); Spacer()} }.padding(.top,80)
            if action == .sleeping { RoundedRectangle(cornerRadius:45).fill(Color.purple.opacity(0.22)).frame(width:300,height:105).offset(y:105) }
        }
    }
    @ViewBuilder private var effects: some View {
        if action == .eating { Text("🥣").font(.system(size:72)).offset(y:125); Text("Gnam! Gnam!").font(.title3.bold()).offset(y:-145) }
        if action == .washing {
            ForEach(0..<12,id:\.self){ i in Circle().fill(.white.opacity(0.85)).frame(width:CGFloat(14+i%4*5)).offset(x:CGFloat((i*47)%220-110),y:CGFloat((i*71)%260-130)) }
            Text("🧼").font(.system(size:58)).offset(x:105,y:70)
        }
        if action == .playing { Text("🎾").font(.system(size:62)).offset(x:toyX,y:110) }
        if action == .sleeping { Text("Zzz").font(.system(size:38,weight:.black)).foregroundColor(.purple).offset(x:100,y:-90) }
        if action == .cuddling { ForEach(0..<6,id:\.self){ i in Text("💛").font(.system(size:28)).offset(x:CGFloat(i*38-95),y:CGFloat(-100-i%2*45)) } }
    }
    private func needs(_ pet:Pet)->some View {
        HStack(spacing:7){
            mini("fork.knife",pet.hunger,.orange); mini("heart.fill",pet.happiness,.pink); mini("sparkles",pet.cleanliness,.blue); mini("moon.fill",pet.energy,.purple)
        }
    }
    private func mini(_ icon:String,_ value:Double,_ color:Color)->some View {
        VStack(spacing:4){Image(systemName:icon).foregroundColor(color); ProgressView(value:value,total:100).tint(color);Text("\(Int(value))%").font(.caption2.bold())}
            .padding(8).frame(maxWidth:.infinity).background(.ultraThinMaterial,in:RoundedRectangle(cornerRadius:14))
    }
    private var actionBar: some View {
        HStack(spacing:8){
            button("Mangia","fork.knife",.orange){perform(.eating)}
            button("Lava","drop.fill",.blue){perform(.washing)}
            button("Gioca","balloon.fill",.green){perform(.playing)}
            button("Dormi","moon.fill",.purple){perform(.sleeping)}
        }
    }
    private func button(_ title:String,_ icon:String,_ color:Color,_ tap:@escaping()->Void)->some View {
        Button(action:tap){VStack(spacing:5){Image(systemName:icon).font(.title2);Text(title).font(.caption.bold())}.foregroundColor(color).frame(maxWidth:.infinity).padding(.vertical,11).background(.ultraThinMaterial,in:RoundedRectangle(cornerRadius:17))}
    }
    private func perform(_ newAction:PetAction){
        withAnimation(.spring(response:0.45,dampingFraction:0.65)){action=newAction;if newAction == .playing {toyX = 100}}
        if newAction == .eating { game.feed(item: GameStore.shopItems[0]) }
        if newAction == .washing { game.wash() }
        if newAction == .sleeping { game.sleep() }
        if newAction == .cuddling { game.cuddle() }
        if newAction == .playing { game.finishMiniGame(score:5) }
        DispatchQueue.main.asyncAfter(deadline:.now()+2.8){withAnimation{action = .idle; toyX = -100}}
    }
    private func message(for a:PetAction,pet:Pet)->String {
        switch a {case .idle:return "Tocca \(pet.name) per fargli una coccola";case .eating:return "\(pet.name) sta mangiando!";case .washing:return "Strofina le bolle: che profumo!";case .playing:return "\(pet.name) rincorre la pallina!";case .sleeping:return "Buonanotte \(pet.name)…";case .cuddling:return "\(pet.name) adora le tue coccole!"}
    }
}
