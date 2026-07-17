import SwiftUI

@main
struct GenuineSkinApp: App {
    @StateObject private var accountStore = LocalAccountStore()

    var body: some Scene {
        WindowGroup {
            LoginView()
                .environmentObject(accountStore)
        }
    }
}
