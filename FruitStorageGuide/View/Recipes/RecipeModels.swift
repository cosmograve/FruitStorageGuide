import Foundation
import SwiftData

enum RecipeCategory: String, CaseIterable, Identifiable, Hashable {
    case smoothies
    case desserts
    case hot
    case salads

    var id: Self { self }

    var title: String {
        switch self {
        case .smoothies:
            return "Smoothies"
        case .desserts:
            return "Desserts"
        case .hot:
            return "Hot"
        case .salads:
            return "Salads"
        }
    }

    var icon: String {
        switch self {
        case .smoothies:
            return "🥤"
        case .desserts:
            return "🍰"
        case .hot:
            return "🍜"
        case .salads:
            return "🥗"
        }
    }

    var chipTitle: String {
        "\(icon) \(title)"
    }
}

enum RecipeFilter: CaseIterable, Identifiable, Hashable {
    case all
    case smoothies
    case desserts
    case hot
    case salads

    var id: Self { self }

    var title: String {
        switch self {
        case .all:
            return "All"
        case .smoothies:
            return RecipeCategory.smoothies.chipTitle
        case .desserts:
            return RecipeCategory.desserts.chipTitle
        case .hot:
            return RecipeCategory.hot.chipTitle
        case .salads:
            return RecipeCategory.salads.chipTitle
        }
    }

    var category: RecipeCategory? {
        switch self {
        case .all:
            return nil
        case .smoothies:
            return .smoothies
        case .desserts:
            return .desserts
        case .hot:
            return .hot
        case .salads:
            return .salads
        }
    }
}

struct RecipeIngredient: Identifiable, Hashable {
    let id: String
    let title: String
}

struct RecipeStep: Identifiable, Hashable {
    let id: String
    let title: String
    let description: String
    let imageAssetName: String?
}

struct RecipeItem: Identifiable, Hashable {
    let id: String
    let category: RecipeCategory
    let badgeTitle: String
    let title: String
    let summary: String
    let imageAssetName: String?
    let tags: [String]
    let prepMinutes: Int
    let difficulty: String
    let calories: Int
    let ingredients: [RecipeIngredient]
    let steps: [RecipeStep]
    let sourceName: String
    let sourceURL: String
}

@Model
final class FavoriteRecipeRecord {
    @Attribute(.unique) var recipeID: String
    var updatedAt: Date

    init(recipeID: String, updatedAt: Date = .now) {
        self.recipeID = recipeID
        self.updatedAt = updatedAt
    }
}

@Model
final class RecipeIngredientStateRecord {
    @Attribute(.unique) var key: String
    var recipeID: String
    var ingredientID: String
    var isChecked: Bool
    var updatedAt: Date

    init(
        recipeID: String,
        ingredientID: String,
        isChecked: Bool,
        updatedAt: Date = .now
    ) {
        key = "\(recipeID)::\(ingredientID)"
        self.recipeID = recipeID
        self.ingredientID = ingredientID
        self.isChecked = isChecked
        self.updatedAt = updatedAt
    }
}

