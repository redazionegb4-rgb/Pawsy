import Foundation

struct Pet: Identifiable, Codable, Equatable {
    enum Kind: String, Codable, CaseIterable, Identifiable {
        case dog, cat, rabbit, hamster
        var id: String { rawValue }
        var title: String {
            switch self { case .dog: return "Cane"; case .cat: return "Gatto"; case .rabbit: return "Coniglio"; case .hamster: return "Criceto" }
        }
        var emoji: String {
            switch self { case .dog: return "🐶"; case .cat: return "🐱"; case .rabbit: return "🐰"; case .hamster: return "🐹" }
        }
        var colorName: String {
            switch self { case .dog: return "orange"; case .cat: return "purple"; case .rabbit: return "pink"; case .hamster: return "yellow" }
        }
    }

    enum Personality: String, Codable, CaseIterable {
        case playful = "Giocherellone"
        case sweet = "Affettuoso"
        case shy = "Timido"
        case curious = "Curioso"
    }

    var id: UUID
    var name: String
    var kind: Kind
    var personality: Personality
    var level: Int
    var xp: Int
    var hunger: Double
    var happiness: Double
    var cleanliness: Double
    var energy: Double
    var selectedAccessory: String?
    var createdAt: Date

    static func starter(kind: Kind, name: String) -> Pet {
        Pet(id: UUID(), name: name, kind: kind, personality: Personality.allCases.randomElement() ?? .sweet, level: 1, xp: 0, hunger: 78, happiness: 82, cleanliness: 72, energy: 88, selectedAccessory: nil, createdAt: Date())
    }
}

struct ShopItem: Identifiable, Codable, Equatable {
    enum Category: String, Codable, CaseIterable, Identifiable {
        case food = "Cibo"
        case accessory = "Accessori"
        case furniture = "Arredi"
        var id: String { rawValue }
    }
    let id: String
    let name: String
    let icon: String
    let category: Category
    let price: Int
    let effect: Double
}

struct DailyMission: Identifiable, Codable, Equatable {
    let id: String
    let title: String
    let icon: String
    let target: Int
    var progress: Int
    let reward: Int
    var isClaimed: Bool
}

struct PersistedGame: Codable {
    var pets: [Pet]
    var selectedPetID: UUID?
    var coins: Int
    var ownedItems: [String]
    var missions: [DailyMission]
    var lastDailyReward: Date?
    var useDarkMode: Bool
}
