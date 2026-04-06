import SwiftUI

struct ChangePasswordView: View {
    @StateObject var viewModel: AuthViewModel
    let onDone: () -> Void

    var body: some View {
        Form {
            Section {
                SecureField("Auth.OldPassword", text: $viewModel.oldPassword)
                    .textContentType(.oneTimeCode)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                SecureField("Auth.NewPassword", text: $viewModel.newPassword)
                    .textContentType(.oneTimeCode)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
            }

            Button("Common.Update") {
                if viewModel.changePassword() {
                    viewModel.oldPassword = ""
                    viewModel.newPassword = ""
                }
            }
            .disabled(viewModel.oldPassword.isEmpty || viewModel.newPassword.isEmpty)
        }
        .navigationTitle("Settings.ChangePassword")
        .navigationBarTitleDisplayMode(.inline)
        .alert("Common.Success", isPresented: Binding(get: {
            viewModel.successMessage != nil
        }, set: { _ in
            viewModel.successMessage = nil
        })) {
            Button("OK") {
                onDone()
            }
        } message: {
            Text(viewModel.successMessage ?? "")
        }
        .alert("Error", isPresented: Binding(get: {
            viewModel.errorMessage != nil
        }, set: { _ in
            viewModel.errorMessage = nil
        })) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(viewModel.errorMessage ?? "")
        }
    }
}

#Preview {
    ChangePasswordView(viewModel: AuthViewModel(authManager: AuthManager.live()), onDone: { })
}
