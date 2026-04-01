import SwiftData
import SwiftUI
import UIKit

enum GuideLayout {
    static let horizontalPadding: CGFloat = 18
    static let topPadding: CGFloat = 12
    static let gridSpacing: CGFloat = 16
    static let cardCornerRadius: CGFloat = 30
    static let cardImageCornerRadius: CGFloat = 28
    static let cardInnerPadding: CGFloat = 12
    static let detailSectionSpacing: CGFloat = 14
    static let bottomContentPadding: CGFloat = 120
    static let searchBottomPadding: CGFloat = 90
    static let ripenessChipSpacing: CGFloat = 8
    static let ripenessChipHorizontalPadding: CGFloat = 16
    static let ripenessChipIndicatorSize: CGFloat = 18
    static let ripenessChipIndicatorSpacing: CGFloat = 8
    static let ripenessChipBaseFontSize: CGFloat = 17
    static let ripenessChipHeight: CGFloat = 40
}

private struct GuideRipenessChipMetrics {
    let fontSize: CGFloat
    let horizontalPadding: CGFloat
    let indicatorSize: CGFloat
    let contentSpacing: CGFloat
    let rowSpacing: CGFloat
}

struct GuideView: View {
    @Binding var isSearchPresented: Bool
    let onSelectFruit: (String) -> Void

    @FocusState private var isSearchFieldFocused: Bool
    @State private var searchText = ""

    private let columns = [
        GridItem(.flexible(), spacing: GuideLayout.gridSpacing),
        GridItem(.flexible(), spacing: GuideLayout.gridSpacing)
    ]

    private var fruits: [GuideFruit] {
        GuideFruitCatalog.fruits
    }

    private var filteredFruits: [GuideFruit] {
        let trimmedQuery = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedQuery.isEmpty else {
            return fruits
        }

        return fruits.filter { fruit in
            fruit.name.localizedCaseInsensitiveContains(trimmedQuery)
        }
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            AppColorPalette.background
                .ignoresSafeArea()

            VStack(spacing: 0) {
                header
                    .padding(.horizontal, GuideLayout.horizontalPadding)
                    .padding(.top, GuideLayout.topPadding)

                ScrollView(.vertical, showsIndicators: false) {
                    if filteredFruits.isEmpty {
                        GuideEmptyStateView()
                            .padding(.top, 72)
                            .padding(.bottom, GuideLayout.bottomContentPadding)
                    } else {
                        LazyVGrid(columns: columns, spacing: GuideLayout.gridSpacing) {
                            ForEach(filteredFruits) { fruit in
                                Button {
                                    onSelectFruit(fruit.name)
                                } label: {
                                    GuideFruitCard(fruit: fruit)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.top, 20)
                        .padding(.bottom, GuideLayout.bottomContentPadding)
                    }
                }
                .padding(.horizontal, GuideLayout.horizontalPadding)
            }

            if isSearchPresented {
                searchOverlay
                    .padding(.horizontal, 16)
                    .padding(.bottom, GuideLayout.searchBottomPadding)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                    .zIndex(2)
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        .animation(.easeInOut(duration: 0.22), value: isSearchPresented)
        .onChange(of: isSearchPresented) { _, isPresented in
            if isPresented {
                isSearchFieldFocused = true
            } else {
                isSearchFieldFocused = false
                searchText = ""
            }
        }
    }

    private var header: some View {
        Text("Guide")
            .appFont(.sfProDisplaySemiBold, size: 17)
            .foregroundStyle(AppColorPalette.brandWhite)
            .frame(maxWidth: .infinity)
            .padding(.top, 4)
    }

    private var searchOverlay: some View {
        HStack(spacing: 10) {
            HStack(spacing: 10) {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 18, weight: .medium))
                    .foregroundStyle(AppColorPalette.tabInactive)

                TextField("Find", text: $searchText)
                    .appFont(.sfProDisplaySemiBold, size: 17)
                    .foregroundStyle(AppColorPalette.brandWhite)
                    .focused($isSearchFieldFocused)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()

                if !searchText.isEmpty {
                    Button {
                        searchText = ""
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 18, weight: .medium))
                            .foregroundStyle(AppColorPalette.tabInactive)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 16)
            .frame(height: 48)
            .background(
                Capsule()
                    .fill(AppGradientPalette.chipAndCard)
            )

            Button {
                withAnimation(.easeInOut(duration: 0.22)) {
                    isSearchPresented = false
                }
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(AppColorPalette.brandAccent)
                    .frame(width: 48, height: 48)
                    .background(
                        Circle()
                            .fill(AppGradientPalette.chipAndCard)
                    )
            }
            .buttonStyle(.plain)
        }
    }
}

struct GuideFruitDetailView: View {
    let fruitName: String

    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \FruitGuideNote.updatedAt, order: .reverse) private var notes: [FruitGuideNote]

