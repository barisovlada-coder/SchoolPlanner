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

    static let ocean = Palette(id: "ocean", name: "Океан",
        primary: Color(hex: 0x2E86FF), secondary: Color(hex: 0x00D4FF),
        background: Color(hex: 0xF5F8FF), card: .white,
        textPrimary: Color(hex: 0x0A1A33), textSecondary: Color(hex: 0x5A6B85))

    static let sunset = Palette(id: "sunset", name: "Закат",
        primary: Color(hex: 0xFF6B6B), secondary: Color(hex: 0xFFB347),
        background: Color(hex: 0xFFF7F2), card: .white,
        textPrimary: Color(hex: 0x2A1414), textSecondary: Color(hex: 0x7A5555))

    static let forest = Palette(id: "forest", name: "Лес",
        primary: Color(hex: 0x2E7D32), secondary: Color(hex: 0x81C784),
        background: Color(hex: 0xF4FBF4), card: .white,
        textPrimary: Color(hex: 0x102412), textSecondary: Color(hex: 0x4E6B50))

    static let darkViolet = Palette(id: "violet", name: "Неон",
        primary: Color(hex: 0x9B5CFF), secondary: Color(hex: 0x00E5FF),
        background: Color(hex: 0x0E0B1A), card: Color(hex: 0x1A1630),
        textPrimary: Color(hex: 0xF2EEFF), textSecondary: Color(hex: 0xA79FD0))

    static let all: [Palette] = [.ocean, .sunset, .forest, .darkViolet]
    static func by(_ id: String) -> Palette { all.first { $0.id == id } ?? .ocean }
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
