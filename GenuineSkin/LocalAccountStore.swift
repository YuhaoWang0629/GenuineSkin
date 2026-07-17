import Foundation
import Security

@MainActor
final class LocalAccountStore: ObservableObject {
    @Published private(set) var currentAccount: LocalAccount?

    private let accountKey = "localAccount"
    private let passwordService = "com.genuineskin.local-account"
    private let passwordAccount = "primary-user"

    init() {
        currentAccount = loadAccount()
    }

    func createAccount(name: String, email: String, password: String) throws {
        guard currentAccount == nil else {
            throw AccountError.accountAlreadyExists
        }

        let account = LocalAccount(name: name, email: email.lowercased())
        guard let encoded = try? JSONEncoder().encode(account) else {
            throw AccountError.saveFailed
        }

        try savePassword(password)
        UserDefaults.standard.set(encoded, forKey: accountKey)
        currentAccount = account
    }

    func signIn(email: String, password: String) throws {
        guard let account = loadAccount(), account.email == email.lowercased() else {
            throw AccountError.invalidCredentials
        }

        guard password == storedPassword() else {
            throw AccountError.invalidCredentials
        }

        currentAccount = account
    }

    func signOut() {
        currentAccount = nil
    }

    private func loadAccount() -> LocalAccount? {
        guard let data = UserDefaults.standard.data(forKey: accountKey) else {
            return nil
        }
        return try? JSONDecoder().decode(LocalAccount.self, from: data)
    }

    private func savePassword(_ password: String) throws {
        deleteStoredPassword()
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: passwordService,
            kSecAttrAccount as String: passwordAccount,
            kSecValueData as String: Data(password.utf8)
        ]

        guard SecItemAdd(query as CFDictionary, nil) == errSecSuccess else {
            throw AccountError.saveFailed
        }
    }

    private func storedPassword() -> String? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: passwordService,
            kSecAttrAccount as String: passwordAccount,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]
        var result: CFTypeRef?
        guard SecItemCopyMatching(query as CFDictionary, &result) == errSecSuccess,
              let data = result as? Data else {
            return nil
        }
        return String(data: data, encoding: .utf8)
    }

    private func deleteStoredPassword() {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: passwordService,
            kSecAttrAccount as String: passwordAccount
        ]
        SecItemDelete(query as CFDictionary)
    }
}

struct LocalAccount: Codable, Equatable {
    let name: String
    let email: String
}

enum AccountError: LocalizedError {
    case accountAlreadyExists
    case invalidCredentials
    case saveFailed

    var errorDescription: String? {
        switch self {
        case .accountAlreadyExists:
            "An account is already saved on this device. Please log in."
        case .invalidCredentials:
            "The email or password is incorrect."
        case .saveFailed:
            "Your account could not be saved. Please try again."
        }
    }
}
