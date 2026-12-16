import Foundation

enum TMDBEndpoint {
    case popularMovies
    case trendingMovies
    case movieDetails(id: Int)
    case popularTVShows
    case trendingTVShows
    case tvShowDetails(id: Int)

    private var path: String {
        switch self {
        case .popularMovies:
            return "/3/movie/popular"
        case .trendingMovies:
            return "/3/trending/movie/week"
        case .movieDetails(let id):
            return "/3/movie/\(id)"
        case .popularTVShows:
            return "/3/tv/popular"
        case .trendingTVShows:
            return "/3/trending/tv/week"
        case .tvShowDetails(let id):
            return "/3/tv/\(id)"
        }
    }

    func makeURL(apiKey: String) throws -> URL {
        var components = URLComponents(string: "https://api.themoviedb.org")
        components?.path = path
        components?.queryItems = [
            URLQueryItem(name: "language", value: "uk-UA"),
            URLQueryItem(name: "api_key", value: apiKey)
        ]

        guard let url = components?.url else {
            throw TMDBError.invalidURL
        }
        return url
    }
}
