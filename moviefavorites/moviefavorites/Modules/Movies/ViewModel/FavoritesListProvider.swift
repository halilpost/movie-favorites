import Foundation
import Combine

@MainActor
final class FavoritesListProvider: ObservableObject {
    @Published private(set) var lists: [FavoriteListSummary] = []
    private let repository: FavoritesRepositoryProtocol

    @MainActor
    convenience init() {
        self.init(repository: FavoritesRepository.shared)
    }

    init(repository: FavoritesRepositoryProtocol) {
        self.repository = repository
    }

    func loadLists() async {
        do {
            lists = try await repository.fetchLists()
        } catch {
            lists = []
        }
    }

    func createList(name: String) async throws -> FavoriteListSummary {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let newList = try await repository.createList(name: trimmed)
        lists = [newList] + lists
        return newList
    }
}
