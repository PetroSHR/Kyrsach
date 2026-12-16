import SwiftUI

struct TVShowSectionView: View {
    let title: String
    let shows: [TVShow]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.title2.bold())
                .padding(.horizontal)

            if shows.isEmpty {
                Text("Поки немає серіалів для показу.")
                    .foregroundStyle(.secondary)
                    .padding(.horizontal)
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(alignment: .top, spacing: 14) {
                        ForEach(shows) { show in
                            NavigationLink(value: show) {
                                TVShowCardView(show: show)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal)
                }
            }
        }
    }
}
