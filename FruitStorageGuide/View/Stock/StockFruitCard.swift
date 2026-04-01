import UIKit
import SwiftUI

struct SwipeableStockCard: View {
    let fruit: StockFruitCardItem
    let onAdvance: () -> Void
    let onDelete: () -> Void

    @State private var restingOffset: CGFloat = 0
    @State private var dragStartOffset: CGFloat = 0
    @State private var isDraggingHorizontally = false
    @State private var isPerformingAction = false

    private let leadingActionWidth: CGFloat = 76
    private let trailingActionWidth: CGFloat = 96
    private let snapAnimation = Animation.spring(response: 0.24, dampingFraction: 0.88)

    var body: some View {
        ZStack {
            backgroundActions

            StockFruitCard(fruit: fruit)
                .offset(x: restingOffset)
        }
        .contentShape(Rectangle())
        .gesture(dragGesture)
    }

    private var maximumLeadingOffset: CGFloat {
        fruit.stage.next == nil ? 0 : leadingActionWidth
    }

    private var actionBackgroundFill: Color {
        isRevealingTrailingAction ? AppColorPalette.brandAccent : Color(hex: "171E49")
    }

    private var isRevealingTrailingAction: Bool {
        restingOffset < 0
    }

    private var backgroundActions: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 40, style: .continuous)
                .fill(actionBackgroundFill)

            HStack(spacing: 0) {
                if let next = fruit.stage.next {
                    Button {
                        performAfterClosingCard(onAdvance)
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: "arrow.right")
                                .font(.system(size: 14, weight: .bold))

                            StockStageIndicator(stage: next, size: 16)
                        }
                        .foregroundStyle(AppColorPalette.brandWhite)
                        .frame(width: leadingActionWidth)
                        .frame(maxHeight: .infinity)
                    }
                    .buttonStyle(.plain)
                    .disabled(isPerformingAction)
                }

                Spacer(minLength: 0)

                Button {
                    performAfterClosingCard(onDelete)
                } label: {
                    VStack(spacing: 10) {
                        Image(systemName: "trash")
                            .font(.system(size: 20, weight: .medium))

                        Text("Delete")
                            .appFont(.sfProMedium, size: 15)
                    }
                    .foregroundStyle(AppColorPalette.brandWhite)
                    .frame(width: trailingActionWidth)
                    .frame(maxHeight: .infinity)
                }
                .buttonStyle(.plain)
                .disabled(isPerformingAction)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }

    private var dragGesture: some Gesture {
        DragGesture(minimumDistance: 12, coordinateSpace: .local)
            .onChanged { value in
                guard shouldHandleHorizontalDrag(for: value) else {
                    return
                }

                if !isDraggingHorizontally {
                    isDraggingHorizontally = true
                    dragStartOffset = restingOffset
                }

                restingOffset = clampedOffset(dragStartOffset + value.translation.width)
            }
            .onEnded { value in
                defer {
                    isDraggingHorizontally = false
                }

                guard isDraggingHorizontally else {
                    return
                }

                let proposed = clampedOffset(dragStartOffset + value.predictedEndTranslation.width)

                withAnimation(snapAnimation) {
                    restingOffset = snappedOffset(for: proposed)
                }
            }
    }

    private func closeCard() {
        withAnimation(snapAnimation) {
            restingOffset = 0
        }
    }

    private func performAfterClosingCard(_ action: @escaping () -> Void) {
        guard !isPerformingAction else {
            return
        }

        isPerformingAction = true
        dragStartOffset = 0
        isDraggingHorizontally = false

        withAnimation(snapAnimation) {
            restingOffset = 0
        }

        Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(180))
            action()
            isPerformingAction = false
        }
    }

    private func shouldHandleHorizontalDrag(for value: DragGesture.Value) -> Bool {
        guard !isPerformingAction else {
            return false
        }

        return abs(value.translation.width) > abs(value.translation.height)
    }

    private func clampedOffset(_ proposed: CGFloat) -> CGFloat {
        max(min(proposed, maximumLeadingOffset), -trailingActionWidth)
    }

    private func snappedOffset(for proposed: CGFloat) -> CGFloat {
        if proposed > leadingActionWidth * 0.45 && fruit.stage.next != nil {
            return leadingActionWidth
        }

        if proposed < -trailingActionWidth * 0.45 {
            return -trailingActionWidth
        }

        return 0
    }
}

struct StockFruitCard: View {
    let fruit: StockFruitCardItem

    var body: some View {
        VStack(spacing: 16) {
            StockFruitPhotoView(
                imageData: fruit.photoData,
                style: fruit.photoStyle,
                placeholderIcon: fruit.placeholderIcon
            )
                .frame(height: 116)
                .padding(.top, 20)
                .padding(.horizontal, 20)

            HStack(spacing: 10) {
                Text(fruit.name)
                    .appFont(.sfProDisplaySemiBold, size: 20)
                    .foregroundStyle(AppColorPalette.brandWhite)
                    .lineLimit(1)

                Spacer(minLength: 0)

                StockStageIndicator(stage: fruit.stage, size: 18)
            }
            .padding(.horizontal, 18)
            .padding(.bottom, 20)
        }
        .frame(maxWidth: .infinity)
        .background(AppGradientPalette.chipAndCard)
        .clipShape(RoundedRectangle(cornerRadius: 40, style: .continuous))
        .shadow(color: Color(hex: "00144D", opacity: 0.35), radius: 18, y: 8)
    }
}

struct StockFruitPhotoView: View {
    let imageData: Data?
    let style: FruitPhotoStyle
    let placeholderIcon: String

    var body: some View {
        GeometryReader { proxy in
            ZStack {
                if let image = fruitImage {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                        .frame(width: proxy.size.width, height: proxy.size.height)
                } else {
                    RoundedRectangle(cornerRadius: 31, style: .continuous)
                        .fill(style.background)

                    ForEach(Array(style.accentColors.enumerated()), id: \.offset) { index, color in
                        Circle()
                            .fill(color.opacity(index == 1 ? 0.55 : 0.8))
                            .frame(
                                width: proxy.size.width * (index == 1 ? 0.64 : 0.48),
                                height: proxy.size.width * (index == 1 ? 0.64 : 0.48)
                            )
                            .offset(offset(for: index, in: proxy.size))
                            .blur(radius: index == 1 ? 6 : 0)
                    }

                    Text(placeholderIcon)
                        .font(.system(size: min(proxy.size.width * 0.46, 58)))
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 31, style: .continuous))
        }
    }

    private var fruitImage: UIImage? {
        guard let imageData else {
            return nil
        }

        return UIImage(data: imageData)
    }

    private func offset(for index: Int, in size: CGSize) -> CGSize {
        switch index {
        case 0:
            return CGSize(width: -size.width * 0.18, height: -size.height * 0.14)
        case 1:
            return CGSize(width: size.width * 0.2, height: -size.height * 0.1)
        default:
            return CGSize(width: 0, height: size.height * 0.2)
        }
    }
}

struct StockStageIndicator: View {
    let stage: FruitRipeness
    let size: CGFloat

    var body: some View {
        Circle()
            .fill(stage.gradient)
            .frame(width: size, height: size)
            .shadow(color: indicatorShadowColor, radius: 6)
    }

    private var indicatorShadowColor: Color {
        switch stage {
        case .firm:
            return Color(hex: "2EEA32", opacity: 0.45)
        case .ready:
            return Color(hex: "FFD51E", opacity: 0.42)
        case .overripe:
            return Color(hex: "FF2D2D", opacity: 0.4)
        }
    }
}
