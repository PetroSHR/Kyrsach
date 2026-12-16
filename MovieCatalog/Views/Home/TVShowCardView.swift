import SwiftUI

struct TVShowCardView: View {
    let show: TVShow

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            PosterImageView(path: show.posterPath, size: "w342")
                .frame(width: 142, height: 213)
                .clipShape(RoundedRectangle(cornerRadius: 12))

            Text(show.name)
                .font(.subheadline.weight(.semibold))
                .lineLimit(2)
                .frame(width: 142, alignment: .leading)

            HStack(spacing: 5) {
                Image(systemName: "star.fill")
                    .foregroundStyle(.yellow)
                Text(show.voteAverage, format: .number.precision(.fractionLength(1)))
                if !show.year.isEmpty {
                    Text("· \(show.year)")
                        .foregroundStyle(.secondary)
                }
            }
            .font(.caption)
        }
        .accessibilityElement(children: .combine)
    }
}
