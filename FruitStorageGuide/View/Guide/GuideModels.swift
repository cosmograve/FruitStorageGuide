import Foundation
import SwiftData

nonisolated struct GuideFruit: Identifiable, Hashable {
    let name: String
    let emoji: String
    let imageAssetName: String?
    let storageTip: String
    let warning: String
    let ripenessNotes: [FruitRipeness: String]

    var id: String { name }
}

@Model
final class FruitGuideNote {
    @Attribute(.unique) var fruitName: String
    var text: String
    var updatedAt: Date

    init(
        fruitName: String,
        text: String,
        updatedAt: Date = .now
    ) {
        self.fruitName = fruitName
        self.text = text
        self.updatedAt = updatedAt
    }
}

enum GuideFruitCatalog {
    nonisolated static let fruits = FruitCatalog.items.compactMap(makeFruit)

    nonisolated static func fruit(named rawName: String) -> GuideFruit? {
        let canonicalName = FruitCatalog.item(for: rawName)?.name ?? rawName
        return fruits.first { $0.name == canonicalName }
    }

    nonisolated private static func makeFruit(from item: FruitCatalogItem) -> GuideFruit? {
        let profile = profile(for: item.name)

        return GuideFruit(
            name: item.name,
            emoji: item.emoji ?? "🍇",
            imageAssetName: imageAssetName(for: item.name),
            storageTip: profile.storageTip(for: item.name),
            warning: profile.warning(for: item.name),
            ripenessNotes: profile.ripenessNotes(for: item.name)
        )
    }

    nonisolated private static func imageAssetName(for fruitName: String) -> String {
        let safeName = fruitName.filter { $0.isLetter || $0.isNumber }
        return "Guide\(safeName)"
    }

    nonisolated private static func profile(for fruitName: String) -> GuideFruitProfile {
        switch fruitName {
        case "Avocado":
            return .avocado
        case "Apple", "Green Apple", "Red Apple":
            return .apple
        case "Banana":
            return .banana
        case "Strawberry", "Bilberry", "Blueberry", "Raspberry":
            return .berry
        case "Grapes":
            return .grape
        case "Orange", "Lemon", "Mandarin", "Lime", "Pomelo", "Grapefruit":
            return .citrus
        case "Kiwi", "Green Kiwi", "Gold Kiwi":
            return .kiwi
        case "Peach", "Nectarine", "Apricot":
            return .stoneFruit
        case "Pear", "Yellow Pear":
            return .pear
        case "Cherry", "Sweet Cherry":
            return .cherry
        case "Melon":
            return .melon
        case "Watermelon":
            return .watermelon
        case "Pineapple":
            return .pineapple
        case "Mango":
            return .mango
        default:
            return .stoneFruit
        }
    }
}

enum GuideFruitProfile {
    case avocado
    case apple
    case banana
    case berry
    case grape
    case citrus
    case kiwi
    case stoneFruit
    case pear
    case cherry
    case melon
    case watermelon
    case pineapple
    case mango

