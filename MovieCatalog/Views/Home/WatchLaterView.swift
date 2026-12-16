import SwiftUI

struct WatchLaterView: View {
    @EnvironmentObject private var store: WatchLaterStore
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        Group {
            if store.items.isEmpty {
                ContentUnavailableView(
                    "Список порожній",
                    systemImage: "bookmark",
                    description: Text("Збережені фільми й серіали з’являться тут.")
                )
            } else {
                List {
                    ForEach(store.items) { item in
                        NavigationLink(value: item) {
                            row(for: item)
                        }
                    }
                    .onDelete(perform: deleteItems)
                }
                .navigationDestination(for: WatchLaterItem.self) { item in
                    switch item {
                    case .movie(let movie):
                        MovieDetailView(movie: movie)
                    case .tvShow(let show):
                        TVShowDetailView(show: show)
                    }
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

    @ViewBuilder
    private func row(for item: WatchLaterItem) -> some View {
        switch item {
        case .movie(let movie):
            mediaRow(title: movie.title, year: movie.year, posterPath: movie.posterPath, type: "Фільм")
        case .tvShow(let show):
            mediaRow(title: show.name, year: show.year, posterPath: show.posterPath, type: "Серіал")
        }
    }

    private func mediaRow(title: String, year: String, posterPath: String?, type: String) -> some View {
        HStack(spacing: 12) {
            PosterImageView(path: posterPath, size: "w185")
                .frame(width: 56, height: 84)
                .clipShape(RoundedRectangle(cornerRadius: 8))
            VStack(alignment: .leading, spacing: 6) {
                Text(title).font(.headline)
                HStack(spacing: 8) {
                    Text(type)
                    if !year.isEmpty { Text(year) }
                }
                .font(.caption)
                .foregroundStyle(.secondary)
            }
        }
    }

    private func deleteItems(at offsets: IndexSet) {
        let items = store.items
        for index in offsets.sorted(by: >) {
            switch items[index] {
            case .movie(let movie): store.remove(movie)
            case .tvShow(let show): store.remove(show)
            }
        }
    }
}
