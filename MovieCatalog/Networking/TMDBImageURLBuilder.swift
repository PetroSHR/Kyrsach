import Foundation

enum TMDBImageURLBuilder {
    static func poster(path: String?, size: String = "w500") -> URL? {
        makeURL(path: path, size: size)
    }

    static func backdrop(path: String?, size: String = "w780") -> URL? {
        makeURL(path: path, size: size)
    }

    private static func makeURL(path: String?, size: String) -> URL? {
        guard let path, !path.isEmpty else { return nil }
        let normalizedPath = path.hasPrefix("/") ? String(path.dropFirst()) : path
        return URL(string: "https://image.tmdb.org/t/p/\(size)/\(normalizedPath)")
    }
}
