import Combine
import Foundation

@MainActor
final class MediaSearchViewModel: ObservableObject {
    @Published private(set) var movies: [Movie] = []
    @Published private(set) var tvShows: [TVShow] = []
    @Published private(set) var isLoading = false
    @Published private(set) var errorMessage: String?

    private let client: TMDBClient
    private var activeRequestID = UUID()

    init(client: TMDBClient = .shared) {
        self.client = client
    }

    func search(query: String, forTVShows: Bool) async {
        let requestID = UUID()
        activeRequestID = requestID
        isLoading = true
        errorMessage = nil
        defer {
            if activeRequestID == requestID {
                isLoading = false
            }
        }

        do {
            if forTVShows {
                let results = try await client.searchTVShows(query: query)
                try Task.checkCancellation()
                guard activeRequestID == requestID else { return }
                tvShows = results
                movies = []
            } else {
                let results = try await client.searchMovies(query: query)
                try Task.checkCancellation()
                guard activeRequestID == requestID else { return }
                movies = results
                tvShows = []
            }
        } catch {
            guard activeRequestID == requestID else { return }
            if error is CancellationError || (error as? URLError)?.code == .cancelled {
                errorMessage = nil
            } else {
                errorMessage = error.localizedDescription
            }
        }
    }

    func clearResults() {
        activeRequestID = UUID()
        movies = []
        tvShows = []
        isLoading = false
        errorMessage = nil
    }
}
