import Foundation

// Reads the TMDB v3 API key from the app's Info.plist.
enum AppConfig {
    static var tmdbAPIKey: String {
        Bundle.main.object(forInfoDictionaryKey: "TMDBAPIKey") as? String ?? ""
    }
}
