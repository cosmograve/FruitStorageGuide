import SwiftUI

extension Color {
    init(hex: String, opacity: Double = 1) {
        let sanitizedHex = hex
            .trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
            .uppercased()

        var value: UInt64 = 0
        Scanner(string: sanitizedHex).scanHexInt64(&value)

        let red: Double
        let green: Double
        let blue: Double
        let alpha: Double

        switch sanitizedHex.count {
        case 3:
            red = Double((value >> 8) * 17) / 255
            green = Double(((value >> 4) & 0xF) * 17) / 255
            blue = Double((value & 0xF) * 17) / 255
            alpha = opacity
        case 6:
            red = Double((value >> 16) & 0xFF) / 255
            green = Double((value >> 8) & 0xFF) / 255
            blue = Double(value & 0xFF) / 255
            alpha = opacity
        case 8:
            red = Double((value >> 24) & 0xFF) / 255
            green = Double((value >> 16) & 0xFF) / 255
            blue = Double((value >> 8) & 0xFF) / 255
            alpha = Double(value & 0xFF) / 255 * opacity
        default:
            red = 0
            green = 0
            blue = 0
            alpha = opacity
        }

        self.init(.sRGB, red: red, green: green, blue: blue, opacity: alpha)
    }
}

enum AppColorPalette {
    static let background = Color(hex: "01071A")
    static let brandWhite = Color.white
    static let brandAccent = Color(hex: "FF4000")

    static let tabBar = Color(hex: "00228E")
    static let tabSelectionBackground = Color.white.opacity(0.05)
    static let tabInactive = Color(hex: "BFBBBF")

    static let addPlaceholder = Color(hex: "052280")
    static let formPanel = Color(hex: "0A2C99")
    static let formField = Color(hex: "020A1F")
    static let overlaySurface = Color(hex: "111633")
    static let divider = Color.white.opacity(0.08)
    static let mutedText = Color(hex: "717684")

    static let citrus = Color(hex: "FF8D28")
    static let berries = Color(hex: "CB30E0")
    static let stoneFruits = Color(hex: "00C3D0")
}

enum AppGradientPalette {
    static let chipAndCard = LinearGradient(
        colors: [
            Color(hex: "052280"),
            Color(hex: "01071A")
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let knowledgeDetail = LinearGradient(
        colors: [
            Color(hex: "052280"),
            Color(hex: "01071A")
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let blockRed = LinearGradient(
        colors: [
            Color(hex: "080505"),
            Color(hex: "1A0101")
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}
