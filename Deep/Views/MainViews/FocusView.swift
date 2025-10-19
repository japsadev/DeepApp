import SwiftUI
import MCEmojiPicker
import UserNotifications
import RevenueCat
import RevenueCatUI
import FamilyControls

struct FocusView: View {
    @Binding var isFocusScreenActive: Bool
    @Binding var isSessionActive: Bool
    @State private var focusDuration: Double = 10 // Default 10 minutes
    @State private var elapsedTime: TimeInterval = 0
    @State private var isTimerRunning = false
    @State private var isHalfSheet = false
    @State private var angle = Angle(degrees: 0)
    @State private var selectedTag: Tag? = nil
    @State private var isAddingTag = false
    @State private var tags: [Tag] = []
    @State private var isTimerMode = true
    @State private var timer: Timer?
    @State private var showSlider = true
    @State private var sessions: [Session] = []
    @State private var isPulsing = false
    @State private var showControls = false
    @State private var selectedTagScale: CGFloat = 1.0
    @State private var impactFeedback = UIImpactFeedbackGenerator(style: .medium)
    @State private var notificationFeedback = UINotificationFeedbackGenerator()
    @State private var backgroundDate: Date?
    @State private var notificationGranted = false
    @AppStorage("notificationsEnabled") private var notificationsEnabled: Bool = false
    @AppStorage("hapticFeedbackEnabled") private var hapticFeedbackEnabled: Bool = true

    // Add these new properties
    @AppStorage("savedTimerDuration") private var savedTimerDuration: Double = 0
    @AppStorage("savedElapsedTime") private var savedElapsedTime: Double = 0
    @AppStorage("savedIsTimerRunning") private var savedIsTimerRunning: Bool = false
    @AppStorage("savedIsTimerMode") private var savedIsTimerMode: Bool = true
    @AppStorage("savedBackgroundDate") private var savedBackgroundDate: Double = 0
    @AppStorage("savedSelectedTagName") private var savedSelectedTagName: String = ""

    @State private var showStopConfirmation = false
    @State private var showFinishButton = false

    @StateObject private var screenTimeManager = ScreenTimeManager.shared

