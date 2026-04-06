import Foundation
import Combine

@MainActor
final class FavoritesViewModel: ObservableObject {
    @Published private(set) var lists: [FavoriteListSummary] = []
    @Published private(set) var selectedListMovies: [FavoriteMovieSummary] = []
    @Published private(set) var selectedListID: UUID?
    @Published private(set) var isLoading: Bool = false
    @Published var errorMessage: String?

    private let repository: FavoritesRepositoryProtocol

    init(repository: FavoritesRepositoryProtocol? = nil) {
        self.repository = repository ?? FavoritesRepository.shared
    }

    func loadLists() {
        isLoading = true
        Task {
            do {
                let lists = try await repository.fetchLists()
                self.lists = lists
                self.isLoading = false
            } catch {
                self.errorMessage = "Failed to load lists."
                self.isLoading = false
            }
        }
    }

    func createList(name: String) {
        isLoading = true
        Task {
            do {
                let newList = try await repository.createList(name: name)
                self.lists.insert(newList, at: 0)
                self.isLoading = false
            } catch {
                self.errorMessage = "Failed to create list."
                self.isLoading = false
            }
        }
    }

    func renameList(id: UUID, newName: String) {
        isLoading = true
        Task {
            do {
                try await repository.renameList(id: id, newName: newName)
                await reloadLists()
                self.isLoading = false
            } catch {
                self.errorMessage = "Failed to rename list."
                self.isLoading = false
            }
        }
    }

    func deleteList(id: UUID) {
        isLoading = true
        Task {
            do {
                try await repository.deleteList(id: id)
                await reloadLists()
                self.isLoading = false
            } catch {
                self.errorMessage = "Failed to delete list."
                self.isLoading = false
            }
        }
    }

    func loadMovies(in listID: UUID) {
        isLoading = true
        selectedListID = listID
        Task {
            do {
                let movies = try await repository.fetchMovies(in: listID)
                self.selectedListMovies = movies
                self.isLoading = false
            } catch {
                self.errorMessage = "Failed to load movies."
                self.isLoading = false
            }
        }
    }

    func addMovie(_ movie: FavoriteMovieSummary, to listID: UUID) {
        isLoading = true
        Task {
            do {
                try await repository.addMovie(movie, to: listID)
                await reloadLists()
                await reloadMoviesIfNeeded(listID: listID)
                self.isLoading = false
            } catch {
                self.errorMessage = "Failed to add movie."
                self.isLoading = false
            }
        }
    }

    func removeMovie(movieID: Int, from listID: UUID) {
        isLoading = true
        Task {
            do {
                try await repository.removeMovie(movieID: movieID, from: listID)
                await reloadLists()
                await reloadMoviesIfNeeded(listID: listID)
                self.isLoading = false
            } catch {
                self.errorMessage = "Failed to remove movie."
                self.isLoading = false
            }
        }
    }

    func moveMovie(movieID: Int, from sourceListID: UUID, to destinationListID: UUID) {
        let removedMovie = selectedListID == sourceListID ? selectedListMovies.first(where: { $0.id == movieID }) : nil
        if selectedListID == sourceListID {
            selectedListMovies.removeAll { $0.id == movieID }
        }
        isLoading = true
        Task {
            do {
                try await repository.moveMovie(movieID: movieID, from: sourceListID, to: destinationListID)
                await reloadLists()
                self.isLoading = false
            } catch {
                if let removedMovie {
                    selectedListMovies.insert(removedMovie, at: 0)
                }
                self.errorMessage = "Failed to move movie."
                self.isLoading = false
            }
        }
    }

    func loadListsNow() async {
        do {
            let lists = try await repository.fetchLists()
            self.lists = lists
        } catch {
            self.errorMessage = "Failed to refresh lists."
        }
    }

    func isMovie(_ movieID: Int, in listID: UUID) {
        isLoading = true
        Task {
            do {
                let isInList = try await repository.isMovie(movieID, in: listID)
                if !isInList {
                    self.errorMessage = nil
                }
                self.isLoading = false
            } catch {
                self.errorMessage = "Failed to check movie."
                self.isLoading = false
            }
        }
    }

    private func reloadLists() async {
        do {
            let lists = try await repository.fetchLists()
            self.lists = lists
        } catch {
            self.errorMessage = "Failed to refresh lists."
        }
    }

    private func reloadMoviesIfNeeded(listID: UUID) async {
        do {
            let movies = try await repository.fetchMovies(in: listID)
            self.selectedListMovies = movies
        } catch {
            self.errorMessage = "Failed to refresh movies."
        }
    }
}
