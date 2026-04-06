import SwiftUI

struct MainCoordinatorView: View, Coordinator {
    typealias CoordinatorView = MainCoordinatorView
    let onLogout: () -> Void
    let authManager: AuthManager
    let settings: SettingsStore

    @Binding var selectedTab: Int

    var body: some View {
        TabView(selection: $selectedTab) {
            MoviesCoordinatorView(onOpenFavorites: {
                selectedTab = 1
            })
            .start()
            .tabItem {
                Label("Tab.Movies", systemImage: "film")
            }
            .tag(0)

            FavoritesCoordinatorView()
                .start()
                .tabItem {
                    Label("Tab.Favorites", systemImage: "heart")
                }
                .tag(1)

            SettingsCoordinatorView(
                onLogout: onLogout,
                settings: settings,
                authManager: authManager
            )
                .start()
                .tabItem {
                    Label("Tab.Settings", systemImage: "gear")
                }
                .tag(2)
        }
    }

    @ViewBuilder func start() -> MainCoordinatorView {
        self
    }
}
