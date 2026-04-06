import SwiftUI

struct AuthCoordinatorView: View, Coordinator {
    typealias CoordinatorView = AuthCoordinatorView
    enum Route: Hashable {
        case login
        case register
    }

    @State private var path = NavigationPath()
    @StateObject private var authManager: AuthManager

    init(authManager: AuthManager) {
        _authManager = StateObject(wrappedValue: authManager)
    }

    var body: some View {
        NavigationStack(path: $path) {
            AuthRootView(onLogin: {
                path.append(Route.login)
            }, onRegister: {
                path.append(Route.register)
            })
            .navigationDestination(for: Route.self) { route in
                switch route {
                case .login:
                    LoginView(viewModel: AuthViewModel(authManager: authManager)) {
                        path.removeLast(path.count)
                    }
                case .register:
                    RegisterView(viewModel: AuthViewModel(authManager: authManager)) {
                        path.removeLast(path.count)
                    }
                }
            }
        }
    }

    @ViewBuilder func start() -> AuthCoordinatorView {
        self
    }
}
