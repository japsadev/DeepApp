import SwiftUI
import RevenueCat
import RevenueCatUI
import Shimmer
import FamilyControls

struct SettingsView: View {
    @StateObject private var premiumManager = PremiumManager.shared
    @StateObject private var screenTimeManager = ScreenTimeManager.shared
    @AppStorage("appTheme") private var appTheme: String = "System"
    @AppStorage("notificationsEnabled") private var notificationsEnabled: Bool = false
    @AppStorage("appLanguage") private var appLanguage: String = "English"
    @AppStorage("hapticFeedbackEnabled") private var hapticFeedbackEnabled: Bool = true
    @State private var showingTagManagement = false
    @State private var tags: [Tag] = []
    @State private var selectedTag: Tag?
    @State private var isRestoring = false
    @State private var showRestoreAlert = false
    @State private var restoreAlertMessage = ""
    @State private var restoreAlertTitle = ""
    @State private var showPaywall = false

    let themes = ["System", "Light", "Dark"]

    var body: some View {
        NavigationStack {
            List {
                // Pro Features Section
                Section {
                    Button(action: {
                        if !premiumManager.isPremium {
                            showPaywall = true
                        }
                    }) {
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Text(premiumManager.isPremium ? "You are" : "Upgrade to")
                                    .font(.title3)
                                    .bold()
                                    .foregroundColor(.primary)
                                Text(premiumManager.isPremium ? "PRO" : "PRO")
                                    .font(.title3.bold())
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 4)
                                    .background(premiumManager.isPremium ? Color.pink.gradient : Color.purple.gradient)
                                    .shimmering(
                                        active: true,
                                        animation: .easeInOut(duration: 1.5).repeatForever(autoreverses: false),
                                        gradient: Gradient(stops: [
                                            .init(color: .primary.opacity(0.9), location: 0),
                                            .init(color: .primary, location: 0.5),
                                            .init(color: .primary.opacity(0.9), location: 1)
                                        ]),
                                        bandSize: 0.3
                                    )
                                    .foregroundColor(.white)
                                    .cornerRadius(8)
                            }

                            Text(premiumManager.isPremium ?
                                "Thank you for supporting Deep. Enjoy all premium features!" :
                                "Switch to Pro plan to get access to unlimited tags, sessions stats, timeline view and more")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                                .multilineTextAlignment(.leading)

                            Button(action: {
                                if !premiumManager.isPremium {
                                    showPaywall = true
                                }
                            }) {
                                HStack {
                                    Image(systemName: premiumManager.isPremium ? "heart.fill" : "bolt.fill")
                                    Text(premiumManager.isPremium ? "Thank You!" : "Upgrade")
                                }
                                .font(.headline)
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(premiumManager.isPremium ? Color.pink.gradient : Color.blue.gradient)
                                .cornerRadius(12)
                                .shimmering(
                                    active: true,
                                    animation: .easeInOut(duration: 1.5).repeatForever(autoreverses: false),
                                    gradient: Gradient(stops: [
                                        .init(color: .primary.opacity(0.9), location: 0),
                                        .init(color: .primary, location: 0.5),
                                        .init(color: .primary.opacity(0.9), location: 1)
                                    ]),
                                    bandSize: 0.3
                                )
                            }
                            .padding(.top, 8)
                        }
                        .padding(.top, 8)
                        .padding(.bottom, 8)
                        .background(Color.clear)
                        .cornerRadius(16)
                    }
                    .disabled(premiumManager.isPremium)
                }

