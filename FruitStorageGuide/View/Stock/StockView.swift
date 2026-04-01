import SwiftData
import SwiftUI

struct StockView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \StoredFruit.createdAt, order: .reverse) private var fruits: [StoredFruit]

    let onAddFruit: () -> Void

    @State private var selectedFilter: StockFilter = .all

    private enum Layout {
        static let topContentInset: CGFloat = 12
        static let horizontalPadding: CGFloat = 16
        static let gridSpacing: CGFloat = 16
        static let filterChipsHeight: CGFloat = 40
        static let headerToFiltersSpacing: CGFloat = 12
        static let filtersToContentSpacing: CGFloat = 24
        static let bottomContentInset: CGFloat = 110
    }

    private let columns = [
        GridItem(.flexible(), spacing: Layout.gridSpacing),
        GridItem(.flexible(), spacing: Layout.gridSpacing)
    ]

    var body: some View {
        VStack(spacing: 0) {
            header
            filterChips
                .padding(.top, Layout.headerToFiltersSpacing)

            content
                .padding(.top, Layout.filtersToContentSpacing)
        }
        .padding(.top, Layout.topContentInset)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
    }

    @ViewBuilder
    private var content: some View {
        if filteredFruits.isEmpty {
            StockEmptyStateView(isCompletelyEmpty: fruits.isEmpty)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else {
            ScrollView(.vertical, showsIndicators: false) {
                LazyVGrid(columns: columns, spacing: Layout.gridSpacing) {
                    ForEach(filteredFruits, id: \.id) { fruit in
                        SwipeableStockCard(
                            fruit: StockFruitCardItem(fruit: fruit),
                            onAdvance: { advanceStage(for: fruit.id) },
                            onDelete: { deleteFruit(with: fruit.id) }
                        )
                    }
                }
                .padding(.horizontal, Layout.horizontalPadding)
                .padding(.bottom, Layout.bottomContentInset)
            }
        }
    }

    private var filteredFruits: [StoredFruit] {
        guard let stage = selectedFilter.stage else {
            return fruits
        }

        return fruits.filter { $0.stage == stage }
    }

    private var header: some View {
        ZStack {
            Text("Fruit Tracker")
                .appFont(.sfProDisplaySemiBold, size: 17)
                .foregroundStyle(AppColorPalette.brandWhite)

            HStack {
                Spacer()

                Button(action: onAddFruit) {
                    Image(systemName: "plus")
                        .font(.system(size: 22, weight: .semibold))
                        .foregroundStyle(AppColorPalette.brandWhite)
                        .frame(width: 28, height: 28)
                }
                .buttonStyle(.plain)
            }
        }
        .frame(height: 28)
        .padding(.horizontal, Layout.horizontalPadding)
    }

    private var filterChips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            LazyHStack(spacing: 10) {
                ForEach(StockFilter.allCases) { filter in
                    StockFilterChip(
                        filter: filter,
                        isSelected: selectedFilter == filter
                    ) {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            selectedFilter = filter
                        }
                    }
                }
            }
        }
        .contentMargins(.horizontal, Layout.horizontalPadding, for: .scrollContent)
        .frame(height: Layout.filterChipsHeight)
        .scrollClipDisabled()
    }

    private func advanceStage(for id: UUID) {
        guard let fruit = fruits.first(where: { $0.id == id }),
              let next = fruit.stage.next else {
            return
        }

        fruit.stage = next

        try? modelContext.save()

        let reminderItems = fruits.map(\.reminderItem)
        Task {
            await FruitNotificationManager.refreshNotifications(for: reminderItems)
        }
    }

    private func deleteFruit(with id: UUID) {
        guard let fruit = fruits.first(where: { $0.id == id }) else {
            return
        }

        let archiveEntry = ArchivedFruit(fruit: fruit)
        let remainingReminderItems = fruits
            .filter { $0.id != id }
            .map(\.reminderItem)

        withAnimation(.easeInOut(duration: 0.2)) {
            modelContext.insert(archiveEntry)
            modelContext.delete(fruit)
        }

        try? modelContext.save()

        Task {
            await FruitNotificationManager.refreshNotifications(for: remainingReminderItems)
        }
    }
}

#Preview("Filled") {
    StockView(onAddFruit: {})
        .background(AppColorPalette.background)
        .modelContainer(for: [StoredFruit.self, ArchivedFruit.self], inMemory: true)
}

#Preview("Empty") {
    StockView(onAddFruit: {})
        .background(AppColorPalette.background)
        .modelContainer(for: [StoredFruit.self, ArchivedFruit.self], inMemory: true)
}
