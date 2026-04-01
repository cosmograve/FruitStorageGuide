import SwiftData
import SwiftUI

enum MainAppTab: CaseIterable, Identifiable, Equatable {
    case stock
    case guide
    case recipes
    case stat

    var id: Self { self }

    var title: String {
        switch self {
        case .stock:
            return "Stock"
        case .guide:
            return "Guide"
        case .recipes:
            return "Recipes"
        case .stat:
            return "Stat"
        }
    }

    var iconName: String {
        switch self {
        case .stock:
            return "shippingbox.fill"
        case .guide:
            return "book.closed.fill"
        case .recipes:
            return "fork.knife"
        case .stat:
            return "chart.bar.fill"
        }
    }
}

struct MainAppTabBar: View {
    @Binding var selectedTab: MainAppTab
    let onAddFruit: () -> Void
    let onOpenGuideFruit: (String) -> Void
    let onOpenRecipe: (String) -> Void
    
    @State private var isGuideSearchPresented = false
    @Namespace private var tabSelectionNamespace

    private enum Layout {
        static let iconSize: CGFloat = 17
        static let iconLabelSpacing: CGFloat = 4
        static let selectionInset: CGFloat = 4
        static let horizontalPadding: CGFloat = 20
        static let bottomPadding: CGFloat = 18
        static let itemVerticalPadding: CGFloat = 9
        static let itemHorizontalPadding: CGFloat = 8
        static let tabBarSpacing: CGFloat = 12
        static let tabBarHeight: CGFloat = 56
        static let searchButtonSize: CGFloat = tabBarHeight
        static let tabAnimation = Animation.snappy(duration: 0.26, extraBounce: 0.04)
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            AppColorPalette.background
                .ignoresSafeArea()

            currentScreen
                .id(selectedTab)
                .transition(.opacity)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)

            tabBar
                .padding(.horizontal, Layout.horizontalPadding)
                .padding(.bottom, Layout.bottomPadding)
        }
        .animation(Layout.tabAnimation, value: selectedTab)
        .onChange(of: selectedTab) { _, newTab in
            if newTab != .guide {
                isGuideSearchPresented = false
            }
        }
    }

    private var currentScreen: some View {
        Group {
            switch selectedTab {
            case .stock:
                StockView(onAddFruit: onAddFruit)
            case .guide:
                GuideView(
                    isSearchPresented: $isGuideSearchPresented,
                    onSelectFruit: onOpenGuideFruit
                )
            case .recipes:
                RecipesView(onSelectRecipe: onOpenRecipe)
            case .stat:
                StatView()
            }
        }
    }

    private var tabBar: some View {
        HStack(spacing: Layout.tabBarSpacing) {
            HStack(spacing: 0) {
                ForEach(MainAppTab.allCases) { tab in
                    Button {
                        withAnimation(Layout.tabAnimation) {
                            selectedTab = tab
                        }
                    } label: {
                        VStack(spacing: Layout.iconLabelSpacing) {
                            Image(systemName: tab.iconName)
                                .font(.system(size: Layout.iconSize, weight: .medium))
                                .frame(height: Layout.iconSize)

                            Text(tab.title)
                                .appFont(.sfProMedium, size: 10)
                        }
                        .foregroundStyle(foregroundColor(for: tab))
                        .frame(maxWidth: .infinity)
                        .padding(.horizontal, Layout.itemHorizontalPadding)
                        .padding(.vertical, Layout.itemVerticalPadding)
                        .background {
                            if selectedTab == tab {
                                Capsule()
                                    .fill(AppColorPalette.tabSelectionBackground)
                                    .matchedGeometryEffect(id: "selected-tab", in: tabSelectionNamespace)
                            }
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(Layout.selectionInset)
            .frame(height: Layout.tabBarHeight)
            .frame(maxWidth: .infinity)
            .background(
                Capsule()
                    .fill(AppColorPalette.tabBar)
            )

            if selectedTab == .guide {
                Button {
                    withAnimation(.easeInOut(duration: 0.22)) {
                        isGuideSearchPresented.toggle()
                    }
                } label: {
                    Image(systemName: "magnifyingglass")
                        .font(.system(size: 20, weight: .medium))
                        .foregroundStyle(AppColorPalette.brandWhite)
                        .frame(width: Layout.searchButtonSize, height: Layout.searchButtonSize)
                        .background(
                            Capsule()
                                .fill(AppColorPalette.tabBar)
                        )
                }
                .buttonStyle(.plain)
                .transition(.scale.combined(with: .opacity))
            }
        }
    }

    private func foregroundColor(for tab: MainAppTab) -> Color {
        selectedTab == tab ? AppColorPalette.brandAccent : AppColorPalette.tabInactive
    }
}

#Preview {
    MainAppTabBar(
        selectedTab: .constant(.guide),
        onAddFruit: {},
        onOpenGuideFruit: { _ in },
        onOpenRecipe: { _ in }
    )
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
