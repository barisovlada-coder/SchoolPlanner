import SwiftUI

enum AppTheme: String, CaseIterable, Identifiable {
    case system, light, dark
    var id: String { rawValue }
    var title: String {
        switch self { case .system: "Системная"; case .light: "Светлая"; case .dark: "Тёмная" }
    }
    var colorScheme: ColorScheme? {
        switch self { case .system: nil; case .light: .light; case .dark: .dark }
    }
}

struct Palette: Identifiable, Equatable {
    let id: String
    let name: String
    let primary: Color
    let secondary: Color
    let background: Color
    let card: Color
    let textPrimary: Color
    let textSecondary: Color

    static let midnight = Palette(
        id: "midnight", name: "Midnight",
        primary: Color(hex: 0x7C5CFF), secondary: Color(hex: 0x3DD6FF),
        background: Color(hex: 0x0B0A14), card: Color(hex: 0x161428),
        textPrimary: Color(hex: 0xF2EFFF), textSecondary: Color(hex: 0x9A94C0)
    )

    static let ocean = Palette(
        id: "ocean", name: "Океан",
        primary: Color(hex: 0x2E86FF), secondary: Color(hex: 0x00D4FF),
        background: Color(hex: 0x06121F), card: Color(hex: 0x0E1E33),
        textPrimary: Color(hex: 0xF0F7FF), textSecondary: Color(hex: 0x8FA8C7)
    )

    static let aurora = Palette(
        id: "aurora", name: "Аврора",
        primary: Color(hex: 0x00C9A7), secondary: Color(hex: 0x9CFF57),
        background: Color(hex: 0x07120F), card: Color(hex: 0x10221D),
        textPrimary: Color(hex: 0xECFFF8), textSecondary: Color(hex: 0x86B5A8)
    )

    static let sunset = Palette(
        id: "sunset", name: "Закат",
        primary: Color(hex: 0xFF6B6B), secondary: Color(hex: 0xFFB347),
        background: Color(hex: 0x1A0C0C), card: Color(hex: 0x2B1616),
        textPrimary: Color(hex: 0xFFF4EE), textSecondary: Color(hex: 0xD2A5A5)
    )

    static let all: [Palette] = [.midnight, .ocean, .aurora, .sunset]
    static func by(_ id: String) -> Palette { all.first { $0.id == id } ?? .midnight }
}

extension Color {
    init(hex: UInt32) {
        self.init(.sRGB,
                  red: Double((hex >> 16) & 0xFF) / 255,
                  green: Double((hex >> 8) & 0xFF) / 255,
                  blue: Double(hex & 0xFF) / 255,
                  opacity: 1)
    }
}
