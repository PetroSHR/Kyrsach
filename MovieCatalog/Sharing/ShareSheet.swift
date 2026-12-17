import SwiftUI
import UIKit
import Foundation

struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }

    func updateUIViewController(_ controller: UIActivityViewController, context: Context) {}
}

enum MediaShareFileExporter {
    private static let attribution = "This product uses the TMDB API but is not endorsed or certified by TMDB."

    static func movieFile(for movie: Movie, details: MovieDetail?) throws -> URL {
        let title = movie.title
        let year = year(from: details?.releaseDate, fallback: movie.releaseDate)
        let genres = details?.genres.map(\.name).joined(separator: " · ") ?? ""
        let overview = details?.overview.nonEmpty ?? movie.overview.nonEmpty ?? "Опис відсутній."

        return try writeFile(
            title: title,
            identifier: movie.id,
            content: makeContent(
                title: title,
                kind: "Фільм",
                year: year,
                rating: movie.voteAverage,
                genres: genres,
                overview: overview
            )
        )
    }

    static func tvShowFile(for show: TVShow, details: TVShowDetail?) throws -> URL {
        let title = show.name
        let year = year(from: details?.firstAirDate, fallback: show.firstAirDate)
        let genres = details?.genres.map(\.name).joined(separator: " · ") ?? ""
        let overview = details?.overview.nonEmpty ?? show.overview.nonEmpty ?? "Опис відсутній."

        return try writeFile(
            title: title,
            identifier: show.id,
            content: makeContent(
                title: title,
                kind: "Серіал",
                year: year,
                rating: show.voteAverage,
                genres: genres,
                overview: overview
            )
        )
    }

    private static func makeContent(
        title: String,
        kind: String,
        year: String,
        rating: Double,
        genres: String,
        overview: String
    ) -> String {
        """
        # \(title)

        Тип: \(kind)
        Рік: \(year.isEmpty ? "Не вказано" : year)
        Рейтинг TMDB: \(String(format: "%.1f", rating))/10
        Жанри: \(genres.isEmpty ? "Не вказано" : genres)

        Опис:
        \(overview)

        Джерело даних: TMDB
        \(attribution)
        """
    }

    private static func writeFile(title: String, identifier: Int, content: String) throws -> URL {
        let safeTitle = title
            .replacingOccurrences(of: "[^\\p{L}\\p{N}-]+", with: "_", options: .regularExpression)
            .trimmingCharacters(in: CharacterSet(charactersIn: "_"))
        let fileName = "\(safeTitle.isEmpty ? "media" : safeTitle)-\(identifier).txt"
        let fileURL = FileManager.default.temporaryDirectory.appendingPathComponent(fileName)
        try content.write(to: fileURL, atomically: true, encoding: .utf8)
        return fileURL
    }

    private static func year(from primaryDate: String?, fallback: String?) -> String {
        let date = primaryDate ?? fallback ?? ""
        return String(date.prefix(4))
    }
}

private extension String {
    var nonEmpty: String? {
        isEmpty ? nil : self
    }
}