                // App Settings Section
                Section {
                    Picker(selection: $appTheme) {
                        ForEach(themes, id: \.self) { theme in
                            Text(theme).tag(theme)
                        }
                    } label: {
                        Label {
                            Text("App theme")
                        } icon: {
                            Image(systemName: "circle.lefthalf.filled")
                                .foregroundColor(.primary)
                        }
                    }

                    NavigationLink {
                        AppIconSelectionView()
                    } label: {
                        Label {
                            Text("App Icon")
                        } icon: {
                            Image(systemName: "app.badge")
                                .foregroundColor(.primary)
                        }
                    }

                    Toggle(isOn: $notificationsEnabled) {
                        Label {
                            Text("Notifications")
                        } icon: {
                            Image(systemName: "bell")
                                .foregroundColor(.primary)
                        }
                    }
                    .tint(.blue)
                    .onChange(of: notificationsEnabled) { newValue in
                        if newValue {
                            requestNotificationPermission()
                        }
                    }

                    Toggle(isOn: $hapticFeedbackEnabled) {
                        Label {
                            Text("Haptic Feedback")
                        } icon: {
                            Image(systemName: "iphone.radiowaves.left.and.right")
                                .foregroundColor(.primary)
                        }
                    }
                    .tint(.blue)

                    NavigationLink(destination: TagManagementView(tags: $tags, selectedTag: $selectedTag)) {
                        Label {
                            Text("Manage Tags")
                        } icon: {
                            Image(systemName: "tag")
                                .foregroundColor(.primary)
                        }
                    }
                }


