import SwiftUI

struct WatchLaterView: View {
    @EnvironmentObject private var store: WatchLaterStore
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        Group {
            if store.movies.isEmpty {
                ContentUnavailableView(
                    "Список порожній",
                    systemImage: "bookmark",
                    description: Text("Збережені фільми з’являться тут.")
                )
            } else {
                List {
                    ForEach(store.movies) { movie in
                        NavigationLink(value: movie) {
                            HStack(spacing: 12) {
                                PosterImageView(path: movie.posterPath, size: "w185")
                                    .frame(width: 56, height: 84)
                                    .clipShape(RoundedRectangle(cornerRadius: 8))
                                VStack(alignment: .leading, spacing: 6) {
                                    Text(movie.title).font(.headline)
                                    Text(movie.year).font(.caption).foregroundStyle(.secondary)
                                }
                            }
                        }
                    }
                    .onDelete { offsets in
                        for index in offsets.sorted(by: >) {
                            store.remove(store.movies[index])
                        }
                    }
                }
                .navigationDestination(for: Movie.self) { movie in
                    MovieDetailView(movie: movie)
                }
            }
        }
        .navigationTitle("Дивитись пізніше")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Готово") { dismiss() }
            }
        }
    }
}

