import SwiftUI
import RevenueCat
import RevenueCatUI

struct TimelineView: View {
    @Environment(\.colorScheme) private var colorScheme
    @StateObject private var premiumManager = PremiumManager.shared
    @StateObject private var sessionManager = SessionManager.shared
    @State private var currentDate = Date()
    @State private var isLoading = true
    @State private var selectedSession: Session?
    @State private var showPaywall = false
    @State private var showingDeleteAlert = false
    @State private var sessionToDelete: Session?
    @State private var showingEditSheet = false
    @State private var sessionToEdit: Session?
    @State private var slideOffset: CGFloat = 0
    @State private var dragOffset: CGFloat = 0
    @State private var previousDate: Date = Date()
    @State private var nextDate: Date = Date()
    @State private var weekOffset: Int = 0
    @State private var showTodayButton = false
    @State private var todayButtonAlignment: HorizontalAlignment = .trailing
    private let hapticFeedback = UIImpactFeedbackGenerator(style: .light)

    private var backgroundColor: Color {
        colorScheme == .dark ? Color(red: 28/255, green: 28/255, blue: 30/255) : Color(red: 242/255, green: 242/255, blue: 247/255)
    }
    
    private var headerBackgroundColor: Color {
        colorScheme == .dark ? Color.black.opacity(0.3) : Color.white.opacity(0.9)
    }
    
    private var dividerColor: Color {
        colorScheme == .dark ? Color(white: 0.3) : Color(white: 0.8)
    }
    
    private var weekDates: [Date] {
        let calendar = Calendar.current
        
        // Eğer weekOffset değişmişse, mevcut tarihi hafta başına göre ayarla
        if weekOffset != 0 {
            // Önce mevcut tarihin hafta başını bul
            let weekday = calendar.component(.weekday, from: currentDate)
            let mondayOffset = weekday == 1 ? -6 : 2-weekday
            let currentMonday = calendar.date(byAdding: .day, value: mondayOffset, to: currentDate)!
            
            // weekOffset'e göre doğru haftanın başlangıcını hesapla
            let targetMonday = calendar.date(byAdding: .day, value: weekOffset * 7, to: currentMonday)!
            
            // Haftanın günlerini oluştur
            return (0..<7).map { day in
                calendar.date(byAdding: .day, value: day, to: targetMonday)!
            }
        } else {
            // Normal hafta hesaplaması (weekOffset = 0)
            let weekday = calendar.component(.weekday, from: currentDate)
            let mondayOffset = weekday == 1 ? -6 : 2-weekday
            let monday = calendar.date(byAdding: .day, value: mondayOffset, to: currentDate)!
            
            return (0..<7).map { day in
                calendar.date(byAdding: .day, value: day, to: monday)!
            }
        }
    }
    
    private func isSelectedDate(_ date: Date) -> Bool {
        Calendar.current.isDate(date, inSameDayAs: currentDate)
    }
    
    private var isCurrentDateToday: Bool {
        Calendar.current.isDateInToday(currentDate)
    }

    var displayedSessions: [Session] {
        let sessions = premiumManager.isPremium ? sessionManager.sessions : DummyData.dummySessions
        return sessions
            .filter { Calendar.current.isDate($0.date, inSameDayAs: currentDate) }
            .sorted(by: { $0.date < $1.date })
    }

