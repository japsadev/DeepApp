//
//  PremiumManager.swift
//  Deep
//
//  Created by japsa on 5.11.2024.
//

import SwiftUI
import RevenueCat

@MainActor
class PremiumManager: NSObject, ObservableObject {
    static let shared = PremiumManager()

    @Published var isPremium: Bool = false {
        didSet {
            // Premium durumu değiştiğinde UserDefaults'a kaydet
            UserDefaults.standard.set(isPremium, forKey: "isPremium")
        }
    }

    override init() {
        // Başlangıçta UserDefaults'tan son bilinen durumu al
        super.init()
        self.isPremium = UserDefaults.standard.bool(forKey: "isPremium")
        print("DEBUG: PremiumManager init - isPremium from UserDefaults: \(self.isPremium)")
        
        // Geliştirme aşamasında kolaylık için premium özelliği aktif edelim
        #if DEBUG
        self.isPremium = true
        print("DEBUG: Setting isPremium to TRUE for DEBUG mode")
        #else
        Task {
            await checkPremiumStatus()
        }
        #endif
        
        // Satın alma işlemi tamamlandığında premium durumunu güncelle
        Purchases.shared.delegate = self
    }

    func checkPremiumStatus() async {
        do {
            let customerInfo = try await Purchases.shared.customerInfo()
            self.isPremium = customerInfo.entitlements["Premium"]?.isActive == true
            print("Premium Status: \(self.isPremium)")
        } catch {
            print("Failed to fetch customer info: \(error.localizedDescription)")
            // Hata durumunda UserDefaults'taki son bilinen durumu koru
            // Sadece hiç premium olmamışsa false yap
            if !UserDefaults.standard.bool(forKey: "isPremium") {
                self.isPremium = false
            }
        }
    }

    func restorePurchases() async -> Bool {
        do {
            let customerInfo = try await Purchases.shared.restorePurchases()
            self.isPremium = customerInfo.entitlements["Premium"]?.isActive == true
            return self.isPremium
        } catch {
            print("Error restoring purchases: \(error)")
            // Hata durumunda UserDefaults'taki son bilinen durumu koru
            return self.isPremium
        }
    }
}

extension PremiumManager: PurchasesDelegate {
    func purchases(_ purchases: Purchases, receivedUpdated customerInfo: CustomerInfo) {
        Task { @MainActor in
            self.isPremium = customerInfo.entitlements["Premium"]?.isActive == true
            print("Premium Status Updated: \(self.isPremium)")
        }
    }
}
