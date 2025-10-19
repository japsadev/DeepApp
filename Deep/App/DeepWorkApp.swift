import SwiftUI
import RevenueCat
import RevenueCatUI
import ManagedSettings
import FamilyControls

@main
struct DeepWorkApp: App {
    @StateObject var premiumManager = PremiumManager.shared
    @State private var showInitialPaywall = false

    init() {
        Purchases.logLevel = .debug
        Purchases.configure(withAPIKey: "appl_GtseVChBFfFLFBnJfeLkolNXDYS")
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .fullScreenCover(isPresented: $showInitialPaywall) {
                    CustomPaywallView(displayCloseButton: true)
                }
                .environmentObject(premiumManager)
                .task {
                    // Premium durumunu kontrol et
                    await premiumManager.checkPremiumStatus()
                    // Premium değilse paywall'ı göster
                    showInitialPaywall = !premiumManager.isPremium
                }
        }
    }
}
