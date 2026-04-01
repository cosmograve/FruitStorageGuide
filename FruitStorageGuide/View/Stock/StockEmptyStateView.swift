import SwiftUI

struct StockEmptyStateView: View {
    let isCompletelyEmpty: Bool

    private enum Layout {
        static let spacing: CGFloat = 10
        static let iconSize: CGFloat = 24
        static let horizontalPadding: CGFloat = 52
        static let bottomPadding: CGFloat = 110
    }

    var body: some View {
        VStack(spacing: Layout.spacing) {
            Spacer()

            Image(systemName: "shippingbox.fill")
                .font(.system(size: Layout.iconSize, weight: .semibold))
                .foregroundStyle(AppColorPalette.mutedText)

            Text(emptyTitle)
                .appFont(.sfProDisplayBold, size: 22)
                .foregroundStyle(AppColorPalette.brandWhite)
                .multilineTextAlignment(.center)

            Text(emptySubtitle)
                .appFont(.sfProMedium, size: 22)
                .foregroundStyle(AppColorPalette.mutedText)
                .multilineTextAlignment(.center)
                .lineSpacing(2)

            Spacer()
        }
        .padding(.horizontal, Layout.horizontalPadding)
        .padding(.bottom, Layout.bottomPadding)
    }

    private var emptyTitle: String {
        isCompletelyEmpty ? "Your freezer is empty" : "Nothing found"
    }

    private var emptySubtitle: String {
        isCompletelyEmpty
            ? "Start by adding what's in your freezer"
            : "Try another filter or add a new fruit"
    }
}

#Preview {
    StockEmptyStateView(isCompletelyEmpty: true)
        .background(AppColorPalette.background)
}
