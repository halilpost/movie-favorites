import Foundation
import Combine

enum AuthError: Error {
    case invalidCredentials
    case userNotFound
    case validationFailed
    case passwordMismatch
    case wrongPassword
}

@MainActor
final class AuthManager: ObservableObject {
    @Published private(set) var isLoggedIn: Bool = false

    private let keychain: KeychainService
    private let userStore: UserStore
    private let sessionKey = "auth_session"

    init(keychain: KeychainService, userStore: UserStore) {
        self.keychain = keychain
        self.userStore = userStore
    }

    static func live() -> AuthManager {
        AuthManager(keychain: .shared, userStore: UserStore())
    }

    func loadSession() {
        let hasLaunchedKey = "has_launched_before"
        let defaults = UserDefaults.standard
        if !defaults.bool(forKey: hasLaunchedKey) {
            defaults.set(true, forKey: hasLaunchedKey)
            keychain.removeValue(for: sessionKey)
            isLoggedIn = false
            return
        }

        let hasSession = keychain.getBool(for: sessionKey)
        if hasSession, userStore.loadUser() == nil {
            keychain.removeValue(for: sessionKey)
            isLoggedIn = false
            return
        }

        isLoggedIn = hasSession
    }

    func register(email: String, password: String, confirmPassword: String, fullName: String) throws {
        let trimmedName = fullName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard isValid(email: email), !password.isEmpty, !trimmedName.isEmpty else {
            throw AuthError.validationFailed
        }
        guard password == confirmPassword else {
            throw AuthError.passwordMismatch
        }

        userStore.saveUser(email: email, password: password, fullName: trimmedName)
        keychain.setBool(true, for: sessionKey)
        isLoggedIn = true
    }

    func login(email: String, password: String) throws {
        guard isValid(email: email), !password.isEmpty else {
            throw AuthError.validationFailed
        }
        guard let user = userStore.loadUser() else {
            throw AuthError.userNotFound
        }
        guard user.email == email, user.password == password else {
            throw AuthError.invalidCredentials
        }

        keychain.setBool(true, for: sessionKey)
        isLoggedIn = true
    }

    func logout() {
        keychain.removeValue(for: sessionKey)
        isLoggedIn = false
    }

    func currentUserFullName() -> String {
        userStore.loadUser()?.fullName ?? ""
    }

    func currentUserEmail() -> String {
        userStore.loadUser()?.email ?? ""
    }

    func changePassword(oldPassword: String, newPassword: String) throws {
        guard let user = userStore.loadUser() else {
            throw AuthError.userNotFound
        }
        guard user.password == oldPassword else {
            throw AuthError.wrongPassword
        }
        guard !newPassword.isEmpty else {
            throw AuthError.validationFailed
        }

        userStore.updatePassword(newPassword)
    }

    private func isValid(email: String) -> Bool {
        let trimmed = email.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return false }
        return trimmed.contains("@") && trimmed.contains(".")
    }
}
