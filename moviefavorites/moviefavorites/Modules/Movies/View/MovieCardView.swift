import SwiftUI

struct MovieCardView: View {
    let movie: Movie
    let isFavorite: Bool
    let onSelect: () -> Void
    let onToggleFavorite: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            CachedAsyncImage(url: posterURL)
                .aspectRatio(2/3, contentMode: .fill)
                .frame(height: 180)
                .clipped()
                .cornerRadius(8)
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
                .contentShape(Rectangle())
                .onTapGesture {
                    onSelect()
                }

            Text(movie.title)
                .font(.headline)
                .lineLimit(1)

            HStack(spacing: 6) {
                if movie.voteAverage > 0 {
                    Text("⭐ \(String(format: "%.1f", movie.voteAverage))")
                        .font(.caption)
                }
                if !movie.year.isEmpty {
                    Text(movie.year)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .frame(height: 16, alignment: .center)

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
        .frame(maxWidth: .infinity, minHeight: 280, alignment: .topLeading)
    }

    private var posterURL: URL? {
        guard let path = movie.posterPath else { return nil }
        return TMDBConfiguration.imageBaseURL.appendingPathComponent(path)
    }
}

#Preview {
    MovieCardView(
        movie: Movie(id: 1, title: "Sample", overview: "", posterPath: nil, releaseDate: "2024-01-01", voteAverage: 6.2, genreIDs: []),
        isFavorite: true,
        onSelect: { },
        onToggleFavorite: { }
    )
    .padding()
}
