import SwiftUI

struct LoginView: View {
    @State private var route: AuthenticationRoute = .splash

    var body: some View {
        Group {
            switch route {
            case .splash:
                SplashView(
                    logIn: { route = .login },
                    signUp: { route = .createAccount },
                    continueAsGuest: { route = .welcome(isGuest: true) }
                )
            case .login:
                LogInScreen(
                    createAccount: { route = .createAccount },
                    continueAsGuest: { route = .welcome(isGuest: true) },
                    signedIn: { route = .welcome(isGuest: false) }
                )
            case .createAccount:
                CreateAccountScreen(
                    logIn: { route = .login },
                    continueAsGuest: { route = .welcome(isGuest: true) },
                    accountCreated: { route = .welcome(isGuest: false) }
                )
            case let .welcome(isGuest):
                WelcomeScreen(isGuest: isGuest, startOver: { route = .splash })
            }
        }
        .animation(.easeInOut(duration: 0.22), value: route)
    }
}

private enum AuthenticationRoute: Equatable {
    case splash
    case login
    case createAccount
    case welcome(isGuest: Bool)
}

private struct SplashView: View {
    let logIn: () -> Void
    let signUp: () -> Void
    let continueAsGuest: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            Spacer(minLength: 46)

            BrandMark()

            ZStack(alignment: .bottom) {
                Ellipse()
                    .fill(.white.opacity(0.7))
                    .frame(width: 266, height: 244)

                IllustrationView()
                    .frame(width: 200, height: 232)
                    .offset(y: 8)
            }
            .padding(.top, 44)

            Rectangle()
                .fill(Color.brandText.opacity(0.45))
                .frame(height: 1)
                .padding(.horizontal, 46)
                .padding(.top, 0)

            Text("Scan, monitor and understand your skin\nwith personalised insights.")
                .multilineTextAlignment(.center)
                .font(.system(size: 16))
                .foregroundStyle(Color.brandText)
                .padding(.top, 31)

            Spacer()

            VStack(spacing: 30) {
                FilledButton(title: "Continue as Guest", action: continueAsGuest)
                OutlineButton(title: "Log In", action: logIn)
                HStack(spacing: 4) {
                    Text("Don't have an account?")
                    Button("Sign Up", action: signUp)
                        .foregroundStyle(Color.brand)
                }
                .font(.footnote)
                .foregroundStyle(Color.brandText)
            }
            .padding(.horizontal, 36)
            .padding(.bottom, 30)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.screenBackground.ignoresSafeArea())
    }
}

private struct LogInScreen: View {
    let createAccount: () -> Void
    let continueAsGuest: () -> Void
    let signedIn: () -> Void
    @EnvironmentObject private var accountStore: LocalAccountStore
    @State private var email = ""
    @State private var password = ""
    @State private var errorMessage: String?

    var body: some View {
        AuthenticationForm(title: "Log In", subtitle: "Welcome back! Please log in to continue.") {
            FormField(label: "Email", placeholder: "Enter your email", text: $email, contentType: .emailAddress)
            FormField(label: "Password", placeholder: "Enter your password", text: $password, contentType: .password, secure: true)

            Button("Forgot password?") {
                errorMessage = "Password reset is coming soon."
            }
            .font(.footnote.weight(.medium))
            .foregroundStyle(Color.brand)
            .frame(maxWidth: .infinity, alignment: .trailing)
            .padding(.top, 3)

            if let errorMessage {
                Text(errorMessage)
                    .font(.footnote)
                    .foregroundStyle(Color.brand)
            }

            FilledButton(title: "Log In") {
                if email.contains("@") && password.count >= 6 {
                    do {
                        try accountStore.signIn(email: email, password: password)
                        signedIn()
                    } catch {
                        errorMessage = error.localizedDescription
                    }
                } else {
                    errorMessage = "Enter a valid email and a password of at least 6 characters."
                }
            }
            .padding(.top, 50)

            OrDivider()
                .padding(.top, 20)
            OutlineButton(title: "Continue as Guest", action: continueAsGuest)
                .padding(.top, 32)
        } footer: {
            HStack(spacing: 4) {
                Text("Don't have an account?")
                Button("Sign Up", action: createAccount).foregroundStyle(Color.brand)
            }
        }
    }
}

private struct CreateAccountScreen: View {
    let logIn: () -> Void
    let continueAsGuest: () -> Void
    let accountCreated: () -> Void
    @EnvironmentObject private var accountStore: LocalAccountStore
    @State private var name = ""
    @State private var email = ""
    @State private var password = ""
    @State private var errorMessage: String?

