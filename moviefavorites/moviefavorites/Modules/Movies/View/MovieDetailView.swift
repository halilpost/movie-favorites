import SwiftUI

struct MovieDetailView: View {
    let movie: Movie
    let isFavorite: Bool
    let onToggleFavorite: () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                CachedAsyncImage(url: posterURL)
                    .aspectRatio(2/3, contentMode: .fit)
                    .cornerRadius(12)
                    .overlay {
                        if posterURL == nil {
                            ZStack {
                                Color.gray.opacity(0.2)
                                Image(systemName: "film")
                                    .font(.largeTitle)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }

                Text(movie.title)
                    .font(.title)

                HStack(spacing: 8) {
                    if movie.voteAverage > 0 {
                        Text("⭐ \(String(format: "%.1f", movie.voteAverage))")
                    }
                    if let date = movie.releaseDate {
                        Text(formattedDate(date))
                            .foregroundStyle(.secondary)
                    }
                }

                if !movie.overview.isEmpty {
                    Text(movie.overview)
                        .font(.body)
                }

                Button {
                    onToggleFavorite()
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: isFavorite ? "heart.fill" : "heart")
                        Text(isFavorite ? "Favorites.Remove" : "Favorites.Add")
                    }
                    .font(.caption)
                }
                .buttonStyle(.borderedProminent)
                .tint(isFavorite ? .red : .blue)
            }
            .padding()
        }
    }

    private var posterURL: URL? {
        guard let path = movie.posterPath else { return nil }
        return TMDBConfiguration.imageBaseURL.appendingPathComponent(path)
    }

    private static let inputFormatter: DateFormatter = {
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.dateFormat = "yyyy-MM-dd"
        return f
    }()

    private static let outputFormatter: DateFormatter = {
        let f = DateFormatter()
        f.locale = Locale.current
        f.dateFormat = "yyyy"
        return f
    }()

    private func formattedDate(_ value: String) -> String {
        if let date = Self.inputFormatter.date(from: value) {
            return Self.outputFormatter.string(from: date)
        }
        return value
    }
}

#Preview {
    MovieDetailView(
        movie: Movie(id: 1, title: "Sample", overview: "Overview", posterPath: nil, releaseDate: "2024-01-01", voteAverage: 7.5, genreIDs: []),
        isFavorite: false,
        onToggleFavorite: { }
    )
}