    var body: some View {
        NavigationStack {
            ZStack {
                backgroundColor.ignoresSafeArea()
                
                Group {
                    if isLoading {
                        ProgressView("Loading data...")
                    } else {
                        ZStack {
                            VStack(spacing: 0) {
                                // Calendar header
                                HStack(spacing: 0) {
                                    // Year and Month
                            VStack(alignment: .leading, spacing: 0) {
                                        Text(currentDate.formatted(.dateTime.year()))
                                            .foregroundStyle(.secondary)
                                            .font(.subheadline)
                                        Text(currentDate.formatted(.dateTime.month(.abbreviated)))
                                            .font(.title2.bold())
                                    }
                                    .frame(width: 65)
                                    
                                    // Vertical Divider
                                    Rectangle()
                                        .fill(dividerColor)
                                        .frame(width: 0.5, height: 44)
                                        .padding(.horizontal, 4)

                                    // Week view with scroll
                                    TabView(selection: $weekOffset) {
                                        ForEach(-50...50, id: \.self) { weekIndex in
                                            WeekView(
                                                weekIndex: weekIndex,
                                                currentDate: $currentDate,
                                                weekDates: getWeekDates(for: weekIndex),
                                                colorScheme: colorScheme,
                                                hapticFeedback: hapticFeedback,
                                                updateAdjacentDates: updateAdjacentDates
                                            )
                                        }
                                    }
                                    .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
                                    .frame(height: 60)
                                    .onChange(of: weekOffset) { newOffset in
                                        let calendar = Calendar.current
                                        if let newDate = calendar.date(byAdding: .weekOfYear, value: newOffset, to: getBaseDate()) {
                                            withAnimation {
                                                currentDate = newDate
                                                updateAdjacentDates()
                                            }
                                        }
                                    }
                                }
                                .padding(.vertical, 8)
                                .background(headerBackgroundColor)
                                
                                // Timeline content
                                ZStack {
                                    // Previous day content
                                    ScrollView {
                                        TimelineContent(date: previousDate, sessions: premiumManager.isPremium ? sessionManager.sessions : DummyData.dummySessions, premiumManager: premiumManager, onSessionTap: { session in
                                                            if premiumManager.isPremium {
                                                                selectedSession = session
                                                            } else {
                                                                showPaywall = true
                                                            }
                                        })
                                    }
                                    .offset(x: -UIScreen.main.bounds.width + slideOffset + dragOffset)
                                    
                                    // Current day content
                                    ScrollView {
                                        TimelineContent(date: currentDate, sessions: premiumManager.isPremium ? sessionManager.sessions : DummyData.dummySessions, premiumManager: premiumManager, onSessionTap: { session in
                                            if premiumManager.isPremium {
                                                selectedSession = session
                                            } else {
                                                showPaywall = true
                                            }
                                        })
                                    }
                                    .offset(x: slideOffset + dragOffset)
                                    
                                    // Next day content
                                    ScrollView {
                                        TimelineContent(date: nextDate, sessions: premiumManager.isPremium ? sessionManager.sessions : DummyData.dummySessions, premiumManager: premiumManager, onSessionTap: { session in
                                            if premiumManager.isPremium {
                                                selectedSession = session
                                            } else {
                                                showPaywall = true
                                            }
                                        })
                                    }
                                    .offset(x: UIScreen.main.bounds.width + slideOffset + dragOffset)
                                }
                                .gesture(
                                    DragGesture()
                                        .onChanged { value in
                                            dragOffset = value.translation.width
                                        }
                                        .onEnded { value in
                                            let threshold: CGFloat = 50
                                            if value.translation.width > threshold {
                                                // Swipe right - go to previous day
                                                withAnimation(.easeInOut(duration: 0.3)) {
                                                    slideOffset = UIScreen.main.bounds.width
                                                    dragOffset = 0
                                                }
                                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                                                    currentDate = previousDate
                                                    slideOffset = 0
                                                    updateAdjacentDates()
                                                    updateWeekOffset(for: previousDate)
                                                }
                                            } else if value.translation.width < -threshold {
                                                // Swipe left - go to next day
                                                withAnimation(.easeInOut(duration: 0.3)) {
                                                    slideOffset = -UIScreen.main.bounds.width
                                                    dragOffset = 0
                                                }
                                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                                                    currentDate = nextDate
                                                    slideOffset = 0
                                                    updateAdjacentDates()
                                                    updateWeekOffset(for: nextDate)
                                                }
                                            } else {
                                                // Reset if threshold not met
                                                withAnimation(.easeInOut(duration: 0.3)) {
                                                    dragOffset = 0
                                                }
                                            }
                                        }
                                )
                            }
                            
                            // Today Button
                            VStack {
                                Spacer()
                                HStack {
                                    if todayButtonAlignment == .leading {
                                        TodayButton(colorScheme: colorScheme, alignment: todayButtonAlignment) {
                                            resetToToday()
                                        }
                                        .transition(.move(edge: .leading).combined(with: .opacity))
                                        Spacer()
                                    } else {
                                        Spacer()
                                        TodayButton(colorScheme: colorScheme, alignment: todayButtonAlignment) {
                                            resetToToday()
                                        }
                                        .transition(.move(edge: .trailing).combined(with: .opacity))
                                    }
                                }
                                .padding(.bottom, 16)
                                .padding(.horizontal)
                            }
                            .opacity(showTodayButton && !isCurrentDateToday ? 1 : 0)
                        }
                    }
                }
            }
            .navigationBarHidden(true)
                .safeAreaInset(edge: .bottom) {
                    if !premiumManager.isPremium {
                        UpgradePrompt(showPaywall: $showPaywall)
                            .padding(.bottom, 8)
                    }
                }
                .sheet(item: $selectedSession) { session in
                    NavigationView {
                        List {
                            // Session Detayları
                            Section {
                                // Emoji ve Tag ismi
                                HStack(spacing: 10) {
                                    Text(session.emoji)
                                        .font(.system(size: 24))
                                    Text(session.tagName)
                                        .font(.headline)
                                        .foregroundColor(session.color)
                                }
                                .padding(.vertical, 8)
                                .padding(.horizontal, 12)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(session.color.opacity(0.1))
                                .cornerRadius(12)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(session.color.opacity(0.3), lineWidth: 2)
                                )
                                .listRowInsets(EdgeInsets(top: 4, leading: 16, bottom: 4, trailing: 16))
                                .listRowBackground(Color.clear)
                                
                                // Tarih
                                HStack {
                                    Image(systemName: "calendar")
                                        .foregroundColor(.gray)
                                    Text("Date:")
                                        .foregroundColor(.gray)
                                    Text(session.date.formatted(date: .abbreviated, time: .omitted))
                                }
                                .padding(.vertical, 8)
                                .padding(.horizontal, 12)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(Color.gray.opacity(0.1))
                                .cornerRadius(12)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(Color.gray.opacity(0.3), lineWidth: 2)
                                )
                                .listRowInsets(EdgeInsets(top: 4, leading: 16, bottom: 4, trailing: 16))
                                .listRowBackground(Color.clear)

                                // Başlangıç-Bitiş Saati ve Süre
                                HStack {
                                    Image(systemName: "clock.arrow.2.circlepath")
                                        .foregroundColor(.gray)
                                    HStack(spacing: 16) {
                                        HStack(spacing: 4) {
                                            Text("Start:")
                                                .foregroundColor(.gray)
                                            Text(session.date.formatted(date: .omitted, time: .shortened))
                                        }
                                        HStack(spacing: 4) {
                                            Text("End:")
                                                .foregroundColor(.gray)
                                            Text(session.date.addingTimeInterval(session.duration).formatted(date: .omitted, time: .shortened))
                                        }
                                    }
                                }
                                .padding(.vertical, 8)
                                .padding(.horizontal, 12)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(Color.gray.opacity(0.1))
                                .cornerRadius(12)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(Color.gray.opacity(0.3), lineWidth: 2)
                                )
                                .listRowInsets(EdgeInsets(top: 4, leading: 16, bottom: 4, trailing: 16))
                                .listRowBackground(Color.clear)

                                // Süre
                                HStack {
                                    Image(systemName: "hourglass")
                                        .foregroundColor(.gray)
                                    Text("Time:")
                                        .foregroundColor(.gray)
                                    Text(formatDuration(session.duration))
                                        .fontWeight(.medium)
                                }
                                .padding(.vertical, 8)
                                .padding(.horizontal, 12)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(Color.gray.opacity(0.1))
                                .cornerRadius(12)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(Color.gray.opacity(0.3), lineWidth: 2)
                                )
                                .listRowInsets(EdgeInsets(top: 4, leading: 16, bottom: 4, trailing: 16))
                                .listRowBackground(Color.clear)
                            }
                            .listRowSeparator(.hidden)
                            
                            // Aksiyonlar
                            Section {
                                HStack(spacing: 12) {
                                    // Delete Button
                                    Button {
                                        print("Delete button tapped") // Debug için
                                        self.sessionToDelete = session
                                        self.showingDeleteAlert = true
                                        self.selectedSession = nil
                                    } label: {
                                        HStack {
                                            Image(systemName: "trash")
                                            Text("Delete")
                                        }
                                        .font(.headline)
                                        .foregroundColor(.red)
                                        .frame(maxWidth: .infinity)
                                        .frame(height: 50)
                                        .background(Color.red.opacity(0.1))
                                        .cornerRadius(25)
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 25)
                                                .stroke(Color.red.opacity(0.5), lineWidth: 2)
                                        )
                                    }
                                    .buttonStyle(PlainButtonStyle())
                                    .contentShape(Rectangle())

                                    // Edit Button
                                    Button(action: {
                                        sessionToEdit = session
                                        showingEditSheet = true
                                        selectedSession = nil
                                    }) {
                                        HStack {
                                            Image(systemName: "pencil")
                                            Text("Edit")
                                        }
                                        .font(.headline)
                                        .foregroundColor(.green)
                                        .frame(maxWidth: .infinity)
                                        .frame(height: 50)
                                        .background(Color.green.opacity(0.1))
                                        .cornerRadius(25)
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 25)
                                                .stroke(Color.green.opacity(0.5), lineWidth: 2)
                                        )
                                    }
                                }
                                .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 4, trailing: 16))
                                .listRowBackground(Color.clear)
                            }
                            .listRowSeparator(.hidden)
                        }
                        .navigationTitle("Session Details")
                        .navigationBarTitleDisplayMode(.inline)
                        .listStyle(PlainListStyle())
                    }
                    .presentationCornerRadius(30)
                    .presentationDetents([.height(300)])
            }
            .onAppear {
                if premiumManager.isPremium {
                    sessionManager.loadSessions()
                    isLoading = false
                } else {
                    isLoading = false
                }
            }
            .animation(.easeInOut, value: selectedSession)
            .fullScreenCover(isPresented: $showPaywall) {
                CustomPaywallView(displayCloseButton: true)
            }
            .alert("Delete Session", isPresented: $showingDeleteAlert) {
                Button("Cancel", role: .cancel) {
                    sessionToDelete = nil
                }
                Button("Delete", role: .destructive) {
                    if let sessionToDelete = sessionToDelete {
                        sessionManager.deleteSession(sessionToDelete)
                        self.sessionToDelete = nil
                    }
                }
            } message: {
                Text("Are you sure you want to delete this session?")
            }
            .sheet(isPresented: $showingEditSheet) {
                if let session = sessionToEdit {
                    NavigationView {
                        EditSessionView(session: session) { updatedSession in
                            withAnimation {
                                sessionManager.updateSession(updatedSession)
                                sessionToEdit = nil
                                selectedSession = nil
                                showingEditSheet = false
                            }
                        }
                    }
                    .presentationCornerRadius(30)
                    .presentationDetents([.height(340)])
                }
            }
        }
        .onChange(of: currentDate) { _ in
            let calendar = Calendar.current
            let today = Date()
            
            if !calendar.isDateInToday(currentDate) {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                    showTodayButton = true
                    // Determine button alignment based on date comparison
                    todayButtonAlignment = currentDate > today ? .trailing : .leading
                }
            } else {
                withAnimation {
                    showTodayButton = false
                }
            }
        }
    }

    func sessionsForHour(_ hour: Int) -> [Session] {
        let calendar = Calendar.current
        return displayedSessions.filter { session in
            let sessionStartHour = calendar.component(.hour, from: session.date)
            let sessionEndDate = session.date.addingTimeInterval(session.duration)
            let sessionEndHour = calendar.component(.hour, from: sessionEndDate)
            
            // If session starts and ends in the same hour
            if sessionStartHour == sessionEndHour {
                return sessionStartHour == hour
            }
            
            // If session crosses midnight
            if sessionEndHour < sessionStartHour {
                return hour >= sessionStartHour || hour <= sessionEndHour
            }
            
            // Normal case - session spans multiple hours
            return hour >= sessionStartHour && hour <= sessionEndHour
        }
    }

    func calculateSessionHeight(duration: TimeInterval) -> CGFloat {
        let minutes = duration / 60
        let baseHeight: CGFloat = 50
        let heightPerMinute: CGFloat = 1
        return baseHeight + (CGFloat(minutes) * heightPerMinute)
    }

    func formatDuration(_ duration: TimeInterval) -> String {
        let hours = Int(duration) / 3600
        let minutes = Int(duration) / 60 % 60
        
        if hours > 0 {
            return String(format: "%dh %dm", hours, minutes)
        } else {
            return String(format: "%d min", minutes)
        }
    }

    func updateAdjacentDates() {
        let calendar = Calendar.current
        previousDate = calendar.date(byAdding: .day, value: -1, to: currentDate) ?? currentDate
        nextDate = calendar.date(byAdding: .day, value: 1, to: currentDate) ?? currentDate
    }

    // Today button action'ı için yeni fonksiyon
    private func resetToToday() {
        withAnimation {
            weekOffset = 0
            currentDate = Date()
            updateAdjacentDates()
            showTodayButton = false
        }
    }

    private func updateWeekOffset(for date: Date) {
        let calendar = Calendar.current
        let today = Date()
        
        // İki tarih arasındaki gün farkını hesapla
        let dayDiff = calendar.dateComponents([.day], from: today, to: date).day ?? 0
        
        // Gün farkını hafta olarak hesapla
        let weekDiff = Int(floor(Double(dayDiff) / 7.0))
        
        withAnimation {
            weekOffset = weekDiff
        }
    }
    
    private func getBaseDate() -> Date {
        return Date()
    }
    
    private func getWeekDates(for weekIndex: Int) -> [Date] {
        let calendar = Calendar.current
        let today = Date()
        
        // weekIndex'e göre hedef tarihi hesapla
        if let targetDate = calendar.date(byAdding: .weekOfYear, value: weekIndex, to: today) {
            // Hedef tarihin bulunduğu haftanın Pazartesi'sini bul
            let weekday = calendar.component(.weekday, from: targetDate)
            let mondayOffset = weekday == 1 ? -6 : 2-weekday
            let monday = calendar.date(byAdding: .day, value: mondayOffset, to: targetDate)!
            
            // Pazartesi'den başlayarak 7 günü oluştur
            return (0..<7).map { day in
                calendar.date(byAdding: .day, value: day, to: monday)!
            }
        }
        return []
    }
}

