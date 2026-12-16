import Combine
import Foundation

@MainActor
final class TVShowViewModel: ObservableObject {
    @Published private(set) var popularTVShows: [TVShow] = []
    @Published private(set) var trendingTVShows: [TVShow] = []
    @Published private(set) var isLoading = false
    @Published var errorMessage: String?

    private let client: TMDBClient

    init(client: TMDBClient = .shared) {
        self.client = client
    }

    func loadTVShows() async {
        guard !isLoading else { return }
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            async let popular = client.fetchTVShows(from: .popularTVShows)
            async let trending = client.fetchTVShows(from: .trendingTVShows)
            let (popularResult, trendingResult) = try await (popular, trending)
            try Task.checkCancellation()
            popularTVShows = popularResult
            trendingTVShows = trendingResult
        } catch {
            guard !error.isCancellation else {
                errorMessage = nil
                return
            }
            errorMessage = error.localizedDescription
        }
    }
}

private extension Error {
    var isCancellation: Bool {
        if self is CancellationError { return true }
        return (self as? URLError)?.code == .cancelled
    }
}
