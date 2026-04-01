import SwiftData
import SwiftUI
import UserNotifications

private enum StatLayout {
    static let topPadding: CGFloat = 12
    static let horizontalPadding: CGFloat = 16
    static let cardSpacing: CGFloat = 16
    static let cardCornerRadius: CGFloat = 28
    static let cardInnerPadding: CGFloat = 18
    static let settingsRowSpacing: CGFloat = 18
    static let bottomPadding: CGFloat = 110
}

private enum FruitCategoryGroup: CaseIterable, Identifiable {
    case citrus
    case berries
    case stoneFruits

    var id: Self { self }

    var title: String {
        switch self {
        case .citrus:
            return "Citrus"
        case .berries:
            return "Berries"
        case .stoneFruits:
            return "Stone Fruits"
        }
    }

    var color: Color {
        switch self {
        case .citrus:
            return AppColorPalette.citrus
        case .berries:
            return AppColorPalette.berries
        case .stoneFruits:
            return AppColorPalette.stoneFruits
        }
    }

    static func resolve(for fruitName: String) -> Self? {
        let canonicalName = FruitCatalog.item(for: fruitName)?.name ?? fruitName

        switch canonicalName {
        case "Orange", "Mandarin", "Lemon", "Lime", "Pomelo", "Grapefruit":
            return .citrus
        case "Strawberry", "Grapes", "Cherry", "Sweet Cherry", "Bilberry", "Blueberry", "Raspberry":
            return .berries
        case "Avocado", "Apple", "Banana", "Kiwi", "Peach", "Pear", "Melon", "Watermelon",
             "Pineapple", "Mango", "Nectarine", "Green Apple", "Green Kiwi", "Gold Kiwi",
             "Apricot", "Yellow Pear", "Red Apple":
            return .stoneFruits
        default:
            return nil
        }
    }
}

private struct CategoryUsageRow: Identifiable {
    let category: FruitCategoryGroup
    let count: Int
    let progress: CGFloat

    var id: FruitCategoryGroup { category }
}

private struct StatSummary {
    let totalTracked: Int
    let efficiency: Int?
    let usageRows: [CategoryUsageRow]

    init(activeFruits: [StoredFruit], archivedFruits: [ArchivedFruit]) {
        func spoilageDate(for selectedDate: Date, calendar: Calendar) -> Date {
            calendar.date(byAdding: .day, value: 1, to: calendar.startOfDay(for: selectedDate))
                ?? selectedDate
        }

        totalTracked = activeFruits.count + archivedFruits.count

        let now = Date()
        let calendar = Calendar.current
        let handledInTimeCount = archivedFruits.filter { archivedFruit in
            archivedFruit.archivedAt < spoilageDate(for: archivedFruit.selectedDate, calendar: calendar)
        }.count
        let overdueArchivedCount = archivedFruits.filter { archivedFruit in
            archivedFruit.archivedAt >= spoilageDate(for: archivedFruit.selectedDate, calendar: calendar)
        }.count
        let overdueActiveCount = activeFruits.filter { activeFruit in
            now >= spoilageDate(for: activeFruit.selectedDate, calendar: calendar)
        }.count
        let efficiencySampleSize = handledInTimeCount + overdueArchivedCount + overdueActiveCount

        if efficiencySampleSize == 0 {
            efficiency = nil
        } else {
            efficiency = Int((Double(handledInTimeCount) / Double(efficiencySampleSize) * 100).rounded())
        }

        let windowStart = Calendar.current.date(byAdding: .day, value: -30, to: .now) ?? .now
        let recentArchivedFruits = archivedFruits.filter { $0.archivedAt >= windowStart }

        let counts = recentArchivedFruits.reduce(into: [FruitCategoryGroup: Int]()) { result, fruit in
            guard let category = FruitCategoryGroup.resolve(for: fruit.name) else {
                return
            }

            result[category, default: 0] += 1
        }

        let maxCount = max(counts.values.max() ?? 0, 1)

        usageRows = FruitCategoryGroup.allCases.map { category in
            let count = counts[category, default: 0]
            return CategoryUsageRow(
                category: category,
                count: count,
                progress: CGFloat(count) / CGFloat(maxCount)
            )
        }
    }

