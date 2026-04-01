import SwiftData
import SwiftUI
import UIKit

private enum AddFruitCoordinateSpace {
    static let root = "AddFruitRoot"
}

private struct NameFieldFramePreferenceKey: PreferenceKey {
    static var defaultValue: CGRect = .zero

    static func reduce(value: inout CGRect, nextValue: () -> CGRect) {
        let nextFrame = nextValue()
        if nextFrame != .zero {
            value = nextFrame
        }
    }
}

fileprivate enum AddFruitLayout {
    static let horizontalPadding: CGFloat = 15
    static let topPadding: CGFloat = 8
    static let bottomPadding: CGFloat = 24
    static let sectionSpacing: CGFloat = 14
    static let sectionInnerPadding: CGFloat = 16
    static let sectionCornerRadius: CGFloat = 28
    static let fieldCornerRadius: CGFloat = 18
    static let fieldHeight: CGFloat = 44
    static let photoSize: CGFloat = 160
    static let addButtonHeight: CGFloat = 52
    static let dropdownTopInset: CGFloat = 8
    static let dropdownMaxHeight: CGFloat = 252
    static let chipSpacing: CGFloat = 8
    static let chipHorizontalPadding: CGFloat = 16
    static let chipIndicatorSize: CGFloat = 18
    static let chipIndicatorSpacing: CGFloat = 8
    static let chipBaseFontSize: CGFloat = 17
}

private struct AddFruitStatusChipMetrics {
    let fontSize: CGFloat
    let horizontalPadding: CGFloat
    let indicatorSize: CGFloat
    let contentSpacing: CGFloat
    let rowSpacing: CGFloat
}

private extension Calendar {
    static var addFruit: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.locale = Locale(identifier: "en_US_POSIX")
        calendar.firstWeekday = 1
        return calendar
    }
}

