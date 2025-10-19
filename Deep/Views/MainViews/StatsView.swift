import SwiftUI
import Charts
import RevenueCat
import RevenueCatUI

struct StatsView: View {
    @StateObject private var premiumManager = PremiumManager.shared
    @StateObject private var sessionManager = SessionManager.shared
    @State private var sessions: [Session] = []
    @State private var selectedTag: String?
    @State private var timeRange: TimeRange = .day
    @State private var showLogs = false
    @State private var selectedDate: Date = Date()
    @State private var tags: [Tag] = []
    @State private var showPaywall = false

    enum TimeRange: String, CaseIterable {
        case day = "Day"
        case week = "Week"
        case month = "Month"
        case year = "Year"
    }

    var displayedSessions: [Session] {
        if premiumManager.isPremium {
            return sessionManager.sessions // Use sessionManager's sessions directly
        } else {
            return DummyData.dummySessions
        }
    }

    var displayedTags: [Tag] {
        if premiumManager.isPremium {
            return tags
        } else {
            return DummyData.dummyTags
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    TagFilterView(selectedTag: $selectedTag, sessions: displayedSessions, tags: displayedTags)

                    TimeRangeView(timeRange: $timeRange, selectedDate: $selectedDate)

                    TotalFocusTimeCard(sessions: filteredSessions, tagColor: selectedTagColor)
                    HStack {
                        SessionCountCard(sessions: filteredSessions, tagColor: selectedTagColor)
                        AverageSessionDurationCard(sessions: filteredSessions, tagColor: selectedTagColor)
                    }

                    switch timeRange {
                    case .day:
                        FocusedTimeDistributionChart(sessions: filteredSessions, tagColor: selectedTagColor)
                    case .week:
                        WeeklyFocusedTimeDistributionChart(sessions: filteredSessions, tagColor: selectedTagColor)
                    case .month:
                        MonthlyFocusedTimeDistributionChart(sessions: filteredSessions, tagColor: selectedTagColor, selectedDate: selectedDate)
                    case .year:
                        YearlyFocusedTimeDistributionChart(sessions: filteredSessions, tagColor: selectedTagColor, selectedDate: selectedDate)
                    }

                    if timeRange != .day {
                        MostFocusedPeriodChart(sessions: filteredSessions, tagColor: selectedTagColor)
                    }

                    if timeRange == .month || timeRange == .year {
                        MostFocusedDayOfWeekChart(sessions: filteredSessions, tagColor: selectedTagColor)
                    }

                    TopTagsCard(sessions: filteredSessions)

                    Button(action: { showLogs.toggle() }) {
                        Text(showLogs ? "Hide Logs" : "Show Logs")
                            .padding()
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                            .background(Color.gray.opacity(0.1))
                            .cornerRadius(20)
                            .overlay(
                                RoundedRectangle(cornerRadius: 20)
                                    .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                                )
                    }

                    if showLogs {
                        LogList(sessions: filteredSessions)
                    }
                }
                .padding()
            }
            .navigationTitle("Statistics")
            .safeAreaInset(edge: .bottom) {
                if !premiumManager.isPremium {
                    UpgradePrompt(showPaywall: $showPaywall)
                        .padding(.bottom, 8)
                }
            }
            .fullScreenCover(isPresented: $showPaywall) {
                CustomPaywallView(displayCloseButton: true)
            }
        }
        .onAppear {
            print("DEBUG: StatsView appeared")
            loadTags()
            print("DEBUG: Premium status: \(premiumManager.isPremium)")
            print("DEBUG: Session count in SessionManager: \(sessionManager.sessions.count)")
            if premiumManager.isPremium {
                print("DEBUG: Using real sessions")
            } else {
                print("DEBUG: Using dummy sessions")
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: NSNotification.Name("SessionsUpdated"))) { _ in
            print("DEBUG: Received SessionsUpdated notification in StatsView")
            if premiumManager.isPremium {
                loadTags()
            }
        }
    }

    var filteredSessions: [Session] {
        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: selectedDate)
        
        return displayedSessions.filter { session in
            if selectedTag != nil && session.tagName != selectedTag {
                return false
            }
            
            switch timeRange {
            case .day:
                return calendar.isDate(session.date, inSameDayAs: selectedDate)
            case .week:
                let weekStart = calendar.date(from: calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: selectedDate))!
                let weekEnd = calendar.date(byAdding: .day, value: 7, to: weekStart)!
                return session.date >= weekStart && session.date < weekEnd
            case .month:
                return calendar.isDate(session.date, equalTo: selectedDate, toGranularity: .month)
            case .year:
                return calendar.isDate(session.date, equalTo: selectedDate, toGranularity: .year)
            }
        }
    }

    var selectedTagColor: Color {
        if let selectedTag = selectedTag,
           let tag = displayedTags.first(where: { $0.name == selectedTag }) {
            return tag.color
        }
        return .primary
    }

    func loadTags() {
        if let savedTags = UserDefaults.standard.data(forKey: "savedTags"),
           let decodedTags = try? JSONDecoder().decode([Tag].self, from: savedTags) {
            tags = decodedTags.sorted(by: { $0.order < $1.order })
        }
    }
}

extension View {
    func snapshot() -> UIImage? {
        let renderer = ImageRenderer(content: self)
        renderer.scale = UIScreen.main.scale
        renderer.isOpaque = true
        
        // Ensure we're on the main thread
        if Thread.isMainThread {
            return renderer.uiImage
        } else {
            var result: UIImage?
            DispatchQueue.main.sync {
                result = renderer.uiImage
            }
            return result
        }
    }
    
    func addWatermark() -> some View {
        self.overlay(
            VStack {
                Spacer()
                HStack {
                    Spacer()
                    HStack(spacing: 4) {
                        Image("AppIcon")
                            .resizable()
                            .frame(width: 20, height: 20)
                            .cornerRadius(4)
                        Text("Deep Work")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(.secondary)
                    }
                    .padding(12)
                }
            }
        )
    }
} 