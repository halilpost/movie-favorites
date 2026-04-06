import Foundation

protocol MoviesRepositoryProtocol {
    func searchMovies(query: String, page: Int) async throws -> MovieSearchResponse
}

final class MoviesRepository: MoviesRepositoryProtocol {
    private let service: TMDBServiceProtocol

    init(service: TMDBServiceProtocol = TMDBService()) {
        self.service = service
    }

    func searchMovies(query: String, page: Int) async throws -> MovieSearchResponse {
        try await service.searchMovies(query: query, page: page)
    }
}
