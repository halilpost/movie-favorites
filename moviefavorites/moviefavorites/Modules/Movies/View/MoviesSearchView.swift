import SwiftUI

struct MoviesSearchView: View {
    @ObservedObject var viewModel: MoviesViewModel
    let onSelectMovie: (Movie) -> Void
    let onSelectList: (Movie) -> Void
    let onRemoveFavorite: (Movie) -> Void
    let onOpenFavorites: () -> Void

    @State private var hasSearched: Bool = false
    
    private let columns = [GridItem(.flexible()), GridItem(.flexible())]

    var body: some View {
        VStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                    Text("Tab.Movies")
                        .font(.largeTitle)
                        .bold()

                    Text("Movies.Subtitle")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal)
                .padding(.bottom, 4)
            HStack {
                HStack(spacing: 8) {
                    Image(systemName: "magnifyingglass")
                        .foregroundStyle(.secondary)

                    TextField("Movies.SearchPlaceholder", text: $viewModel.query)
                        .textInputAutocapitalization(.never)
                        .submitLabel(.search)
                        .onSubmit {
                            let trimmed = viewModel.query.trimmingCharacters(in: .whitespacesAndNewlines)
                            guard !trimmed.isEmpty else {
                                viewModel.errorMessage = "Movies.EmptySearch"
                                dismissKeyboard()
                                return
                            }
                            hasSearched = true
                            viewModel.search()
                            dismissKeyboard()
                        }

                    if !viewModel.query.isEmpty {
                        Button {
                            viewModel.query = ""
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundStyle(.secondary)
                        }
                    }
                }
                .padding(10)
                .background(Color(.systemGray6))
                .cornerRadius(12)

                Button("Movies.Search") {
                    let trimmed = viewModel.query.trimmingCharacters(in: .whitespacesAndNewlines)
                    guard !trimmed.isEmpty else {
                        viewModel.errorMessage = "Movies.EmptySearch"
                        dismissKeyboard()
                        return
                    }
                    hasSearched = true
                    viewModel.search()
                    dismissKeyboard()
                }
                .buttonStyle(.borderedProminent)
            }
            .padding(.horizontal)

            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 8) {
                VStack(spacing: 6) {
                    Menu {
                        ForEach(MovieSortOption.allCases) { option in
                            Button {
                                viewModel.sortOption = option
                            } label: {
                                Text(option.titleKey)
                            }
                        }
                    } label: {
                        HStack(spacing: 6) {
                            Text(viewModel.sortOption.titleKey)
                                .lineLimit(1)
                                .minimumScaleFactor(0.6)
                                .allowsTightening(true)
                            Image(systemName: "chevron.up.chevron.down")
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }
                        .font(.subheadline)
                        .foregroundStyle(.primary)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                        .padding(.horizontal, 10)
                        .background(Color(.systemGray6))
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                    }
                    .buttonStyle(.plain)
                }
                .frame(maxWidth: .infinity)

                VStack(spacing: 6) {
                    Menu {
                        ForEach(MovieFilterOption.allCases) { option in
                            Button {
                                viewModel.filterOption = option
                            } label: {
                                Text(option.titleKey)
                            }
                        }
                    } label: {
                        HStack(spacing: 6) {
                            Text(viewModel.filterOption.titleKey)
                                .lineLimit(1)
                                .minimumScaleFactor(0.6)
                                .allowsTightening(true)
                            Image(systemName: "chevron.up.chevron.down")
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }
                        .font(.subheadline)
                        .foregroundStyle(.primary)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                        .padding(.horizontal, 10)
                        .background(Color(.systemGray6))
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                    }
                    .buttonStyle(.plain)
                }
                .frame(maxWidth: .infinity)

                VStack(spacing: 6) {
                    Menu {
                        ForEach(MovieGenreOption.allCases) { option in
                            Button {
                                viewModel.genreOption = option
                            } label: {
                                Text(option.titleKey)
                            }
                        }
                    } label: {
                        HStack(spacing: 6) {
                            Text(viewModel.genreOption.titleKey)
                                .lineLimit(1)
                                .minimumScaleFactor(0.6)
                                .allowsTightening(true)
                            Image(systemName: "chevron.up.chevron.down")
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }
                        .font(.subheadline)
                        .foregroundStyle(.primary)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                        .padding(.horizontal, 10)
                        .background(Color(.systemGray6))
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                    }
                    .buttonStyle(.plain)
                }
                .frame(maxWidth: .infinity)
                }
                .padding(.horizontal)
            }

            if !viewModel.history.isEmpty {
                VStack(alignment: .leading, spacing: 10) {
                    HStack(alignment: .center) {
                        Text("Movies.HistoryTitle")
                            .font(.headline)
                            .frame(maxWidth: .infinity, alignment: .leading)

                        Button {
                            viewModel.clearHistory()
                        } label: {
                            Text("Movies.Clear")
                                .font(.caption)
                                .foregroundStyle(.red)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 6)
                                .background(Color.red.opacity(0.1))
                                .clipShape(Capsule())
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.horizontal)

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(viewModel.history, id: \.self) { item in
                                Button(item) {
                                    hasSearched = true
                                    viewModel.selectHistory(item)
                                }
                                .font(.caption)
                                .foregroundStyle(.primary)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(Color(.systemGray6))
                                .clipShape(Capsule())
                                .overlay {
                                    Capsule()
                                        .stroke(Color(.systemGray4), lineWidth: 0.5)
                                }
                            }
                        }
                        .padding(.horizontal)
                    }
                }
            }

            if viewModel.results.isEmpty {
                let trimmed = viewModel.query.trimmingCharacters(in: .whitespacesAndNewlines)
                if viewModel.isLoading {
                    ProgressView()
                        .padding(.top, 24)
                } else if !hasSearched || trimmed.isEmpty {
                    VStack(spacing: 12) {
                        Image(systemName: "film.stack")
                            .font(.system(size: 40))
                            .foregroundStyle(.secondary)

                        Text("Movies.EmptyStateTitle")
                            .font(.headline)

                        Text("Movies.EmptyStateSubtitle")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    .multilineTextAlignment(.center)
                    .padding(.top, 40)
                    .padding(.horizontal)
                } else {
                    Text("Movies.NoResults")
                        .foregroundStyle(.secondary)
                        .padding(.top, 24)
                }
            } else {
                ZStack {
                    ScrollViewReader { proxy in
                        ScrollView {
                            Color.clear
                                .frame(height: 0)
                                .id("top")

                            LazyVGrid(columns: columns, spacing: 16) {
                                ForEach(Array(viewModel.results.enumerated()), id: \.element.id) { index, movie in
                                    MovieCardView(
                                        movie: movie,
                                        isFavorite: viewModel.favoriteMovieIDs.contains(movie.id),
                                        onSelect: {
                                            onSelectMovie(movie)
                                        },
                                        onToggleFavorite: {
                                            if viewModel.favoriteMovieIDs.contains(movie.id) {
                                                viewModel.removeFromAllFavoritesSilently(movieID: movie.id)
                                            } else {
                                                onSelectList(movie)
                                            }
                                        }
                                    )
                                    .onAppear {
                                        viewModel.loadNextPageIfNeeded(currentIndex: index)
                                    }
                                }
                            }
                            .padding(.horizontal)

                            if viewModel.isLoadingPage {
                                ProgressView()
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 16)
                            }
                        }
                        .overlay(alignment: .bottomTrailing) {
                            Button {
                                withAnimation(.easeOut(duration: 0.25)) {
                                    proxy.scrollTo("top", anchor: .top)
                                }
                            } label: {
                                Image(systemName: "arrow.up")
                                    .font(.headline)
                                    .foregroundStyle(.white)
                                    .padding(12)
                                    .background(Color.blue)
                                    .clipShape(Circle())
                                    .shadow(radius: 4)
                            }
                            .padding(.trailing, 16)
                            .padding(.bottom, 16)
                        }
                    }

                    if viewModel.isLoading {
                        ProgressView()
                            .padding(12)
                            .background(.ultraThinMaterial)
                            .cornerRadius(12)
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .ignoresSafeArea(.keyboard, edges: .bottom)
        .onChange(of: viewModel.sortOption) { _ in
            viewModel.updateResultsForFilters()
        }
        .onChange(of: viewModel.filterOption) { _ in
            viewModel.updateResultsForFilters()
        }
        .onChange(of: viewModel.genreOption) { _ in
            viewModel.updateResultsForFilters()
        }
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    onOpenFavorites()
                } label: {
                    Image(systemName: "heart.fill")
                }
                .accessibilityLabel("Tab.Favorites")
            }
        }
        .alert("Common.Error", isPresented: Binding(get: {
            viewModel.errorMessage != nil
        }, set: { _ in
            viewModel.errorMessage = nil
        })) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(LocalizedStringKey(viewModel.errorMessage ?? ""))
        }
    }
}

#Preview {
    MoviesSearchView(
        viewModel: MoviesViewModel(),
        onSelectMovie: { _ in },
        onSelectList: { _ in },
        onRemoveFavorite: { _ in },
        onOpenFavorites: { }
    )
}