struct EditSessionView: View {
    let session: Session
    let onUpdate: (Session) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var duration: Double
    @State private var date: Date
    @State private var startTime: Date
    
    init(session: Session, onUpdate: @escaping (Session) -> Void) {
        self.session = session
        self.onUpdate = onUpdate
        _duration = State(initialValue: session.duration / 60) // Dakikaya çevir
        _date = State(initialValue: session.date)
        _startTime = State(initialValue: session.date)
    }
    
    var endTime: Date {
        return startTime.addingTimeInterval(duration * 60)
    }
    
    var body: some View {
        Form {
            Section {
                // Tag bilgisi
                HStack {
                    Text(session.emoji)
                        .font(.title2)
                    Text(session.tagName)
                        .foregroundColor(session.color)
                }
                .padding(.vertical, 4)
                .listRowBackground(session.color.opacity(0.1))
                
                // Tarih seçimi
                DatePicker("Date", selection: $date, displayedComponents: .date)
                    .onChange(of: date) { newDate in
                        updateStartTime()
                    }
                
                // Başlangıç saati
                DatePicker("Start Time", selection: $startTime, displayedComponents: .hourAndMinute)
                    .onChange(of: startTime) { _ in
                        updateStartTime()
                    }
                
                // Bitiş saati (readonly)
                HStack {
                    Text("End Time")
                    Spacer()
                    Text(endTime.formatted(date: .omitted, time: .shortened))
                        .foregroundColor(.gray)
                }
                
                // Süre
                HStack {
                    Text("Duration")
                    Spacer()
                    TextField("Minutes", value: $duration, format: .number.rounded(increment: 1))
                        .keyboardType(.numberPad)
                        .multilineTextAlignment(.trailing)
                        .frame(width: 60)
                    Text("minutes")
                        .foregroundColor(.gray)
                }
            }
            
            Section {
                Button(action: saveChanges) {
                    HStack {
                        Image(systemName: "checkmark.circle.fill")
                        Text("Save Changes")
                    }
                    .font(.headline)
                    .foregroundColor(.green)
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                    .background(Color.green.opacity(0.1))
                    .cornerRadius(25)
                    .overlay(
                        RoundedRectangle(cornerRadius: 25)
                            .stroke(Color.green.opacity(0.5), lineWidth: 2)
                    )
                }
                .listRowInsets(EdgeInsets(top: 4, leading: 16, bottom: 4, trailing: 16))
                .listRowBackground(Color.clear)
            }
        }
    }
    