    var body: some View {
        ZStack {
            // Radial gradient with dynamic intensity based on session state
            RadialGradient(
                gradient: Gradient(colors: [
                    (selectedTag?.color ?? .blue).opacity(isTimerRunning ? 0.5 : 0.2),
                    .clear
                ]),
                center: .center,
                startRadius: 0,
                endRadius: UIScreen.main.bounds.width * 0.8
            )
            .ignoresSafeArea()
            .animation(.easeInOut(duration: 0.5), value: isTimerRunning)

            VStack(spacing: 20) {
                // Tag selection buttons
                HStack(spacing: 0) {
                    if !isTimerRunning || isTimerMode {
                        Button(action: {
                            withAnimation(.spring()) {
                                isTimerMode = true
                                resetTimer()
                            }
                            if hapticFeedbackEnabled {
                                impactFeedback.impactOccurred()
                            }
                        }) {
                            HStack(spacing: 4) {
                                Image(systemName: "timer")
                                    .font(.system(size: 16, weight: .medium))
                                Text("Timer")
                                    .font(.system(size: 16, weight: .bold))
                                    .fontDesign(.rounded)
                            }
                            .foregroundColor(isTimerMode ? .white : .primary)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(
                                RoundedRectangle(cornerRadius: 20)
                                    .fill(isTimerMode ? (selectedTag?.color ?? .blue) : Color.clear))
                        }
                    }

                    if !isTimerRunning || !isTimerMode {
                        Button(action: {
                            withAnimation(.spring()) {
                                isTimerMode = false
                                resetTimer()
                            }
                            if hapticFeedbackEnabled {
                                impactFeedback.impactOccurred()
                            }
                        }) {
                            HStack(spacing: 4) {
                                Image(systemName: "stopwatch")
                                    .font(.system(size: 16, weight: .medium))
                                Text("Stopwatch")
                                    .font(.system(size: 16, weight: .bold))
                                    .fontDesign(.rounded)
                            }
                            .foregroundColor(isTimerMode ? .primary : .white)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(
                                RoundedRectangle(cornerRadius: 20)
                                    .fill(isTimerMode ? Color.clear : (selectedTag?.color ?? .blue)))
                        }
                    }
                }
                .padding(4)
                .background(.ultraThinMaterial)
                .cornerRadius(20)
                .padding(.top, 110)
                .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isTimerMode)

                Button(action: {
                    withAnimation(.spring()) {
                        isHalfSheet.toggle()
                    }
                }) {
                }

                ZStack {
                    CircularSliderView(
                        value: $focusDuration,
                        inRange: isTimerMode ? 0...180 : 180...180,
                        step: 5,
                        sliderColor: selectedTag?.color ?? .blue,
                        emoji: selectedTag?.emoji ?? "🎯",
                        showSlider: showSlider && isTimerMode,
                        isTimerMode: isTimerMode,
                        isRunning: isTimerRunning,
                        sessionName: selectedTag?.name ?? "Focus Session",
                        timeString: timeString(from: isTimerMode ? Int(focusDuration * 60 - elapsedTime) : Int(elapsedTime))
                    )
                }
                .frame(width: 300, height: 300)
                .padding(.top, 20)
                .padding(.bottom, 20)

                HStack(spacing: 20) {
                    if showControls {
                        Button(action: {
                            if hapticFeedbackEnabled {
                                impactFeedback.impactOccurred()
                            }
                            resetTimer()
                        }) {
                            Image(systemName: "arrow.counterclockwise")
                                .font(.system(size: 24))
                                .foregroundColor(.white)
                                .frame(width: 60, height: 60)
                                .background(Color.gray.opacity(0.4).gradient)
                                .clipShape(Circle())
                        }
                        .transition(.scale.combined(with: .opacity))
                    }

                    Button(action: {
                        if isTimerRunning {
                            if hapticFeedbackEnabled {
                                impactFeedback.impactOccurred()
                            }
                            pauseTimer()
                        } else {
                            if hapticFeedbackEnabled {
                                notificationFeedback.notificationOccurred(.success)
                            }
                            startTimer()
                        }
                    }) {
                        Image(systemName: isTimerRunning ? "pause.fill" : "play.fill")
                            .font(.system(size: 30))
                            .foregroundColor(.white)
                            .frame(width: 80, height: 80)
                            .background(Color(selectedTag?.color ?? .blue).gradient)
                            .clipShape(Circle())
                    }

                    if showControls {
                        Button(action: {
                            if hapticFeedbackEnabled {
                                impactFeedback.impactOccurred()
                            }
                            showStopConfirmation = true
                        }) {
                            Image(systemName: "stop.fill")
                                .font(.system(size: 24))
                                .foregroundColor(.white)
                                .frame(width: 60, height: 60)
                                .background(Color.gray.opacity(0.4).gradient)
                                .clipShape(Circle())
                        }
                        .transition(.scale.combined(with: .opacity))
                    }
                }
                .padding(.bottom)
                .animation(.bouncy, value: showControls)
            }

            ZStack {
                Button {
                    isAddingTag = true
                } label: {
                    Image(systemName: "plus")
                        .padding(10)
                        .background(Color.gray.opacity(0.1))
                        .foregroundColor(Color.primary)
                        .font(Font.system(size: 16, weight: .bold, design: .rounded))
                        .clipShape(Circle())
                }
                .scaleEffect(isHalfSheet ? 1 : 0.5)
                .position(x: isHalfSheet ? 0 : 160, y: isHalfSheet ? 25 : 20)
                .opacity(isHalfSheet ? 1 : 0)
                .opacity(isTimerRunning ? 0 : 1)
                .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isTimerRunning)

                Button {
                    withAnimation(.spring()) {
                        isHalfSheet.toggle()
                    }
                } label: {
                    Image(systemName: "xmark")
                        .padding(10)
                        .background(Color.gray.opacity(0.1))
                        .foregroundColor(Color.primary)
                        .font(Font.system(size: 16, weight: .bold, design: .rounded))
                        .clipShape(Circle())
                }
                .scaleEffect(isHalfSheet ? 1 : 0.5)
                .position(x: isHalfSheet ? UIScreen.main.bounds.width - 85 : UIScreen.main.bounds.width - 160, y: isHalfSheet ? 25 : 20)
                .opacity(isHalfSheet ? 1 : 0)
                .opacity(isTimerRunning ? 0 : 1)
                .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isTimerRunning)