    @FocusState private var isNoteFieldFocused: Bool
    @State private var selectedStage: FruitRipeness = .firm
    @State private var isEditingNote = false
    @State private var draftNote = ""

    private var fruit: GuideFruit? {
        GuideFruitCatalog.fruit(named: fruitName)
    }

    private var noteRecord: FruitGuideNote? {
        guard let canonicalName = fruit?.name else {
            return nil
        }

        return notes.first { $0.fruitName == canonicalName }
    }

    var body: some View {
        ZStack {
            AppColorPalette.background
                .ignoresSafeArea()

            VStack(spacing: 0) {
                header
                    .padding(.horizontal, 10)
                    .padding(.top, 8)

                ScrollView(.vertical, showsIndicators: false) {
                    VStack(spacing: GuideLayout.detailSectionSpacing) {
                        if let fruit {
                            GuideDetailHeroCard(fruit: fruit)
                            storageCard(for: fruit)
                            warningCard(for: fruit)
                            ripenessCard(for: fruit)
                            notesCard(for: fruit)
                        } else {
                            GuideEmptyStateView(
                                title: "Fruit not found",
                                subtitle: "This guide card is unavailable right now."
                            )
                            .padding(.top, 80)
                        }
                    }
                    .padding(.horizontal, 10)
                    .padding(.top, 16)
                    .padding(.bottom, 40)
                }
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        .onAppear {
            draftNote = noteRecord?.text ?? ""
        }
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

            Text("Details")
                .appFont(.sfProDisplaySemiBold, size: 15)
                .foregroundStyle(AppColorPalette.brandWhite)

            Spacer()

            Color.clear
                .frame(width: 28, height: 28)
        }
    }

    private func storageCard(for fruit: GuideFruit) -> some View {
        GuideInfoCard(
            title: "Storage Tip",
            message: fruit.storageTip,
            titleColor: AppColorPalette.brandWhite,
            iconSystemName: "snowflake",
            iconBackground: Color(hex: "041846"),
            iconForeground: Color(hex: "0181FF"),
            background: AnyShapeStyle(AppGradientPalette.chipAndCard)
        )
    }

    private func warningCard(for fruit: GuideFruit) -> some View {
        GuideInfoCard(
            title: "Warning",
            message: fruit.warning,
            titleColor: AppColorPalette.brandWhite,
            iconSystemName: "exclamationmark.triangle.fill",
            iconBackground: Color(hex: "2E0505"),
            iconForeground: AppColorPalette.brandAccent,
            background: AnyShapeStyle(
                LinearGradient(
                    colors: [Color(hex: "800505"), Color(hex: "1A0101")],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
        )
    }

    private func ripenessCard(for fruit: GuideFruit) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Ripeness Stages")
                .appFont(.sfProDisplaySemiBold, size: 17)
                .foregroundStyle(AppColorPalette.brandWhite)

            GeometryReader { proxy in
                let metrics = ripenessChipMetrics(for: proxy.size.width)

                HStack(spacing: metrics.rowSpacing) {
                    ForEach(FruitRipeness.allCases) { stage in
                        AppCapsuleChip(
                            title: stage.title,
                            leadingStage: stage,
                            isSelected: selectedStage == stage,
                            allowsTextCompression: true,
                            fillsAvailableWidth: true,
                            fontSize: metrics.fontSize,
                            contentSpacing: metrics.contentSpacing,
                            horizontalPadding: metrics.horizontalPadding,
                            indicatorSize: metrics.indicatorSize,
                            height: GuideLayout.ripenessChipHeight
                        ) {
                            withAnimation(.easeInOut(duration: 0.2)) {
                                selectedStage = stage
                            }
                        }
                    }
                }
            }
            .frame(height: GuideLayout.ripenessChipHeight)

            Text(fruit.ripenessNotes[selectedStage] ?? "")
                .appFont(.sfProDisplayRegular, size: 17)
                .foregroundStyle(AppColorPalette.mutedText)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(18)
        .background(
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .fill(AppGradientPalette.chipAndCard)
        )
    }

    private func ripenessChipMetrics(for availableWidth: CGFloat) -> GuideRipenessChipMetrics {
        let stageCount = CGFloat(FruitRipeness.allCases.count)
        guard stageCount > 0 else {
            return GuideRipenessChipMetrics(
                fontSize: GuideLayout.ripenessChipBaseFontSize,
                horizontalPadding: GuideLayout.ripenessChipHorizontalPadding,
                indicatorSize: GuideLayout.ripenessChipIndicatorSize,
                contentSpacing: GuideLayout.ripenessChipIndicatorSpacing,
                rowSpacing: GuideLayout.ripenessChipSpacing
            )
        }

        let titleWidths = FruitRipeness.allCases
            .map(\.title)
            .map { title in
                let attributes: [NSAttributedString.Key: Any] = [
                    .font: AppFontStyle.sfProDisplaySemiBold.uiFont(size: GuideLayout.ripenessChipBaseFontSize)
                ]
                return ceil((title as NSString).size(withAttributes: attributes).width)
            }

        let totalSpacing = GuideLayout.ripenessChipSpacing * (stageCount - 1)
        let perChipWidth = (availableWidth - totalSpacing) / stageCount
        let longestTitleWidth = titleWidths.max() ?? 0
        let requiredChipWidthAtBase = longestTitleWidth
            + (GuideLayout.ripenessChipHorizontalPadding * 2)
            + GuideLayout.ripenessChipIndicatorSize
            + GuideLayout.ripenessChipIndicatorSpacing

        guard requiredChipWidthAtBase > 0, perChipWidth > 0 else {
            return GuideRipenessChipMetrics(
                fontSize: GuideLayout.ripenessChipBaseFontSize,
                horizontalPadding: GuideLayout.ripenessChipHorizontalPadding,
                indicatorSize: GuideLayout.ripenessChipIndicatorSize,
                contentSpacing: GuideLayout.ripenessChipIndicatorSpacing,
                rowSpacing: GuideLayout.ripenessChipSpacing
            )
        }

        let scale = min((perChipWidth - 1) / requiredChipWidthAtBase, 1)

        return GuideRipenessChipMetrics(
            fontSize: floor(GuideLayout.ripenessChipBaseFontSize * scale * 10) / 10,
            horizontalPadding: floor(GuideLayout.ripenessChipHorizontalPadding * scale * 10) / 10,
            indicatorSize: floor(GuideLayout.ripenessChipIndicatorSize * scale * 10) / 10,
            contentSpacing: floor(GuideLayout.ripenessChipIndicatorSpacing * scale * 10) / 10,
            rowSpacing: floor(GuideLayout.ripenessChipSpacing * scale * 10) / 10
        )
    }

    private func notesCard(for fruit: GuideFruit) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 10) {
                ZStack {
                    Circle()
                        .fill(Color(hex: "041846"))
                        .frame(width: 24, height: 24)

                    Image(systemName: "text.alignleft")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(Color(hex: "0181FF"))
                }

                Text("My Notes")
                    .appFont(.sfProDisplayBold, size: 17)
                    .foregroundStyle(AppColorPalette.brandWhite)

                Spacer()

                Button {
                    draftNote = noteRecord?.text ?? ""

                    withAnimation(.easeInOut(duration: 0.2)) {
                        isEditingNote.toggle()
                    }

                    if isEditingNote {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                            isNoteFieldFocused = true
                        }
                    }
                } label: {
                    Image(systemName: noteRecord == nil ? "plus" : "pencil")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundStyle(AppColorPalette.brandWhite)
                        .frame(width: 28, height: 28)
                        .background(
                            Circle()
                                .fill(AppColorPalette.brandAccent)
                        )
                }
                .buttonStyle(.plain)
            }