    private func updateStartTime() {
        let calendar = Calendar.current
        let dateComponents = calendar.dateComponents([.year, .month, .day], from: date)
        let timeComponents = calendar.dateComponents([.hour, .minute], from: startTime)
        
        if let newDate = calendar.date(bySettingHour: timeComponents.hour ?? 0,
                                     minute: timeComponents.minute ?? 0,
                                     second: 0,
                                     of: calendar.date(from: dateComponents) ?? date) {
            startTime = newDate
        }
    }
    
    private func saveChanges() {
        let calendar = Calendar.current
        let dateComponents = calendar.dateComponents([.year, .month, .day], from: date)
        let timeComponents = calendar.dateComponents([.hour, .minute], from: startTime)
        
        if let finalDate = calendar.date(bySettingHour: timeComponents.hour ?? 0,
                                       minute: timeComponents.minute ?? 0,
                                       second: 0,
                                       of: calendar.date(from: dateComponents) ?? date) {
            let updatedSession = Session(
                id: session.id,
                duration: Double(Int(duration)) * 60,
                tagName: session.tagName,
                date: finalDate,
                emoji: session.emoji,
                color: session.color
            )
            
            onUpdate(updatedSession)
            dismiss()
        }
    }
}

extension View {
    func cornerRadius(_ radius: CGFloat, corners: UIRectCorner) -> some View {
        clipShape(RoundedCorner(radius: radius, corners: corners))
    }
}

