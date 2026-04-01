import SwiftUI

struct AppCapsuleChip: View {
    let title: String
    let leadingStage: FruitRipeness?
    let isSelected: Bool
    let allowsTextCompression: Bool
    let fillsAvailableWidth: Bool
    let fontSize: CGFloat
    let contentSpacing: CGFloat
    let horizontalPadding: CGFloat
    let indicatorSize: CGFloat
    let height: CGFloat
    let action: () -> Void

    init(
        title: String,
        leadingStage: FruitRipeness? = nil,
        isSelected: Bool,
        allowsTextCompression: Bool = false,
        fillsAvailableWidth: Bool = false,
        fontSize: CGFloat = 17,
        contentSpacing: CGFloat = 8,
        horizontalPadding: CGFloat = 16,
        indicatorSize: CGFloat = 18,
        height: CGFloat = 40,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.leadingStage = leadingStage
        self.isSelected = isSelected
        self.allowsTextCompression = allowsTextCompression
        self.fillsAvailableWidth = fillsAvailableWidth
        self.fontSize = fontSize
        self.contentSpacing = contentSpacing
        self.horizontalPadding = horizontalPadding
        self.indicatorSize = indicatorSize
        self.height = height
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: contentSpacing) {
                if let leadingStage {
                    StockStageIndicator(stage: leadingStage, size: indicatorSize)
                }

                Text(title)
                    .appFont(.sfProDisplaySemiBold, size: fontSize)
                    .foregroundStyle(AppColorPalette.brandWhite)
                    .lineLimit(1)
                    .minimumScaleFactor(allowsTextCompression ? 0.7 : 1)
                    .allowsTightening(allowsTextCompression)
            }
            .frame(maxWidth: fillsAvailableWidth ? .infinity : nil)
            .padding(.horizontal, horizontalPadding)
            .frame(height: height)
            .background(backgroundFill)
            .clipShape(Capsule())
            .fixedSize(horizontal: !fillsAvailableWidth, vertical: false)
        }
        .buttonStyle(.plain)
        .frame(maxWidth: fillsAvailableWidth ? .infinity : nil)
    }

    @ViewBuilder
    private var backgroundFill: some View {
        if isSelected {
            Capsule()
                .fill(AppColorPalette.brandAccent)
        } else {
            Capsule()
                .fill(AppGradientPalette.chipAndCard)
        }
    }
}

struct StockFilterChip: View {
    let filter: StockFilter
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        AppCapsuleChip(
            title: filter.title,
            leadingStage: filter.stage,
            isSelected: isSelected,
            action: action
        )
    }
}

#Preview {
    HStack {
        StockFilterChip(filter: .all, isSelected: true) {}
        StockFilterChip(filter: .firm, isSelected: false) {}
        StockFilterChip(filter: .ready, isSelected: false) {}
        StockFilterChip(filter: .overripe, isSelected: false) {}
    }
    .padding()
    .background(AppColorPalette.background)
}
