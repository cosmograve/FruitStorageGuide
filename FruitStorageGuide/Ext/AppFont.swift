import SwiftUI
import UIKit

extension Font {
    enum AppFontStyle: CaseIterable {
        case sfProDisplaySemiBold
        case sfProDisplayMedium
        case sfProMedium
        case sfProSemiBold
        case sfProDisplayRegular
        case sfProDisplayBold

        fileprivate var fallbackWeight: Font.Weight {
            switch self {
            case .sfProDisplaySemiBold, .sfProSemiBold:
                return .semibold
            case .sfProDisplayMedium, .sfProMedium:
                return .medium
            case .sfProDisplayRegular:
                return .regular
            case .sfProDisplayBold:
                return .bold
            }
        }

        fileprivate var fallbackUIFontWeight: UIFont.Weight {
            switch self {
            case .sfProDisplaySemiBold, .sfProSemiBold:
                return .semibold
            case .sfProDisplayMedium, .sfProMedium:
                return .medium
            case .sfProDisplayRegular:
                return .regular
            case .sfProDisplayBold:
                return .bold
            }
        }

        fileprivate var fontCandidates: [String] {
            switch self {
            case .sfProDisplaySemiBold:
                return [
                    "SFProDisplay-Semibold",
                    "SF Pro Display Semibold",
                    "SFProDisplay-SemiBold"
                ]
            case .sfProDisplayMedium:
                return [
                    "SFProDisplay-Medium",
                    "SF Pro Display Medium"
                ]
            case .sfProMedium:
                return [
                    "SFProText-Medium",
                    "SF Pro Text Medium",
                    "SFPro-Medium",
                    "SFProDisplay-Medium"
                ]
            case .sfProSemiBold:
                return [
                    "SFProText-Semibold",
                    "SF Pro Text Semibold",
                    "SFPro-Semibold",
                    "SFProDisplay-Semibold"
                ]
            case .sfProDisplayRegular:
                return [
                    "SFProDisplay-Regular",
                    "SF Pro Display Regular"
                ]
            case .sfProDisplayBold:
                return [
                    "SFProDisplay-Bold",
                    "SF Pro Display Bold"
                ]
            }
        }
    }

    fileprivate static func resolvedFontName(for style: AppFontStyle, size: CGFloat) -> String? {
        style.fontCandidates.first(where: { UIFont(name: $0, size: size) != nil })
    }

    static func sfPro(_ size: CGFloat, _ style: AppFontStyle) -> Font {
        if let fontName = resolvedFontName(for: style, size: size) {
            return .custom(fontName, size: size)
        }

        return .system(size: size, weight: style.fallbackWeight, design: .default)
    }

    static func sfProDisplaySemiBold(_ size: CGFloat) -> Font {
        sfPro(size, .sfProDisplaySemiBold)
    }

    static func sfProDisplayMedium(_ size: CGFloat) -> Font {
        sfPro(size, .sfProDisplayMedium)
    }

    static func sfProMedium(_ size: CGFloat) -> Font {
        sfPro(size, .sfProMedium)
    }

    static func sfProSemiBold(_ size: CGFloat) -> Font {
        sfPro(size, .sfProSemiBold)
    }

    static func sfProDisplayRegular(_ size: CGFloat) -> Font {
        sfPro(size, .sfProDisplayRegular)
    }

    static func sfProDisplayBold(_ size: CGFloat) -> Font {
        sfPro(size, .sfProDisplayBold)
    }
}

typealias AppFontStyle = Font.AppFontStyle

extension AppFontStyle {
    func uiFont(size: CGFloat) -> UIFont {
        if let fontName = Font.resolvedFontName(for: self, size: size),
           let font = UIFont(name: fontName, size: size) {
            return font
        }

        return UIFont.systemFont(ofSize: size, weight: fallbackUIFontWeight)
    }

    func swiftUIFont(size: CGFloat) -> Font {
        Font.sfPro(size, self)
    }
}

extension View {
    func appFont(_ style: AppFontStyle, size: CGFloat) -> some View {
        font(style.swiftUIFont(size: size))
    }
}