struct RoundedCorner: Shape {
    var radius: CGFloat = .infinity
    var corners: UIRectCorner = .allCorners

    func path(in rect: CGRect) -> Path {
        let path = UIBezierPath(roundedRect: rect, byRoundingCorners: corners, cornerRadii: CGSize(width: radius, height: radius))
        return Path(path.cgPath)
    }
}

struct TimelineContent: View {
    @Environment(\.colorScheme) private var colorScheme
    let date: Date
    let sessions: [Session]
    let premiumManager: PremiumManager
    let onSessionTap: (Session) -> Void
    @State private var currentTime = Date()
    let timer = Timer.publish(every: 60, on: .main, in: .common).autoconnect()
    
    private var backgroundColor: Color {
        colorScheme == .dark ? Color(red: 28/255, green: 28/255, blue: 30/255) : Color(red: 242/255, green: 242/255, blue: 247/255)
    }
    
    private var dividerColor: Color {
        colorScheme == .dark ? Color(white: 0.3) : Color(white: 0.8)
    }
    
    private var isToday: Bool {
        Calendar.current.isDateInToday(date)
    }
    
    private var currentTimePosition: CGFloat {
        let calendar = Calendar.current
        let hour = CGFloat(calendar.component(.hour, from: currentTime))
        let minute = CGFloat(calendar.component(.minute, from: currentTime))
        return (hour + minute / 60) * 60 // 60 is minHeight of hour row
    }
    
