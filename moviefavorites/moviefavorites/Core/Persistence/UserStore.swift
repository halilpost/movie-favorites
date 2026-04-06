import Foundation

struct StoredUser: Codable {
    let email: String
    let password: String
    let fullName: String

    init(email: String, password: String, fullName: String) {
        self.email = email
        self.password = password
        self.fullName = fullName
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        email = try container.decode(String.self, forKey: .email)
        password = try container.decode(String.self, forKey: .password)
        fullName = try container.decodeIfPresent(String.self, forKey: .fullName) ?? ""
    }
}

final class UserStore {
    private let userDefaults: UserDefaults
    private let key = "stored_user"

    init(userDefaults: UserDefaults = .standard) {
        self.userDefaults = userDefaults
    }

    func saveUser(email: String, password: String, fullName: String) {
        let user = StoredUser(email: email, password: password, fullName: fullName)
        let data = try? JSONEncoder().encode(user)
        userDefaults.set(data, forKey: key)
    }

    func loadUser() -> StoredUser? {
        guard let data = userDefaults.data(forKey: key) else {
            return nil
        }
        return try? JSONDecoder().decode(StoredUser.self, from: data)
    }

    func updatePassword(_ newPassword: String) {
        guard let user = loadUser() else { return }
        saveUser(email: user.email, password: newPassword, fullName: user.fullName)
    }
}
