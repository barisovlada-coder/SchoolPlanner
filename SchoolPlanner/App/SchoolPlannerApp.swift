import SwiftUI

@main
struct SchoolPlannerApp: App {
    @StateObject var store = ScheduleStore()
    @StateObject var theme = ThemeManager()
    @StateObject var diary = DiaryService()

    var body: some Scene {
        WindowGroup {
            TabView {
                HomeView().tabItem { Label("Сейчас", systemImage: "clock") }
                DiaryView().tabItem { Label("Дневник", systemImage: "book") }
                SettingsView().tabItem { Label("Настройки", systemImage: "gearshape") }
            }
            .environmentObject(store)
            .environmentObject(theme)
            .environmentObject(diary)
            .preferredColorScheme(theme.theme.colorScheme)
        }
    }
}
