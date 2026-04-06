import SwiftUI

struct MoviesCoordinatorView: View, Coordinator {
    typealias CoordinatorView = MoviesCoordinatorView
    @StateObject private var viewModel = MoviesViewModel()
    @StateObject private var listProvider = FavoritesListProvider()
    @State private var selectedMovie: Movie?
    @State private var isShowingListPicker: Bool = false
    @State private var selectedForList: Movie?

    let onOpenFavorites: () -> Void

    var body: some View {
        NavigationStack {
            MoviesSearchView(
                viewModel: viewModel,
                onSelectMovie: { movie in
                    selectedMovie = movie
                },
                onSelectList: { movie in
                    selectedForList = movie
                    isShowingListPicker = true
                    Task { await listProvider.loadLists() }
                },
                onRemoveFavorite: { movie in
                    viewModel.removeFromAllFavorites(movieID: movie.id)
                },
                onOpenFavorites: {
                    onOpenFavorites()
                }
            )
            .navigationDestination(
                isPresented: Binding(
                    get: { selectedMovie != nil },
                    set: { if !$0 { selectedMovie = nil } }
                )
            ) {
                if let movie = selectedMovie {
                    MovieDetailView(
                        movie: movie,
                        isFavorite: viewModel.favoriteMovieIDs.contains(movie.id),
                        onToggleFavorite: {
                            if viewModel.favoriteMovieIDs.contains(movie.id) {
                                viewModel.removeFromAllFavorites(movieID: movie.id)
                            } else {
                                selectedForList = movie
                                isShowingListPicker = true
                                Task { await listProvider.loadLists() }
                            }
                        }
                    )
                }
            }
        }
        .ignoresSafeArea(.keyboard, edges: .bottom)
        .task {
            await listProvider.loadLists()
        }
        .sheet(isPresented: $isShowingListPicker) {
            if let movie = selectedForList {
                SelectFavoriteListView(
                    lists: listProvider.lists,
                    onSelect: { list in
                        viewModel.addToFavorites(movie, listID: list.id)
                        isShowingListPicker = false
                    },
                    onCreateList: { name in
                        Task {
                            do {
                                let list = try await listProvider.createList(name: name)
                                viewModel.addToFavorites(movie, listID: list.id)
                                isShowingListPicker = false
                            } catch {
                                return
                            }
                        }
                    },
                    onCancel: {
                        isShowingListPicker = false
                    }
                )
            }
        }
    }

    @ViewBuilder func start() -> MoviesCoordinatorView {
        self
    }
}

#Preview {
    MoviesCoordinatorView(onOpenFavorites: { })
}
