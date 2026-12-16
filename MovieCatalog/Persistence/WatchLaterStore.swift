import Combine
import Foundation

@MainActor
final class WatchLaterStore: ObservableObject {
    @Published private(set) var movies: [Movie] = []

    private let storageKey = "watchLaterMovies"

    init() {
        guard let data = UserDefaults.standard.data(forKey: storageKey),
              let savedMovies = try? JSONDecoder().decode([Movie].self, from: data) else {
            return
        }
        movies = savedMovies
    }

    func contains(_ movie: Movie) -> Bool {
        movies.contains { $0.id == movie.id }
    }

    func toggle(_ movie: Movie) {
        if contains(movie) {
            movies.removeAll { $0.id == movie.id }
        } else {
            movies.append(movie)
        }
        persist()
    }

    func remove(_ movie: Movie) {
        movies.removeAll { $0.id == movie.id }
        persist()
    }

    private func persist() {
        guard let data = try? JSONEncoder().encode(movies) else { return }
        UserDefaults.standard.set(data, forKey: storageKey)
    }
}

