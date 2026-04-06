import SwiftUI

struct SettingsView: View {
    let fullName: String
    let email: String
    @ObservedObject var settings: SettingsStore
    let onChangePassword: () -> Void
    let onLogout: () -> Void

    var body: some View {
        List {
            Section("Settings.Account") {
                HStack {
                    Text("Settings.FullName")
                    Spacer()
                    Text(fullName.isEmpty ? "-" : fullName)
                        .foregroundStyle(.secondary)
                }

                HStack {
                    Text("Settings.Email")
                    Spacer()
                    Text(email.isEmpty ? "-" : email)
                        .foregroundStyle(.secondary)
                }

                Button("Settings.ChangePassword") {
                    onChangePassword()
                }
                Button("Settings.Logout", role: .destructive) {
                    onLogout()
                }
            }

            Section("Settings.App") {
                Picker("Settings.Theme", selection: $settings.theme) {
                    Text("Settings.System").tag(AppTheme.system)
                    Text("Settings.Light").tag(AppTheme.light)
                    Text("Settings.Dark").tag(AppTheme.dark)
                }

                Picker("Settings.Language", selection: $settings.language) {
                    Text("Settings.System").tag(AppLanguage.system)
                    Text("Settings.English").tag(AppLanguage.english)
                    Text("Settings.Turkish").tag(AppLanguage.turkish)
                }

                HStack {
                    Text("Settings.Version")
                    Spacer()
                    Text(Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "-")
                        .foregroundStyle(.secondary)
                }
            }
        }
        .navigationTitle("Tab.Settings")
    }
}

#Preview {
    SettingsView(fullName: "Halil Postacı", email: "halil@example.com", settings: SettingsStore(), onChangePassword: { }, onLogout: { })
}
