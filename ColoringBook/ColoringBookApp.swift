import SwiftUI

@main
struct ColoringBookApp: App {
    @StateObject private var purchaseManager = PurchaseManager()
    @StateObject private var creationsManager = UserCreationsManager()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(purchaseManager)
                .environmentObject(creationsManager)
        }
    }
}
