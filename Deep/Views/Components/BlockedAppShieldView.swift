import SwiftUI
import ManagedSettings
import UIKit
import FamilyControls

struct BlockedAppShieldView {
    static func configureShield(_ store: ManagedSettingsStore, apps: Set<ApplicationToken>) {
        // Engelleme ayarları
        store.shield.applications = apps
        store.shield.applicationCategories = ShieldSettings.ActivityCategoryPolicy.specific([])
        store.shield.webDomainCategories = ShieldSettings.ActivityCategoryPolicy.specific([])
        store.shield.webDomains = Set<WebDomainToken>()
    }
} 