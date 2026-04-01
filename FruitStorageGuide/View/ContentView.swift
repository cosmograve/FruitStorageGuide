import SwiftData
import SwiftUI

private enum AppRoute: Hashable {
    case addFruit
    case guideFruit(String)
    case recipe(String)
}

struct ContentView: View {
    @State private var selectedTab: MainAppTab = .stock
    @State private var path: [AppRoute] = []

    var body: some View {
        NavigationStack(path: $path) {
            MainAppTabBar(
                selectedTab: $selectedTab,
                onAddFruit: { path.append(.addFruit) },
                onOpenGuideFruit: { path.append(.guideFruit($0)) },
                onOpenRecipe: { path.append(.recipe($0)) }
            )
            .navigationDestination(for: AppRoute.self) { route in
                switch route {
                case .addFruit:
                    AddFruitView()
                case let .guideFruit(fruitName):
                    GuideFruitDetailView(fruitName: fruitName)
                case let .recipe(recipeID):
                    RecipeDetailView(recipeID: recipeID)
                }
            }
            .toolbar(.hidden, for: .navigationBar)
        }
    }
}

#Preview {
    ContentView()
        .modelContainer(
            for: [
                StoredFruit.self,
                ArchivedFruit.self,
                FruitGuideNote.self,
                FavoriteRecipeRecord.self,
                RecipeIngredientStateRecord.self
            ],
            inMemory: true
        )
}
