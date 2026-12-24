import SwiftUI

final class ThemeManager: ObservableObject {
    @AppStorage("theme") var themeRaw: String = AppTheme.system.rawValue
    @AppStorage("palette") var paletteId: String = Palette.midnight.id
    var theme: AppTheme { AppTheme(rawValue: themeRaw) ?? .system }
    var palette: Palette { Palette.by(paletteId) }
}
