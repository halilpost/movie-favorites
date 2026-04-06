import SwiftUI

struct FavoritesCoordinatorView: View, Coordinator {
    typealias CoordinatorView = FavoritesCoordinatorView
    @StateObject private var viewModel = FavoritesViewModel()

    @State private var selectedList: FavoriteListSummary?
    @State private var isShowingMoveSheet: Bool = false
    @State private var moveMovieID: Int?

    var body: some View {
        NavigationStack {
            FavoritesListsView(viewModel: viewModel) { list in
                selectedList = list
            }
            .navigationDestination(
                isPresented: Binding(
                    get: { selectedList != nil },
                    set: { if !$0 { selectedList = nil } }
                )
            ) {
                if let list = selectedList {
                    FavoritesListDetailView(
                        list: list,
                        viewModel: viewModel
                    ) { movieID in
                        Task {
                            await viewModel.loadListsNow()
                            moveMovieID = movieID
                            isShowingMoveSheet = true
                        }
                    }
                }
            }
        }
        .sheet(isPresented: $isShowingMoveSheet) {
            if let list = selectedList, let movieID = moveMovieID {
                FavoritesMoveMovieView(
                    lists: viewModel.lists,
                    currentListID: list.id,
                    onSelect: { destination in
                        viewModel.moveMovie(movieID: movieID, from: list.id, to: destination.id)
                        isShowingMoveSheet = false
                    },
                    onCancel: {
                        isShowingMoveSheet = false
                    }
                )
            }
        }
    }

    @ViewBuilder func start() -> FavoritesCoordinatorView {
        self
    }
}

#Preview {
    FavoritesCoordinatorView()
}
