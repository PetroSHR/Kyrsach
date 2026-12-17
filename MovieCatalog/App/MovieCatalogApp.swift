import SwiftUI

@main
struct MovieCatalogApp: App {
    @StateObject private var watchLaterStore = WatchLaterStore()
    @StateObject private var appearanceStore = AppearanceStore()

    var body: some Scene {
        WindowGroup {
            HomeView()
                .environmentObject(watchLaterStore)
                .environmentObject(appearanceStore)
                .preferredColorScheme(appearanceStore.colorScheme)
        }
    }
}

@MainActor
final class AppearanceStore: ObservableObject {
    private static let storageKey = "isDarkAppearanceEnabled"

    @Published private(set) var isDarkMode: Bool

    var colorScheme: ColorScheme {
        isDarkMode ? .dark : .light
    }

    init() {
        if let savedValue = UserDefaults.standard.object(forKey: Self.storageKey) as? Bool {
            isDarkMode = savedValue
        } else {
            isDarkMode = true
        }
    }

    func setDarkMode(_ isDarkMode: Bool) {
        self.isDarkMode = isDarkMode
        UserDefaults.standard.set(isDarkMode, forKey: Self.storageKey)
    }
}
