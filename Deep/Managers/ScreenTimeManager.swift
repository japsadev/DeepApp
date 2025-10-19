import Foundation
import FamilyControls
import ManagedSettings
import DeviceActivity
import SwiftUI

@MainActor
class ScreenTimeManager: ObservableObject {
    static let shared = ScreenTimeManager()
    private let store = ManagedSettingsStore()
    private let center = DeviceActivityCenter()
    
    @Published var isAuthorized = false
    @Published var selection = FamilyActivitySelection()
    @Published var showAppPicker = false
    
    var selectedApps: Set<ApplicationToken> {
        selection.applicationTokens
    }
    
    private init() {
        loadSelection()
    }
    
    func checkAuthorization() async {
        do {
            try await AuthorizationCenter.shared.requestAuthorization(for: .individual)
            isAuthorized = true
        } catch {
            print("Authorization failed: \(error.localizedDescription)")
            isAuthorized = false
            
            // Yetki yoksa Settings'e yönlendir
            if let url = URL(string: UIApplication.openSettingsURLString) {
                await UIApplication.shared.open(url)
            }
        }
    }
    
    func showPicker() async {
        do {
            try await AuthorizationCenter.shared.requestAuthorization(for: .individual)
            await MainActor.run {
                showAppPicker = true
            }
        } catch {
            print("Authorization failed: \(error.localizedDescription)")
        }
    }
    
    func hidePicker() {
        showAppPicker = false
        saveSelection()
    }
    
    func saveSelection() {
        if let encodedSelection = try? JSONEncoder().encode(selection) {
            UserDefaults.standard.set(encodedSelection, forKey: "savedAppSelection")
        }
    }
    
    private func loadSelection() {
        if let savedData = UserDefaults.standard.data(forKey: "savedAppSelection"),
           let decodedSelection = try? JSONDecoder().decode(FamilyActivitySelection.self, from: savedData) {
            selection = decodedSelection
        }
    }
    
    func startMonitoring(for duration: TimeInterval) {
        guard isAuthorized else { return }
        
        // Configure the activity
        let schedule = DeviceActivitySchedule(
            intervalStart: DateComponents(hour: 0, minute: 0),
            intervalEnd: DateComponents(hour: 23, minute: 59),
            repeats: false
        )
        
        let activity = DeviceActivityName("com.deepwork.focusSession")
        
        do {
            try center.startMonitoring(
                activity,
                during: schedule
            )
            
            // Apply shield settings
            BlockedAppShieldView.configureShield(store, apps: selectedApps)
            
        } catch {
            print("Failed to start monitoring: \(error)")
        }
    }
    
    func stopMonitoring() {
        let activity = DeviceActivityName("com.deepwork.focusSession")
        center.stopMonitoring([activity])
        
        // Remove all shields
        store.shield.applications = nil
        store.shield.applicationCategories = ShieldSettings.ActivityCategoryPolicy.specific([])
        store.shield.webDomainCategories = ShieldSettings.ActivityCategoryPolicy.specific([])
        store.shield.webDomains = nil
    }
} 