struct AddFruitView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \StoredFruit.createdAt, order: .reverse) private var storedFruits: [StoredFruit]

    @State private var selectedName = ""
    @State private var selectedDate: Date?
    @State private var selectedStage: FruitRipeness = .firm
    @State private var photoData: Data?

    @State private var isNameDropdownPresented = false
    @State private var isCalendarPresented = false
    @State private var isPhotoSourceDialogPresented = false
    @State private var isCustomNameAlertPresented = false

    @State private var activePhotoSource: PhotoPickerSource?
    @State private var displayedMonth = Calendar.addFruit.startOfDay(for: .now)
    @State private var nameFieldFrame: CGRect = .zero
    @State private var customFruitName = ""
    @State private var sessionCustomFruitNames: [String] = []

    private let calendar = Calendar.addFruit

    var body: some View {
        ZStack(alignment: .topLeading) {
            AppColorPalette.background
                .ignoresSafeArea()

            VStack(spacing: 0) {
                header
                    .padding(.horizontal, AddFruitLayout.horizontalPadding)
                    .padding(.top, AddFruitLayout.topPadding)

                GeometryReader { proxy in
                    ScrollView(.vertical, showsIndicators: false) {
                        VStack(spacing: AddFruitLayout.sectionSpacing) {
                            photoPickerButton

                            nameSection

                            dateSection

                            statusSection

                            Spacer(minLength: 0)

                            addProductButton
                        }
                        .frame(
                            maxWidth: .infinity,
                            minHeight: max(
                                proxy.size.height - AddFruitLayout.sectionSpacing - AddFruitLayout.bottomPadding,
                                0
                            ),
                            alignment: .top
                        )
                        .padding(.horizontal, AddFruitLayout.horizontalPadding)
                        .padding(.top, AddFruitLayout.sectionSpacing)
                        .padding(.bottom, AddFruitLayout.bottomPadding)
                    }
                }
            }

            if isNameDropdownPresented {
                overlayDismissLayer
                nameDropdownOverlay
            }
        }
        .coordinateSpace(name: AddFruitCoordinateSpace.root)
        .toolbar(.hidden, for: .navigationBar)
        .onPreferenceChange(NameFieldFramePreferenceKey.self) { frame in
            nameFieldFrame = frame
        }
        .confirmationDialog(
            "Upload from gallery or take a photo?",
            isPresented: $isPhotoSourceDialogPresented,
            titleVisibility: .visible
        ) {
            if UIImagePickerController.isSourceTypeAvailable(.photoLibrary) {
                Button("Gallery") {
                    activePhotoSource = .library
                }
            }

            if UIImagePickerController.isSourceTypeAvailable(.camera) {
                Button("Take Photo") {
                    activePhotoSource = .camera
                }
            }

            Button("Cancel", role: .cancel) {}
        }
        .fullScreenCover(item: $activePhotoSource) { source in
            SystemImagePicker(sourceType: source.sourceType) { image in
                guard let image else {
                    return
                }

                photoData = image.jpegData(compressionQuality: 0.88)
            }
            .ignoresSafeArea()
        }
        .alert("Add Custom Fruit", isPresented: $isCustomNameAlertPresented) {
            TextField("Fruit name", text: $customFruitName)

            Button("Cancel", role: .cancel) {
                customFruitName = ""
            }

            Button("OK") {
                applyCustomFruitName()
            }
        } message: {
            Text("Add your own fruit name.")
        }
    }

    private var header: some View {
        HStack {
            Button {
                dismiss()
            } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(AppColorPalette.brandWhite)
                    .frame(width: 28, height: 28)
            }
            .buttonStyle(.plain)

            Spacer()

            Text("Add Fruit")
                .appFont(.sfProDisplaySemiBold, size: 17)
                .foregroundStyle(AppColorPalette.brandWhite)

            Spacer()

            Color.clear
                .frame(width: 28, height: 28)
        }
        .frame(height: 28)
        .padding(.top, 6)
    }

    private var photoPickerButton: some View {
        Button {
            closeTransientUI()
            isPhotoSourceDialogPresented = true
        } label: {
            ZStack {
                if let selectedImage {
                    Image(uiImage: selectedImage)
                        .resizable()
                        .scaledToFill()
                        .frame(width: AddFruitLayout.photoSize, height: AddFruitLayout.photoSize)
                        .overlay(
                            RoundedRectangle(cornerRadius: 40, style: .continuous)
                                .fill(Color.black.opacity(0.22))
                        )
                } else {
                    RoundedRectangle(cornerRadius: 40, style: .continuous)
                        .fill(AppColorPalette.addPlaceholder)
                }

                Image(systemName: "square.and.arrow.up")
                    .font(.system(size: 28, weight: .medium))
                    .foregroundStyle(AppColorPalette.brandWhite)
            }
            .frame(width: AddFruitLayout.photoSize, height: AddFruitLayout.photoSize)
            .clipShape(RoundedRectangle(cornerRadius: 40, style: .continuous))
        }
        .buttonStyle(.plain)
        .frame(maxWidth: .infinity)
    }

    private var nameSection: some View {
        AddFruitSectionCard(title: "Name fruit") {
            Button {
                closeCalendar()
                withAnimation(.easeInOut(duration: 0.2)) {
                    isNameDropdownPresented.toggle()
                }
            } label: {
                inputField(
                    title: selectedName.isEmpty ? "Name" : selectedName,
                    isPlaceholder: selectedName.isEmpty,
                    trailingSystemImage: isNameDropdownPresented ? "chevron.up" : "chevron.down"
                )
            }
            .buttonStyle(.plain)
            .background(
                GeometryReader { proxy in
                    Color.clear
                        .preference(
                            key: NameFieldFramePreferenceKey.self,
                            value: proxy.frame(in: .named(AddFruitCoordinateSpace.root))
                        )
                }
            )
        }
    }

    private var dateSection: some View {
        AddFruitSectionCard(title: "Date") {
            VStack(spacing: 12) {
                Button {
                    closeDropdown()
                    displayedMonth = startOfMonth(for: selectedDate ?? .now)

                    withAnimation(.easeInOut(duration: 0.2)) {
                        isCalendarPresented.toggle()
                    }
                } label: {
                    inputField(
                        title: selectedDateText,
                        isPlaceholder: selectedDate == nil,
                        trailingSystemImage: "calendar"
                    )
                }
                .buttonStyle(.plain)

                if isCalendarPresented {
                    AddFruitCalendarView(
                        selectedDate: $selectedDate,
                        displayedMonth: $displayedMonth
                    ) {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            isCalendarPresented = false
                        }
                    }
                }
            }
        }
    }

    private var statusSection: some View {
        AddFruitSectionCard(title: "Status") {
            GeometryReader { proxy in
                let metrics = statusChipMetrics(for: proxy.size.width)

                HStack(spacing: metrics.rowSpacing) {
                    ForEach(FruitRipeness.allCases) { stage in
                        AppCapsuleChip(
                            title: stage.title,
                            leadingStage: stage,
                            isSelected: selectedStage == stage,
                            fillsAvailableWidth: true,
                            fontSize: metrics.fontSize,
                            contentSpacing: metrics.contentSpacing,
                            horizontalPadding: metrics.horizontalPadding,
                            indicatorSize: metrics.indicatorSize
                        ) {
                            withAnimation(.easeInOut(duration: 0.2)) {
                                selectedStage = stage
                            }
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .frame(height: 40)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private var addProductButton: some View {
        Button {
            addFruit()
        } label: {
            Text("Add Product")
                .appFont(.sfProMedium, size: 17)
                .foregroundStyle(AppColorPalette.brandWhite)
                .frame(maxWidth: .infinity)
                .frame(height: AddFruitLayout.addButtonHeight)
                .background(
                    Capsule()
                        .fill(AppColorPalette.brandAccent)
                )
        }
        .buttonStyle(.plain)
        .padding(.top, 26)
        .opacity(isAddProductEnabled ? 1 : 0.56)
        .disabled(!isAddProductEnabled)
    }

    private var overlayDismissLayer: some View {
        Color.black.opacity(0.001)
            .ignoresSafeArea()
            .contentShape(Rectangle())
            .onTapGesture {
                closeDropdown()
            }
    }

    private var nameDropdownOverlay: some View {
        VStack(spacing: 0) {
            Button {
                closeDropdown()
                isCustomNameAlertPresented = true
            } label: {
                HStack {
                    Text("+ Add custom...")
                        .appFont(.sfProMedium, size: 17)
                        .foregroundStyle(AppColorPalette.brandWhite)

                    Spacer()
                }
                .padding(.horizontal, 16)
                .frame(height: 50)
            }
            .buttonStyle(.plain)

            Divider()
                .overlay(AppColorPalette.divider)

            ScrollView(.vertical, showsIndicators: true) {
                VStack(spacing: 0) {
                    ForEach(availableFruitItems) { item in
                        Button {
                            selectedName = item.name
                            closeDropdown()
                        } label: {
                            HStack {
                                Text(item.name)
                                    .appFont(.sfProDisplaySemiBold, size: 17)
                                    .foregroundStyle(AppColorPalette.brandWhite)

                                Spacer()
                            }
                            .padding(.horizontal, 16)
                            .frame(height: 48)
                        }
                        .buttonStyle(.plain)

                        if item != availableFruitItems.last {
                            Divider()
                                .overlay(AppColorPalette.divider)
                        }
                    }
                }
            }
            .frame(maxHeight: AddFruitLayout.dropdownMaxHeight)
        }
        .frame(width: nameFieldFrame.width)
        .background(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(AppColorPalette.overlaySurface)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .stroke(AppColorPalette.divider, lineWidth: 1)
        )
        .shadow(color: Color.black.opacity(0.22), radius: 20, y: 10)
        .offset(
            x: nameFieldFrame.minX,
            y: nameFieldFrame.maxY + AddFruitLayout.dropdownTopInset
        )
        .zIndex(10)
    }

    private var selectedDateText: String {
        guard let selectedDate else {
            return "XX.XX.XX"
        }

        return Self.dateFormatter.string(from: selectedDate)
    }

    private var selectedImage: UIImage? {
        guard let photoData else {
            return nil
        }

        return UIImage(data: photoData)
    }

    private var isAddProductEnabled: Bool {
        !selectedName.isEmpty && selectedDate != nil
    }

    private var availableFruitItems: [FruitCatalogItem] {
        let allNames = FruitCatalog.presetNames + sessionCustomFruitNames + storedFruits.map(\.name)
        var seen = Set<String>()

        return allNames.compactMap { rawName in
            let normalizedName = normalize(rawName)
            guard !normalizedName.isEmpty else {
                return nil
            }

            let key = normalizedName.lowercased()
            guard seen.insert(key).inserted else {
                return nil
            }

            if let catalogItem = FruitCatalog.item(for: normalizedName) {
                return catalogItem
            }

            return FruitCatalogItem(
                name: normalizedName,
                emoji: FruitCatalog.emoji(for: normalizedName)
            )
        }
    }

    private func inputField(
        title: String,
        isPlaceholder: Bool,
        trailingSystemImage: String
    ) -> some View {
        HStack(spacing: 12) {
            Text(title)
                .appFont(.sfProDisplaySemiBold, size: 17)
                .foregroundStyle(isPlaceholder ? AppColorPalette.mutedText : AppColorPalette.brandWhite)
                .lineLimit(1)

            Spacer(minLength: 0)

            Image(systemName: trailingSystemImage)
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(AppColorPalette.brandWhite.opacity(0.88))
        }
        .padding(.horizontal, 16)
        .frame(height: AddFruitLayout.fieldHeight)
        .background(
            RoundedRectangle(cornerRadius: AddFruitLayout.fieldCornerRadius, style: .continuous)
                .fill(AppColorPalette.formField)
        )
    }

    private func statusChipMetrics(for availableWidth: CGFloat) -> AddFruitStatusChipMetrics {
        let stageCount = CGFloat(FruitRipeness.allCases.count)
        guard stageCount > 0 else {
            return AddFruitStatusChipMetrics(
                fontSize: AddFruitLayout.chipBaseFontSize,
                horizontalPadding: AddFruitLayout.chipHorizontalPadding,
                indicatorSize: AddFruitLayout.chipIndicatorSize,
                contentSpacing: AddFruitLayout.chipIndicatorSpacing,
                rowSpacing: AddFruitLayout.chipSpacing
            )
        }

        let titleWidths = FruitRipeness.allCases
            .map(\.title)
            .map { title in
                let attributes: [NSAttributedString.Key: Any] = [
                    .font: AppFontStyle.sfProDisplaySemiBold.uiFont(size: AddFruitLayout.chipBaseFontSize)
                ]
                return ceil((title as NSString).size(withAttributes: attributes).width)
            }

        let totalSpacing = AddFruitLayout.chipSpacing * (stageCount - 1)
        let perChipWidth = (availableWidth - totalSpacing) / stageCount
        let longestTitleWidth = titleWidths.max() ?? 0
        let requiredChipWidthAtBase = longestTitleWidth
            + (AddFruitLayout.chipHorizontalPadding * 2)
            + AddFruitLayout.chipIndicatorSize
            + AddFruitLayout.chipIndicatorSpacing

        guard requiredChipWidthAtBase > 0, perChipWidth > 0 else {
            return AddFruitStatusChipMetrics(
                fontSize: AddFruitLayout.chipBaseFontSize,
                horizontalPadding: AddFruitLayout.chipHorizontalPadding,
                indicatorSize: AddFruitLayout.chipIndicatorSize,
                contentSpacing: AddFruitLayout.chipIndicatorSpacing,
                rowSpacing: AddFruitLayout.chipSpacing
            )
        }

        let scale = min((perChipWidth - 1) / requiredChipWidthAtBase, 1)

        return AddFruitStatusChipMetrics(
            fontSize: floor(AddFruitLayout.chipBaseFontSize * scale * 10) / 10,
            horizontalPadding: floor(AddFruitLayout.chipHorizontalPadding * scale * 10) / 10,
            indicatorSize: floor(AddFruitLayout.chipIndicatorSize * scale * 10) / 10,
            contentSpacing: floor(AddFruitLayout.chipIndicatorSpacing * scale * 10) / 10,
            rowSpacing: floor(AddFruitLayout.chipSpacing * scale * 10) / 10
        )
    }

    private func addFruit() {
        guard isAddProductEnabled, let selectedDate else {
            return
        }

        let fruit = StoredFruit(
            name: selectedName,
            stage: selectedStage,
            selectedDate: selectedDate,
            photoData: photoData
        )

        modelContext.insert(fruit)
        try? modelContext.save()

        let reminderItems = storedFruits.map(\.reminderItem) + [fruit.reminderItem]
        Task {
            await FruitNotificationManager.refreshNotifications(for: reminderItems)
        }

        dismiss()
    }

    private func applyCustomFruitName() {
        let normalizedName = normalize(customFruitName)
        guard !normalizedName.isEmpty else {
            customFruitName = ""
            return
        }

        if !sessionCustomFruitNames.contains(where: { $0.caseInsensitiveCompare(normalizedName) == .orderedSame }) {
            sessionCustomFruitNames.append(normalizedName)
        }

        selectedName = normalizedName
        customFruitName = ""
    }

    private func normalize(_ value: String) -> String {
        value
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .localizedCapitalized
    }

    private func closeTransientUI() {
        closeDropdown()
        closeCalendar()
    }

    private func closeDropdown() {
        withAnimation(.easeInOut(duration: 0.2)) {
            isNameDropdownPresented = false
        }
    }

    private func closeCalendar() {
        withAnimation(.easeInOut(duration: 0.2)) {
            isCalendarPresented = false
        }
    }

    private func startOfMonth(for date: Date) -> Date {
        calendar.date(from: calendar.dateComponents([.year, .month], from: date)) ?? date
    }

    private static let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "dd.MM.yyyy"
        return formatter
    }()
}

struct AddFruitSectionCard<Content: View>: View {
    let title: String
    let content: Content

    init(title: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .appFont(.sfProDisplaySemiBold, size: 17)
                .foregroundStyle(AppColorPalette.brandWhite)

            content
        }
        .padding(AddFruitLayout.sectionInnerPadding)
        .background(
            RoundedRectangle(cornerRadius: AddFruitLayout.sectionCornerRadius, style: .continuous)
                .fill(AppColorPalette.formPanel)
        )
    }
}

struct AddFruitCalendarView: View {
    @Binding var selectedDate: Date?
    @Binding var displayedMonth: Date

    let onSelect: () -> Void

    private let calendar = Calendar.addFruit

    private var monthDays: [Date?] {
        guard let monthInterval = calendar.dateInterval(of: .month, for: displayedMonth),
              let dayRange = calendar.range(of: .day, in: .month, for: monthInterval.start) else {
            return []
        }

        let firstDayWeekday = calendar.component(.weekday, from: monthInterval.start)
        let leadingDays = (firstDayWeekday - calendar.firstWeekday + 7) % 7

        var dates = Array<Date?>(repeating: nil, count: leadingDays)
        dates += dayRange.compactMap { day in
            calendar.date(byAdding: .day, value: day - 1, to: monthInterval.start)
        }

        while dates.count % 7 != 0 {
            dates.append(nil)
        }

        return dates
    }

    var body: some View {
        VStack(spacing: 14) {
            HStack {
                Text(Self.monthFormatter.string(from: displayedMonth))
                    .appFont(.sfProDisplaySemiBold, size: 17)
                    .foregroundStyle(AppColorPalette.brandWhite)

                Spacer()

                HStack(spacing: 16) {
                    Button {
                        shiftMonth(by: -1)
                    } label: {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(AppColorPalette.brandAccent)
                    }
                    .buttonStyle(.plain)

                    Button {
                        shiftMonth(by: 1)
                    } label: {
                        Image(systemName: "chevron.right")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(AppColorPalette.brandAccent)
                    }
                    .buttonStyle(.plain)
                }
            }

            HStack {
                ForEach(Self.weekdaySymbols, id: \.self) { symbol in
                    Text(symbol)
                        .appFont(.sfProMedium, size: 10)
                        .foregroundStyle(AppColorPalette.mutedText)
                        .frame(maxWidth: .infinity)
                }
            }

            LazyVGrid(
                columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 7),
                spacing: 10
            ) {
                ForEach(Array(monthDays.enumerated()), id: \.offset) { _, date in
                    if let date {
                        Button {
                            selectedDate = date
                            onSelect()
                        } label: {
                            Text("\(calendar.component(.day, from: date))")
                                .appFont(.sfProMedium, size: 17)
                                .foregroundStyle(AppColorPalette.brandWhite)
                                .frame(width: 34, height: 34)
                                .background(
                                    Circle()
                                        .fill(
                                            isSelected(date)
                                                ? AppColorPalette.brandAccent
                                                : Color.clear
                                        )
                                )
                        }
                        .buttonStyle(.plain)
                        .frame(maxWidth: .infinity)
                    } else {
                        Color.clear
                            .frame(height: 34)
                    }
                }
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(AppColorPalette.formField)
        )
    }

    private func shiftMonth(by value: Int) {
        guard let shiftedMonth = calendar.date(byAdding: .month, value: value, to: displayedMonth) else {
            return
        }

        displayedMonth = startOfMonth(for: shiftedMonth)
    }

    private func startOfMonth(for date: Date) -> Date {
        calendar.date(from: calendar.dateComponents([.year, .month], from: date)) ?? date
    }

    private func isSelected(_ date: Date) -> Bool {
        guard let selectedDate else {
            return false
        }

        return calendar.isDate(selectedDate, inSameDayAs: date)
    }

    private static let weekdaySymbols = ["SUN", "MON", "TUE", "WED", "THU", "FRI", "SAT"]

    private static let monthFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "LLLL yyyy"
        return formatter
    }()
}
