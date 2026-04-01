import SwiftData
import SwiftUI
import UIKit

enum RecipesLayout {
    static let horizontalPadding: CGFloat = 14
    static let topPadding: CGFloat = 12
    static let cardCornerRadius: CGFloat = 40
    static let cardImageHeight: CGFloat = 214
    static let detailHeroHeight: CGFloat = 272
    static let detailHeroOverlap: CGFloat = detailHeroHeight / 5
}

private struct RecipeHeroInfoHeightPreferenceKey: PreferenceKey {
    static var defaultValue: CGFloat = 0

    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = max(value, nextValue())
    }
}

struct RecipesView: View {
    let onSelectRecipe: (String) -> Void

    @Environment(\.modelContext) private var modelContext
    @Query(sort: \FavoriteRecipeRecord.updatedAt, order: .reverse) private var favoriteRecords: [FavoriteRecipeRecord]

    @State private var selectedFilter: RecipeFilter = .all
    @State private var favoritesOnly = false

    private var favoriteIDs: Set<String> {
        Set(favoriteRecords.map(\.recipeID))
    }

    private var filteredRecipes: [RecipeItem] {
        RecipeCatalog.items.filter { recipe in
            let matchesCategory = selectedFilter.category.map { recipe.category == $0 } ?? true
            let matchesFavoriteMode = !favoritesOnly || favoriteIDs.contains(recipe.id)
            return matchesCategory && matchesFavoriteMode
        }
    }

    var body: some View {
        ZStack {
            AppColorPalette.background
                .ignoresSafeArea()

            VStack(spacing: 0) {
                header
                    .padding(.horizontal, RecipesLayout.horizontalPadding)
                    .padding(.top, RecipesLayout.topPadding)

                chips
                    .padding(.top, 18)

                ScrollView(.vertical, showsIndicators: false) {
                    VStack(spacing: 20) {
                        if filteredRecipes.isEmpty {
                            RecipeEmptyStateView(favoritesOnly: favoritesOnly)
                                .padding(.top, 84)
                        } else {
                            ForEach(filteredRecipes) { recipe in
                                RecipeCard(
                                    recipe: recipe,
                                    isFavorite: favoriteIDs.contains(recipe.id),
                                    onToggleFavorite: { toggleFavorite(recipe.id) }
                                )
                                .contentShape(Rectangle())
                                .onTapGesture {
                                    onSelectRecipe(recipe.id)
                                }
                            }
                        }
                    }
                    .padding(.horizontal, RecipesLayout.horizontalPadding)
                    .padding(.top, 24)
                    .padding(.bottom, 130)
                }
            }
        }
        .toolbar(.hidden, for: .navigationBar)
    }

    private var header: some View {
        HStack {
            Color.clear
                .frame(width: 28, height: 28)

            Spacer()

            Text(favoritesOnly ? "Favorite" : "Recipes")
                .appFont(.sfProDisplaySemiBold, size: 17)
                .foregroundStyle(AppColorPalette.brandWhite)

            Spacer()

            Button {
                withAnimation(.easeInOut(duration: 0.2)) {
                    favoritesOnly.toggle()
                }
            } label: {
                Image(systemName: favoriteIDs.isEmpty && !favoritesOnly ? "star" : (favoritesOnly ? "star.fill" : "star"))
                    .font(.system(size: 19, weight: .semibold))
                    .foregroundStyle(favoritesOnly ? AppColorPalette.brandAccent : AppColorPalette.brandWhite)
                    .frame(width: 28, height: 28)
            }
            .buttonStyle(.plain)
        }
    }

    private var chips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(RecipeFilter.allCases) { filter in
                    AppCapsuleChip(
                        title: filter.title,
                        isSelected: selectedFilter == filter
                    ) {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            selectedFilter = filter
                        }
                    }
                }
            }
            .padding(.horizontal, RecipesLayout.horizontalPadding)
        }
    }

    private func toggleFavorite(_ recipeID: String) {
        if let record = favoriteRecords.first(where: { $0.recipeID == recipeID }) {
            modelContext.delete(record)
        } else {
            modelContext.insert(FavoriteRecipeRecord(recipeID: recipeID))
        }

        try? modelContext.save()
    }
}

