import Combine
import Foundation

@MainActor
final class TVShowDetailViewModel: ObservableObject {
    @Published private(set) var details: TVShowDetail?
    @Published private(set) var isLoading = false
    @Published var errorMessage: String?

    private let showID: Int
    private let client: TMDBClient

    init(showID: Int, client: TMDBClient = .shared) {
        self.showID = showID
        self.client = client
    }

    func loadDetails() async {
        guard details == nil, !isLoading else { return }
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            let loadedDetails = try await client.fetchTVShowDetails(id: showID)
            try Task.checkCancellation()
            details = loadedDetails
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
