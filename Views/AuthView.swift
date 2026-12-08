import SwiftUI
import SwiftData

struct AuthView: View {
    @Environment(\.modelContext) private var context
    @Bindable var viewModel: AuthViewModel

    @FocusState private var focusedField: Field?

    private enum Field: Hashable {
        case email
        case password
    }

    private let cardTextColor = Color(red: 0.24, green: 0.14, blue: 0.08)

    var body: some View {
        NavigationStack {
            ZStack {
                Color.appBackground
                    .ignoresSafeArea()
                    .onTapGesture {
                        focusedField = nil
                    }

                VStack(spacing: 24) {
                    Image(systemName: "cup.and.saucer.fill")
                        .font(.system(size: 64))
                        .foregroundStyle(.accent)

                    Text(viewModel.isRegistering ? "Create Account" : "Welcome Back")
                        .font(.title.bold())
                        .foregroundStyle(Color.appText)

                    VStack(spacing: 16) {
                        TextField("Email", text: $viewModel.email)
                            .foregroundStyle(cardTextColor)
                            .tint(.accentColor)
                            .focused($focusedField, equals: .email)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                            .keyboardType(.emailAddress)
                            .textContentType(.emailAddress)
                            .submitLabel(.next)
                            .onSubmit {
                                focusedField = .password
                            }
                            .padding()
                            .background(Color.white.opacity(0.9), in: .rect(cornerRadius: 12))

                        SecureField("Password", text: $viewModel.password)
                            .foregroundStyle(cardTextColor)
                            .tint(.accentColor)
                            .focused($focusedField, equals: .password)
                            .textContentType(viewModel.isRegistering ? .newPassword : .password)
                            .submitLabel(.go)
                            .onSubmit {
                                submitAuth()
                            }
                            .padding()
                            .background(Color.white.opacity(0.9), in: .rect(cornerRadius: 12))
                    }

                    if let error = viewModel.errorMessage {
                        Text(error)
                            .foregroundStyle(.red)
                            .font(.caption)
                            .multilineTextAlignment(.center)
                    }

                    Button(viewModel.isRegistering ? "Sign Up" : "Sign In") {
                        submitAuth()
                    }
                    .font(.headline)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.accentColor, in: .rect(cornerRadius: 12))

                    Button(viewModel.isRegistering ? "Already have an account? Sign In" : "Don't have an account? Sign Up") {
                        viewModel.isRegistering.toggle()
                        viewModel.errorMessage = nil
                    }
                    .font(.subheadline)
                    .foregroundStyle(Color.appText)
                }
                .padding()
            }
        }
    }

    private func submitAuth() {
        focusedField = nil
        if viewModel.isRegistering {
            viewModel.signUp(context: context)
        } else {
            viewModel.signIn(context: context)
        }
    }
}