struct RecipeDetailView: View {
    let recipeID: String

    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \FavoriteRecipeRecord.updatedAt, order: .reverse) private var favoriteRecords: [FavoriteRecipeRecord]
    @Query(sort: \RecipeIngredientStateRecord.updatedAt, order: .reverse) private var ingredientStateRecords: [RecipeIngredientStateRecord]

    @State private var heroInfoHeight: CGFloat = 0

    private var recipe: RecipeItem? {
        RecipeCatalog.recipe(id: recipeID)
    }

    private var isFavorite: Bool {
        favoriteRecords.contains { $0.recipeID == recipeID }
    }

    private var heroCardOffset: CGFloat {
        max(0, heroInfoHeight - RecipesLayout.detailHeroOverlap)
    }

    var body: some View {
        ZStack {
            AppColorPalette.background
                .ignoresSafeArea()

            VStack(spacing: 0) {
                header
                    .padding(.horizontal, 10)
                    .padding(.top, 6)

                ScrollView(.vertical, showsIndicators: false) {
                    if let recipe {
                        VStack(spacing: 18) {
                            hero(recipe)
                            VStack(spacing: 18) {
                                ingredientsCard(recipe)
                                stepsSection(recipe)
                            }
                            .padding(.horizontal, 10)
                        }
                        .padding(.top, 8)
                        .padding(.bottom, 40)
                    } else {
                        GuideEmptyStateView(
                            title: "Recipe not found",
                            subtitle: "This recipe card is unavailable right now."
                        )
                        .padding(.top, 96)
                    }
                }
            }
        }
        .toolbar(.hidden, for: .navigationBar)
    }

    private var header: some View {
        HStack {
            Button {
                dismiss()
            } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(AppColorPalette.brandWhite)
                    .frame(width: 28, height: 28)
            }
            .buttonStyle(.plain)

            Spacer()

            Text("Recipes")
                .appFont(.sfProDisplaySemiBold, size: 15)
                .foregroundStyle(AppColorPalette.brandWhite)

            Spacer()

            Button {
                toggleFavorite()
            } label: {
                Image(systemName: isFavorite ? "star.fill" : "star")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(isFavorite ? AppColorPalette.brandAccent : AppColorPalette.brandWhite)
                    .frame(width: 28, height: 28)
            }
            .buttonStyle(.plain)
        }
        .frame(height: 28)
    }

    private func hero(_ recipe: RecipeItem) -> some View {
        ZStack(alignment: .bottom) {
            RecipeRemoteImage(
                imageAssetName: recipe.imageAssetName,
                placeholderIcon: recipe.category.icon,
                cornerRadius: 0
            )
            .frame(height: RecipesLayout.detailHeroHeight)
            .overlay {
                LinearGradient(
                    colors: [Color.clear, Color.black.opacity(0.64)],
                    startPoint: .center,
                    endPoint: .bottom
                )
            }

            RecipeHeroInfoCard(recipe: recipe)
                .padding(.horizontal, 14)
                .background {
                    GeometryReader { proxy in
                        Color.clear
                            .preference(
                                key: RecipeHeroInfoHeightPreferenceKey.self,
                                value: proxy.size.height
                            )
                    }
                }
                .offset(y: heroCardOffset)
        }
        .onPreferenceChange(RecipeHeroInfoHeightPreferenceKey.self) { heroInfoHeight = $0 }
        .padding(.bottom, heroCardOffset)
        .frame(maxWidth: .infinity)
    }

    private func ingredientsCard(_ recipe: RecipeItem) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Ingredients:")
                .appFont(.sfProDisplayBold, size: 17)
                .foregroundStyle(AppColorPalette.brandWhite)

            VStack(spacing: 10) {
                ForEach(recipe.ingredients) { ingredient in
                    Button {
                        toggleIngredient(ingredientID: ingredient.id)
                    } label: {
                        HStack(spacing: 12) {
                            Text(ingredient.title)
                                .appFont(.sfProDisplayBold, size: 17)
                                .foregroundStyle(AppColorPalette.brandWhite)

                            Spacer()

                            ZStack {
                                Circle()
                                    .strokeBorder(Color.white.opacity(isIngredientChecked(ingredient.id) ? 0 : 0.32), lineWidth: 1.4)
                                    .background(
                                        Circle()
                                            .fill(isIngredientChecked(ingredient.id) ? AppColorPalette.brandAccent : Color.clear)
                                    )
                                    .frame(width: 20, height: 20)

                                if isIngredientChecked(ingredient.id) {
                                    Image(systemName: "checkmark")
                                        .font(.system(size: 10, weight: .bold))
                                        .foregroundStyle(AppColorPalette.brandWhite)
                                }
                            }
                        }
                        .padding(.leading, 20)
                        .padding(.trailing, 20)
                        .padding(.vertical, 22)
                        .background(
                            Capsule()
                                .fill(AppGradientPalette.chipAndCard)
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private func stepsSection(_ recipe: RecipeItem) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Step-by-Step")
                .appFont(.sfProDisplayBold, size: 17)
                .foregroundStyle(AppColorPalette.brandWhite)

            VStack(spacing: 14) {
                ForEach(Array(recipe.steps.enumerated()), id: \.element.id) { index, step in
                    RecipeStepCard(
                        stepNumber: index + 1,
                        step: step,
                        fallbackIcon: recipe.category.icon
                    )
                }
            }
        }
    }

    private func toggleFavorite() {
        if let record = favoriteRecords.first(where: { $0.recipeID == recipeID }) {
            modelContext.delete(record)
        } else {
            modelContext.insert(FavoriteRecipeRecord(recipeID: recipeID))
        }

        try? modelContext.save()
    }

    private func isIngredientChecked(_ ingredientID: String) -> Bool {
        ingredientStateRecords.first {
            $0.recipeID == recipeID && $0.ingredientID == ingredientID
        }?.isChecked ?? false
    }

    private func toggleIngredient(ingredientID: String) {
        if let record = ingredientStateRecords.first(where: {
            $0.recipeID == recipeID && $0.ingredientID == ingredientID
        }) {
            record.isChecked.toggle()
            record.updatedAt = .now
        } else {
            modelContext.insert(
                RecipeIngredientStateRecord(
                    recipeID: recipeID,
                    ingredientID: ingredientID,
                    isChecked: true
                )
            )
        }

        try? modelContext.save()
    }
}

struct RecipeCard: View {
    let recipe: RecipeItem
    let isFavorite: Bool
    let onToggleFavorite: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            ZStack(alignment: .topTrailing) {
                RecipeRemoteImage(
                    imageAssetName: recipe.imageAssetName,
                    placeholderIcon: recipe.category.icon,
                    cornerRadius: 0
                )
                .frame(height: RecipesLayout.cardImageHeight)

                Button(action: onToggleFavorite) {
                    Image(systemName: isFavorite ? "star.fill" : "star")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(isFavorite ? AppColorPalette.brandAccent : AppColorPalette.brandWhite)
                        .frame(width: 42, height: 42)
                        .background(
                            Circle()
                                .fill(Color(hex: "01071A", opacity: 0.92))
                        )
                }
                .buttonStyle(.plain)
                .padding(.top, 14)
                .padding(.trailing, 14)
            }

            VStack(alignment: .leading, spacing: 10) {
                Text(recipe.title)
                    .appFont(.sfProDisplaySemiBold, size: 24)
                    .foregroundStyle(AppColorPalette.brandWhite)
                    .lineLimit(2)

                HStack(spacing: 8) {
                    ForEach(recipe.tags, id: \.self) { tag in
                        RecipeTagChip(title: tag)
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 12)
            .padding(.bottom, 18)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(AppGradientPalette.chipAndCard)
        }
        .clipShape(RoundedRectangle(cornerRadius: RecipesLayout.cardCornerRadius, style: .continuous))
        .shadow(color: Color(hex: "00144D", opacity: 0.32), radius: 18, y: 8)
    }
}

struct RecipeHeroInfoCard: View {
    let recipe: RecipeItem

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(recipe.badgeTitle)
                .appFont(.sfProDisplaySemiBold, size: 17)
                .foregroundStyle(Color(hex: "9CD1FF"))

            Text(recipe.title)
                .appFont(.sfProDisplayBold, size: 34)
                .foregroundStyle(AppColorPalette.brandWhite)
                .lineLimit(2)

            Text(recipe.summary)
                .appFont(.sfProDisplayRegular, size: 17)
                .foregroundStyle(AppColorPalette.mutedText)
                .fixedSize(horizontal: false, vertical: true)

            HStack(spacing: 20) {
                RecipeMetricView(
                    icon: "clock",
                    color: Color(hex: "2EEA32"),
                    title: "TIME",
                    value: "\(recipe.prepMinutes) min"
                )
                RecipeMetricView(
                    icon: "chart.bar",
                    color: Color(hex: "F7D100"),
                    title: "DIFFICULTY",
                    value: recipe.difficulty
                )
                RecipeMetricView(
                    icon: "flame.fill",
                    color: AppColorPalette.brandAccent,
                    title: "KCAL",
                    value: "\(recipe.calories) kcal"
                )
            }
        }
        .padding(.horizontal, 18)
        .padding(.top, 14)
        .padding(.bottom, 18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .fill(AppGradientPalette.chipAndCard)
        )
    }
}

