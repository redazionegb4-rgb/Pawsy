import SwiftUI

struct ShopView: View {
    @EnvironmentObject private var game: GameStore
    @State private var category: ShopItem.Category = .accessory
    var items: [ShopItem] { GameStore.shopItems.filter { $0.category == category } }
    var body: some View {
        NavigationStack {
            ZStack {
                PawsyBackground()
                ScrollView {
                    VStack(spacing: 16) {
                        HStack { Text("Personalizza il tuo mondo").font(.subheadline).foregroundColor(.secondary); Spacer(); CoinPill(coins: game.coins) }
                        Picker("Categoria", selection: $category) { ForEach(ShopItem.Category.allCases) { Text($0.rawValue).tag($0) } }.pickerStyle(.segmented)
                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 14) {
                            ForEach(items) { item in
                                ShopItemCard(item: item)
                            }
                        }
                    }.padding(18)
                }
            }.navigationTitle("Negozio")
        }
    }
}

struct ShopItemCard: View {
    @EnvironmentObject private var game: GameStore
    let item: ShopItem
    var owned: Bool { game.ownedItems.contains(item.id) }
    var equipped: Bool { game.selectedPet?.selectedAccessory == item.id }
    var body: some View {
        GlassCard {
            VStack(spacing: 10) {
                Text(item.icon).font(.system(size: 52)).frame(height: 64)
                Text(item.name).font(.headline).multilineTextAlignment(.center)
                if item.category == .food { Text("+\(Int(item.effect)) fame").font(.caption).foregroundColor(.secondary) }
                Button {
                    game.buy(item)
                } label: {
                    Text(buttonText).font(.caption.bold()).frame(maxWidth: .infinity).padding(.vertical, 9)
                        .foregroundColor(.white).background(buttonColor, in: Capsule())
                }.buttonStyle(.plain)
            }
        }
    }
    private var buttonText: String {
        if equipped { return "Indossato" }
        if owned { return item.category == .accessory ? "Indossa" : "Posseduto" }
        return "🪙 \(item.price)"
    }
    private var buttonColor: Color { equipped ? .green : .pawsyPurple }
}
