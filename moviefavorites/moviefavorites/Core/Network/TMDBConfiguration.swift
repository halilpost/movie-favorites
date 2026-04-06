import Foundation

enum TMDBConfiguration {
    static var apiKey: String {
        string(for: "TMDB_API_KEY")
    }

    static var baseURL: URL {
        URL(string: string(for: "TMDB_BASE_URL")) ?? URL(string: "https://api.themoviedb.org/3")!
    }

    static var imageBaseURL: URL {
        URL(string: string(for: "TMDB_IMAGE_BASE_URL")) ?? URL(string: "https://image.tmdb.org/t/p/w500")!
    }

    private static func string(for key: String) -> String {
        let value = secretsValue(for: key)
        if value.isEmpty {
            print("[TMDB] Missing \(key) in Secrets.xcconfig")
        }
        return value
    }

    private static func secretsValue(for key: String) -> String {
        guard let url = Bundle.main.url(forResource: "Secrets", withExtension: "xcconfig"),
              let data = try? Data(contentsOf: url),
              let contents = String(data: data, encoding: .utf8)
        else {
            return ""
        }

        for line in contents.split(separator: "\n") {
            let trimmed = line.trimmingCharacters(in: .whitespacesAndNewlines)
            if trimmed.isEmpty || trimmed.hasPrefix("//") || trimmed.hasPrefix("#") {
                continue
            }
            let parts = trimmed.split(separator: "=", maxSplits: 1).map { $0.trimmingCharacters(in: .whitespaces) }
            if parts.count == 2, parts[0] == key {
                var value = parts[1]
                if value.hasPrefix("\"") && value.hasSuffix("\"") && value.count >= 2 {
                    value.removeFirst()
                    value.removeLast()
                }
                return value
            }
        }

        return ""
    }
}