struct RecipeMetricView: View {
    let icon: String
    let color: Color
    let title: String
    let value: String

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(color)
                .frame(width: 26, height: 26)
                .background(
                    Circle()
                        .fill(Color.white.opacity(0.04))
                )

            Text(title)
                .appFont(.sfProDisplayRegular, size: 14)
                .foregroundStyle(AppColorPalette.mutedText)

            Text(value)
                .appFont(.sfProDisplayRegular, size: 14)
                .foregroundStyle(AppColorPalette.brandWhite)
        }
        .frame(maxWidth: .infinity)
    }
}

struct RecipeStepCard: View {
    let stepNumber: Int
    let step: RecipeStep
    let fallbackIcon: String

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            RecipeRemoteImage(
                imageAssetName: step.imageAssetName,
                placeholderIcon: fallbackIcon,
                cornerRadius: 28
            )
            .frame(height: 150)

            HStack(spacing: 10) {
                ZStack {
                    Circle()
                        .fill(AppColorPalette.brandAccent)
                        .frame(width: 18, height: 18)

                    Text("\(stepNumber)")
                        .appFont(.sfProDisplayBold, size: 10)
                        .foregroundStyle(AppColorPalette.brandWhite)
                }

                Text(step.title)
                    .appFont(.sfProDisplaySemiBold, size: 20)
                    .foregroundStyle(AppColorPalette.brandWhite)
            }

