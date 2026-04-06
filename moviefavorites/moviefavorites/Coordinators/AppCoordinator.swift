import Foundation
import Combine

@MainActor
final class AppCoordinator: ObservableObject {
    enum Root {
        case auth
        case main
    }

    @Published private(set) var root: Root = .auth

    func setRoot(isLoggedIn: Bool) {
        root = isLoggedIn ? .main : .auth
    }

    func showAuth() {
        root = .auth
    }

    func showMain() {
        root = .main
    }
}
