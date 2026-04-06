import SwiftUI

struct AppCoordinatorView: View {
    @StateObject private var coordinator = AppCoordinator()
    @StateObject private var authManager = AuthManager.live()
    @StateObject private var settings = SettingsStore()
    @State private var selectedTab: Int = 0

    var body: some View {
        Group {
            switch coordinator.root {
            case .auth:
                AuthCoordinatorView(authManager: authManager)
                    .start()
            case .main:
                MainCoordinatorView(
                    onLogout: {
                        authManager.logout()
                        coordinator.showAuth()
                    },
                    authManager: authManager,
                    settings: settings,
                    selectedTab: $selectedTab
                )
                .start()
            }
        }
        .preferredColorScheme(settings.theme.colorScheme)
        .applyLocale(settings.language.locale)
        .onAppear {
            authManager.loadSession()
            coordinator.setRoot(isLoggedIn: authManager.isLoggedIn)
        }
        .onChange(of: authManager.isLoggedIn) { newValue in
            coordinator.setRoot(isLoggedIn: newValue)
        }
    }
}

#Preview {
    AppCoordinatorView()
}
