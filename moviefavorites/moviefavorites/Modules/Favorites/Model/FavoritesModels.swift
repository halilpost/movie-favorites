import Foundation

struct FavoriteListSummary: Identifiable, Hashable {
    let id: UUID
    let name: String
    let movieCount: Int
    let updatedAt: Date
}

struct FavoriteMovieSummary: Identifiable, Hashable {
    let id: Int
    let title: String
    let posterPath: String?
    let releaseDate: String?
    let rating: Double
    let overview: String?
}
