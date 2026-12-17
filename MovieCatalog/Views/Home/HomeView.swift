import SwiftUI

struct HomeView: View {
    @StateObject private var movieViewModel = MovieViewModel()
    @StateObject private var tvShowViewModel = TVShowViewModel()
    @EnvironmentObject private var watchLaterStore: WatchLaterStore
    @State private var selectedKind: MediaKind = .movies
    @State private var isShowingWatchLater = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 12) {
                Picker("Тип контенту", selection: $selectedKind) {
                    Text("Фільми").tag(MediaKind.movies)
                    Text("Серіали").tag(MediaKind.tvShows)
                }
                .pickerStyle(.segmented)
                .padding(.horizontal)
                .padding(.top, 8)

                selectedContent
            }
            .navigationTitle(selectedKind.navigationTitle)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    NavigationLink {
                        SettingsView()
                    } label: {
                        HStack(spacing: 7) {
                            Image(systemName: "person.crop.circle.fill")
                            Text("Petro")
                        }
                        .font(.subheadline.weight(.medium))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 7)
                        .background(Color.secondary.opacity(0.12), in: Capsule())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Відкрити налаштування")
                }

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
            .navigationDestination(for: TVShow.self) { show in
                TVShowDetailView(show: show)
            }
            .sheet(isPresented: $isShowingWatchLater) {
                NavigationStack {
                    WatchLaterView()
                }
                .environmentObject(watchLaterStore)
            }
            .task(id: selectedKind) {
                await loadSelectedContent()
            }
        }
    }

    @ViewBuilder
    private var selectedContent: some View {
        switch selectedKind {
        case .movies:
            if movieViewModel.isLoading && movieViewModel.popularMovies.isEmpty {
                LoadingView()
            } else if let error = movieViewModel.errorMessage,
                      movieViewModel.popularMovies.isEmpty,
                      movieViewModel.trendingMovies.isEmpty {
                ErrorView(message: error) {
                    Task { await movieViewModel.loadMovies() }
                }
            } else {
                movieLists
            }
        case .tvShows:
            if tvShowViewModel.isLoading && tvShowViewModel.popularTVShows.isEmpty {
                LoadingView()
            } else if let error = tvShowViewModel.errorMessage,
                      tvShowViewModel.popularTVShows.isEmpty,
                      tvShowViewModel.trendingTVShows.isEmpty {
                ErrorView(message: error) {
                    Task { await tvShowViewModel.loadTVShows() }
                }
            } else {
                tvShowLists
            }
        }
    }

    private var movieLists: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 28) {
                MovieSectionView(title: "Популярне", movies: movieViewModel.popularMovies)
                MovieSectionView(title: "У тренді", movies: movieViewModel.trendingMovies)
                tmdbAttribution

                if let error = movieViewModel.errorMessage {
                    inlineError(error)
                }
            }
            .padding(.vertical)
        }
        .background(Color(uiColor: .systemBackground))
        .refreshable {
            await movieViewModel.loadMovies()
        }
    }

    private var tvShowLists: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 28) {
                TVShowSectionView(title: "Популярне", shows: tvShowViewModel.popularTVShows)
                TVShowSectionView(title: "У тренді", shows: tvShowViewModel.trendingTVShows)
                tmdbAttribution

                if let error = tvShowViewModel.errorMessage {
                    inlineError(error)
                }
            }
            .padding(.vertical)
        }
        .background(Color(uiColor: .systemBackground))
        .refreshable {
            await tvShowViewModel.loadTVShows()
        }
    }

    private var tmdbAttribution: some View {
        Text("This product uses the TMDB API but is not endorsed or certified by TMDB.")
            .font(.footnote)
            .foregroundStyle(.secondary)
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity)
            .padding(.horizontal)
            .padding(.vertical, 6)
    }

    private func inlineError(_ message: String) -> some View {
        Text(message)
            .font(.footnote)
            .foregroundStyle(.secondary)
            .padding(.horizontal)
    }

    private func loadSelectedContent() async {
        switch selectedKind {
        case .movies:
            await movieViewModel.loadMovies()
        case .tvShows:
            await tvShowViewModel.loadTVShows()
        }
    }
}

private enum MediaKind: Hashable {
    case movies
    case tvShows

    var navigationTitle: String {
        switch self {
        case .movies: "Фільми"
        case .tvShows: "Серіали"
        }
    }
}
