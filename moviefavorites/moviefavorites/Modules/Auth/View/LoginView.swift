import SwiftUI

struct LoginView: View {
    @StateObject var viewModel: AuthViewModel
    let onAuthenticated: () -> Void

    var body: some View {
        Form {
            Section {
                TextField("Auth.Email", text: $viewModel.email)
                    .textInputAutocapitalization(.never)
                    .keyboardType(.emailAddress)
                SecureField("Auth.Password", text: $viewModel.password)
                    .textContentType(.oneTimeCode)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
            }

            Button("Auth.Login") {
                if viewModel.login() {
                    onAuthenticated()
                }
            }
            .disabled(viewModel.email.isEmpty || viewModel.password.isEmpty)
        }
        .navigationTitle("Auth.Login")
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
    LoginView(viewModel: AuthViewModel(authManager: AuthManager.live()), onAuthenticated: { })
}