    nonisolated func storageTip(for fruitName: String) -> String {
        let lowercasedName = fruitName.lowercased()

        switch self {
        case .avocado:
            return "Keep \(lowercasedName) at room temperature until it gives slightly near the stem. Once ripe, move it to the fridge and use it within 2 to 3 days."
        case .apple:
            return "Store \(lowercasedName) dry in the fridge crisper drawer. They hold their crunch longest when kept cold and away from moisture."
        case .banana:
            return "Keep \(lowercasedName) at room temperature and out of direct sun. Once fully yellow, you can chill them to slow softening, even if the peel darkens."
        case .berry:
            return "Refrigerate \(lowercasedName) unwashed in a shallow breathable container. Wash only right before eating to keep the surface dry and reduce mold."
        case .grape:
            return "Keep \(lowercasedName) in the fridge in a ventilated bag or open bowl. Leave them dry and unwashed until serving."
        case .citrus:
            return "Keep \(lowercasedName) on the counter for a few days if you will eat it soon. For longer freshness, refrigerate it dry in the crisper drawer."
        case .kiwi:
            return "Let \(lowercasedName) ripen at room temperature until slightly soft. Once ready, refrigerate it to buy a few extra days."
        case .stoneFruit:
            return "Keep \(lowercasedName) on the counter until fragrant and slightly soft. Refrigerate only after it reaches the texture you want."
        case .pear:
            return "Ripen \(lowercasedName) at room temperature, stem side down if possible. Once it softens near the neck, refrigerate it and eat it soon."
        case .cherry:
            return "Refrigerate \(lowercasedName) immediately and keep it very dry. Leave stems on and wash only right before eating."
        case .melon:
            return "Whole \(lowercasedName) can stay at room temperature until fragrant. After cutting, refrigerate pieces in a sealed container."
        case .watermelon:
            return "Keep whole \(lowercasedName) in a cool spot or the fridge. Once cut, cover it well and refrigerate it right away."
        case .pineapple:
            return "Keep \(lowercasedName) at room temperature for a short time if you want it a little softer. Refrigerate cut pieces and eat them within a few days."
        case .mango:
            return "Keep \(lowercasedName) at room temperature until it softens slightly and smells sweet near the stem. Once ripe, move it to the fridge for up to 5 days."
        }
    }

    nonisolated func warning(for fruitName: String) -> String {
        let lowercasedName = fruitName.lowercased()

        switch self {
        case .avocado:
            return "Keep \(lowercasedName) away from bananas and apples if you want to slow ripening. Ethylene can push it from firm to overripe quickly."
        case .apple:
            return "Apples release ethylene, so do not crowd them next to berries or very soft fruit. They can make nearby produce age faster."
        case .banana:
            return "Bananas release a lot of ethylene gas. Keep them separate from avocados, mangos, pears, and kiwis when you want those fruits to last longer."
        case .berry:
            return "Extra moisture is the main problem here. Wet berries collapse and mold fast, so keep them dry until the last minute."
        case .grape:
            return "Do not trap \(lowercasedName) in a sealed wet bag. Moisture makes the stems brown and the fruit spoil much faster."
        case .citrus:
            return "Avoid storing \(lowercasedName) while damp. Trapped moisture can lead to rind mold and soft spots."
        case .kiwi:
            return "Kiwi ripens very fast next to apples and bananas. Separate it once it starts to soften if you want more shelf life."
        case .stoneFruit:
            return "Bruising speeds up spoilage. Do not stack \(lowercasedName) under heavy produce and handle it gently once soft."
        case .pear:
            return "Pears can jump from underripe to mushy very quickly. Check the neck daily and separate them from bananas once they begin to soften."
        case .cherry:
            return "Moisture is the enemy here. Wet cherries split and mold quickly, so keep them cold and dry."
        case .melon:
            return "Once \(lowercasedName) is cut, it must stay refrigerated. Do not leave cut pieces at room temperature for long."
        case .watermelon:
            return "Cut watermelon loses quality fast when uncovered. Wrap it well so it does not dry out or absorb fridge odors."
        case .pineapple:
            return "Pineapple does not get much sweeter after harvest. Do not leave it on the counter for too long waiting for a dramatic ripening change."
        case .mango:
            return "Keep away from apples! Mangos are sensitive to ethylene gas, which makes them overripen too fast."
        }
    }

