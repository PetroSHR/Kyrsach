import SwiftUI

struct HomeView: View {
    @StateObject private var movieViewModel = MovieViewModel()
    @StateObject private var tvShowViewModel = TVShowViewModel()
    @StateObject private var searchViewModel = MediaSearchViewModel()
    @EnvironmentObject private var watchLaterStore: WatchLaterStore
    @State private var selectedKind: MediaKind = .movies
    @State private var isShowingWatchLater = false
    @State private var searchQuery = ""
    @State private var isWaitingForSearch = false

    private var searchTaskKey: String {
        "\(selectedKind == .movies ? "movies" : "tvShows")-\(searchQuery)"
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 12) {
                HStack(spacing: 8) {
                    Image(systemName: "magnifyingglass")
                        .foregroundStyle(.secondary)
                    TextField("Пошук фільмів і серіалів", text: $searchQuery)
                        .font(.subheadline)
                        .autocorrectionDisabled()
                        .textInputAutocapitalization(.never)
                        .submitLabel(.search)
                        .accessibilityLabel("Пошук фільмів і серіалів")

                    if !searchQuery.isEmpty {
                        Button {
                            searchQuery = ""
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundStyle(.secondary)
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("Очистити пошук")
                    }
                }
                .padding(.horizontal, 12)
                .frame(height: 44)
                .background(Color.secondary.opacity(0.12), in: RoundedRectangle(cornerRadius: 12))
                .padding(.horizontal)
                .padding(.top, 8)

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
            .navigationBarTitleDisplayMode(.large)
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
            .task(id: searchTaskKey) {
                let query = searchQuery.trimmingCharacters(in: .whitespacesAndNewlines)
                searchViewModel.clearResults()
                guard query.count >= 2 else {
                    isWaitingForSearch = false
                    return
                }
                isWaitingForSearch = true

                do {
                    try await Task.sleep(nanoseconds: 350_000_000)
                } catch {
                    return
                }
                isWaitingForSearch = false
                guard !Task.isCancelled else { return }
                await searchViewModel.search(query: query, forTVShows: selectedKind == .tvShows)
            }
        }
    }

    @ViewBuilder
    private var selectedContent: some View {
        if !searchQuery.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            searchResultsContent
        } else {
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
    }

    @ViewBuilder
    private var searchResultsContent: some View {
        let query = searchQuery.trimmingCharacters(in: .whitespacesAndNewlines)

        if query.count < 2 {
            ContentUnavailableView(
                "Пошук",
                systemImage: "magnifyingglass",
                description: Text("Введіть щонайменше 2 символи.")
            )
        } else if isWaitingForSearch || searchViewModel.isLoading {
            LoadingView()
        } else if let error = searchViewModel.errorMessage {
            ErrorView(message: error) {
                Task { await searchViewModel.search(query: query, forTVShows: selectedKind == .tvShows) }
            }
        } else if selectedKind == .movies {
            if searchViewModel.movies.isEmpty {
                ContentUnavailableView(
                    "Нічого не знайдено",
                    systemImage: "film",
                    description: Text("Спробуйте змінити пошуковий запит.")
                )
            } else {
                ScrollView {
                    LazyVStack(spacing: 14) {
                        ForEach(searchViewModel.movies) { movie in
                            NavigationLink(value: movie) {
                                HStack(alignment: .top, spacing: 12) {
                                    PosterImageView(path: movie.posterPath, size: "w185")
                                        .frame(width: 64, height: 96)
                                        .clipShape(RoundedRectangle(cornerRadius: 8))
                                    VStack(alignment: .leading, spacing: 6) {
                                        Text(movie.title)
                                            .font(.headline)
                                            .foregroundStyle(.primary)
                                            .lineLimit(2)
                                        Label {
                                            Text(movie.voteAverage, format: .number.precision(.fractionLength(1)))
                                        } icon: {
                                            Image(systemName: "star.fill")
                                        }
                                            .font(.caption)
                                            .foregroundStyle(.yellow)
                                        Text(movie.overview.isEmpty ? "Опис відсутній." : movie.overview)
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                            .lineLimit(3)
                                    }
                                    Spacer(minLength: 0)
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                            .padding(.horizontal)
                        }
                    }
                    .padding(.vertical)
                }
            }
        } else if searchViewModel.tvShows.isEmpty {
            ContentUnavailableView(
                "Нічого не знайдено",
                systemImage: "tv",
                description: Text("Спробуйте змінити пошуковий запит.")
            )
        } else {
            ScrollView {
                LazyVStack(spacing: 14) {
                    ForEach(searchViewModel.tvShows) { show in
                        NavigationLink(value: show) {
                            HStack(alignment: .top, spacing: 12) {
                                PosterImageView(path: show.posterPath, size: "w185")
                                    .frame(width: 64, height: 96)
                                    .clipShape(RoundedRectangle(cornerRadius: 8))
                                VStack(alignment: .leading, spacing: 6) {
                                    Text(show.name)
                                        .font(.headline)
                                        .foregroundStyle(.primary)
                                        .lineLimit(2)
                                    Label {
                                        Text(show.voteAverage, format: .number.precision(.fractionLength(1)))
                                    } icon: {
                                        Image(systemName: "star.fill")
                                    }
                                        .font(.caption)
                                        .foregroundStyle(.yellow)
                                    Text(show.overview.isEmpty ? "Опис відсутній." : show.overview)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                        .lineLimit(3)
                                }
                                Spacer(minLength: 0)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .padding(.horizontal)
                    }
                }
                .padding(.vertical)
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