    private var filteredSessions: [Session] {
        let calendar = Calendar.current
        return sessions.filter {
            calendar.isDate($0.date, inSameDayAs: date)
        }.sorted(by: { $0.date < $1.date })
    }
    
    var body: some View {
        ZStack(alignment: .topLeading) {
            // Background grid with hours
            VStack(alignment: .leading, spacing: 0) {
                ForEach(0..<24) { hour in
                    VStack(alignment: .leading, spacing: 0) {
                        HStack(alignment: .top) {
                            Text(String(format: "%02d:00", hour))
                                .font(.system(size: 13, weight: .medium))
                                .foregroundStyle(.secondary)
                                .frame(width: 50, alignment: .leading)
                                .padding(.top, 8)

                            Spacer()
                        }
                        
                        Divider()
                            .background(dividerColor)
                    }
                    .frame(minHeight: 60)
                }
            }
            .zIndex(1)
            
            // Sessions layer
            VStack(alignment: .leading, spacing: 0) {
                ForEach(0..<24) { hour in
                    let hourSessions = sessionsForHour(hour)
                    HStack(alignment: .top) {
                        Rectangle()
                            .fill(.clear)
                            .frame(width: 50)
                        
                        ZStack(alignment: .topLeading) {
                            ForEach(hourSessions) { session in
                                let position = calculateSessionPosition(session)
                                SessionTimelineView(session: session)
                                    .frame(height: calculateSessionHeight(duration: session.duration))
                                    .offset(y: position)
                                    .onTapGesture {
                                        onSessionTap(session)
                                    }
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .frame(height: 60)
                    }
                }
            }
            .zIndex(2)
            
            // Current time indicator
            if isToday {
                HStack(spacing: 0) {
                    Text(currentTime.formatted(date: .omitted, time: .shortened))
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(colorScheme == .dark ? .black : .white)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(
                            Capsule()
                                .fill(colorScheme == .dark ? .white : .black)
                        )
                    
                    Rectangle()
                        .fill(colorScheme == .dark ? .white : .black)
                        .frame(height: 1)
                }
                .offset(y: currentTimePosition)
                .zIndex(3)
            }
        }
        .padding(.horizontal)
        .background(backgroundColor)
        .onReceive(timer) { time in
            currentTime = time
        }
    }
    
    func sessionsForHour(_ hour: Int) -> [Session] {
        let calendar = Calendar.current
        return filteredSessions.filter { session in
            let sessionStartHour = calendar.component(.hour, from: session.date)
            return sessionStartHour == hour
        }
    }
    
    private func calculateSessionPosition(_ session: Session) -> CGFloat {
        let calendar = Calendar.current
        let startHour = calendar.component(.hour, from: session.date)
        let startMinute = calendar.component(.minute, from: session.date)
        return CGFloat(startMinute)
    }
    
    func calculateSessionHeight(duration: TimeInterval) -> CGFloat {
        let minutes = duration / 60
        let baseHeight: CGFloat = 50
        let heightPerMinute: CGFloat = 1
        return baseHeight + (CGFloat(minutes) * heightPerMinute)
    }
}

struct TodayButton: View {
    let colorScheme: ColorScheme
    let alignment: HorizontalAlignment
    let action: () -> Void
    private let hapticFeedback = UIImpactFeedbackGenerator(style: .medium)
    
    private var backgroundColor: Color {
        colorScheme == .dark ? .white : .black
    }
    
    private var foregroundColor: Color {
        colorScheme == .dark ? .black : .white
    }
    
    var body: some View {
        Button(action: {
            hapticFeedback.impactOccurred()
            action()
        }) {
            HStack(spacing: 8) {
                if alignment == .leading {
                    Image(systemName: "chevron.right")
                        .font(.system(size: 16, weight: .semibold))
                }
                
                Text("Today")
                    .font(.system(size: 16, weight: .semibold))
                
                if alignment == .trailing {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 16, weight: .semibold))
                }
            }
            .foregroundColor(foregroundColor)
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(
                Capsule()
                    .fill(backgroundColor)
            )
        }
        .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 4)
    }
}

