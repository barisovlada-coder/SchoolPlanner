import SwiftUI

@main
struct SchoolPlannerApp: App {
    @StateObject var store = ScheduleStore()
    @StateObject var theme = ThemeManager()

    var body: some Scene {
        WindowGroup {
            TabView {
                HomeView().tabItem { Label("Сейчас", systemImage: "clock") }
                SettingsView().tabItem { Label("Настройки", systemImage: "gearshape") }
            }
            .environmentObject(store)
            .environmentObject(theme)
            .preferredColorScheme(theme.theme.colorScheme)
        }
    }
}