    var hasTrackedFruit: Bool {
        totalTracked > 0
    }

    var hasUsageData: Bool {
        usageRows.contains { $0.count > 0 }
    }
}

struct StatView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \StoredFruit.createdAt, order: .reverse) private var fruits: [StoredFruit]
    @Query(sort: \ArchivedFruit.archivedAt, order: .reverse) private var archivedFruits: [ArchivedFruit]
    @AppStorage(FruitNotificationManager.notificationsEnabledKey) private var notificationsEnabled = false

    @State private var notificationsAlertMessage: String?

    private var summary: StatSummary {
        StatSummary(activeFruits: fruits, archivedFruits: archivedFruits)
    }

    var body: some View {
        VStack(spacing: 0) {
            header
                .padding(.horizontal, StatLayout.horizontalPadding)
                .padding(.top, StatLayout.topPadding)

            ScrollView(.vertical, showsIndicators: false) {
                VStack(alignment: .leading, spacing: StatLayout.cardSpacing) {
                    metricsCard
                    efficiencyCard
                    usageCard
                    settingsTitle
                    settingsCard
                }
                .padding(.horizontal, StatLayout.horizontalPadding)
                .padding(.top, StatLayout.cardSpacing)
                .padding(.bottom, StatLayout.bottomPadding)
            }
        }
        .background(AppColorPalette.background)
        .task {
            await syncNotificationState()
            cleanupExpiredArchive()
        }
        .alert("Notifications", isPresented: notificationsAlertPresentedBinding) {
            Button("OK", role: .cancel) {
                notificationsAlertMessage = nil
            }
        } message: {
            Text(notificationsAlertMessage ?? "")
        }
    }

    private var header: some View {
        Text("Stats & Settings")
            .appFont(.sfProDisplaySemiBold, size: 17)
            .foregroundStyle(AppColorPalette.brandWhite)
            .frame(maxWidth: .infinity)
            .padding(.top, 4)
    }

    private var metricsCard: some View {
        StatHighlightCard(
            eyebrow: "METRICS",
            value: summary.hasTrackedFruit ? "\(summary.totalTracked)" : "-",
            subtitle: summary.hasTrackedFruit
                ? "Total fruits tracked"
                : "Add your first fruit to see stats",
            assetName: "StatsMetricsIllustration"
        )
    }

    private var efficiencyCard: some View {
        StatHighlightCard(
            eyebrow: "EFFICIENCY",
            value: summary.efficiency.map { "\($0)%" } ?? "-%",
            subtitle: summary.efficiency == nil
                ? "Eat fruit at peak ripeness to boost this."
                : "Eaten at peak ripeness",
            assetName: "StatsEffectIllustration"
        )
    }

    private var usageCard: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Usage by Category")
                        .appFont(.sfProDisplayBold, size: 28)
                        .foregroundStyle(AppColorPalette.brandWhite)

                    Text(summary.hasUsageData ? "Last 30 days distribution" : "Your favorite fruit groups will appear here.")
                        .appFont(.sfProMedium, size: 15)
                        .foregroundStyle(AppColorPalette.mutedText)
                }

                Spacer(minLength: 16)

                Image(systemName: "chart.bar.fill")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(AppColorPalette.tabInactive)
                    .padding(.top, 6)
            }

            if summary.hasUsageData {
                VStack(spacing: 18) {
                    ForEach(summary.usageRows) { row in
                        if row.count > 0 {
                            StatUsageRowView(row: row)
                        }
                    }
                }
            } else {
                VStack(spacing: 18) {
                    ForEach(FruitCategoryGroup.allCases) { category in
                        StatUsagePlaceholderRow(color: category.color)
                    }
                }
            }
        }
        .padding(StatLayout.cardInnerPadding)
        .background(
            RoundedRectangle(cornerRadius: StatLayout.cardCornerRadius, style: .continuous)
                .fill(AppGradientPalette.chipAndCard)
        )
    }

    private var settingsTitle: some View {
        Text("Settings")
            .appFont(.sfProDisplayBold, size: 22)
            .foregroundStyle(AppColorPalette.brandWhite)
            .padding(.top, 2)
    }

    private var settingsCard: some View {
        VStack(spacing: StatLayout.settingsRowSpacing) {
            HStack(spacing: 14) {
                StatSettingsIcon(systemName: "bell.fill")

                VStack(alignment: .leading, spacing: 3) {
                    Text("1-Day Notifications")
                        .appFont(.sfProDisplaySemiBold, size: 17)
                        .foregroundStyle(AppColorPalette.brandWhite)

                    Text("Alert me at peak ripeness")
                        .appFont(.sfProMedium, size: 15)
                        .foregroundStyle(AppColorPalette.mutedText)
                }

                Spacer(minLength: 12)

                Toggle("", isOn: notificationToggleBinding)
                    .labelsHidden()
                    .tint(Color(hex: "52E36B"))
            }

            HStack(spacing: 14) {
                StatSettingsIcon(systemName: "archivebox.fill")

                VStack(alignment: .leading, spacing: 3) {
                    Text("Archive Cleanup")
                        .appFont(.sfProDisplaySemiBold, size: 17)
                        .foregroundStyle(AppColorPalette.brandWhite)

                    Text("Auto-delete data older than 90 days")
                        .appFont(.sfProMedium, size: 15)
                        .foregroundStyle(AppColorPalette.mutedText)
                }

                Spacer(minLength: 12)

                Button {
                    clearArchive()
                } label: {
                    Text("Clear")
                        .appFont(.sfProDisplaySemiBold, size: 15)
                        .foregroundStyle(AppColorPalette.brandWhite)
                        .padding(.horizontal, 20)
                        .frame(height: 30)
                        .background(
                            Capsule()
                                .fill(AppColorPalette.brandAccent)
                        )
                }
                .buttonStyle(.plain)
                .opacity(archivedFruits.isEmpty ? 0.45 : 1)
                .disabled(archivedFruits.isEmpty)
            }
        }
        .padding(StatLayout.cardInnerPadding)
        .background(
            RoundedRectangle(cornerRadius: StatLayout.cardCornerRadius, style: .continuous)
                .fill(AppGradientPalette.chipAndCard)
        )
    }

    private var notificationToggleBinding: Binding<Bool> {
        Binding(
            get: { notificationsEnabled },
            set: { newValue in
                if newValue {
                    Task {
                        await enableNotifications()
                    }
                } else {
                    notificationsEnabled = false
                    Task {
                        await FruitNotificationManager.refreshNotifications(for: [])
                    }
                }
            }
        )
    }

    private var notificationsAlertPresentedBinding: Binding<Bool> {
        Binding(
            get: { notificationsAlertMessage != nil },
            set: { isPresented in
                if !isPresented {
                    notificationsAlertMessage = nil
                }
            }
        )
    }

    @MainActor
    private func enableNotifications() async {
        let status = await FruitNotificationManager.authorizationStatus()
        let isAuthorized: Bool

        switch status {
        case .authorized, .provisional, .ephemeral:
            isAuthorized = true
        case .notDetermined:
            isAuthorized = await FruitNotificationManager.requestAuthorization()
        default:
            isAuthorized = false
        }

        guard isAuthorized else {
            notificationsEnabled = false
            notificationsAlertMessage = "Allow notifications in system settings to receive ripeness reminders."
            return
        }

        notificationsEnabled = true
        await FruitNotificationManager.refreshNotifications(for: fruits.map(\.reminderItem))
    }

    @MainActor
    private func syncNotificationState() async {
        let status = await FruitNotificationManager.authorizationStatus()
        let isAuthorized = status == .authorized || status == .provisional || status == .ephemeral

        if notificationsEnabled && !isAuthorized {
            notificationsEnabled = false
        }
    }

    private func cleanupExpiredArchive() {
        guard let cutoffDate = Calendar.current.date(byAdding: .day, value: -90, to: .now) else {
            return
        }

        let expiredEntries = archivedFruits.filter { $0.archivedAt < cutoffDate }
        guard !expiredEntries.isEmpty else {
            return
        }

        expiredEntries.forEach(modelContext.delete)
        try? modelContext.save()
    }

    private func clearArchive() {
        guard !archivedFruits.isEmpty else {
            return
        }

        archivedFruits.forEach(modelContext.delete)
        try? modelContext.save()
    }
}

