import SwiftUI

struct FavoritesListDetailView: View {
    let list: FavoriteListSummary
    @StateObject var viewModel: FavoritesViewModel
    let onMoveMovie: (Int) -> Void

    var body: some View {
        VStack {
            if viewModel.selectedListMovies.isEmpty {
                Text("Favorites.EmptyList")
                    .foregroundStyle(.secondary)
            } else {
                Text("Favorites.SwipeHint.Detail")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal)
                List {
                    ForEach(viewModel.selectedListMovies) { movie in
                        HStack(alignment: .top, spacing: 12) {
                            CachedAsyncImage(url: posterURL(for: movie))
                                .aspectRatio(2/3, contentMode: .fill)
                                .frame(width: 60, height: 90)
                                .clipped()
                                .cornerRadius(6)
                                .overlay {
                                    if posterURL(for: movie) == nil {
                                        ZStack {
                                            Color.gray.opacity(0.2)
                                            Image(systemName: "film")
                                                .font(.title2)
                                                .foregroundStyle(.secondary)
                                        }
                                    }
                                }

                            VStack(alignment: .leading, spacing: 6) {
                                Text(movie.title)
                                    .font(.headline)
                                HStack(spacing: 8) {
                                    Text("⭐ \(String(format: "%.1f", movie.rating))")
                                        .font(.subheadline)
                                    if let date = movie.releaseDate {
                                        Text(formattedDate(date))
                                            .font(.subheadline)
                                            .foregroundStyle(.secondary)
                                    }
                                }
                                if let overview = movie.overview, !overview.isEmpty {
                                    Text(overview)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                        .lineLimit(3)
                                }
                            }
                            Spacer()
                        }
                        .swipeActions(edge: .trailing) {
                            Button {
                                onMoveMovie(movie.id)
                            } label: {
                                Text("Favorites.Move")
                            }
                            Button(role: .destructive) {
                                viewModel.removeMovie(movieID: movie.id, from: list.id)
                            } label: {
                                Text("Favorites.Remove")
                            }
                        }
                    }
                }
                .listStyle(.plain)
            }
        }
        .navigationTitle(list.name)
        .onAppear {
            viewModel.loadMovies(in: list.id)
        }
        .alert("Error", isPresented: Binding(get: {
            viewModel.errorMessage != nil
        }, set: { _ in
            viewModel.errorMessage = nil
        })) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(viewModel.errorMessage ?? "")
        }
    }

    private func posterURL(for movie: FavoriteMovieSummary) -> URL? {
        guard let path = movie.posterPath else { return nil }
        return TMDBConfiguration.imageBaseURL.appendingPathComponent(path)
    }

    private func formattedDate(_ value: String) -> String {
        let input = DateFormatter()
        input.locale = Locale(identifier: "en_US_POSIX")
        input.dateFormat = "yyyy-MM-dd"

        let output = DateFormatter()
        output.locale = Locale.current
        output.dateFormat = "yyyy"

        if let date = input.date(from: value) {
            return output.string(from: date)
        }
        return value
    }
}

#Preview {
    FavoritesListDetailView(
        list: FavoriteListSummary(id: UUID(), name: "Sci-Fi", movieCount: 0, updatedAt: Date()),
        viewModel: FavoritesViewModel(),
        onMoveMovie: { _ in }
    )
}
