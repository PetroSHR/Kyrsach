import Foundation

enum TMDBError: LocalizedError {
    case missingAccessToken
    case invalidURL
    case invalidResponse
    case httpStatus(Int)
    case decoding(Error)

    var errorDescription: String? {
        switch self {
        case .missingAccessToken:
            return "Додайте TMDB Access Token у налаштуваннях Xcode."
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