struct WeekView: View {
    let weekIndex: Int
    @Binding var currentDate: Date
    let weekDates: [Date]
    let colorScheme: ColorScheme
    let hapticFeedback: UIImpactFeedbackGenerator
    let updateAdjacentDates: () -> Void
    
    private func isSelectedDate(_ date: Date) -> Bool {
        Calendar.current.isDate(date, inSameDayAs: currentDate)
    }
    
    var body: some View {
        HStack(spacing: 0) {
            ForEach(weekDates, id: \.self) { date in
                VStack(spacing: 4) {
                    Text(date.formatted(.dateTime.weekday(.narrow)))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    
                    Text(date.formatted(.dateTime.day()))
                        .font(.system(.body, design: .rounded))
                        .fontWeight(isSelectedDate(date) ? .bold : .bold)
                        .foregroundStyle(isSelectedDate(date) ? (colorScheme == .dark ? .black : .white) : .primary)
                        .frame(width: 32, height: 32)
                        .background(
                            Group {
                                if isSelectedDate(date) {
                                    RoundedRectangle(cornerRadius: 8)
                                        .fill(colorScheme == .dark ? .white : .black)
                                }
                            }
                        )
                }
                .frame(maxWidth: .infinity)
                .contentShape(Rectangle())
                .onTapGesture {
                    hapticFeedback.impactOccurred()
                    withAnimation {
                        currentDate = date
                        updateAdjacentDates()
                    }
                }
            }
        }
    }
}
