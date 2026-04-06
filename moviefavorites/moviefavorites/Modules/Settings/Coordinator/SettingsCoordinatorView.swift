import SwiftUI

struct SettingsCoordinatorView: View, Coordinator {
    typealias CoordinatorView = SettingsCoordinatorView

    let onLogout: () -> Void
    @ObservedObject var settings: SettingsStore
    @ObservedObject var authManager: AuthManager

    @State private var showChangePassword = false

    var body: some View {
        NavigationStack {
            SettingsView(
                fullName: authManager.currentUserFullName(),
                email: authManager.currentUserEmail(),
                settings: settings,
                onChangePassword: {
                    showChangePassword = true
                },
                onLogout: {
                    authManager.logout()
                    onLogout()
                }
            )
            .navigationDestination(isPresented: $showChangePassword) {
                ChangePasswordView(viewModel: AuthViewModel(authManager: authManager)) {
                    showChangePassword = false
                }
            }
        }
    }

    @ViewBuilder func start() -> SettingsCoordinatorView {
        self
    }
}