            Text(step.description)
                .appFont(.sfProDisplayRegular, size: 17)
                .foregroundStyle(AppColorPalette.mutedText)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

struct RecipeTagChip: View {
    let title: String

    var body: some View {
        Text(title)
            .appFont(.sfProDisplaySemiBold, size: 17)
            .foregroundStyle(AppColorPalette.brandWhite)
            .lineLimit(1)
            .minimumScaleFactor(0.8)
            .padding(.horizontal, 12)
            .frame(height: 32)
            .background(
                Capsule()
                    .fill(Color(hex: "0A1F60"))
            )
    }
}

struct RecipeRemoteImage: View {
    let imageAssetName: String?
    let placeholderIcon: String
    let cornerRadius: CGFloat

    init(
        imageAssetName: String?,
        placeholderIcon: String,
        cornerRadius: CGFloat = 32
    ) {
        self.imageAssetName = imageAssetName
        self.placeholderIcon = placeholderIcon
        self.cornerRadius = cornerRadius
    }

    var body: some View {
        GeometryReader { proxy in
            Group {
                if let uiImage = imageAssetName.flatMap(UIImage.init(named:)) {
                    Image(uiImage: uiImage)
                        .resizable()
                        .scaledToFill()
                        .frame(width: proxy.size.width, height: proxy.size.height)
                } else {
                    ZStack {
                        Rectangle()
                            .fill(AppGradientPalette.knowledgeDetail)

                        Text(placeholderIcon)
                            .font(.system(size: min(proxy.size.width, proxy.size.height) * 0.28))
                    }
                }
            }
            .clipped()
        }
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
    }
}

struct RecipeEmptyStateView: View {
    let favoritesOnly: Bool

    var body: some View {
        VStack(spacing: 10) {
            Image(systemName: favoritesOnly ? "star.slash" : "fork.knife")
                .font(.system(size: 24, weight: .semibold))
                .foregroundStyle(AppColorPalette.mutedText)

            Text(favoritesOnly ? "No favorites yet" : "No recipes here")
                .appFont(.sfProDisplayBold, size: 22)
                .foregroundStyle(AppColorPalette.brandWhite)

            Text(
                favoritesOnly
                    ? "Tap the star on a recipe card and it will appear here."
                    : "Choose another category and recipe cards will appear here."
            )
            .appFont(.sfProDisplayRegular, size: 17)
            .foregroundStyle(AppColorPalette.mutedText)
            .multilineTextAlignment(.center)
        }
        .padding(.horizontal, 32)
    }
}

#Preview("Recipes") {
    RecipesView(onSelectRecipe: { _ in })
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

#Preview("Recipe Detail") {
    NavigationStack {
        RecipeDetailView(recipeID: "strawberry-banana-smoothie")
    }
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
