import Foundation

enum TMDBEndpoint {
    case popularMovies
    case trendingMovies
    case movieDetails(id: Int)
    case searchMovies(query: String)
    case popularTVShows
    case trendingTVShows
    case tvShowDetails(id: Int)
    case searchTVShows(query: String)

    private var path: String {
        switch self {
        case .popularMovies:
            return "/3/movie/popular"
        case .trendingMovies:
            return "/3/trending/movie/week"
        case .movieDetails(let id):
            return "/3/movie/\(id)"
        case .searchMovies:
            return "/3/search/movie"
        case .popularTVShows:
            return "/3/tv/popular"
        case .trendingTVShows:
            return "/3/trending/tv/week"
        case .tvShowDetails(let id):
            return "/3/tv/\(id)"
        case .searchTVShows:
            return "/3/search/tv"
        }
    }

    private var searchQuery: String? {
        switch self {
        case .searchMovies(let query), .searchTVShows(let query):
            query
        default:
            nil
        }
    }

    func makeURL(apiKey: String) throws -> URL {
        var components = URLComponents(string: "https://api.themoviedb.org")
        components?.path = path
        var queryItems = [
            URLQueryItem(name: "language", value: "uk-UA"),
            URLQueryItem(name: "api_key", value: apiKey)
        ]
        if let searchQuery {
            queryItems.append(URLQueryItem(name: "query", value: searchQuery))
        }
        components?.queryItems = queryItems

        guard let url = components?.url else {
            throw TMDBError.invalidURL
        }
        return url
    }
}
