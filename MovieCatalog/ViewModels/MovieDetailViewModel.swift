import Combine
import Foundation

@MainActor
final class MovieDetailViewModel: ObservableObject {
    @Published private(set) var details: MovieDetail?
    @Published private(set) var isLoading = false
    @Published var errorMessage: String?

    private let movieID: Int
    private let client: TMDBClient

    init(movieID: Int, client: TMDBClient = .shared) {
        self.movieID = movieID
        self.client = client
    }

    func loadDetails() async {
        guard details == nil, !isLoading else { return }
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            details = try await client.fetchMovieDetails(id: movieID)
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

