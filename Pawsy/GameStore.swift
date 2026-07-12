import Foundation
import SwiftUI

@MainActor
final class GameStore: ObservableObject {
    @Published var pets: [Pet] = [] { didSet { save() } }
    @Published var selectedPetID: UUID? { didSet { save() } }
    @Published var coins: Int = 450 { didSet { save() } }
    @Published var ownedItems: Set<String> = [] { didSet { save() } }
    @Published var missions: [DailyMission] = GameStore.defaultMissions { didSet { save() } }
    @Published var lastDailyReward: Date? { didSet { save() } }
    @Published var useDarkMode: Bool = false { didSet { save() } }
    @Published var toast: String?

    private let saveKey = "pawsy.save.3d.v1"
    private var isLoading = true

    static let shopItems: [ShopItem] = [
        .init(id: "food_kibble", name: "Croccantini", icon: "🥣", category: .food, price: 20, effect: 18),
        .init(id: "food_cookie", name: "Biscottino", icon: "🍪", category: .food, price: 35, effect: 28),
        .init(id: "food_carrot", name: "Carotina", icon: "🥕", category: .food, price: 30, effect: 24),
        .init(id: "acc_bow", name: "Fiocchetto", icon: "🎀", category: .accessory, price: 180, effect: 0),
        .init(id: "acc_crown", name: "Coroncina", icon: "👑", category: .accessory, price: 320, effect: 0),
        .init(id: "acc_glasses", name: "Occhiali", icon: "🕶️", category: .accessory, price: 260, effect: 0),
        .init(id: "furn_bed", name: "Cuccia soffice", icon: "🛏️", category: .furniture, price: 420, effect: 0),
        .init(id: "furn_lamp", name: "Lampada luna", icon: "🌙", category: .furniture, price: 290, effect: 0)
    ]

    static let defaultMissions: [DailyMission] = [
        .init(id: "feed", title: "Dagli da mangiare 2 volte", icon: "fork.knife", target: 2, progress: 0, reward: 60, isClaimed: false),
        .init(id: "play", title: "Gioca una partita", icon: "gamecontroller.fill", target: 1, progress: 0, reward: 90, isClaimed: false),
        .init(id: "care", title: "Prenditi cura del tuo Pawsy", icon: "heart.fill", target: 3, progress: 0, reward: 75, isClaimed: false)
    ]

    init() {
        load()
        isLoading = false
    }

    var selectedPet: Pet? {
        guard let id = selectedPetID else { return pets.first }
        return pets.first(where: { $0.id == id }) ?? pets.first
    }

    var canClaimDailyReward: Bool {
        guard let last = lastDailyReward else { return true }
        return !Calendar.current.isDateInToday(last)
    }

    func adopt(kind: Pet.Kind, name: String) {
        let pet = Pet.starter(kind: kind, name: name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? kind.title : name)
        pets.append(pet)
        selectedPetID = pet.id
        coins += 100
        showToast("Benvenuto, \(pet.name)! +100 monete")
    }

    func select(_ pet: Pet) { selectedPetID = pet.id }

    func feed(item: ShopItem) {
        guard coins >= item.price else { showToast("Monete insufficienti"); return }
        coins -= item.price
        updateSelected { pet in
            pet.hunger = min(100, pet.hunger + item.effect)
            pet.happiness = min(100, pet.happiness + 4)
            addXP(to: &pet, amount: 8)
        }
        progressMission("feed")
        progressMission("care")
        showToast("Gnam! \(item.name)")
    }

    func wash() {
        updateSelected { pet in
            pet.cleanliness = 100
            pet.happiness = min(100, pet.happiness + 7)
            addXP(to: &pet, amount: 12)
        }
        progressMission("care")
        showToast("Pulitissimo! ✨")
    }

    func cuddle() {
        updateSelected { pet in
            pet.happiness = min(100, pet.happiness + 10)
            addXP(to: &pet, amount: 5)
        }
        progressMission("care")
        showToast("Che coccole! 💛")
    }

