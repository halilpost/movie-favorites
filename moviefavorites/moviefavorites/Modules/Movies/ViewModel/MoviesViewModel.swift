import Foundation
import Combine

@MainActor
final class MoviesViewModel: ObservableObject {
    @Published var query: String = ""
    @Published private(set) var allResults: [Movie] = []
    @Published private(set) var results: [Movie] = []
    @Published private(set) var isLoading: Bool = false
    @Published var errorMessage: String?
    @Published private(set) var history: [String] = []
    @Published var sortOption: MovieSortOption = .none
    @Published var filterOption: MovieFilterOption = .all
    @Published var genreOption: MovieGenreOption = .any
    @Published private(set) var favoriteMovieIDs: Set<Int> = []
    @Published private(set) var isLoadingPage: Bool = false

    private let repository: MoviesRepositoryProtocol
    private let historyStore: SearchHistoryStore
    private let favoritesRepository: FavoritesRepository
    private var favoritesCancellable: AnyCancellable?
    private var currentQuery: String = ""
    private var currentPage: Int = 1
    private var totalPages: Int?
    private var seenMovieIDs: Set<Int> = []
    private var paginationTask: Task<Void, Never>?

    @MainActor
    convenience init() {
        self.init(
            repository: MoviesRepository(),
            historyStore: SearchHistoryStore(),
            favoritesRepository: FavoritesRepository.shared
        )
    }

    init(
        repository: MoviesRepositoryProtocol,
        historyStore: SearchHistoryStore,
        favoritesRepository: FavoritesRepository
    ) {
        self.repository = repository
        self.historyStore = historyStore
        self.favoritesRepository = favoritesRepository
        self.history = historyStore.load()
        self.favoriteMovieIDs = favoritesRepository.favoriteMovieIDs
        favoritesCancellable = favoritesRepository.$favoriteMovieIDs
            .receive(on: DispatchQueue.main)
            .sink { [weak self] ids in
                self?.favoriteMovieIDs = ids
            }
    }

    func search() {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            errorMessage = "Movies.EmptySearch"
            return
        }

