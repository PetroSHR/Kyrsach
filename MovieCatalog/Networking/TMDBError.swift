import Foundation

enum TMDBError: LocalizedError {
    case missingAPIKey
    case invalidURL
    case invalidResponse
    case httpStatus(Int)
    case decoding(Error)

    var errorDescription: String? {
        switch self {
        case .missingAPIKey:
            return "Додайте TMDB API key у Configuration/Secrets.xcconfig."
        case .invalidURL:
            return "Не вдалося створити адресу запиту."
        case .invalidResponse:
            return "Сервер повернув некоректну відповідь."
        case .httpStatus(let status):
            return "Помилка TMDB. Код відповіді: \(status)."
        case .decoding:
            return "Не вдалося прочитати відповідь TMDB."
        }
    }
}
