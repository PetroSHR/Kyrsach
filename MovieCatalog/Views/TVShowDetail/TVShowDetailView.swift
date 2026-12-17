import SwiftUI

struct TVShowDetailView: View {
    let show: TVShow

    @StateObject private var viewModel: TVShowDetailViewModel
    @EnvironmentObject private var watchLaterStore: WatchLaterStore
    @State private var isShowingShareSheet = false
    @State private var isShowingShareError = false
    @State private var shareErrorMessage = ""
    @State private var shareFileURL: URL?

    init(show: TVShow) {
        self.show = show
        _viewModel = StateObject(wrappedValue: TVShowDetailViewModel(showID: show.id))
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                PosterImageView(path: show.backdropPath ?? show.posterPath, size: "w780")
                    .frame(maxWidth: .infinity)
                    .frame(height: 250)
                    .clipped()

                VStack(alignment: .leading, spacing: 16) {
                    titleBlock

                    HStack(spacing: 12) {
                        Button {
                            watchLaterStore.toggle(show)
                        } label: {
                            Label(
                                watchLaterStore.contains(show) ? "Збережено" : "Дивитись пізніше",
                                systemImage: watchLaterStore.contains(show) ? "bookmark.fill" : "bookmark"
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
            return show.overview
        }
        return overview
    }

    private var titleBlock: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(show.name)
                .font(.largeTitle.bold())
                .fixedSize(horizontal: false, vertical: true)
            HStack(spacing: 8) {
                Label(String(format: "%.1f", show.voteAverage), systemImage: "star.fill")
                    .foregroundStyle(.yellow)
                if !show.year.isEmpty {
                    Text(show.year)
                }
            }
            .font(.subheadline)
            .foregroundStyle(.secondary)
        }
    }

    private func prepareShareFile() {
        do {
            shareFileURL = try MediaShareFileExporter.tvShowFile(for: show, details: viewModel.details)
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
    private func detailMetadata(_ details: TVShowDetail) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            if let firstAirDate = details.firstAirDate ?? show.firstAirDate,
               !firstAirDate.isEmpty {
                Label("Перший показ: \(firstAirDate)", systemImage: "calendar")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            if !details.genres.isEmpty {
                Text(details.genres.map(\.name).joined(separator: " · "))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            if let runtime = details.episodeRunTime?.first {
                Label("\(runtime) хв / епізод", systemImage: "clock")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            if let seasons = details.numberOfSeasons {
                Label("Сезонів: \(seasons)", systemImage: "square.stack")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            if let episodes = details.numberOfEpisodes {
                Label("Епізодів: \(episodes)", systemImage: "play.rectangle")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
    }
}