        isLoading = true
        currentQuery = trimmed
        currentPage = 1
        totalPages = nil
        allResults = []
        results = []
        seenMovieIDs = []
        Task {
            do {
                let response = try await repository.searchMovies(query: trimmed, page: 1)
                self.totalPages = response.totalPages
                let newItems = filterNewItems(response.results)
                self.allResults = newItems
                let filteredNew = applyFilters(newItems)
                self.results = applySorting(filteredNew)
                self.historyStore.add(trimmed)
                self.history = self.historyStore.load()
                self.isLoading = false
            } catch {
                self.errorMessage = "Movies.SearchFailed"
                self.isLoading = false
            }
        }
    }

    func loadNextPageIfNeeded(currentIndex: Int) {
        guard !isLoading, !isLoadingPage else { return }
        guard !currentQuery.isEmpty else { return }

        let threshold = 5
        let triggerIndex = max(results.count - threshold, 0)
        guard currentIndex >= triggerIndex else { return }

        if let totalPages {
            guard currentPage < totalPages else { return }
        } else {
            guard allResults.count % 20 == 0 else { return }
        }

        isLoadingPage = true
        let nextPage = currentPage + 1
        paginationTask?.cancel()
        paginationTask = Task {
            do {
                let response = try await repository.searchMovies(query: currentQuery, page: nextPage)
                self.currentPage = nextPage
                self.totalPages = response.totalPages ?? self.totalPages
                let newItems = self.filterNewItems(response.results)
                self.allResults.append(contentsOf: newItems)
                let filteredNew = self.applyFilters(newItems)
                let sortedNew = self.applySorting(filteredNew)
                self.results = self.mergeSorted(self.results, sortedNew)
                self.isLoadingPage = false
            } catch {
                self.isLoadingPage = false
            }
        }
    }

    func updateResultsForFilters() {
        let filtered = applyFilters(allResults)
        results = applySorting(filtered)
    }

    func selectHistory(_ item: String) {
        query = item
        search()
    }

    func clearHistory() {
        historyStore.clear()
        history = []
    }

    func addToFavorites(_ movie: Movie, listID: UUID) {
        let summary = FavoriteMovieSummary(
            id: movie.id,
            title: movie.title,
            posterPath: movie.posterPath,
            releaseDate: movie.releaseDate,
            rating: movie.voteAverage,
            overview: movie.overview
        )

        favoriteMovieIDs.insert(movie.id)
        isLoading = true
        Task {
            do {
                try await favoritesRepository.addMovie(summary, to: listID)
                isLoading = false
            } catch {
                favoriteMovieIDs.remove(movie.id)
                errorMessage = "Favorites.AddFailed"
                isLoading = false
            }
        }
    }

    func removeFromAllFavorites(movieID: Int) {
        isLoading = true
        Task {
            do {
                try await favoritesRepository.removeMovieFromAllLists(movieID: movieID)
                isLoading = false
            } catch {
                errorMessage = "Favorites.RemoveFailed"
                isLoading = false
            }
        }
    }

    func removeFromAllFavoritesSilently(movieID: Int) {
        favoriteMovieIDs.remove(movieID)
        Task {
            do {
                try await favoritesRepository.removeMovieFromAllLists(movieID: movieID)
            } catch {
                favoriteMovieIDs.insert(movieID)
                errorMessage = "Favorites.RemoveFailed"
            }
        }
    }

    private func applyFilters(_ movies: [Movie]) -> [Movie] {
        movies.filter { movie in
            if movie.posterPath == nil || movie.posterPath?.isEmpty == true {
                return false
            }
            switch filterOption {
            case .all:
                break
            case .year2020s:
                if !movie.year.hasPrefix("202") { return false }
            case .ratingAbove7:
                if movie.voteAverage < 7 { return false }
            }

            if let genreID = genreOption.genreID {
                if !movie.genreIDs.contains(genreID) { return false }
            }

            return true
        }
    }

    private func applySorting(_ movies: [Movie]) -> [Movie] {
        switch sortOption {
        case .none:
            return movies
        case .titleAsc:
            return movies.sorted { $0.title.localizedCaseInsensitiveCompare($1.title) == .orderedAscending }
        case .titleDesc:
            return movies.sorted { $0.title.localizedCaseInsensitiveCompare($1.title) == .orderedDescending }
        case .newest:
            return movies.sorted { ($0.releaseDate ?? "") > ($1.releaseDate ?? "") }
        case .oldest:
            return movies.sorted { ($0.releaseDate ?? "") < ($1.releaseDate ?? "") }
        case .ratingDesc:
            return movies.sorted { $0.voteAverage > $1.voteAverage }
        }
    }

    private func filterNewItems(_ movies: [Movie]) -> [Movie] {
        var unique: [Movie] = []
        unique.reserveCapacity(movies.count)
        for movie in movies {
            if seenMovieIDs.insert(movie.id).inserted {
                unique.append(movie)
            }
        }
        return unique
    }

    private func mergeSorted(_ existing: [Movie], _ incoming: [Movie]) -> [Movie] {
        guard !existing.isEmpty else { return incoming }
        guard !incoming.isEmpty else { return existing }

        if sortOption == .none {
            return existing + incoming
        }

        var merged: [Movie] = []
        merged.reserveCapacity(existing.count + incoming.count)

        var i = 0
        var j = 0
        while i < existing.count && j < incoming.count {
            if shouldPlaceFirst(existing[i], incoming[j]) {
                merged.append(existing[i])
                i += 1
            } else {
                merged.append(incoming[j])
                j += 1
            }
        }

        if i < existing.count { merged.append(contentsOf: existing[i...]) }
        if j < incoming.count { merged.append(contentsOf: incoming[j...]) }

        return merged
    }

    private func shouldPlaceFirst(_ lhs: Movie, _ rhs: Movie) -> Bool {
        switch sortOption {
        case .none:
            return true
        case .titleAsc:
            return lhs.title.localizedCaseInsensitiveCompare(rhs.title) != .orderedDescending
        case .titleDesc:
            return lhs.title.localizedCaseInsensitiveCompare(rhs.title) == .orderedDescending
        case .newest:
            return (lhs.releaseDate ?? "") >= (rhs.releaseDate ?? "")
        case .oldest:
            return (lhs.releaseDate ?? "") <= (rhs.releaseDate ?? "")
        case .ratingDesc:
            return lhs.voteAverage >= rhs.voteAverage
        }
    }

    deinit {
        paginationTask?.cancel()
    }
}
