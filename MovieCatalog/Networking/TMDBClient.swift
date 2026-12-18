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

    func searchMovies(query: String) async throws -> [Movie] {
        let response: TMDBListResponse<Movie> = try await request(.searchMovies(query: query))
        return response.results
    }

    func fetchTVShows(from endpoint: TMDBEndpoint) async throws -> [TVShow] {
        let response: TMDBListResponse<TVShow> = try await request(endpoint)
        return response.results
    }

    func fetchTVShowDetails(id: Int) async throws -> TVShowDetail {
        try await request(.tvShowDetails(id: id))
    }

    func searchTVShows(query: String) async throws -> [TVShow] {
        let response: TMDBListResponse<TVShow> = try await request(.searchTVShows(query: query))
        return response.results
    }

    private func request<Response: Decodable>(_ endpoint: TMDBEndpoint) async throws -> Response {
        let apiKey = AppConfig.tmdbAPIKey.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !apiKey.isEmpty else {
            throw TMDBError.missingAPIKey
        }

        var urlRequest = URLRequest(url: try endpoint.makeURL(apiKey: apiKey))
        urlRequest.httpMethod = "GET"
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
