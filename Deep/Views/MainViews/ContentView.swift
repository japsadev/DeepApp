import SwiftUI
import RevenueCat
import RevenueCatUI

struct ContentView: View {
    @StateObject private var premiumManager = PremiumManager.shared
    @State private var selectedTab = 1
    @AppStorage("appTheme") private var appTheme: String = "System"
    @AppStorage("hasSeenOnboarding") private var hasSeenOnboarding: Bool = false
    @State private var isSessionActive = false
    @State private var showOnboarding = false

    var body: some View {
        ZStack(alignment: .bottom) {
            TabView(selection: $selectedTab) {
                StatsView()
                    .tabItem {
                        Label("Stats", systemImage: "chart.bar")
                    }
                    .tag(0)

                FocusView(isFocusScreenActive: .constant(true), isSessionActive: $isSessionActive)
                    .tabItem {
                        Label("Focus", systemImage: "timer")
                    }
                    .tag(1)

                TimelineView()
                    .tabItem {
                        Label("Timeline", systemImage: "clock")
                    }
                    .tag(2)

                SettingsView()
                    .tabItem {
                        Label("Settings", systemImage: "gearshape")
                    }
                    .tag(3)
            }
            .tint(.primary)
            
            if isSessionActive {
                Color(uiColor: .systemBackground)
                    .frame(height: 49)
                    .transition(.opacity)
                    .onTapGesture { }
            }
        }
        .preferredColorScheme(colorScheme)
        .animation(.easeInOut, value: isSessionActive)
        .onChange(of: isSessionActive) { newValue in
            if newValue {
                selectedTab = 1
            }
        }
        .fullScreenCover(isPresented: .init(
            get: { !hasSeenOnboarding },
            set: { if !$0 { hasSeenOnboarding = true } }
        )) {
            OnboardingView()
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
}
