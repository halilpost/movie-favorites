import SwiftUI

struct RegisterView: View {
    @StateObject var viewModel: AuthViewModel
    let onAuthenticated: () -> Void

    var body: some View {
        Form {
            Section {
                TextField("Auth.FullName", text: $viewModel.fullName)
                    .textInputAutocapitalization(.words)
                TextField("Auth.Email", text: $viewModel.email)
                    .textInputAutocapitalization(.never)
                    .keyboardType(.emailAddress)
                SecureField("Auth.Password", text: $viewModel.password)
                    .textContentType(.oneTimeCode)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                SecureField("Auth.ConfirmPassword", text: $viewModel.confirmPassword)
                    .textContentType(.oneTimeCode)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
            }

            Button("Auth.Register") {
                if viewModel.register() {
                    onAuthenticated()
                }
            }
            .disabled(viewModel.fullName.isEmpty || viewModel.email.isEmpty || viewModel.password.isEmpty || viewModel.confirmPassword.isEmpty)
        }
        .navigationTitle("Auth.Register")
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
    RegisterView(viewModel: AuthViewModel(authManager: AuthManager.live()), onAuthenticated: { })
}