enum RecipeCatalog {
    nonisolated static let items: [RecipeItem] = [
        RecipeItem(
            id: "strawberry-banana-smoothie",
            category: .smoothies,
            badgeTitle: "INSTRUCTABLES",
            title: "Strawberry Banana Smoothie",
            summary: "Fresh strawberries, banana, and vanilla blend into a chilled smoothie with real step photos from the original recipe page.",
            imageAssetName: "RecipeIBHeroStrawberryBanana",
            tags: ["Strawberry", "Banana", "Vanilla"],
            prepMinutes: 10,
            difficulty: "Easy",
            calories: 285,
            ingredients: [
                RecipeIngredient(id: "fresh-strawberries", title: "Fresh strawberries"),
                RecipeIngredient(id: "2-bananas", title: "2 bananas"),
                RecipeIngredient(id: "vanilla-ice-cream-or-yogurt", title: "Vanilla ice cream or yogurt"),
                RecipeIngredient(id: "1-cup-ice", title: "1 cup ice")
            ],
            steps: [
                RecipeStep(
                    id: "strawberry-banana-smoothie-step-1",
                    title: "Put Your Cups Into the Refrigerator",
                    description: "Put the number of cups you are going to use to drink your smoothie in the refrigerator. This will help keep your smoothie cool while you are drinking it.",
                    imageAssetName: "RecipeIBStepStrawberryBanana01"
                ),
                RecipeStep(
                    id: "strawberry-banana-smoothie-step-2",
                    title: "Wash & Cut the Strawberries",
                    description: "Wash the strawberries in a spaghetti strainer, thoroughly cleansing them with water. Then, spread the berries out on a plate and cut the stems off. Cut each strawberry in half and keep them ready for the blender.",
                    imageAssetName: "RecipeIBStepStrawberryBanana02"
                ),
                RecipeStep(
                    id: "strawberry-banana-smoothie-step-3",
                    title: "Cut Bananas",
                    description: "Take 2 bananas and cut them both in half. Put them in a separate bowl for the next step.",
                    imageAssetName: "RecipeIBStepStrawberryBanana03"
                ),
                RecipeStep(
                    id: "strawberry-banana-smoothie-step-4",
                    title: "Add Ice Cream or Yogurt",
                    description: "Put 4 scoops of vanilla ice cream into the blender. Vanilla yogurt can be used instead if you want a lighter version.",
                    imageAssetName: "RecipeIBStepStrawberryBanana04"
                ),
                RecipeStep(
                    id: "strawberry-banana-smoothie-step-5",
                    title: "Fill the Blender",
                    description: "Add the strawberries, bananas, ice cream or yogurt, and 1 cup of ice to the blender jar.",
                    imageAssetName: "RecipeIBStepStrawberryBanana05"
                ),
                RecipeStep(
                    id: "strawberry-banana-smoothie-step-6",
                    title: "Blend the Ingredients",
                    description: "Blend on medium power for 1 minute, then on high for another minute until the smoothie turns creamy.",
                    imageAssetName: "RecipeIBStepStrawberryBanana06"
                ),
                RecipeStep(
                    id: "strawberry-banana-smoothie-step-7",
                    title: "Pour & Enjoy",
                    description: "Pour the smoothie into the chilled cups and serve right away.",
                    imageAssetName: "RecipeIBStepStrawberryBanana07"
                )
            ],
            sourceName: "Instructables",
            sourceURL: "https://www.instructables.com/Strawberry-Banana-Smoothie-1/"
        ),
        RecipeItem(
            id: "kale-pineapple-green-smoothie",
            category: .smoothies,
            badgeTitle: "INSTRUCTABLES",
            title: "Kale Pineapple Green Smoothie",
            summary: "A bright green smoothie with kale, pineapple, cucumber, and passionfruit, adapted from the original photo-documented tutorial.",
            imageAssetName: "RecipeIBHeroGreenSmoothie",
            tags: ["Kale", "Pineapple", "Cucumber"],
            prepMinutes: 10,
            difficulty: "Easy",
            calories: 165,
            ingredients: [
                RecipeIngredient(id: "kale-leaves", title: "Kale leaves"),
                RecipeIngredient(id: "half-pineapple", title: "1/2 pineapple"),
                RecipeIngredient(id: "half-cucumber", title: "1/2 cucumber"),
                RecipeIngredient(id: "passionfruit-pulp", title: "Pulp of 3 passionfruit"),
                RecipeIngredient(id: "cold-water", title: "1 cup cold water")
            ],
            steps: [
                RecipeStep(
                    id: "kale-pineapple-green-smoothie-step-1",
                    title: "Chop the Kale",
                    description: "Coarsely chop the kale, using leaves only and removing the stems. Add 2 handfuls to the blender.",
                    imageAssetName: "RecipeIBStepGreenSmoothie01"
                ),
                RecipeStep(
                    id: "kale-pineapple-green-smoothie-step-2",
                    title: "Prepare the Pineapple",
                    description: "Slice half of a ripe pineapple, trim away the skin, and chop it into chunks before adding it to the blender.",
                    imageAssetName: "RecipeIBStepGreenSmoothie02"
                ),
                RecipeStep(
                    id: "kale-pineapple-green-smoothie-step-3",
                    title: "Chop Up a Cucumber",
                    description: "Slice half of a cucumber into large discs and add them together with the kale and pineapple.",
                    imageAssetName: "RecipeIBStepGreenSmoothie03"
                ),
                RecipeStep(
                    id: "kale-pineapple-green-smoothie-step-4",
                    title: "Prepare Passionfruit Pulp",
                    description: "Scoop the pulp of 3 passionfruit into the blender. The original recipe suggests citrus juice as an alternative if needed.",
                    imageAssetName: "RecipeIBStepGreenSmoothie04"
                ),
                RecipeStep(
                    id: "kale-pineapple-green-smoothie-step-5",
                    title: "Add Water and Blend",
                    description: "Add 1 cup of cold water and blend at high speed for at least 1 minute, or until completely smooth.",
                    imageAssetName: "RecipeIBStepGreenSmoothie05"
                ),
                RecipeStep(
                    id: "kale-pineapple-green-smoothie-step-6",
                    title: "Enjoy",
                    description: "Pour the smoothie into glasses and serve right away.",
                    imageAssetName: "RecipeIBStepGreenSmoothie06"
                )
            ],
            sourceName: "Instructables",
            sourceURL: "https://www.instructables.com/Energy-Boosting-Kale-Pineapple-Green-Smoothie/"
        ),
        RecipeItem(
            id: "berry-madness-smoothie",
            category: .smoothies,
            badgeTitle: "INSTRUCTABLES",
            title: "Berry Madness Smoothie",
            summary: "A quick berry smoothie with banana, frozen berries, yogurt, and milk, kept close to the original step-by-step tutorial.",
            imageAssetName: "RecipeIBHeroBerrySmoothie",
            tags: ["Banana", "Berries", "Yogurt"],
            prepMinutes: 8,
            difficulty: "Easy",
            calories: 310,
            ingredients: [
                RecipeIngredient(id: "large-banana", title: "1 large banana"),
                RecipeIngredient(id: "frozen-strawberries", title: "1/2 cup frozen strawberries"),
                RecipeIngredient(id: "frozen-blueberries", title: "1/2 cup frozen blueberries"),
                RecipeIngredient(id: "yogurt", title: "1/2 cup yogurt"),
                RecipeIngredient(id: "milk", title: "2 cups milk")
            ],
            steps: [
                RecipeStep(
                    id: "berry-madness-smoothie-step-1",
                    title: "Gather Ingredients",
                    description: "Set out the banana, frozen strawberries, frozen blueberries, yogurt, milk, and a blender.",
                    imageAssetName: "RecipeIBStepBerrySmoothie01"
                ),
                RecipeStep(
                    id: "berry-madness-smoothie-step-2",
                    title: "Add Your Ingredients",
                    description: "Add the banana, frozen strawberries, frozen blueberries, yogurt, and milk to the blender jar.",
                    imageAssetName: "RecipeIBStepBerrySmoothie02"
                ),
                RecipeStep(
                    id: "berry-madness-smoothie-step-3",
                    title: "Blend",
                    description: "Blend on low first, then use the smoothie or chop setting until the mixture is smooth.",
                    imageAssetName: "RecipeIBStepBerrySmoothie03"
                ),
                RecipeStep(
                    id: "berry-madness-smoothie-step-4",
                    title: "Serve",
                    description: "Pour into any glass or cup and serve immediately.",
                    imageAssetName: "RecipeIBStepBerrySmoothie04"
                )
            ],
            sourceName: "Instructables",
            sourceURL: "https://www.instructables.com/Berry-Madness-Smoothie/"
        ),
        RecipeItem(
            id: "watermelon-feta-salad",
            category: .salads,
            badgeTitle: "INSTRUCTABLES",
            title: "Watermelon & Feta Salad",
            summary: "Watermelon, feta, almonds, and raspberry-chervil vinaigrette come together in a plated fruit salad with real prep photos.",
            imageAssetName: "RecipeIBHeroWatermelonSalad",
            tags: ["Watermelon", "Feta", "Raspberry"],
            prepMinutes: 25,
            difficulty: "Medium",
            calories: 240,
            ingredients: [
                RecipeIngredient(id: "watermelon", title: "Watermelon"),
                RecipeIngredient(id: "feta-cheese", title: "Feta cheese"),
                RecipeIngredient(id: "sliced-almonds", title: "Sliced almonds"),
                RecipeIngredient(id: "english-cucumber", title: "English cucumber"),
                RecipeIngredient(id: "fresh-raspberries", title: "Fresh raspberries"),
                RecipeIngredient(id: "chervil-vinaigrette", title: "Chervil vinaigrette")
            ],
            steps: [
                RecipeStep(
                    id: "watermelon-feta-salad-step-1",
                    title: "Peel the Watermelon",
                    description: "Cut both ends off the watermelon, stand it upright, and slice away the rind from top to bottom until the fruit is fully exposed.",
                    imageAssetName: "RecipeIBStepWatermelonSalad01"
                ),
                RecipeStep(
                    id: "watermelon-feta-salad-step-2",
                    title: "Toast the Almonds",
                    description: "Spread the sliced almonds on a tray and toast them in a 350°F oven for 5 to 10 minutes.",
                    imageAssetName: "RecipeIBStepWatermelonSalad02"
                ),
                RecipeStep(
                    id: "watermelon-feta-salad-step-3",
                    title: "Make the Cucumber Rings",
                    description: "Trim the cucumber, then carefully cut long slices and shape them into rings for plating.",
                    imageAssetName: "RecipeIBStepWatermelonSalad03"
                ),
                RecipeStep(
                    id: "watermelon-feta-salad-step-4",
                    title: "Blend the Vinaigrette",
                    description: "Blend raspberries, sugar, Dijon mustard, ginger, white balsamic vinegar, and oil into a bright vinaigrette.",
                    imageAssetName: "RecipeIBStepWatermelonSalad04"
                ),
                RecipeStep(
                    id: "watermelon-feta-salad-step-5",
                    title: "Plate the Salad",
                    description: "Arrange the cucumber ring, watermelon slices, feta, toasted almonds, and vinaigrette on the plate.",
                    imageAssetName: "RecipeIBStepWatermelonSalad05"
                )
            ],
            sourceName: "Instructables",
            sourceURL: "https://www.instructables.com/Watermelon-and-Feta-Salad-with-Raspberry-and-Cherv/"
        ),
        RecipeItem(
            id: "amazing-apple-crisp",
            category: .desserts,
            badgeTitle: "INSTRUCTABLES",
            title: "Amazing Apple Crisp",
            summary: "Warm apple crisp with oats and cinnamon, using the original illustrated bake steps and the final plated dessert photo.",
            imageAssetName: "RecipeIBHeroAppleCrisp",
            tags: ["Apple", "Oats", "Cinnamon"],
            prepMinutes: 55,
            difficulty: "Medium",
            calories: 380,
            ingredients: [
                RecipeIngredient(id: "apples", title: "6 apples"),
                RecipeIngredient(id: "white-sugar", title: "White sugar"),
                RecipeIngredient(id: "brown-sugar", title: "Brown sugar"),
                RecipeIngredient(id: "ground-cinnamon", title: "Ground cinnamon"),
                RecipeIngredient(id: "all-purpose-flour", title: "All-purpose flour"),
                RecipeIngredient(id: "old-fashioned-oats", title: "Old-fashioned oats"),
                RecipeIngredient(id: "butter", title: "Butter")
            ],
            steps: [
                RecipeStep(
                    id: "amazing-apple-crisp-step-1",
                    title: "Gather Ingredients",
                    description: "Set out the apples, sugars, cinnamon, flour, oats, salt, and butter, plus the baking tools from the original recipe.",
                    imageAssetName: "RecipeIBStepAppleCrisp01"
                ),
                RecipeStep(
                    id: "amazing-apple-crisp-step-2",
                    title: "Prep the Apples",
                    description: "Preheat the oven to 350°F, peel and chop the apples, then toss them with sugar and cinnamon.",
                    imageAssetName: "RecipeIBStepAppleCrisp02"
                ),
                RecipeStep(
                    id: "amazing-apple-crisp-step-3",
                    title: "Mix Other Ingredients",
                    description: "Combine the brown sugar, flour, oats, salt, and the remaining cinnamon in a large bowl.",
                    imageAssetName: "RecipeIBStepAppleCrisp03"
                ),
                RecipeStep(
                    id: "amazing-apple-crisp-step-4",
                    title: "Cut in the Butter",
                    description: "Work the cold butter into the topping mixture with a fork or pastry cutter until it looks crumbly.",
                    imageAssetName: "RecipeIBStepAppleCrisp04"
                ),
                RecipeStep(
                    id: "amazing-apple-crisp-step-5",
                    title: "Place, Top, Bake",
                    description: "Transfer the apples to a buttered pan, add the topping evenly, and bake until golden and bubbling.",
                    imageAssetName: "RecipeIBStepAppleCrisp05"
                ),
                RecipeStep(
                    id: "amazing-apple-crisp-step-6",
                    title: "Plate and Serve",
                    description: "Let the crisp cool for a few minutes, then serve it warm. The original tutorial finishes it with vanilla ice cream and caramel sauce.",
                    imageAssetName: "RecipeIBStepAppleCrisp06"
                )
            ],
            sourceName: "Instructables",
            sourceURL: "https://www.instructables.com/Amazing-Apple-Crisp/"
        ),
        RecipeItem(
            id: "peach-cobbler",
            category: .desserts,
            badgeTitle: "INSTRUCTABLES",
            title: "Peach Cobbler",
            summary: "A simple baked peach cobbler with clear prep and bake photos pulled from the original recipe walkthrough.",
            imageAssetName: "RecipeIBHeroPeachCobbler",
            tags: ["Peach", "Cinnamon", "Baked"],
            prepMinutes: 50,
            difficulty: "Medium",
            calories: 360,
            ingredients: [
                RecipeIngredient(id: "peaches", title: "4 cups peaches"),
                RecipeIngredient(id: "melted-butter", title: "1/2 cup melted butter"),
                RecipeIngredient(id: "sugar", title: "Sugar"),
                RecipeIngredient(id: "flour", title: "Flour"),
                RecipeIngredient(id: "milk", title: "Milk"),
                RecipeIngredient(id: "baking-powder", title: "Baking powder"),
                RecipeIngredient(id: "cinnamon", title: "Cinnamon")
            ],
            steps: [
                RecipeStep(
                    id: "peach-cobbler-step-1",
                    title: "Gather Ingredients",
                    description: "Set out the butter, peaches, sugar, salt, baking powder, flour, cinnamon, milk, and a 9x13 pan.",
                    imageAssetName: "RecipeIBStepPeachCobbler01"
                ),
                RecipeStep(
                    id: "peach-cobbler-step-2",
                    title: "Build the Base",
                    description: "Pour half of the melted butter into the pan, add the peaches, and toss them with the smaller amount of sugar.",
                    imageAssetName: "RecipeIBStepPeachCobbler02"
                ),
                RecipeStep(
                    id: "peach-cobbler-step-3",
                    title: "Mix the Batter",
                    description: "Whisk together the sugar, salt, baking powder, flour, cinnamon, and milk, then spoon the batter over the peaches.",
                    imageAssetName: "RecipeIBStepPeachCobbler03"
                ),
                RecipeStep(
                    id: "peach-cobbler-step-4",
                    title: "Bake",
                    description: "Bake the cobbler on the middle rack for about 45 minutes, checking until the top is golden and set.",
                    imageAssetName: "RecipeIBStepPeachCobbler04"
                ),
                RecipeStep(
                    id: "peach-cobbler-step-5",
                    title: "Cool and Serve",
                    description: "Let the cobbler cool slightly before serving so the filling can settle.",
                    imageAssetName: "RecipeIBStepPeachCobbler05"
                )
            ],
            sourceName: "Instructables",
            sourceURL: "https://www.instructables.com/Peach-Cobbler/"
        ),
        RecipeItem(
            id: "baked-pears",
            category: .hot,
            badgeTitle: "INSTRUCTABLES",
            title: "Baked Pears",
            summary: "Warm pears baked in cider, butter, and brown sugar, presented with a complete set of real step photos from the source page.",
            imageAssetName: "RecipeIBHeroBakedPears",
            tags: ["Pear", "Apple Cider", "Brown Sugar"],
            prepMinutes: 40,
            difficulty: "Medium",
            calories: 245,
            ingredients: [
                RecipeIngredient(id: "pears", title: "Pears"),
                RecipeIngredient(id: "butter", title: "Butter"),
                RecipeIngredient(id: "brown-sugar", title: "Brown sugar"),
                RecipeIngredient(id: "apple-cider-or-juice", title: "Apple cider or juice"),
                RecipeIngredient(id: "honey", title: "Honey"),
                RecipeIngredient(id: "cinnamon", title: "Cinnamon"),
                RecipeIngredient(id: "vanilla-ice-cream", title: "Vanilla ice cream")
            ],
            steps: [
                RecipeStep(
                    id: "baked-pears-step-1",
                    title: "Gather Ingredients",
                    description: "Set out the pears, butter, brown sugar, apple cider or juice, honey, cinnamon, and optional ice cream.",
                    imageAssetName: "RecipeIBStepBakedPears01"
                ),
                RecipeStep(
                    id: "baked-pears-step-2",
                    title: "Preheat Oven to 400°F",
                    description: "Preheat the oven to 400°F and position the racks so a baking dish fits comfortably in the middle.",
                    imageAssetName: "RecipeIBStepBakedPears02"
                ),
                RecipeStep(
                    id: "baked-pears-step-3",
                    title: "Mix Ingredients",
                    description: "Combine brown sugar, apple cider, and butter in a high-walled baking dish to create the cooking sauce.",
                    imageAssetName: "RecipeIBStepBakedPears03"
                ),
                RecipeStep(
                    id: "baked-pears-step-4",
                    title: "Cut Pears",
                    description: "Cut each pear in half and remove the core.",
                    imageAssetName: "RecipeIBStepBakedPears04"
                ),
                RecipeStep(
                    id: "baked-pears-step-5",
                    title: "Pear Bath",
                    description: "Dunk the pear halves in the sauce, then place them cut-side up and ladle some of the mixture into the centers.",
                    imageAssetName: "RecipeIBStepBakedPears05"
                ),
                RecipeStep(
                    id: "baked-pears-step-6",
                    title: "Bake",
                    description: "Transfer the baking dish to the oven and bake the pears for 10 minutes.",
                    imageAssetName: "RecipeIBStepBakedPears06"
                ),
                RecipeStep(
                    id: "baked-pears-step-7",
                    title: "Rotate & Baste",
                    description: "Remove the pears, baste them with the sauce, rotate the pan, and return it to the oven.",
                    imageAssetName: "RecipeIBStepBakedPears07"
                ),
                RecipeStep(
                    id: "baked-pears-step-8",
                    title: "Add Ice Cream",
                    description: "Plate the warm pears with a scoop of vanilla ice cream if you want the same hot-and-cold finish as the source recipe.",
                    imageAssetName: "RecipeIBStepBakedPears08"
                ),
                RecipeStep(
                    id: "baked-pears-step-9",
                    title: "Drizzle",
                    description: "Spoon the cooking sauce over the pears and the plate to finish the dessert.",
                    imageAssetName: "RecipeIBStepBakedPears09"
                ),
                RecipeStep(
                    id: "baked-pears-step-10",
                    title: "Serve",
                    description: "Serve the pears warm while the fruit is soft and the sauce is still glossy.",
                    imageAssetName: "RecipeIBStepBakedPears10"
                )
            ],
            sourceName: "Instructables",
            sourceURL: "https://www.instructables.com/Baked-Pears/"
        ),
        RecipeItem(
            id: "banana-pancakes",
            category: .hot,
            badgeTitle: "INSTRUCTABLES",
            title: "Banana Pancakes",
            summary: "Soft banana pancakes with a simple batter and a full sequence of real cooking photos from the original tutorial.",
            imageAssetName: "RecipeIBHeroBananaPancakes",
            tags: ["Banana", "Pancakes", "Cinnamon"],
            prepMinutes: 25,
            difficulty: "Easy",
            calories: 330,
            ingredients: [
                RecipeIngredient(id: "ripe-bananas", title: "Ripe bananas"),
                RecipeIngredient(id: "flour", title: "Flour"),
                RecipeIngredient(id: "eggs", title: "Eggs"),
                RecipeIngredient(id: "ground-cinnamon", title: "Ground cinnamon"),
                RecipeIngredient(id: "milk", title: "Milk"),
                RecipeIngredient(id: "butter-for-the-pan", title: "Butter for the pan")
            ],
            steps: [
                RecipeStep(
                    id: "banana-pancakes-step-1",
                    title: "Smash the Bananas",
                    description: "Mash the bananas completely with a bottle or masher so they blend smoothly into the batter.",
                    imageAssetName: "RecipeIBStepBananaPancakes01"
                ),
                RecipeStep(
                    id: "banana-pancakes-step-2",
                    title: "Add the Flour and Cinnamon",
                    description: "Stir the flour and cinnamon into the mashed bananas.",
                    imageAssetName: "RecipeIBStepBananaPancakes02"
                ),
                RecipeStep(
                    id: "banana-pancakes-step-3",
                    title: "Add the Eggs",
                    description: "Add the eggs next, together with any optional extras mentioned in the original tutorial.",
                    imageAssetName: "RecipeIBStepBananaPancakes03"
                ),
                RecipeStep(
                    id: "banana-pancakes-step-4",
                    title: "Add Milk",
                    description: "Add a little milk if you want a looser batter or a larger batch, being careful not to make it too runny.",
                    imageAssetName: "RecipeIBStepBananaPancakes04"
                ),
                RecipeStep(
                    id: "banana-pancakes-step-5",
                    title: "Cook on a Hot Pan",
                    description: "Heat the pan, add a little butter if needed, and pour in the batter.",
                    imageAssetName: "RecipeIBStepBananaPancakes05"
                ),
                RecipeStep(
                    id: "banana-pancakes-step-6",
                    title: "Turn When Bubbles Appear",
                    description: "Flip the pancakes when bubbles appear on the surface, then cook the second side until nicely browned.",
                    imageAssetName: "RecipeIBStepBananaPancakes06"
                ),
                RecipeStep(
                    id: "banana-pancakes-step-7",
                    title: "Serve",
                    description: "Keep the pancakes warm in a basket or wrapped in a blanket and serve them together.",
                    imageAssetName: "RecipeIBStepBananaPancakes07"
                )
            ],
            sourceName: "Instructables",
            sourceURL: "https://www.instructables.com/Delicious-Banana-Pancakes/"
        )
    ]

    nonisolated static func recipe(id: String) -> RecipeItem? {
        items.first { $0.id == id }
    }
}