            if isEditingNote {
                HStack(spacing: 10) {
                    TextField("Note", text: $draftNote, axis: .vertical)
                        .appFont(.sfProDisplayRegular, size: 17)
                        .foregroundStyle(AppColorPalette.brandWhite)
                        .focused($isNoteFieldFocused)
                        .lineLimit(3)

                    if !draftNote.isEmpty {
                        Button {
                            draftNote = ""
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .font(.system(size: 16, weight: .medium))
                                .foregroundStyle(AppColorPalette.tabInactive)
                        }
                        .buttonStyle(.plain)
                    }

                    Button {
                        saveNote(for: fruit)
                    } label: {
                        Image(systemName: "checkmark")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundStyle(AppColorPalette.brandWhite)
                            .frame(width: 36, height: 36)
                            .background(
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .fill(AppColorPalette.brandAccent)
                            )
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(
                    Capsule()
                        .fill(AppColorPalette.formField)
                )
            } else if let noteRecord, !noteRecord.text.isEmpty {
                Text(noteRecord.text)
                    .appFont(.sfProDisplayRegular, size: 17)
                    .foregroundStyle(AppColorPalette.mutedText)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(18)
        .background(
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .fill(AppGradientPalette.chipAndCard)
        )
    }

    private func saveNote(for fruit: GuideFruit) {
        let trimmedNote = draftNote.trimmingCharacters(in: .whitespacesAndNewlines)

        if let noteRecord {
            if trimmedNote.isEmpty {
                modelContext.delete(noteRecord)
            } else {
                noteRecord.text = trimmedNote
                noteRecord.updatedAt = .now
            }
        } else if !trimmedNote.isEmpty {
            modelContext.insert(FruitGuideNote(fruitName: fruit.name, text: trimmedNote))
        }

        try? modelContext.save()

        withAnimation(.easeInOut(duration: 0.2)) {
            isEditingNote = false
        }

        isNoteFieldFocused = false
    }
}

struct GuideFruitCard: View {
    let fruit: GuideFruit

    private enum Layout {
        static let photoHeight: CGFloat = 116
        static let photoHorizontalPadding: CGFloat = 20
        static let photoTopPadding: CGFloat = 20
        static let rowHorizontalPadding: CGFloat = 18
        static let rowBottomPadding: CGFloat = 20
        static let spacing: CGFloat = 16
        static let cornerRadius: CGFloat = 40
        static let imageCornerRadius: CGFloat = 31
    }

    var body: some View {
        VStack(spacing: Layout.spacing) {
            GuideFruitImage(
                imageAssetName: fruit.imageAssetName,
                placeholderIcon: fruit.emoji,
                photoStyle: FruitPhotoStyle.resolved(for: fruit.name),
                cornerRadius: Layout.imageCornerRadius
            )
            .frame(height: Layout.photoHeight)
            .padding(.top, Layout.photoTopPadding)
            .padding(.horizontal, Layout.photoHorizontalPadding)

            HStack(spacing: 10) {
                Text(fruit.name)
                    .appFont(.sfProDisplaySemiBold, size: 20)
                    .foregroundStyle(AppColorPalette.brandWhite)
                    .lineLimit(1)
                    .minimumScaleFactor(0.82)

                Spacer(minLength: 0)
            }
            .padding(.horizontal, Layout.rowHorizontalPadding)
            .padding(.bottom, Layout.rowBottomPadding)
        }
        .frame(maxWidth: .infinity)
        .background(AppGradientPalette.chipAndCard)
        .clipShape(RoundedRectangle(cornerRadius: Layout.cornerRadius, style: .continuous))
        .shadow(color: Color(hex: "00144D", opacity: 0.35), radius: 18, y: 8)
    }
}

struct GuideDetailHeroCard: View {
    let fruit: GuideFruit

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            GuideFruitImage(
                imageAssetName: fruit.imageAssetName,
                placeholderIcon: fruit.emoji,
                photoStyle: FruitPhotoStyle.resolved(for: fruit.name)
            )
            .frame(height: 274)

            LinearGradient(
                colors: [Color.clear, Color.black.opacity(0.66)],
                startPoint: .center,
                endPoint: .bottom
            )

            Text(fruit.name)
                .appFont(.sfProDisplayBold, size: 17)
                .foregroundStyle(AppColorPalette.brandWhite)
                .padding(.leading, 20)
                .padding(.bottom, 22)
        }
        .clipShape(RoundedRectangle(cornerRadius: 36, style: .continuous))
    }
}

