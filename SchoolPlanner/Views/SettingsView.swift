import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var theme: ThemeManager
    var body: some View {
        Form {
            Section("Тема") {
                Picker("Тема", selection: $theme.themeRaw) {
                    ForEach(AppTheme.allCases) { t in Text(t.title).tag(t.rawValue) }
                }.pickerStyle(.segmented)
            }
            Section("Палитра") {
                ForEach(Palette.all) { p in
                    Button {
                        theme.paletteId = p.id
                    } label: {
                        HStack {
                            Circle().fill(p.primary).frame(width: 24, height: 24)
                            Circle().fill(p.secondary).frame(width: 24, height: 24)
                            Text(p.name).foregroundStyle(.primary)
                            Spacer()
                            if theme.paletteId == p.id { Image(systemName: "checkmark") }
                        }
                    }
                }
            }
        }.navigationTitle("Настройки")
    }
}
