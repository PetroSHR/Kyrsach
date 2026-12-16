import Combine
import Foundation

@MainActor
final class MovieViewModel: ObservableObject {
    @Published private(set) var popularMovies: [Movie] = []
    @Published private(set) var trendingMovies: [Movie] = []
    @Published private(set) var isLoading = false
    @Published var errorMessage: String?

    private let client: TMDBClient

    init(client: TMDBClient = .shared) {
        self.client = client
    }

    func loadMovies() async {
        guard !isLoading else { return }
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            async let popular = client.fetchMovies(from: .popularMovies)
            async let trending = client.fetchMovies(from: .trendingMovies)
            let (popularResult, trendingResult) = try await (popular, trending)
            try Task.checkCancellation()
            popularMovies = popularResult
            trendingMovies = trendingResult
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

