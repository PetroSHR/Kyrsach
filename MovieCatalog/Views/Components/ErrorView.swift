import SwiftUI

struct ErrorView: View {
    let message: String
    let retry: () -> Void

    var body: some View {
        ContentUnavailableView {
            Label("Не вдалося завантажити", systemImage: "wifi.exclamationmark")
        } description: {
            Text(message)
        } actions: {
            Button("Спробувати ще раз", action: retry)
                .buttonStyle(.borderedProminent)
        }
    }
}