struct GuideFruitImage: View {
    let imageAssetName: String?
    let placeholderIcon: String
    let photoStyle: FruitPhotoStyle
    let cornerRadius: CGFloat

    init(
        imageAssetName: String?,
        placeholderIcon: String,
        photoStyle: FruitPhotoStyle,
        cornerRadius: CGFloat = GuideLayout.cardImageCornerRadius
    ) {
        self.imageAssetName = imageAssetName
        self.placeholderIcon = placeholderIcon
        self.photoStyle = photoStyle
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
                            .fill(photoStyle.background)

                        Text(placeholderIcon)
                            .font(.system(size: min(proxy.size.width, proxy.size.height) * 0.34))
                    }
                }
            }
            .clipped()
        }
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
    }
}

struct GuideInfoCard: View {
    let title: String
    let message: String
    let titleColor: Color
    let iconSystemName: String
    let iconBackground: Color
    let iconForeground: Color
    let background: AnyShapeStyle

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 10) {
                ZStack {
                    Circle()
                        .fill(iconBackground)
                        .frame(width: 24, height: 24)

                    Image(systemName: iconSystemName)
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(iconForeground)
                }

                Text(title)
                    .appFont(.sfProDisplayBold, size: 17)
                    .foregroundStyle(titleColor)
            }

            Text(message)
                .appFont(.sfProDisplayRegular, size: 17)
                .foregroundStyle(AppColorPalette.mutedText)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(18)
        .background(
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .fill(background)
        )
    }
}

struct GuideEmptyStateView: View {
    let title: String
    let subtitle: String

    init(
        title: String = "Nothing found",
        subtitle: String = "Try another search and the fruit card will appear here."
    ) {
        self.title = title
        self.subtitle = subtitle
    }

    var body: some View {
        VStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 24, weight: .semibold))
                .foregroundStyle(AppColorPalette.mutedText)

            Text(title)
                .appFont(.sfProDisplayBold, size: 22)
                .foregroundStyle(AppColorPalette.brandWhite)

            Text(subtitle)
                .appFont(.sfProDisplayRegular, size: 17)
                .foregroundStyle(AppColorPalette.mutedText)
                .multilineTextAlignment(.center)
        }
        .padding(.horizontal, 32)
    }
}

#Preview("Guide") {
    GuideView(isSearchPresented: .constant(false)) { _ in }
        .modelContainer(for: [StoredFruit.self, ArchivedFruit.self, FruitGuideNote.self], inMemory: true)
}

#Preview("Guide Detail") {
    NavigationStack {
        GuideFruitDetailView(fruitName: "Mango")
    }
    .modelContainer(for: [StoredFruit.self, ArchivedFruit.self, FruitGuideNote.self], inMemory: true)
}