    func sleep() {
        updateSelected { pet in
            pet.energy = 100
            pet.hunger = max(0, pet.hunger - 5)
            addXP(to: &pet, amount: 10)
        }
        progressMission("care")
        showToast("Riposo completato 🌙")
    }

    func finishMiniGame(score: Int) {
        let reward = max(10, min(180, score * 3))
        coins += reward
        updateSelected { pet in
            pet.happiness = min(100, pet.happiness + 14)
            pet.energy = max(0, pet.energy - 8)
            addXP(to: &pet, amount: max(5, score / 2))
        }
        progressMission("play")
        showToast("Hai vinto \(reward) monete!")
    }

    func buy(_ item: ShopItem) {
        guard item.category != .food else { feed(item: item); return }
        guard !ownedItems.contains(item.id) else {
            if item.category == .accessory { equip(item) }
            return
        }
        guard coins >= item.price else { showToast("Monete insufficienti"); return }
        coins -= item.price
        ownedItems.insert(item.id)
        if item.category == .accessory { equip(item) }
        showToast("Acquistato: \(item.name)")
    }

    func equip(_ item: ShopItem) {
        guard ownedItems.contains(item.id) else { return }
        updateSelected { $0.selectedAccessory = item.id }
        showToast("\(item.name) indossato")
    }

    func claimDailyReward() {
        guard canClaimDailyReward else { return }
        coins += 150
        lastDailyReward = Date()
        showToast("Premio giornaliero: +150 🪙")
    }

    func claimMission(_ mission: DailyMission) {
        guard let index = missions.firstIndex(where: { $0.id == mission.id }), missions[index].progress >= missions[index].target, !missions[index].isClaimed else { return }
        missions[index].isClaimed = true
        coins += missions[index].reward
        showToast("Missione completata: +\(missions[index].reward)")
    }

    func reset() {
        UserDefaults.standard.removeObject(forKey: saveKey)
        pets = []
        selectedPetID = nil
        coins = 450
        ownedItems = []
        missions = Self.defaultMissions
        lastDailyReward = nil
        useDarkMode = false
    }

    private func progressMission(_ id: String) {
        guard let index = missions.firstIndex(where: { $0.id == id }), !missions[index].isClaimed else { return }
        missions[index].progress = min(missions[index].target, missions[index].progress + 1)
    }

    private func updateSelected(_ update: (inout Pet) -> Void) {
        guard let id = selectedPet?.id, let index = pets.firstIndex(where: { $0.id == id }) else { return }
        update(&pets[index])
    }

    private func addXP(to pet: inout Pet, amount: Int) {
        pet.xp += amount
        while pet.xp >= pet.level * 100 {
            pet.xp -= pet.level * 100
            pet.level += 1
            coins += 100
        }
    }

    private func showToast(_ text: String) {
        toast = text
        Task {
            try? await Task.sleep(nanoseconds: 1_800_000_000)
            if toast == text { toast = nil }
        }
    }

    private func save() {
        guard !isLoading else { return }
        let data = PersistedGame(pets: pets, selectedPetID: selectedPetID, coins: coins, ownedItems: Array(ownedItems), missions: missions, lastDailyReward: lastDailyReward, useDarkMode: useDarkMode)
        if let encoded = try? JSONEncoder().encode(data) { UserDefaults.standard.set(encoded, forKey: saveKey) }
    }

    private func load() {
        guard let data = UserDefaults.standard.data(forKey: saveKey), let decoded = try? JSONDecoder().decode(PersistedGame.self, from: data) else { return }
        pets = decoded.pets
        selectedPetID = decoded.selectedPetID
        coins = decoded.coins
        ownedItems = Set(decoded.ownedItems)
        missions = decoded.missions
        lastDailyReward = decoded.lastDailyReward
        useDarkMode = decoded.useDarkMode
    }
}
