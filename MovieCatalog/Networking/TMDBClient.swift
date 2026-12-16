import Foundation

final class TMDBClient {
    static let shared = TMDBClient()

    private let session: URLSession
    private let decoder: JSONDecoder

    init(session: URLSession = .shared) {
        self.session = session
        self.decoder = JSONDecoder()
    }

    func fetchMovies(from endpoint: TMDBEndpoint) async throws -> [Movie] {
        let response: TMDBListResponse<Movie> = try await request(endpoint)
        return response.results
    }

    func fetchMovieDetails(id: Int) async throws -> MovieDetail {
        try await request(.movieDetails(id: id))
    }

    private func request<Response: Decodable>(_ endpoint: TMDBEndpoint) async throws -> Response {
        let token = AppConfig.tmdbAccessToken.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !token.isEmpty else {
            throw TMDBError.missingAccessToken
        }

        var urlRequest = URLRequest(url: try endpoint.makeURL())
        urlRequest.httpMethod = "GET"
        urlRequest.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        urlRequest.setValue("application/json", forHTTPHeaderField: "Accept")

        let (data, response) = try await session.data(for: urlRequest)
        guard let httpResponse = response as? HTTPURLResponse else {
            throw TMDBError.invalidResponse
        }
        guard (200..<300).contains(httpResponse.statusCode) else {
            throw TMDBError.httpStatus(httpResponse.statusCode)
        }

        do {
            return try decoder.decode(Response.self, from: data)
        } catch {
            throw TMDBError.decoding(error)
        }
    }
}
