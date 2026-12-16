import SwiftUI

struct HomeView: View {
    @StateObject private var viewModel = MovieViewModel()
    @EnvironmentObject private var watchLaterStore: WatchLaterStore
    @State private var isShowingWatchLater = false

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.isLoading && viewModel.popularMovies.isEmpty {
                    LoadingView()
                } else if let error = viewModel.errorMessage,
                          viewModel.popularMovies.isEmpty,
                          viewModel.trendingMovies.isEmpty {
                    ErrorView(message: error) {
                        Task { await viewModel.loadMovies() }
                    }
                } else {
                    movieLists
                }
            }
            .navigationTitle("Кіно")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        isShowingWatchLater = true
                    } label: {
                        Label("Дивитись пізніше", systemImage: "bookmark")
                    }
                    .accessibilityLabel("Дивитись пізніше")
                }
            }
            .navigationDestination(for: Movie.self) { movie in
                MovieDetailView(movie: movie)
            }
            .sheet(isPresented: $isShowingWatchLater) {
                NavigationStack {
                    WatchLaterView()
                }
                .environmentObject(watchLaterStore)
            }
            .task {
                await viewModel.loadMovies()
            }
            .refreshable {
                await viewModel.loadMovies()
            }
        }
    }

    private var movieLists: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 28) {
                MovieSectionView(title: "Популярне", movies: viewModel.popularMovies)
                MovieSectionView(title: "У тренді", movies: viewModel.trendingMovies)

                Text("This product uses the TMDB API but is not endorsed or certified by TMDB.")
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
                    .padding(.horizontal)

                if let error = viewModel.errorMessage {
                    Text(error)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .padding(.horizontal)
                }
            }
            .padding(.vertical)
        }
        .background(Color(uiColor: .systemBackground))
    }
}

