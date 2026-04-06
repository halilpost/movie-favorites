import Foundation
import SwiftUI

struct MovieSearchResponse: Codable {
    let page: Int
    let results: [Movie]
    let totalPages: Int?

    enum CodingKeys: String, CodingKey {
        case page
        case results
        case totalPages = "total_pages"
    }
}

struct Movie: Codable, Identifiable, Hashable {
    let id: Int
    let title: String
    let overview: String
    let posterPath: String?
    let releaseDate: String?
    let voteAverage: Double
    let genreIDs: [Int]

    var year: String {
        guard let releaseDate, releaseDate.count >= 4 else { return "" }
        return String(releaseDate.prefix(4))
    }

    enum CodingKeys: String, CodingKey {
        case id
        case title
        case overview
        case posterPath = "poster_path"
        case releaseDate = "release_date"
        case voteAverage = "vote_average"
        case genreIDs = "genre_ids"
    }
}

enum MovieSortOption: CaseIterable, Identifiable {
    case none
    case titleAsc
    case titleDesc
    case newest
    case oldest
    case ratingDesc

    var id: String { String(describing: self) }

    var titleKey: LocalizedStringKey {
        switch self {
        case .none: return "Movies.Sort.None"
        case .titleAsc: return "Movies.Sort.TitleAsc"
        case .titleDesc: return "Movies.Sort.TitleDesc"
        case .newest: return "Movies.Sort.Newest"
        case .oldest: return "Movies.Sort.Oldest"
        case .ratingDesc: return "Movies.Sort.Rating"
        }
    }
}

enum MovieFilterOption: CaseIterable, Identifiable {
    case all
    case year2020s
    case ratingAbove7

    var id: String { String(describing: self) }

    var titleKey: LocalizedStringKey {
        switch self {
        case .all: return "Movies.Filter.All"
        case .year2020s: return "Movies.Filter.2020s"
        case .ratingAbove7: return "Movies.Filter.RatingAbove7"
        }
    }
}

enum MovieGenreOption: CaseIterable, Identifiable {
    case any
    case action
    case comedy
    case drama
    case sciFi

    var id: String { String(describing: self) }

    var titleKey: LocalizedStringKey {
        switch self {
        case .any: return "Movies.Genre.Any"
        case .action: return "Movies.Genre.Action"
        case .comedy: return "Movies.Genre.Comedy"
        case .drama: return "Movies.Genre.Drama"
        case .sciFi: return "Movies.Genre.SciFi"
        }
    }

    var genreID: Int? {
        switch self {
        case .any: return nil
        case .action: return 28
        case .comedy: return 35
        case .drama: return 18
        case .sciFi: return 878
        }
    }
}
