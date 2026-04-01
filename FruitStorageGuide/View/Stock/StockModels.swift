import Foundation
import SwiftData
import SwiftUI

enum FruitRipeness: String, CaseIterable, Identifiable, Equatable {
    case firm
    case ready
    case overripe

    var id: Self { self }

    var title: String {
        switch self {
        case .firm:
            return "Firm"
        case .ready:
            return "Ready"
        case .overripe:
            return "Overripe"
        }
    }

    var next: FruitRipeness? {
        switch self {
        case .firm:
            return .ready
        case .ready:
            return .overripe
        case .overripe:
            return nil
        }
    }

    var gradient: LinearGradient {
        switch self {
        case .firm:
            return LinearGradient(
                colors: [Color(hex: "6CFF3A"), Color(hex: "0BAF1E")],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        case .ready:
            return LinearGradient(
                colors: [Color(hex: "FFE667"), Color(hex: "F6BF00")],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        case .overripe:
            return LinearGradient(
                colors: [Color(hex: "FF6E63"), Color(hex: "D90000")],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        }
    }
}

enum StockFilter: CaseIterable, Identifiable, Equatable {
    case all
    case firm
    case ready
    case overripe

    var id: Self { self }

    var title: String {
        switch self {
        case .all:
            return "All"
        case .firm:
            return "Firm"
        case .ready:
            return "Ready"
        case .overripe:
            return "Overripe"
        }
    }

    var stage: FruitRipeness? {
        switch self {
        case .all:
            return nil
        case .firm:
            return .firm
        case .ready:
            return .ready
        case .overripe:
            return .overripe
        }
    }
}

enum FruitPhotoStyle: Equatable {
    case apple
    case orange
    case strawberry
    case mango
    case banana
    case pear
    case lemon
    case lime
    case generic

    var icon: String {
        switch self {
        case .apple:
            return "🍎"
        case .orange:
            return "🍊"
        case .strawberry:
            return "🍓"
        case .mango:
            return "🥭"
        case .banana:
            return "🍌"
        case .pear:
            return "🍐"
        case .lemon:
            return "🍋"
        case .lime:
            return "🟢"
        case .generic:
            return "🍇"
        }
    }

    var background: LinearGradient {
        switch self {
        case .apple:
            return LinearGradient(
                colors: [Color(hex: "290308"), Color(hex: "8A0F1D")],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        case .orange:
            return LinearGradient(
                colors: [Color(hex: "FFD75B"), Color(hex: "F28A00")],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        case .strawberry:
            return LinearGradient(
                colors: [Color(hex: "FFD4E1"), Color(hex: "FF98B6")],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        case .mango:
            return LinearGradient(
                colors: [Color(hex: "056A5E"), Color(hex: "F28F45")],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        case .banana:
            return LinearGradient(
                colors: [Color(hex: "F7D75A"), Color(hex: "D89E00")],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        case .pear:
            return LinearGradient(
                colors: [Color(hex: "A7D845"), Color(hex: "50751B")],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        case .lemon:
            return LinearGradient(
                colors: [Color(hex: "FFF58A"), Color(hex: "E6C300")],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        case .lime:
            return LinearGradient(
                colors: [Color(hex: "90F45A"), Color(hex: "0E8E2F")],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        case .generic:
            return LinearGradient(
                colors: [Color(hex: "21316B"), Color(hex: "091133")],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        }
    }

    var accentColors: [Color] {
        switch self {
        case .apple:
            return [Color(hex: "B11324"), Color(hex: "5A0D17"), Color(hex: "E95148")]
        case .orange:
            return [Color(hex: "FFB52E"), Color(hex: "FFE9A6"), Color(hex: "F07D00")]
        case .strawberry:
            return [Color(hex: "FF7385"), Color(hex: "FFF0F3"), Color(hex: "E83C55")]
        case .mango:
            return [Color(hex: "4FBF72"), Color(hex: "FDB066"), Color(hex: "FF6A4F")]
        case .banana:
            return [Color(hex: "FFF07C"), Color(hex: "FFE086"), Color(hex: "F8B70A")]
        case .pear:
            return [Color(hex: "C0F06D"), Color(hex: "8AD046"), Color(hex: "F4B04B")]
        case .lemon:
            return [Color(hex: "FFF176"), Color(hex: "FFF9BE"), Color(hex: "F7D100")]
        case .lime:
            return [Color(hex: "98FF66"), Color(hex: "D9FFB2"), Color(hex: "3DCF4F")]
        case .generic:
            return [Color(hex: "5F79FF"), Color(hex: "314497"), Color(hex: "E2558C")]
        }
    }

    static func resolved(for fruitName: String) -> FruitPhotoStyle {
        let canonicalName = FruitCatalog.item(for: fruitName)?.name ?? FruitCatalog.normalize(fruitName)

        switch canonicalName {
        case "Apple", "Green Apple", "Red Apple":
            return .apple
        case "Orange", "Mandarin", "Pomelo":
            return .orange
        case "Strawberry", "Cherry", "Sweet Cherry", "Bilberry", "Blueberry", "Raspberry":
            return .strawberry
        case "Mango", "Avocado", "Peach", "Nectarine", "Pineapple", "Apricot":
            return .mango
        case "Banana":
            return .banana
        case "Pear", "Yellow Pear":
            return .pear
        case "Lemon", "Grapefruit", "Gold Kiwi":
            return .lemon
        case "Lime", "Kiwi", "Green Kiwi":
            return .lime
        default:
            return .generic
        }
    }
}

struct FruitCatalogItem: Identifiable, Hashable {
    let name: String
    let emoji: String?

    var id: String { name }
}

enum FruitCatalog {
    nonisolated static let items = [
        FruitCatalogItem(name: "Avocado", emoji: "🥑"),
        FruitCatalogItem(name: "Apple", emoji: "🍎"),
        FruitCatalogItem(name: "Banana", emoji: "🍌"),
        FruitCatalogItem(name: "Strawberry", emoji: "🍓"),
        FruitCatalogItem(name: "Grapes", emoji: "🍇"),
        FruitCatalogItem(name: "Orange", emoji: "🍊"),
        FruitCatalogItem(name: "Lemon", emoji: "🍋"),
        FruitCatalogItem(name: "Kiwi", emoji: "🥝"),
        FruitCatalogItem(name: "Peach", emoji: "🍑"),
        FruitCatalogItem(name: "Pear", emoji: "🍐"),
        FruitCatalogItem(name: "Cherry", emoji: "🍒"),
        FruitCatalogItem(name: "Bilberry", emoji: "🫐"),
        FruitCatalogItem(name: "Melon", emoji: "🍈"),
        FruitCatalogItem(name: "Watermelon", emoji: "🍉"),
        FruitCatalogItem(name: "Pineapple", emoji: "🍍"),
        FruitCatalogItem(name: "Mango", emoji: "🥭"),
        FruitCatalogItem(name: "Nectarine", emoji: "🍑"),
        FruitCatalogItem(name: "Mandarin", emoji: "🍊"),
        FruitCatalogItem(name: "Lime", emoji: "🍋"),
        FruitCatalogItem(name: "Green Apple", emoji: "🍏"),
        FruitCatalogItem(name: "Sweet Cherry", emoji: "🍒"),
        FruitCatalogItem(name: "Blueberry", emoji: "🫐"),
        FruitCatalogItem(name: "Raspberry", emoji: "🍓"),
        FruitCatalogItem(name: "Green Kiwi", emoji: "🥝"),
        FruitCatalogItem(name: "Gold Kiwi", emoji: "🥝"),
        FruitCatalogItem(name: "Pomelo", emoji: "🍊"),
        FruitCatalogItem(name: "Grapefruit", emoji: "🍋"),
        FruitCatalogItem(name: "Apricot", emoji: "🍑"),
        FruitCatalogItem(name: "Yellow Pear", emoji: "🍐"),
        FruitCatalogItem(name: "Red Apple", emoji: "🍎")
    ]

    nonisolated static let presetNames = items.map(\.name)

    nonisolated private static let aliasMap: [String: String] = [
        "avocado": "Avocado",
        "apple": "Apple",
        "banana": "Banana",
        "strawberry": "Strawberry",
        "grapes": "Grapes",
        "grape": "Grapes",
        "orange": "Orange",
        "lemon": "Lemon",
        "kiwi": "Kiwi",
        "peach": "Peach",
        "pear": "Pear",
        "cherry": "Cherry",
        "blueberry": "Blueberry",
        "bilberry": "Bilberry",
        "melon": "Melon",
        "watermelon": "Watermelon",
        "pineapple": "Pineapple",
        "mango": "Mango",
        "nectarine": "Nectarine",
        "mandarin": "Mandarin",
        "lime": "Lime",
        "green apple": "Green Apple",
        "sweet cherry": "Sweet Cherry",
        "raspberry": "Raspberry",
        "green kiwi": "Green Kiwi",
        "yellow kiwi": "Gold Kiwi",
        "gold kiwi": "Gold Kiwi",
        "pomelo": "Pomelo",
        "grapefruit": "Grapefruit",
        "apricot": "Apricot",
        "yellow pear": "Yellow Pear",
        "red apple": "Red Apple",
        "авокадо": "Avocado",
        "яблоко": "Apple",
        "банан": "Banana",
        "клубника": "Strawberry",
        "виноград": "Grapes",
        "апельсин": "Orange",
        "лимон": "Lemon",
        "киви": "Kiwi",
        "персик": "Peach",
        "груша": "Pear",
        "вишня": "Cherry",
        "черника": "Bilberry",
        "дыня": "Melon",
        "арбуз": "Watermelon",
        "ананас": "Pineapple",
        "манго": "Mango",
        "нектарин": "Nectarine",
        "мандарин": "Mandarin",
        "лайм": "Lime",
        "зелёное яблоко": "Green Apple",
        "зеленое яблоко": "Green Apple",
        "черешня": "Sweet Cherry",
        "голубика": "Blueberry",
        "малина": "Raspberry",
        "зелёное киви": "Green Kiwi",
        "зеленое киви": "Green Kiwi",
        "жёлтое киви": "Gold Kiwi",
        "желтое киви": "Gold Kiwi",
        "помело": "Pomelo",
        "грейпфрут": "Grapefruit",
        "абрикос": "Apricot",
        "жёлтая груша": "Yellow Pear",
        "желтая груша": "Yellow Pear",
        "красное яблоко": "Red Apple"
    ]

    nonisolated static func normalize(_ rawValue: String) -> String {
        rawValue
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .lowercased()
    }

    nonisolated static func item(for name: String) -> FruitCatalogItem? {
        let normalizedName = normalize(name)

        if let directItem = items.first(where: { normalize($0.name) == normalizedName }) {
            return directItem
        }

        if let canonicalName = aliasMap[normalizedName] {
            return items.first(where: { $0.name == canonicalName })
        }

        return nil
    }

    nonisolated static func emoji(for name: String) -> String? {
        item(for: name)?.emoji
    }
}

@Model
final class StoredFruit {
    @Attribute(.unique) var id: UUID
    var name: String
    var stageRawValue: String
    var selectedDate: Date
    @Attribute(.externalStorage) var photoData: Data?
    var createdAt: Date

    init(
        id: UUID = UUID(),
        name: String,
        stage: FruitRipeness,
        selectedDate: Date,
        photoData: Data? = nil,
        createdAt: Date = .now
    ) {
        self.id = id
        self.name = name
        self.stageRawValue = stage.rawValue
        self.selectedDate = selectedDate
        self.photoData = photoData
        self.createdAt = createdAt
    }

    var stage: FruitRipeness {
        get { FruitRipeness(rawValue: stageRawValue) ?? .firm }
        set { stageRawValue = newValue.rawValue }
    }

    var photoStyle: FruitPhotoStyle {
        FruitPhotoStyle.resolved(for: name)
    }

    var placeholderIcon: String {
        FruitCatalog.emoji(for: name) ?? photoStyle.icon
    }
}

@Model
final class ArchivedFruit {
    @Attribute(.unique) var id: UUID
    var name: String
    var stageRawValue: String
    var selectedDate: Date
    @Attribute(.externalStorage) var photoData: Data?
    var createdAt: Date
    var archivedAt: Date

    init(
        id: UUID = UUID(),
        name: String,
        stage: FruitRipeness,
        selectedDate: Date,
        photoData: Data? = nil,
        createdAt: Date = .now,
        archivedAt: Date = .now
    ) {
        self.id = id
        self.name = name
        self.stageRawValue = stage.rawValue
        self.selectedDate = selectedDate
        self.photoData = photoData
        self.createdAt = createdAt
        self.archivedAt = archivedAt
    }

    convenience init(fruit: StoredFruit, archivedAt: Date = .now) {
        self.init(
            id: fruit.id,
            name: fruit.name,
            stage: fruit.stage,
            selectedDate: fruit.selectedDate,
            photoData: fruit.photoData,
            createdAt: fruit.createdAt,
            archivedAt: archivedAt
        )
    }

    var stage: FruitRipeness {
        get { FruitRipeness(rawValue: stageRawValue) ?? .firm }
        set { stageRawValue = newValue.rawValue }
    }

    var photoStyle: FruitPhotoStyle {
        FruitPhotoStyle.resolved(for: name)
    }

    var placeholderIcon: String {
        FruitCatalog.emoji(for: name) ?? photoStyle.icon
    }
}

struct StockFruitCardItem: Identifiable, Equatable {
    let id: UUID
    let name: String
    let stage: FruitRipeness
    let photoData: Data?
    let photoStyle: FruitPhotoStyle
    let placeholderIcon: String

    init(fruit: StoredFruit) {
        id = fruit.id
        name = fruit.name
        stage = fruit.stage
        photoData = fruit.photoData
        photoStyle = fruit.photoStyle
        placeholderIcon = fruit.placeholderIcon
    }
}
