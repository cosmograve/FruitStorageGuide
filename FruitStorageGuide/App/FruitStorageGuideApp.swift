import SwiftUI
import SwiftData

@main
struct FruitStorageGuideApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(
            for: [
                StoredFruit.self,
                ArchivedFruit.self,
                FruitGuideNote.self,
                FavoriteRecipeRecord.self,
                RecipeIngredientStateRecord.self
            ]
        )
    }
}
