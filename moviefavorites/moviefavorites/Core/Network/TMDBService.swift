import Foundation

enum NetworkError: Error {
    case invalidURL
    case invalidResponse
}

protocol TMDBServiceProtocol {
    func searchMovies(query: String, page: Int) async throws -> MovieSearchResponse
}

final class TMDBService: TMDBServiceProtocol {
    private let session: URLSession

    init(session: URLSession = .shared) {
        self.session = session
    }

    func searchMovies(query: String, page: Int) async throws -> MovieSearchResponse {
        var components = URLComponents(url: TMDBConfiguration.baseURL.appendingPathComponent("search/movie"), resolvingAgainstBaseURL: false)
        components?.queryItems = [
            URLQueryItem(name: "api_key", value: TMDBConfiguration.apiKey),
            URLQueryItem(name: "query", value: query),
            URLQueryItem(name: "page", value: String(page))
        ]

        guard let url = components?.url else {
            throw NetworkError.invalidURL
        }

        print("[TMDB] Request URL: \(url.absoluteString)")

        let (data, response) = try await session.data(from: url)
        if let httpResponse = response as? HTTPURLResponse {
            print("[TMDB] Response: \(httpResponse.statusCode)")
        }

        guard let httpResponse = response as? HTTPURLResponse, 200..<300 ~= httpResponse.statusCode else {
            throw NetworkError.invalidResponse
        }

        return try JSONDecoder().decode(MovieSearchResponse.self, from: data)
    }
}
