import Foundation
import CoreData
import Combine

enum FavoritesRepositoryError: Error {
    case listNotFound
    case movieNotFound
}

protocol FavoritesRepositoryProtocol {
    func fetchLists() async throws -> [FavoriteListSummary]
    func createList(name: String) async throws -> FavoriteListSummary
    func renameList(id: UUID, newName: String) async throws
    func deleteList(id: UUID) async throws

    func fetchMovies(in listID: UUID) async throws -> [FavoriteMovieSummary]
    func addMovie(_ movie: FavoriteMovieSummary, to listID: UUID) async throws
    func removeMovie(movieID: Int, from listID: UUID) async throws
    func removeMovieFromAllLists(movieID: Int) async throws
    func moveMovie(movieID: Int, from sourceListID: UUID, to destinationListID: UUID) async throws
    func isMovie(_ movieID: Int, in listID: UUID) async throws -> Bool
}

final class FavoritesRepository: FavoritesRepositoryProtocol, ObservableObject {
    static let shared = FavoritesRepository()
    private let context: NSManagedObjectContext
    @Published private(set) var favoriteMovieIDs: Set<Int> = []

    init(context: NSManagedObjectContext = CoreDataStack.shared.viewContext) {
        self.context = context
        Task {
            try? await rebuildFavoriteIDs()
        }
    }

    func fetchLists() async throws -> [FavoriteListSummary] {
        try await context.perform {
            let request = FavoriteList.fetchRequest()
            request.sortDescriptors = [NSSortDescriptor(key: "updatedAt", ascending: false)]

            let lists = try self.context.fetch(request)
            return lists.map { list in
                FavoriteListSummary(
                    id: list.id,
                    name: list.name,
                    movieCount: list.items.count,
                    updatedAt: list.updatedAt
                )
            }
        }
    }

    func createList(name: String) async throws -> FavoriteListSummary {
        try await context.perform {
            let list = FavoriteList(context: self.context)
            list.id = UUID()
            list.name = name
            list.createdAt = Date()
            list.updatedAt = Date()
            list.items = []

            try self.context.save()

            return FavoriteListSummary(
                id: list.id,
                name: list.name,
                movieCount: 0,
                updatedAt: list.updatedAt
            )
        }
    }

    func renameList(id: UUID, newName: String) async throws {
        try await context.perform {
            let list = try self.fetchList(id: id)
            list.name = newName
            list.updatedAt = Date()
            try self.context.save()
        }
    }

    func deleteList(id: UUID) async throws {
        try await context.perform {
            let list = try self.fetchList(id: id)
            self.context.delete(list)
            try self.context.save()
        }
        try await rebuildFavoriteIDs()
    }

    func fetchMovies(in listID: UUID) async throws -> [FavoriteMovieSummary] {
        try await context.perform {
            let list = try self.fetchList(id: listID)
            let items = list.items
            return items
                .sorted(by: { $0.addedAt > $1.addedAt })
                .map { item in
                    let movie = item.movie
                    return FavoriteMovieSummary(
                        id: Int(movie.id),
                        title: movie.title,
                        posterPath: movie.posterPath,
                        releaseDate: movie.releaseDate,
                        rating: movie.rating,
                        overview: movie.overview
                    )
                }
        }
    }

    func addMovie(_ movie: FavoriteMovieSummary, to listID: UUID) async throws {
        try await context.perform {
            let list = try self.fetchList(id: listID)

            if list.items.contains(where: { $0.movieID == Int64(movie.id) }) {
                return
            }

            let storedMovie = try self.fetchOrInsertMovie(movie)

            let item = FavoriteListItem(context: self.context)
            item.id = UUID()
            item.addedAt = Date()
            item.listID = list.id
            item.movieID = storedMovie.id
            item.list = list
            item.movie = storedMovie

            list.updatedAt = Date()
            try self.context.save()
        }
        try await rebuildFavoriteIDs()
    }

    func removeMovie(movieID: Int, from listID: UUID) async throws {
        try await context.perform {
            let list = try self.fetchList(id: listID)

            if let item = list.items.first(where: { $0.movieID == Int64(movieID) }) {
                self.context.delete(item)
                list.updatedAt = Date()
                try self.context.save()
            }
        }
        try await rebuildFavoriteIDs()
    }

    func removeMovieFromAllLists(movieID: Int) async throws {
        try await context.perform {
            let request = FavoriteListItem.fetchRequest()
            request.predicate = NSPredicate(format: "movieID == %d", movieID)
            let items = try self.context.fetch(request)
            for item in items {
                self.context.delete(item)
            }
            if !items.isEmpty {
                try self.context.save()
            }
        }
        try await rebuildFavoriteIDs()
    }

    func moveMovie(movieID: Int, from sourceListID: UUID, to destinationListID: UUID) async throws {
        try await context.perform {
            if sourceListID == destinationListID {
                return
            }

            let sourceList = try self.fetchList(id: sourceListID)
            let destinationList = try self.fetchList(id: destinationListID)

            if destinationList.items.contains(where: { $0.movieID == Int64(movieID) }) {
                if let item = sourceList.items.first(where: { $0.movieID == Int64(movieID) }) {
                    self.context.delete(item)
                    sourceList.updatedAt = Date()
                    try self.context.save()
                }
                return
            }

            guard let item = sourceList.items.first(where: { $0.movieID == Int64(movieID) }) else {
                return
            }

            item.list = destinationList
            item.listID = destinationList.id
            item.addedAt = Date()

            sourceList.updatedAt = Date()
            destinationList.updatedAt = Date()
            try self.context.save()
        }
        try await rebuildFavoriteIDs()
    }

    func isMovie(_ movieID: Int, in listID: UUID) async throws -> Bool {
        try await context.perform {
            let list = try self.fetchList(id: listID)
            return list.items.contains(where: { $0.movieID == Int64(movieID) })
        }
    }

    private func fetchList(id: UUID) throws -> FavoriteList {
        let request = FavoriteList.fetchRequest()
        request.predicate = NSPredicate(format: "id == %@", id as CVarArg)
        request.fetchLimit = 1

        guard let list = try context.fetch(request).first else {
            throw FavoritesRepositoryError.listNotFound
        }

        return list
    }

    private func fetchOrInsertMovie(_ movie: FavoriteMovieSummary) throws -> FavoriteMovie {
        let request = FavoriteMovie.fetchRequest()
        request.predicate = NSPredicate(format: "id == %d", movie.id)
        request.fetchLimit = 1

        if let existing = try context.fetch(request).first {
            return existing
        }

        let storedMovie = FavoriteMovie(context: context)
        storedMovie.id = Int64(movie.id)
        storedMovie.title = movie.title
        storedMovie.posterPath = movie.posterPath
        storedMovie.releaseDate = movie.releaseDate
        storedMovie.rating = movie.rating
        storedMovie.overview = movie.overview
        storedMovie.createdAt = Date()
        return storedMovie
    }

    private func rebuildFavoriteIDs() async throws {
        let ids = try await context.perform {
            let request = FavoriteListItem.fetchRequest()
            let items = try self.context.fetch(request)
            return Set(items.map { Int($0.movieID) })
        }
        await MainActor.run {
            self.favoriteMovieIDs = ids
        }
    }
}
