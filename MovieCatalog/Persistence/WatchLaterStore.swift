import Combine
import Foundation

@MainActor
final class WatchLaterStore: ObservableObject {
    @Published private(set) var movies: [Movie] = []
    @Published private(set) var tvShows: [TVShow] = []

    private let moviesStorageKey = "watchLaterMovies"
    private let tvShowsStorageKey = "watchLaterTVShows"

    var items: [WatchLaterItem] {
        movies.map(WatchLaterItem.movie) + tvShows.map(WatchLaterItem.tvShow)
    }

    init() {
        guard let data = UserDefaults.standard.data(forKey: moviesStorageKey),
              let savedMovies = try? JSONDecoder().decode([Movie].self, from: data) else {
            loadTVShows()
            return
        }
        movies = savedMovies
        loadTVShows()
    }

    func contains(_ movie: Movie) -> Bool {
        movies.contains { $0.id == movie.id }
    }

    func contains(_ show: TVShow) -> Bool {
        tvShows.contains { $0.id == show.id }
    }

    func toggle(_ movie: Movie) {
        if contains(movie) {
            movies.removeAll { $0.id == movie.id }
        } else {
            movies.append(movie)
        }
        persistMovies()
    }

    func toggle(_ show: TVShow) {
        if contains(show) {
            tvShows.removeAll { $0.id == show.id }
        } else {
            tvShows.append(show)
        }
        persistTVShows()
    }

    func remove(_ movie: Movie) {
        movies.removeAll { $0.id == movie.id }
        persistMovies()
    }

    func remove(_ show: TVShow) {
        tvShows.removeAll { $0.id == show.id }
        persistTVShows()
    }

    private func loadTVShows() {
        guard let data = UserDefaults.standard.data(forKey: tvShowsStorageKey),
              let savedTVShows = try? JSONDecoder().decode([TVShow].self, from: data) else {
            return
        }
        tvShows = savedTVShows
    }

    private func persistMovies() {
        guard let data = try? JSONEncoder().encode(movies) else { return }
        UserDefaults.standard.set(data, forKey: moviesStorageKey)
    }

    private func persistTVShows() {
        guard let data = try? JSONEncoder().encode(tvShows) else { return }
        UserDefaults.standard.set(data, forKey: tvShowsStorageKey)
    }
}

enum WatchLaterItem: Identifiable, Hashable {
    case movie(Movie)
    case tvShow(TVShow)

    var id: String {
        switch self {
        case .movie(let movie): "movie-\(movie.id)"
        case .tvShow(let show): "tv-\(show.id)"
        }
    }
}

