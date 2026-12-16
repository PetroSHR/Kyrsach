import SwiftUI

@main
struct MovieCatalogApp: App {
    @StateObject private var watchLaterStore = WatchLaterStore()

    var body: some Scene {
        WindowGroup {
            HomeView()
                .environmentObject(watchLaterStore)
                .preferredColorScheme(.dark)
        }
    }
}
