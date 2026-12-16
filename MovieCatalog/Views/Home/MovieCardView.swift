import SwiftUI

struct MovieCardView: View {
    let movie: Movie

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            PosterImageView(path: movie.posterPath, size: "w342")
                .frame(width: 142, height: 213)
                .clipShape(RoundedRectangle(cornerRadius: 12))

            Text(movie.title)
                .font(.subheadline.weight(.semibold))
                .lineLimit(2)
                .frame(width: 142, alignment: .leading)

            HStack(spacing: 5) {
                Image(systemName: "star.fill")
                    .foregroundStyle(.yellow)
                Text(movie.voteAverage, format: .number.precision(.fractionLength(1)))
                if !movie.year.isEmpty {
                    Text("· \(movie.year)")
                        .foregroundStyle(.secondary)
                }
            }
            .font(.caption)
        }
        .accessibilityElement(children: .combine)
    }
}

