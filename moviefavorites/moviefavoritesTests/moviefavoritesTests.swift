import Foundation
import Testing
@testable import moviefavorites

struct MockMoviesRepository: MoviesRepositoryProtocol {
    let response: MovieSearchResponse

    func searchMovies(query: String, page: Int) async throws -> MovieSearchResponse {
        response
    }
}

final class MockFavoritesRepository: FavoritesRepositoryProtocol {
    var lists: [FavoriteListSummary] = []
    var moviesByList: [UUID: [FavoriteMovieSummary]] = [:]

    func fetchLists() async throws -> [FavoriteListSummary] {
        lists
    }

    func createList(name: String) async throws -> FavoriteListSummary {
        let list = FavoriteListSummary(id: UUID(), name: name, movieCount: 0, updatedAt: Date())
        lists.insert(list, at: 0)
        return list
    }

    func renameList(id: UUID, newName: String) async throws {
        lists = lists.map { $0.id == id ? FavoriteListSummary(id: $0.id, name: newName, movieCount: $0.movieCount, updatedAt: Date()) : $0 }
    }

    func deleteList(id: UUID) async throws {
        lists.removeAll { $0.id == id }
        moviesByList[id] = nil
    }

    func fetchMovies(in listID: UUID) async throws -> [FavoriteMovieSummary] {
        moviesByList[listID] ?? []
    }

    func addMovie(_ movie: FavoriteMovieSummary, to listID: UUID) async throws {
        var movies = moviesByList[listID] ?? []
        if !movies.contains(movie) {
            movies.append(movie)
        }
        moviesByList[listID] = movies
    }

    func removeMovie(movieID: Int, from listID: UUID) async throws {
        moviesByList[listID]?.removeAll { $0.id == movieID }
    }

    func removeMovieFromAllLists(movieID: Int) async throws {
        for key in moviesByList.keys {
            moviesByList[key]?.removeAll { $0.id == movieID }
        }
    }

    func moveMovie(movieID: Int, from sourceListID: UUID, to destinationListID: UUID) async throws {
        guard var source = moviesByList[sourceListID] else { return }
        guard let movie = source.first(where: { $0.id == movieID }) else { return }
        source.removeAll { $0.id == movieID }
        moviesByList[sourceListID] = source
        var destination = moviesByList[destinationListID] ?? []
        if !destination.contains(movie) {
            destination.append(movie)
        }
        moviesByList[destinationListID] = destination
    }

    func isMovie(_ movieID: Int, in listID: UUID) async throws -> Bool {
        moviesByList[listID]?.contains(where: { $0.id == movieID }) ?? false
    }
}

@Test("MovieSearchViewModel shows error for empty search")
func moviesViewModelEmptySearch() async {
    let viewModel = await MainActor.run {
        MoviesViewModel(
            repository: MockMoviesRepository(
                response: MovieSearchResponse(page: 1, results: [], totalPages: 1)
            ),
            historyStore: SearchHistoryStore(),
            favoritesRepository: FavoritesRepository()
        )
    }

    await MainActor.run {
        viewModel.query = "  "
        viewModel.search()
    }

    #expect(await MainActor.run { viewModel.errorMessage != nil })
}

@Test("FavoritesViewModel creates list")
func favoritesViewModelCreateList() async throws {
    let repo = MockFavoritesRepository()
    let viewModel = await MainActor.run { FavoritesViewModel(repository: repo) }

    await MainActor.run {
        viewModel.createList(name: "Sci-Fi")
    }
    try await Task.sleep(nanoseconds: 50_000_000)

    #expect(await MainActor.run { viewModel.lists.first?.name == "Sci-Fi" })
}

@Test("FavoritesViewModel loads lists")
func favoritesViewModelLoadLists() async throws {
    let repo = MockFavoritesRepository()
    repo.lists = [FavoriteListSummary(id: UUID(), name: "Drama", movieCount: 0, updatedAt: Date())]

    let viewModel = await MainActor.run { FavoritesViewModel(repository: repo) }
    await MainActor.run {
        viewModel.loadLists()
    }
    try await Task.sleep(nanoseconds: 50_000_000)

    #expect(await MainActor.run { viewModel.lists.count == 1 })
}