    nonisolated func ripenessNotes(for fruitName: String) -> [FruitRipeness: String] {
        switch self {
        case .avocado:
            return [
                .firm: "Hard to the touch with bright green skin. Best if you still need a day or two of ripening time.",
                .ready: "Yields gently near the stem and feels creamy inside. Great for toast, salads, and bowls.",
                .overripe: "Very soft with dark sunken spots or a fermented smell. Use immediately or skip it."
            ]
        case .apple:
            return [
                .firm: "Skin looks smooth and the flesh feels dense and crisp. Best for slicing and salads.",
                .ready: "Juicy, fragrant, and still crisp when bitten. Great for snacking or baking fresh.",
                .overripe: "Texture turns mealy or very soft, and bruised spots spread quickly. Use soon in sauce or baking."
            ]
        case .banana:
            return [
                .firm: "Peel is green to green-yellow and the fruit feels dense. Best if you want it to last longer.",
                .ready: "Bright yellow with a little give and a sweet aroma. Ideal for eating out of hand.",
                .overripe: "Heavy brown spotting and a very soft feel. Best for smoothies, oats, or banana bread."
            ]
        case .berry:
            return [
                .firm: "Color is still developing and the fruit feels taut. It will taste milder and keep a bit longer.",
                .ready: "Fully colored, fragrant, and plump without leaking juice. Best for snacking and desserts.",
                .overripe: "Soft, wet, or collapsing with dull patches. Eat immediately or remove to protect the rest."
            ]
        case .grape:
            return [
                .firm: "Fruit feels plump and taut with green stems. Best if you want a crisp bite.",
                .ready: "Full color, juicy flesh, and stems that still look fresh. Great chilled straight from the fridge.",
                .overripe: "Wrinkled skin, loose fruit, or brown stems. Use quickly or discard damaged grapes."
            ]
        case .citrus:
            return [
                .firm: "Peel is tight and the fruit feels heavy for its size. It should still smell fresh and clean.",
                .ready: "Bright rind, fragrant oils, and juicy flesh. Best for eating fresh or juicing.",
                .overripe: "Soft spots, dry feel, or dull shriveled peel. Quality drops quickly once the rind breaks down."
            ]
        case .kiwi:
            return [
                .firm: "Very hard with no give when pressed. Good if you need extra days before eating.",
                .ready: "Gives slightly under the thumb and smells lightly sweet. Best for spooning or slicing.",
                .overripe: "Too soft, wrinkled, or syrupy inside. Use right away in smoothies or desserts."
            ]
        case .stoneFruit:
            return [
                .firm: "Still dense with little aroma and little give. Best if you need time before eating.",
                .ready: "Fragrant, colorful, and slightly soft at the shoulders. Great for eating fresh.",
                .overripe: "Very soft, bruised, or starting to wrinkle. Best used immediately in compote or smoothies."
            ]
        case .pear:
            return [
                .firm: "Body is firm and the neck near the stem still feels hard. Let it continue to ripen at room temperature.",
                .ready: "The neck yields gently when pressed and the fruit smells sweet. Best at this stage.",
                .overripe: "Very soft flesh with wet spots or a fermented smell. Use quickly in baking or sauce."
            ]
        case .cherry:
            return [
                .firm: "Skin is glossy, smooth, and taut with fresh green stems. Best for peak crunch.",
                .ready: "Deep color, juicy bite, and stems still attached. Great for snacking and desserts.",
                .overripe: "Skin wrinkles, stems dry out, or juice begins to leak. Remove damaged fruit right away."
            ]
        case .melon:
            return [
                .firm: "Not much aroma yet and the rind still feels tight. Give it more time on the counter.",
                .ready: "Sweet smell, slight softness at the blossom end, and richer color. Best for slicing now.",
                .overripe: "Too soft, bruised, or with a fermented smell. Chill and use quickly if still safe."
            ]
        case .watermelon:
            return [
                .firm: "Rind feels solid and the fruit still sounds tight when tapped. Good if it still needs time.",
                .ready: "Looks heavy for its size with a developed field spot and juicy crisp flesh. Best for serving cold.",
                .overripe: "Texture becomes mealy or watery and the smell turns dull. Cut and check quality right away."
            ]
        case .pineapple:
            return [
                .firm: "Leaves stay tight and the fruit smells mild. It can sit a little longer before cutting.",
                .ready: "Sweet aroma at the base with a little softness and golden color. Best for fresh slices.",
                .overripe: "Very soft shell, fermented smell, or leaking juice. Cut immediately and inspect the flesh."
            ]
        case .mango:
            return [
                .firm: "Hard to the touch, skin is tight. Best for waiting another day or two before eating.",
                .ready: "Gives slightly, smells sweet near the stem, and feels heavy. Great for slicing or smoothies.",
                .overripe: "Too soft with dark patches or a wine-like smell. Use immediately if the flesh is still good."
            ]
        }
    }
}
