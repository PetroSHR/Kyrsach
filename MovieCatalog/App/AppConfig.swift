// Reads the TMDB Bearer token from the app's Info.plist.
// Set TMDB_ACCESS_TOKEN in Xcode Build Settings and map it to TMDBAccessToken in Info.plist.
enum AppConfig {
    static var tmdbAccessToken: String {
        Bundle.main.object(forInfoDictionaryKey: "TMDBAccessToken") as? String ?? ""
    }
}