                // App Blocking Section
                Section(header: Text("Focus Settings")) {
                    Button(action: {
                        Task {
                            await screenTimeManager.showPicker()
                        }
                    }) {
                        Label {
                            Text("Select Apps to Block")
                        } icon: {
                            Image(systemName: "lock.shield")
                                .foregroundColor(.primary)
                        }
                    }
                    
                    if !screenTimeManager.selectedApps.isEmpty {
                        HStack {
                            Image(systemName: "checkmark.shield")
                                .foregroundColor(.green)
                            Text("\(screenTimeManager.selectedApps.count) apps will be blocked during focus")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                    }
                }
                .sheet(isPresented: $screenTimeManager.showAppPicker) {
                    NavigationStack {
                        FamilyActivityPicker(selection: $screenTimeManager.selection)
                            .navigationTitle("Select Apps")
                            .navigationBarTitleDisplayMode(.inline)
                            .toolbar {
                                ToolbarItem(placement: .navigationBarTrailing) {
                                    Button("Done") {
                                        screenTimeManager.hidePicker()
                                    }
                                }
                            }
                    }
                    .presentationDetents([.large])
                    .interactiveDismissDisabled()
                }

                // Share & Rate Section
                Section {
                    Button(action: {
                        shareApp()
                    }) {
                        Label {
                            Text("Share App")
                        } icon: {
                            Image(systemName: "square.and.arrow.up")
                                .foregroundColor(.primary)
                        }
                    }

                    Button(action: {
                        rateApp()
                    }) {
                        Label {
                            Text("Rate Us")
                        } icon: {
                            Image(systemName: "star")
                                .foregroundColor(.primary)
                        }
                    }

                    Button(action: {
                        Task {
                            isRestoring = true
                            let restored = await premiumManager.restorePurchases()
                            isRestoring = false

                            restoreAlertTitle = restored ? "Success" : "No Purchases Found"
                            restoreAlertMessage = restored ?
                                "Your purchases have been restored successfully." :
                                "No previous purchases were found to restore."
                            showRestoreAlert = true
                        }
                    }) {
                        HStack {
                            Label {
                                Text("Restore Purchases")
                            } icon: {
                                Image(systemName: "arrow.clockwise")
                                    .foregroundColor(.primary)
                            }

                            if isRestoring {
                                Spacer()
                                ProgressView()
                                    .tint(.primary)
                            }
                        }
                    }
                    .disabled(isRestoring)
                    .alert(restoreAlertTitle, isPresented: $showRestoreAlert) {
                        Button("OK", role: .cancel) { }
                    } message: {
                        Text(restoreAlertMessage)
                    }
                }

                // More Apps Section
                Section(header: Text("More Apps")) {
                    ForEach(otherApps) { app in
                        Button(action: {
                            openAppStore(appId: app.appStoreId)
                        }) {
                            HStack {
                                Image(app.iconName)
                                    .resizable()
                                    .frame(width: 40, height: 40)
                                    .cornerRadius(8)

                                VStack(alignment: .leading) {
                                    Text(app.name)
                                        .font(.headline)
                                    Text(app.description)
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }

                                Spacer()

                                Image(systemName: "chevron.right")
                                    .foregroundColor(.secondary)
                            }
                        }
                    }
                }

                // App Info Section
                Section {
                    VStack(alignment: .center, spacing: 8) {
                        if let iconsDictionary = Bundle.main.infoDictionary?["CFBundleIcons"] as? [String: Any],
                           let primaryIconsDictionary = iconsDictionary["CFBundlePrimaryIcon"] as? [String: Any],
                           let iconFiles = primaryIconsDictionary["CFBundleIconFiles"] as? [String],
                           let lastIcon = iconFiles.last {
                            if let iconImage = UIImage(named: lastIcon) {
                                Image(uiImage: iconImage)
                                    .resizable()
                                    .frame(width: 60, height: 60)
                                    .cornerRadius(12)
                                    .shimmering(
                                        active: true,
                                        animation: .easeInOut(duration: 1.5).repeatForever(autoreverses: false),
                                        gradient: Gradient(stops: [
                                            .init(color: .primary.opacity(0.9), location: 0),
                                            .init(color: .primary, location: 0.5),
                                            .init(color: .primary.opacity(0.9), location: 1)
                                        ]),
                                        bandSize: 0.3
                                    )
                            }
                        }

                        Text("1.0.1")
                            .font(.footnote)
                            .foregroundColor(.secondary)

                        HStack(spacing: 20) {
                            Button("Privacy policy") {
                                if let url = URL(string: "https://kamiapp.framer.website/page/privacy-policy") {
                                    UIApplication.shared.open(url)
                                }
                            }
                            Button("Terms of service") {
                                if let url = URL(string: "https://kamiapp.framer.website/page/terms-conditions") {
                                    UIApplication.shared.open(url)
                                }
                            }
                        }
                        .font(.footnote)
                        .foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                    .listRowBackground(Color.clear)
                }
            }
            .navigationTitle("Settings")
            .fullScreenCover(isPresented: $showPaywall) {
                CustomPaywallView(displayCloseButton: true)
            }
            .onAppear {
                loadTags()
            }
        }
        .preferredColorScheme(colorScheme)
        .task {
            await screenTimeManager.checkAuthorization()
        }
    }

    private var colorScheme: ColorScheme? {
        switch appTheme {
        case "Light":
            return .light
        case "Dark":
            return .dark
        default:
            return nil
        }
    }

    private func loadTags() {
        if let savedTags = UserDefaults.standard.data(forKey: "savedTags"),
           let decodedTags = try? JSONDecoder().decode([Tag].self, from: savedTags) {
            tags = decodedTags
        }
    }

    func shareApp() {
        let appUrl = URL(string: "https://apps.apple.com/app/id6737627026")!
        let activityVC = UIActivityViewController(
            activityItems: ["Check out Deep!", appUrl],
            applicationActivities: nil
        )
        
        guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let window = windowScene.windows.first,
              let rootVC = window.rootViewController else { return }
        
        if UIDevice.current.userInterfaceIdiom == .pad {
            activityVC.popoverPresentationController?.sourceView = window
            activityVC.popoverPresentationController?.sourceRect = CGRect(
                x: window.bounds.midX,
                y: window.bounds.midY,
                width: 0,
                height: 0
            )
        }
        
        rootVC.present(activityVC, animated: true)
    }

    func rateApp() {
        let appId = "6737627026"
        if let url = URL(string: "itms-apps://itunes.apple.com/app/id\(appId)?action=write-review") {
            UIApplication.shared.open(url)
        }
    }

    func openAppStore(appId: String) {
        if let url = URL(string: "itms-apps://itunes.apple.com/app/id\(appId)") {
            UIApplication.shared.open(url)
        }
    }

    private func saveTags() {
        if let encoded = try? JSONEncoder().encode(tags) {
            UserDefaults.standard.set(encoded, forKey: "savedTags")
        }
    }

    private func requestNotificationPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
            DispatchQueue.main.async {
                if !granted {
                    notificationsEnabled = false
                }
                if let error = error {
                    print("Notification permission error: \(error.localizedDescription)")
                }
            }
        }
    }
} 
