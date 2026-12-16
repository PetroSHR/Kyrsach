import SwiftUI

struct LoadingView: View {
    var body: some View {
        ProgressView("Завантажуємо фільми…")
            .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
