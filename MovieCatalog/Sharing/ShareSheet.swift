import Foundation
import SwiftUI
import UniformTypeIdentifiers

struct ShareableMediaFile: Transferable, Sendable {
    let fileName: String
    let content: String

    static var transferRepresentation: some TransferRepresentation {
        FileRepresentation(exportedContentType: .plainText) { file in
            let fileURL = FileManager.default.temporaryDirectory.appendingPathComponent(file.fileName)
            try file.content.write(to: fileURL, atomically: true, encoding: .utf8)
            return SentTransferredFile(fileURL)
        }
    }
}

enum MediaShareFileExporter {
    private static let attribution = "This product uses the TMDB API but is not endorsed or certified by TMDB."

    static func movieFile(for movie: Movie, details: MovieDetail?) -> ShareableMediaFile {
        let title = movie.title
        let year = year(from: details?.releaseDate, fallback: movie.releaseDate)
        let genres = details?.genres.map(\.name).joined(separator: " · ") ?? ""
        let overview = details?.overview.nonEmpty ?? movie.overview.nonEmpty ?? "Опис відсутній."

        return makeFile(
            title: title,
            identifier: movie.id,
            kind: "Фільм",
            year: year,
            rating: movie.voteAverage,
            genres: genres,
            overview: overview
        )
    }

    static func tvShowFile(for show: TVShow, details: TVShowDetail?) -> ShareableMediaFile {
        let title = show.name
        let year = year(from: details?.firstAirDate, fallback: show.firstAirDate)
        let genres = details?.genres.map(\.name).joined(separator: " · ") ?? ""
        let overview = details?.overview.nonEmpty ?? show.overview.nonEmpty ?? "Опис відсутній."

        return makeFile(
            title: title,
            identifier: show.id,
            kind: "Серіал",
            year: year,
            rating: show.voteAverage,
            genres: genres,
            overview: overview
        )
    }

    private static func makeFile(
        title: String,
        identifier: Int,
        kind: String,
        year: String,
        rating: Double,
        genres: String,
        overview: String
    ) -> ShareableMediaFile {
        let safeTitle = title
            .replacingOccurrences(of: "[^\\p{L}\\p{N}-]+", with: "_", options: .regularExpression)
            .trimmingCharacters(in: CharacterSet(charactersIn: "_"))
        let fileName = "\(safeTitle.isEmpty ? "media" : safeTitle)-\(identifier).txt"
        let content = """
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

        return ShareableMediaFile(fileName: fileName, content: content)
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
