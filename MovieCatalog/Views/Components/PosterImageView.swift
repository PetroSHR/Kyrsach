import SwiftUI

struct PosterImageView: View {
    let path: String?
    var size = "w500"

    var body: some View {
        AsyncImage(url: TMDBImageURLBuilder.poster(path: path, size: size)) { phase in
            switch phase {
            case .success(let image):
                image
                    .resizable()
                    .scaledToFill()
            case .empty:
                placeholder
                    .overlay { ProgressView() }
            case .failure:
                placeholder
                    .overlay {
                        Image(systemName: "film")
                            .font(.largeTitle)
                            .foregroundStyle(.secondary)
                    }
            @unknown default:
                placeholder
            }
        }
        .background(Color.gray.opacity(0.15))
    }

    private var placeholder: some View {
        Rectangle()
            .fill(Color.gray.opacity(0.15))
    }
}
