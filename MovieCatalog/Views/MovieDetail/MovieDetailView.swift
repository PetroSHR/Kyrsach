import SwiftUI

struct MovieDetailView: View {
    let movie: Movie

    @StateObject private var viewModel: MovieDetailViewModel
    @EnvironmentObject private var watchLaterStore: WatchLaterStore
    @State private var isShowingShareSheet = false
    @State private var isShowingShareError = false
    @State private var shareErrorMessage = ""
    @State private var shareFileURL: URL?

    init(movie: Movie) {
        self.movie = movie
        _viewModel = StateObject(wrappedValue: MovieDetailViewModel(movieID: movie.id))
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                PosterImageView(path: movie.backdropPath ?? movie.posterPath, size: "w780")
                    .frame(maxWidth: .infinity)
                    .frame(height: 250)
                    .clipped()

                VStack(alignment: .leading, spacing: 16) {
                    titleBlock

                    HStack(spacing: 12) {
                        Button {
                            watchLaterStore.toggle(movie)
                        } label: {
                            Label(
                                watchLaterStore.contains(movie) ? "Збережено" : "Дивитись пізніше",
                                systemImage: watchLaterStore.contains(movie) ? "bookmark.fill" : "bookmark"
                            )
                        }
                        .buttonStyle(.borderedProminent)

                        Button {
                            prepareShareFile()
                        } label: {
                            Label("Поділитися", systemImage: "square.and.arrow.up")
                        }
                        .buttonStyle(.bordered)
                    }

                    if viewModel.isLoading && viewModel.details == nil {
                        ProgressView()
                    } else if let error = viewModel.errorMessage, viewModel.details == nil {
                        ErrorView(message: error) {
                            Task { await viewModel.loadDetails() }
                        }
                    }

                    if let details = viewModel.details {
                        detailMetadata(details)
                    }

                    Text("Опис")
                        .font(.title3.bold())
                    Text(detailsOverview)
                        .foregroundStyle(.secondary)
                        .textSelection(.enabled)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 24)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $isShowingShareSheet, onDismiss: removeTemporaryShareFile) {
            if let shareFileURL {
                ShareSheet(items: [shareFileURL])
            }
        }
        .alert("Не вдалося створити файл", isPresented: $isShowingShareError) {
            Button("Гаразд", role: .cancel) {}
        } message: {
            Text(shareErrorMessage)
        }
        .task {
            await viewModel.loadDetails()
        }
    }

    private var detailsOverview: String {
        guard let overview = viewModel.details?.overview, !overview.isEmpty else {
            return movie.overview
        }
        return overview
    }

    private var titleBlock: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(movie.title)
                .font(.largeTitle.bold())
                .fixedSize(horizontal: false, vertical: true)
            HStack(spacing: 8) {
                Label(String(format: "%.1f", movie.voteAverage), systemImage: "star.fill")
                    .foregroundStyle(.yellow)
                if !movie.year.isEmpty {
                    Text(movie.year)
                }
            }
            .font(.subheadline)
            .foregroundStyle(.secondary)
        }
    }

    private func prepareShareFile() {
        do {
            shareFileURL = try MediaShareFileExporter.movieFile(for: movie, details: viewModel.details)
            isShowingShareSheet = true
        } catch {
            shareErrorMessage = error.localizedDescription
            isShowingShareError = true
        }
    }

    private func removeTemporaryShareFile() {
        if let shareFileURL {
            try? FileManager.default.removeItem(at: shareFileURL)
        }
        shareFileURL = nil
    }

    @ViewBuilder
    private func detailMetadata(_ details: MovieDetail) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            if !details.genres.isEmpty {
                Text(details.genres.map(\.name).joined(separator: " · "))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            if let runtime = details.runtime {
                Label("\(runtime) хв", systemImage: "clock")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
    }
}


