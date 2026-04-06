import Foundation
import Combine

@MainActor
final class AuthViewModel: ObservableObject {
    @Published var email: String = ""
    @Published var fullName: String = ""
    @Published var password: String = ""
    @Published var confirmPassword: String = ""
    @Published var oldPassword: String = ""
    @Published var newPassword: String = ""
    @Published var errorMessage: String?
    @Published var successMessage: String?
    @Published var isLoading: Bool = false

    private let authManager: AuthManager

    init(authManager: AuthManager) {
        self.authManager = authManager
    }

    func login() -> Bool {
        isLoading = true
        defer { isLoading = false }

        guard isValidEmail(email) else {
            errorMessage = String(localized: "Error.InvalidEmail")
            return false
        }

        do {
            try authManager.login(email: email, password: password)
            return true
        } catch let authError as AuthError {
            switch authError {
            case .userNotFound:
                errorMessage = String(localized: "Error.UserNotFound")
            case .invalidCredentials:
                errorMessage = String(localized: "Error.InvalidCredentials")
            default:
                errorMessage = String(localized: "Error.LoginFailed")
            }
            return false
        } catch {
            errorMessage = String(localized: "Error.LoginFailed")
            return false
        }
    }

    func register() -> Bool {
        isLoading = true
        defer { isLoading = false }

        guard isValidEmail(email) else {
            errorMessage = String(localized: "Error.InvalidEmail")
            return false
        }

        do {
            try authManager.register(email: email, password: password, confirmPassword: confirmPassword, fullName: fullName)
            return true
        } catch let authError as AuthError {
            switch authError {
            case .passwordMismatch:
                errorMessage = String(localized: "Error.PasswordMismatch")
            default:
                errorMessage = String(localized: "Error.RegisterFailed")
            }
            return false
        } catch {
            errorMessage = String(localized: "Error.RegisterFailed")
            return false
        }
    }

    func changePassword() -> Bool {
        isLoading = true
        defer { isLoading = false }

        do {
            try authManager.changePassword(oldPassword: oldPassword, newPassword: newPassword)
            successMessage = String(localized: "Settings.PasswordChangedSuccess")
            return true
        } catch let authError as AuthError {
            switch authError {
            case .wrongPassword:
                errorMessage = String(localized: "Error.WrongPassword")
            default:
                errorMessage = String(localized: "Error.ChangePasswordFailed")
            }
            return false
        } catch {
            errorMessage = String(localized: "Error.ChangePasswordFailed")
            return false
        }
    }

    private func isValidEmail(_ value: String) -> Bool {
        let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.contains("@") && trimmed.contains(".")
    }
}