private struct StatHighlightCard: View {
    let eyebrow: String
    let value: String
    let subtitle: String
    let assetName: String

    var body: some View {
        HStack(alignment: .top, spacing: 16) {
            VStack(alignment: .leading, spacing: 6) {
                Text(eyebrow)
                    .appFont(.sfProDisplaySemiBold, size: 17)
                    .foregroundStyle(Color(hex: "9CD1FF"))

                Text(value)
                    .appFont(.sfProDisplayBold, size: 40)
                    .foregroundStyle(AppColorPalette.brandWhite)

                Text(subtitle)
                    .appFont(.sfProDisplayRegular, size: 17)
                    .foregroundStyle(AppColorPalette.mutedText)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer(minLength: 8)

            Image(assetName)
                .resizable()
                .scaledToFit()
            .frame(width: 92, height: 92)
        }
        .padding(StatLayout.cardInnerPadding)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: StatLayout.cardCornerRadius, style: .continuous)
                .fill(AppGradientPalette.chipAndCard)
        )
    }
}

private struct StatUsageRowView: View {
    let row: CategoryUsageRow

    var body: some View {
        VStack(alignment: .leading, spacing: 9) {
            HStack {
                Text(row.category.title)
                    .appFont(.sfProDisplaySemiBold, size: 17)
                    .foregroundStyle(AppColorPalette.brandWhite)

                Spacer()

                Text("\(row.count) pcs")
                    .appFont(.sfProMedium, size: 17)
                    .foregroundStyle(AppColorPalette.tabInactive)
            }

            GeometryReader { proxy in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(Color.white.opacity(0.12))

                    Capsule()
                        .fill(row.category.color)
                        .frame(width: max(proxy.size.width * row.progress, 6))
                }
            }
            .frame(height: 4)
        }
    }
}