                ZStack(alignment: .center) {
                    Text("Selected Tag")
                       .scaleEffect(1)
                       .font(.system(size: 18, weight: .bold, design: .rounded))
                       .opacity(0.7)
                       .offset(y: isHalfSheet ? -172 : -40)
                       .scaleEffect(isHalfSheet ? 1 : 0.8)
                       .opacity(isHalfSheet ? 1 : 0)
                       .opacity(isTimerRunning ? 0 : 1)
                       .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isTimerRunning)

                    Text(selectedTag != nil ? "\(selectedTag!.emoji) \(selectedTag!.name)" : "📍 Select a Tag")
                        .scaleEffect(selectedTagScale)
                        .onChange(of: selectedTag) { newValue in
                            if newValue != nil {
                                withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                                    selectedTagScale = 1.3
                                }
                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                                    withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                                        selectedTagScale = 1.0
                                    }
                                }
                            }
                        }
                        .scaleEffect(isHalfSheet ? 2 : 1)
                        .font(.system(size: 18, weight: .bold, design: .rounded))
                        .offset(y: isHalfSheet ? -110 : 0)
                        .padding()
                        .opacity(isTimerRunning ? 0 : 1)
                        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isTimerRunning)

                    ScrollView(showsIndicators: false) {
                        if tags.isEmpty {
                            VStack(spacing: 10) {
                                Image(systemName: "tag.circle")
                                    .font(.system(size: 60))
                                    .foregroundColor(.gray.opacity(0.7))
                                    .padding(.top, 40)

                                Text("No Tags Yet")
                                    .font(.title3)
                                    .fontWeight(.bold)
                                    .fontDesign(.rounded)

                                Text("Tap + to create a tag")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                                    .multilineTextAlignment(.center)
                                    .padding(.horizontal, 32)
                            }
                            .frame(width: 260, height: 120)
                        } else {
                            VStack(spacing: 16) {
                                ForEach(tags.sorted(by: { $0.order < $1.order })) { tag in
                                    TagView(tag: tag, isSelected: selectedTag == tag)
                                        .onTapGesture {
                                            selectedTag = tag
                                            if hapticFeedbackEnabled {
                                                let impactFeedback = UIImpactFeedbackGenerator(style: .medium)
                                                impactFeedback.impactOccurred()
                                            }
                                        }
                                }
                            }
                        }
                    }
                    .frame(width: 260, height: 200)
                    .clipShape(RoundedRectangle(cornerRadius: 0, style: .continuous))
                    .offset(y: 30)
                    .scaleEffect(isHalfSheet ? 1 : 0.1)
                    .opacity(isHalfSheet ? 1 : 0)
                    .opacity(isTimerRunning ? 0 : 1)
                    .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isTimerRunning)
                }
            }
            .padding(.horizontal, 44)
            .padding(.vertical, 16)
            .frame(width: isHalfSheet ? UIScreen.main.bounds.width : 160, height: isHalfSheet ? UIScreen.main.bounds.height / 2 : 50)
            .background(.ultraThinMaterial)
            .clipShape(RoundedRectangle(cornerRadius: 44, style: isHalfSheet ? .continuous : .circular))
            .rotationEffect(isHalfSheet ? Angle(degrees: angle.degrees > 180 ? 360 : 0) : angle)
            .position(x: UIScreen.main.bounds.width / 2, y: isHalfSheet ? UIScreen.main.bounds.height - UIScreen.main.bounds.height / 4: 120)
            .ignoresSafeArea()
            .onTapGesture {
                if !isTimerRunning {
                    withAnimation(.spring()) {
                        isHalfSheet.toggle()
                    }
                }
            }
            .allowsHitTesting(!isTimerRunning)
            .opacity(isTimerRunning ? 0 : 1)
        }
        .sheet(isPresented: $isAddingTag) {
            AddTagView(isPresented: $isAddingTag, tags: $tags)
                .presentationDetents([.medium])
                .presentationDragIndicator(.visible)
                .presentationCornerRadius(30)
        }
        .sheet(isPresented: $showStopConfirmation) {
            ZStack {
                // Background with gradient edges
                Color.clear
                    .background(.ultraThinMaterial)
                    .overlay(
                        LinearGradient(
                            colors: [
                                (selectedTag?.color ?? .blue).opacity(0.2),
                                .clear,
                                (selectedTag?.color ?? .blue).opacity(0.2)
                            ],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                
                VStack(spacing: 24) {
                    Text("Are you sure want to end this session?")
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .multilineTextAlignment(.center)
                        .transition(.opacity)
                    
                    Button {
                        showStopConfirmation = false
                    } label: {
                        Text("Keep going!")
                            .font(.system(size: 20, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(
                                RoundedRectangle(cornerRadius: 16)
                                    .fill(selectedTag?.color ?? .blue)
                            )
                            .padding(.horizontal, 32)
                    }
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                    
                    if showFinishButton {
                        Button {
                            showStopConfirmation = false
                            stopTimer()
                        } label: {
                            Text("End this Session")
                                .font(.system(size: 20, weight: .bold, design: .rounded))
                                .foregroundColor(.primary.opacity(0.6))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                                .background(
                                    RoundedRectangle(cornerRadius: 16)
                                        .fill(.ultraThinMaterial)
                                )
                                .padding(.horizontal, 32)
                        }
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                    }
                }
                .padding(.bottom, 32)
            }
            .presentationDetents([.height(300)])
            .presentationCornerRadius(44)
            .presentationDragIndicator(.visible)
            .onAppear {
                withAnimation(.easeOut(duration: 0.3)) {
                    // Show initial elements
                }
                // Delay showing the finish button
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                    withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
                        showFinishButton = true
                    }
                }
            }
            .onDisappear {
                showFinishButton = false
            }
        }
        .onAppear {
            if savedIsTimerRunning {
                isSessionActive = true
            }
            loadTags()
            restoreTimerState()
            if let currentTag = selectedTag {
                if let updatedTag = tags.first(where: { $0.id == currentTag.id }) {
                    selectedTag = updatedTag
                }
            }
        }
        .onDisappear {
            if !isTimerRunning {
                isSessionActive = false
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: Notification.Name("TagsUpdated"))) { _ in
            loadTags()
            if let currentTag = selectedTag {
                if let updatedTag = tags.first(where: { $0.id == currentTag.id }) {
                    selectedTag = updatedTag
                }
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.willResignActiveNotification)) { _ in
            if isTimerRunning {
                backgroundDate = Date()
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)) { _ in
            if isTimerRunning, let backgroundDate = backgroundDate {
                let timeInterval = Date().timeIntervalSince(backgroundDate)
                if isTimerMode {
                    let remainingTime = focusDuration * 60 - elapsedTime
                    elapsedTime += min(timeInterval, remainingTime)

                    if elapsedTime >= focusDuration * 60 {
                        stopTimer()
                    }
                } else {
                    elapsedTime += timeInterval
                }
            }
        }
    }

    private func requestNotificationPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
            DispatchQueue.main.async {
                notificationGranted = granted
                if let error = error {
                    print("Notification permission error: \(error.localizedDescription)")
                }
            }
        }
    }

    private func scheduleNotification(timeInterval: TimeInterval) {
        guard notificationsEnabled && notificationGranted else { return }

        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()

        let content = UNMutableNotificationContent()
        content.title = "Focus Time Complete! 🎯"
        content.body = "Great job! You've completed your focus session."
        content.sound = .default

        if let tag = selectedTag {
            content.title = "Focus Time Complete! \(tag.emoji)"
            content.body = "Great job! You've completed your \(tag.name) focus session."
        }

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: timeInterval, repeats: false)
        let request = UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: trigger)

        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("Notification scheduling error: \(error.localizedDescription)")
            }
        }
    }

    func timeString(from seconds: Int) -> String {
        let minutes = seconds / 60
        let remainingSeconds = seconds % 60
        return String(format: "%02d:%02d", minutes, remainingSeconds)
    }

    func startTimer() {
        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
            isTimerRunning = true
            showControls = true
            showSlider = false
            isSessionActive = true
        }
        
        // Start app blocking if apps are selected
        if !screenTimeManager.selectedApps.isEmpty {
            screenTimeManager.startMonitoring(for: focusDuration * 60)
        }
        
        timer?.invalidate()
        timer = nil
        
        savedTimerDuration = focusDuration
        savedIsTimerRunning = true
        savedIsTimerMode = isTimerMode
        savedBackgroundDate = Date().timeIntervalSince1970
        savedSelectedTagName = selectedTag?.name ?? ""
        
        // Live Activity'yi başlat
        LiveActivityManager.shared.startLiveActivity(
            taskTitle: selectedTag?.name ?? "Focus Session",
            taskName: selectedTag?.emoji ?? "🎯",
            duration: isTimerMode ? Double(focusDuration * 60) : 0
        )
        
        if isTimerMode {
            let remainingTime = focusDuration * 60 - elapsedTime
            scheduleNotification(timeInterval: remainingTime)
        }
        
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
            if isTimerMode {
                if elapsedTime < focusDuration * 60 {
                    elapsedTime += 1
                    savedElapsedTime = elapsedTime
                    // Live Activity'yi güncelle
                    LiveActivityManager.shared.updateLiveActivity(
                        timeRemaining: Double(focusDuration * 60 - elapsedTime),
                        taskName: selectedTag?.emoji ?? "🎯"
                    )
                } else {
                    stopTimer()
                }
            } else {
                elapsedTime += 1
                savedElapsedTime = elapsedTime
                // Kronometre modunda süreyi güncelle
                LiveActivityManager.shared.updateLiveActivity(
                    timeRemaining: Double(elapsedTime),
                    taskName: selectedTag?.emoji ?? "🎯"
                )
            }
        }
    }

    func pauseTimer() {
        withAnimation(.spring()) {
            isTimerRunning = false
        }
        timer?.invalidate()
        timer = nil
        
        // Stop app blocking when paused
        screenTimeManager.stopMonitoring()
    }

    func stopTimer() {
        // Önce elapsedTime'ı koruyalım
        let finalElapsedTime = elapsedTime
        
        print("DEBUG: Stopping timer with elapsed time: \(finalElapsedTime)")
        
        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
            isTimerRunning = false
            showControls = false
            showSlider = true
            isSessionActive = false
        }
        
        // Stop app blocking
        screenTimeManager.stopMonitoring()
        
        timer?.invalidate()
        timer = nil
        
        savedIsTimerRunning = false
        savedElapsedTime = 0
        savedBackgroundDate = 0
        savedSelectedTagName = ""
        
        // Live Activity'yi durdur
        LiveActivityManager.shared.stopLiveActivity()
        
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
        
        if finalElapsedTime > 0 {
            let sessionStartDate = Date().addingTimeInterval(-finalElapsedTime)
            let newSession = Session(
                duration: finalElapsedTime,
                tagName: selectedTag?.name ?? "No Tag",
                date: sessionStartDate,
                emoji: selectedTag?.emoji ?? "📝",
                color: selectedTag?.color ?? .gray
            )
            print("DEBUG: Creating new session with duration: \(finalElapsedTime), tagName: \(newSession.tagName)")
            SessionManager.shared.addSession(newSession)
            print("DEBUG: Session added to SessionManager")
        } else {
            print("DEBUG: Elapsed time is 0 or negative, not creating session")
        }
        
        // En son elapsedTime'ı sıfırlayalım
        elapsedTime = 0
        showSlider = true
    }

    func resetTimer() {
        stopTimer()
        focusDuration = 10
        elapsedTime = 0
    }

    func loadSessions() {
        if let savedSessions = UserDefaults.standard.data(forKey: "savedSessions"),
           let decodedSessions = try? JSONDecoder().decode([Session].self, from: savedSessions) {
            sessions = decodedSessions.sorted(by: { $0.date > $1.date })
        }
    }

    func loadTags() {
        if let savedTags = UserDefaults.standard.data(forKey: "savedTags"),
           let decodedTags = try? JSONDecoder().decode([Tag].self, from: savedTags) {
            tags = decodedTags
        }
    }

    func saveTags() {
        if let encoded = try? JSONEncoder().encode(tags) {
            UserDefaults.standard.set(encoded, forKey: "savedTags")
        }
    }

    private func restoreTimerState() {
        if savedIsTimerRunning {
            focusDuration = savedTimerDuration
            isTimerMode = savedIsTimerMode

            if !savedSelectedTagName.isEmpty {
                selectedTag = tags.first { $0.name == savedSelectedTagName }
            }

            let backgroundTime = Date().timeIntervalSince1970 - savedBackgroundDate
            elapsedTime = savedElapsedTime + backgroundTime

            if isTimerMode && elapsedTime >= focusDuration * 60 {
                elapsedTime = focusDuration * 60
                stopTimer()
            } else {
                // Sadece timer'ı başlat
                startTimer()
            }
        }
    }
} 