    var body: some View {
        AuthenticationForm(title: "Create Account", subtitle: "Create an account to save your results and track\nchanges.") {
            FormField(label: "Full Name", placeholder: "Enter your name", text: $name, contentType: .name)
            FormField(label: "Email", placeholder: "Enter your email", text: $email, contentType: .emailAddress)
            FormField(label: "Password", placeholder: "Enter your password", text: $password, contentType: .newPassword, secure: true)

            if let errorMessage {
                Text(errorMessage)
                    .font(.footnote)
                    .foregroundStyle(Color.brand)
            }

            FilledButton(title: "Create Account") {
                if !name.isEmpty && email.contains("@") && password.count >= 6 {
                    do {
                        try accountStore.createAccount(name: name, email: email, password: password)
                        accountCreated()
                    } catch {
                        errorMessage = error.localizedDescription
                    }
                } else {
                    errorMessage = "Complete all fields with a valid email and password."
                }
            }
            .padding(.top, 93)

            OrDivider()
                .padding(.top, 35)
            OutlineButton(title: "Continue as Guest", action: continueAsGuest)
                .padding(.top, 32)
        } footer: {
            HStack(spacing: 4) {
                Text("Already have an account?")
                Button("Log In", action: logIn).foregroundStyle(Color.brand)
            }
        }
    }
}

private struct AuthenticationForm<Content: View, Footer: View>: View {
    let title: String
    let subtitle: String
    @ViewBuilder let content: Content
    @ViewBuilder let footer: Footer

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 0) {
                Text(title)
                    .font(.system(size: 38, weight: .medium))
                    .foregroundStyle(.black)
                    .padding(.top, 72)

                Text(subtitle)
                    .font(.system(size: 15))
                    .multilineTextAlignment(.center)
                    .foregroundStyle(Color.brandText)
                    .padding(.top, 18)

                VStack(spacing: 26) { content }
                    .padding(.top, 38)
                    .padding(.horizontal, 26)

                footer
                    .font(.footnote)
                    .foregroundStyle(Color.brandText)
                    .padding(.top, 38)
                    .padding(.bottom, 25)
            }
        }
        .background(Color.screenBackground.ignoresSafeArea())
    }
}

private struct FormField: View {
    let label: String
    let placeholder: String
    @Binding var text: String
    let contentType: UITextContentType
    var secure = false

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(label).font(.system(size: 16, weight: .semibold))
            Group {
                if secure {
                    SecureField(placeholder, text: $text)
                } else {
                    TextField(placeholder, text: $text)
                        .keyboardType(contentType == .emailAddress ? .emailAddress : .default)
                        .textInputAutocapitalization(contentType == .emailAddress ? .never : .words)
                }
            }
            .textContentType(contentType)
            .font(.system(size: 14))
            .padding(.horizontal, 13)
            .frame(height: 38)
            .background(Color.brand.opacity(0.03), in: RoundedRectangle(cornerRadius: 5))
            .overlay(RoundedRectangle(cornerRadius: 5).stroke(Color.brand.opacity(0.82)))
        }
        .foregroundStyle(.black)
    }
}

private struct FilledButton: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 38)
                .background(Color.brand, in: Capsule())
        }
    }
}

private struct OutlineButton: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(Color.brand)
                .frame(maxWidth: .infinity)
                .frame(height: 38)
                .overlay(Capsule().stroke(Color.brand))
        }
    }
}

private struct OrDivider: View {
    var body: some View {
        HStack(spacing: 28) {
            Rectangle().fill(Color.brand.opacity(0.32)).frame(height: 1)
            Text("or").font(.system(size: 16, weight: .semibold)).foregroundStyle(.black)
            Rectangle().fill(Color.brand.opacity(0.32)).frame(height: 1)
        }
    }
}

private struct BrandMark: View {
    var body: some View {
        VStack(spacing: 0) {
            Image("logo")
                .resizable()
                .scaledToFit()
                .frame(width: 110, height: 70)
            Text("genuine")
                .font(.system(size: 53, weight: .regular, design: .serif))
            Text("— S K I N —")
                .font(.system(size: 20, weight: .regular, design: .serif))
                .tracking(1.8)
        }
        .foregroundStyle(Color.brand)
    }
}

private struct IllustrationView: View {
    var body: some View {
        Image(systemName: "person.crop.circle.fill")
            .resizable()
            .scaledToFit()
            .foregroundStyle(Color.brandText.opacity(0.88))
            .overlay(alignment: .center) {
                Image(systemName: "iphone")
                    .font(.system(size: 49, weight: .medium))
                    .foregroundStyle(Color.brand)
                    .offset(x: 18, y: 28)
            }
    }
}

private struct WelcomeScreen: View {
    let isGuest: Bool
    let startOver: () -> Void

    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: isGuest ? "face.smiling" : "checkmark.circle.fill")
                .font(.system(size: 68))
                .foregroundStyle(Color.brand)
            Text(isGuest ? "Welcome, guest" : "You're all set")
                .font(.system(size: 32, weight: .medium))
            Text(isGuest ? "You can explore Genuine Skin without an account." : "Your Genuine Skin account is ready.")
                .multilineTextAlignment(.center)
                .foregroundStyle(Color.brandText)
            OutlineButton(title: "Back to Start", action: startOver)
                .padding(.top, 20)
                .padding(.horizontal, 36)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.screenBackground.ignoresSafeArea())
    }
}

private extension Color {
    static let screenBackground = Color(red: 0.985, green: 0.953, blue: 0.94)
    static let brand = Color(red: 0.71, green: 0.40, blue: 0.35)
    static let brandText = Color(red: 0.13, green: 0.11, blue: 0.11)
}

struct LoginView_Previews: PreviewProvider {
    static var previews: some View {
        LoginView()
    }
}