private struct StatUsagePlaceholderRow: View {
    let color: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                RoundedRectangle(cornerRadius: 5, style: .continuous)
                    .fill(Color.white.opacity(0.45))
                    .frame(width: 72, height: 18)

                Spacer()

                RoundedRectangle(cornerRadius: 5, style: .continuous)
                    .fill(Color.white.opacity(0.45))
                    .frame(width: 34, height: 18)
            }

            VStack(alignment: .leading, spacing: 5) {
                Circle()
                    .fill(color)
                    .frame(width: 4, height: 4)

                Capsule()
                    .fill(Color.white.opacity(0.12))
                    .frame(height: 4)
            }
        }
    }
}

private struct StatSettingsIcon: View {
    let systemName: String

    var body: some View {
        ZStack {
            Circle()
                .fill(Color(hex: "041846"))
                .frame(width: 24, height: 24)

            Circle()
                .fill(Color(hex: "0181FF"))
                .frame(width: 16, height: 16)

            Image(systemName: systemName)
                .font(.system(size: 8, weight: .bold))
                .foregroundStyle(AppColorPalette.background)
        }
    }
}

#Preview("Stats Empty") {
    StatView()
        .background(AppColorPalette.background)
        .modelContainer(for: [StoredFruit.self, ArchivedFruit.self], inMemory: true)
}
