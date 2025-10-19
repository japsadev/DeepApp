import SwiftUI
import Shimmer

struct OnboardingView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var currentPage = 0
    
    var body: some View {
        if currentPage == 0 {
            FirstOnboardingPage(onContinue: {
                withAnimation {
                    currentPage = 1
                }
            })
        } else if currentPage == 1 {
            LifeInMonthsPage(onContinue: {
                withAnimation {
                    currentPage = 2
                }
            })
        } else if currentPage == 2 {
            HobbiesPage(onContinue: {
                withAnimation {
                    currentPage = 3
                }
            })
        } else if currentPage == 3 {
            ScreenTimePermissionPage(onContinue: {
                withAnimation {
                    currentPage = 4
                }
            })
        } else {
            NotificationPermissionPage(onContinue: {
                dismiss()
            }, onSkip: {
                dismiss()
            })
        }
    }
}

struct FirstOnboardingPage: View {
    @State private var rotation: Double = 0
    @State private var scale: Double = 0
    @State private var iconOffset: Double = 0
    @State private var titleOpacity: Double = 0
    @State private var descriptionOpacity: Double = 0
    @State private var buttonOpacity: Double = 0
    var onContinue: () -> Void
    
    var body: some View {
        VStack {
            Spacer()
            
            // Logo ve çevreleyen ikonlar
            ZStack {
                // Dönen ikonlar container'ı
                ZStack {
                    ForEach(0..<6) { index in
                        let angle = Double(index) * (360.0 / 6.0)
                        Image(systemName: onboardingIcons[index])
                            .font(.system(size: 24))
                            .foregroundColor(.gray)
                            .offset(x: iconOffset * cos(angle * .pi / 180),
                                    y: iconOffset * sin(angle * .pi / 180))
                            .scaleEffect(scale)
                    }
                }
                .rotationEffect(.degrees(rotation))
                
                // Ana logo (en üstte)
                Image("onboardingIcon")
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: 100, height: 100)
                    .shadow(color: .primary.opacity(0.8), radius: 20)
                
            }
            .frame(width: 300, height: 300)
            .onAppear {
                // Big bang animasyonu
                withAnimation(.spring(duration: 1.5)) {
                    iconOffset = 140
                    scale = 1
                }
                
                // Sürekli dönme animasyonu
                withAnimation(.linear(duration: 8).repeatForever(autoreverses: false).delay(1.5)) {
                    rotation = 360
                }
            }
            
            Spacer()
            
            // Başlık ve açıklama
            Text("Ultra Focus with Deep")
                .font(.system(size: 32, weight: .bold))
                .multilineTextAlignment(.center)
                .padding(.horizontal)
                .opacity(titleOpacity)
                .shimmering(
                    active: true,
                    animation: .easeInOut(duration: 1.5).repeatForever(autoreverses: false),
                    gradient: Gradient(stops: [
                        .init(color: .primary.opacity(0.5), location: 0),
                        .init(color: .white, location: 0.4),
                        .init(color: .primary.opacity(0.5), location: 0.8)
                    ]),
                    bandSize: 0.5
                )
            
            Text("Plan your day, block distractions\nand build better focus")
                .font(.body)
                .multilineTextAlignment(.center)
                .foregroundColor(.gray)
                .padding(.top, 8)
                .padding(.horizontal)
                .opacity(descriptionOpacity)
            
            // İleri butonu
            Button(action: onContinue) {
                HStack {
                    Text("Continue")
                        .font(.headline)
                    Image(systemName: "chevron.right")
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.primary)
                .foregroundColor(Color(.systemBackground))
                .clipShape(RoundedRectangle(cornerRadius: 30))
            }
            .padding(.horizontal, 20)
            .padding(.top, 40)
            .padding(.bottom, 50)
            .opacity(buttonOpacity)
        }
        .onAppear {
            withAnimation(.easeIn.delay(2.0)) {
                titleOpacity = 1
            }
            withAnimation(.easeIn.delay(2.5)) {
                descriptionOpacity = 1
            }
            withAnimation(.easeIn.delay(3.0)) {
                buttonOpacity = 1
            }
        }
    }
    
    private let onboardingIcons = [
        "lock.square",
        "calendar",
        "person.fill.viewfinder",
        "hourglass",
        "clock",
        "chart.bar.fill"
    ]
}

struct LifeInMonthsPage: View {
    @State private var currentMonth = 0
    @State private var showOverlay = false
    @State private var showTapText = false
    @State private var showTopIcons = false
    @State private var showBottomIcons = false
    @State private var topIconOffsets: [CGFloat] = [100, 100, 100]
    @State private var bottomIconOffsets: [CGFloat] = [-100, -100, -100]
    
    var onContinue: () -> Void
    
    let totalYears = 70 // 70 years
    let yearsPerRow = 10 // 10 years per row
    let socialMediaYears = Int(Double(70) * 0.3) // %30 of life
    let generator = UINotificationFeedbackGenerator()
    
    let topIcons = ["instagram", "tiktok", "youtube"]
    let bottomIcons = ["facebook", "twitch", "reddit"]
    
    var body: some View {
        ZStack {
            VStack(spacing: 16) {
                Text("70-Year Human Life")
                    .font(.system(size: 32, weight: .bold))
                    .multilineTextAlignment(.center)
                    .padding(.top, 40)
                
                Text("Each dot represents 1 year of life")
                    .font(.subheadline)
                    .foregroundColor(.gray)
                
                VStack(alignment: .leading, spacing: 6) {
                    ForEach(0..<(totalYears/yearsPerRow), id: \.self) { row in
                        HStack(spacing: 6) {
                            ForEach(0..<yearsPerRow, id: \.self) { col in
                                let yearIndex = row * yearsPerRow + col
                                Circle()
                                    .strokeBorder(Color.primary.opacity(0.3), lineWidth: 1)
                                    .background(
                                        Circle()
                                            .fill(yearIndex < currentMonth ? Color.primary : Color.clear)
                                    )
                                    .frame(width: 28, height: 28)
                            }
                        }
                    }
                }
                .padding(.horizontal)
                
                Spacer()
            }
            .blur(radius: showOverlay ? 10 : 0)
            
            if showOverlay {
                VStack(spacing: 0) {
                    // Üst ikonlar
                    HStack(spacing: 20) {
                        ForEach(Array(topIcons.enumerated()), id: \.element) { index, icon in
                            Image(icon)
                                .resizable()
                                .aspectRatio(contentMode: .fit)
                                .frame(width: 40, height: 40)
                                .offset(y: topIconOffsets[index])
                                .opacity(showTopIcons ? 1 : 0)
                        }
                    }
                    .padding(.bottom, 20)
                    
                    VStack(spacing: 16) {
                        Text("Social Media Takes\n\(Int((Double(socialMediaYears) / Double(totalYears)) * 100))% of Your Life")
                            .font(.system(size: 32, weight: .bold))
                            .multilineTextAlignment(.center)
                        
                        Text("That's \(socialMediaYears) years of your life")
                            .font(.title3)
                            .foregroundColor(.gray)
                    }
                    
                    // Alt ikonlar
                    HStack(spacing: 20) {
                        ForEach(Array(bottomIcons.enumerated()), id: \.element) { index, icon in
                            Image(icon)
                                .resizable()
                                .aspectRatio(contentMode: .fit)
                                .frame(width: 40, height: 40)
                                .offset(y: bottomIconOffsets[index])
                                .opacity(showBottomIcons ? 1 : 0)
                        }
                    }
                    .padding(.top, 20)
                }
                .padding()
                .background(Color(.systemBackground).opacity(0.9))
                .cornerRadius(20)
                .transition(.opacity)
            }
            
            if showTapText {
                VStack {
                    Spacer()
                    Text("Tap anywhere to continue")
                        .font(.headline)
                        .foregroundColor(.gray)
                        .shimmering()
                        .padding(.bottom, 50)
                        .transition(.opacity)
                }
            }
        }
        .animation(.easeInOut, value: showOverlay)
        .animation(.easeInOut, value: showTapText)
        .onTapGesture {
            if showOverlay {
                onContinue()
            }
        }
        .onAppear {
            startFillingDots()
        }
    }
    
    private func startFillingDots() {
        generator.prepare()
        Timer.scheduledTimer(withTimeInterval: 0.25, repeats: true) { timer in
            if currentMonth < socialMediaYears {
                currentMonth += 1
                if currentMonth % yearsPerRow == 0 {
                    generator.notificationOccurred(.success)
                }
            } else {
                timer.invalidate()
                withAnimation {
                    showOverlay = true
                }
                // İkonları sırayla göster
                withAnimation(.spring(duration: 0.8, bounce: 0.4)) {
                    showTopIcons = true
                    for i in 0..<topIconOffsets.count {
                        topIconOffsets[i] = 0
                    }
                }
                
                withAnimation(.spring(duration: 0.8, bounce: 0.4).delay(0.2)) {
                    showBottomIcons = true
                    for i in 0..<bottomIconOffsets.count {
                        bottomIconOffsets[i] = 0
                    }
                }
                
                // En son tap yazısını göster
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
                    withAnimation {
                        showTapText = true
                    }
                }
            }
        }
    }
}

struct HobbiesPage: View {
    @State private var rotation: Double = 0
    var onContinue: () -> Void
    
    let hobbies = [
        "🎨", // sanat
        "🏃", // koşu
        "❤️", // sağlık
        "🗺️", // seyahat
        "⛺️", // kamp
        "🚲", // bisiklet
        "📚", // kitap
        "🎻", // müzik
        "💃", // dans
        "🧘‍♀️", // yoga
    ]
    
    var body: some View {
        ZStack {
            // Beyaz arka plan
            Color.white.ignoresSafeArea()
            
            VStack {
                Spacer()
                
                ZStack {
                    // Dönen emojiler container'ı
                    ZStack {
                        ForEach(0..<hobbies.count, id: \.self) { index in
                            let angle = Double(index) * (360.0 / Double(hobbies.count))
                            Text(hobbies[index])
                                .font(.system(size: 40))
                                .offset(
                                    x: 140 * cos(angle * .pi / 180),
                                    y: 140 * sin(angle * .pi / 180)
                                )
                        }
                    }
                    .rotationEffect(.degrees(rotation))
                    
                    // Ortadaki metin
                    Text("Don't waste your time\nlive life")
                        .font(.system(size: 32, weight: .bold))
                        .foregroundColor(.black)
                        .multilineTextAlignment(.center)
                        .frame(width: 280)
                }
                .frame(height: 400)
                
                Spacer()
                
                Button(action: onContinue) {
                    HStack {
                        Text("Continue")
                            .font(.headline)
                        Image(systemName: "chevron.right")
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.black)
                    .foregroundColor(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 30))
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 50)
            }
        }
        .onAppear {
            withAnimation(.linear(duration: 20).repeatForever(autoreverses: false)) {
                rotation = 360
            }
        }
    }
}

struct ScreenTimePermissionPage: View {
    var onContinue: () -> Void
    @State private var isRequesting = false
    @StateObject private var screenTimeManager = ScreenTimeManager.shared
    
    let socialMediaIcons = [
        "instagram", "facebook", "tiktok", "youtube", "twitter", "reddit", "twitch", "amazon", "disney", "linkedin", "pinterest", "netflix", "whatsapp", "telegram", "spotify", "line", "hulu", "hbo", "discord", "vk"
    ]
    
    var body: some View {
        ZStack {
            // Siyah arka plan
            Color.black.ignoresSafeArea()
            
            VStack(spacing: 20) {
                Spacer()
                
                // App Grid görünümü
                VStack(spacing: 0) {
                    ForEach(0..<3) { row in
                        HStack(spacing: 0) {
                            ForEach(0..<4) { col in
                                let index = row * 4 + col
                                ZStack {
                                    RoundedRectangle(cornerRadius: 20)
                                        .fill(Color.gray.opacity(0.2))
                                        .frame(width: 70, height: 70)
                                    
                                    if index < socialMediaIcons.count {
                                        Image(socialMediaIcons[index])
                                            .resizable()
                                            .aspectRatio(contentMode: .fit)
                                            .frame(width: 35, height: 35)
                                    }
                                }
                                .padding(5)
                            }
                        }
                    }
                }
                .padding(.bottom, 60)

                // Ortadaki hourglass ikonu
                Image(systemName: "hourglass")
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: 50, height: 50)
                    .foregroundColor(.indigo)
                    .padding(.bottom, 40)

                // Başlık ve açıklama
                Text("Screen Time")
                    .font(.system(size: 32, weight: .bold))
                    .multilineTextAlignment(.center)
                    .foregroundColor(.white)
                    .padding(.horizontal)

                Text("This lets us block distracting apps.\nYour data is private and never\nleaves your phone.")
                    .font(.body)
                    .multilineTextAlignment(.center)
                    .foregroundColor(.gray)
                    .padding(.top, 6)
                    .padding(.horizontal)

                // Connect screen time butonu
                Button(action: {
                    isRequesting = true
                    Task {
                        await screenTimeManager.checkAuthorization()
                        isRequesting = false
                        if screenTimeManager.isAuthorized {
                            onContinue()
                        }
                    }
                }) {
                    HStack {
                        if isRequesting {
                            ProgressView()
                                .tint(.black)
                                .padding(.trailing, 5)
                        }
                        Text("Connect screen time")
                            .font(.headline)
                        if !isRequesting {
                            Image(systemName: "chevron.right")
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.white)
                    .foregroundColor(.black)
                    .clipShape(RoundedRectangle(cornerRadius: 30))
                }
                .disabled(isRequesting)
                .padding(.horizontal, 20)
                .padding(.bottom, 50)
            }
        }
    }
}

struct NotificationPermissionPage: View {
    var onContinue: () -> Void
    var onSkip: () -> Void
    @State private var isRequesting = false
    @AppStorage("notificationsEnabled") private var notificationsEnabled: Bool = false
    
    var body: some View {
        ZStack {
            // Siyah arka plan
            Color.black.ignoresSafeArea()
            
            VStack(spacing: 20) {
                Spacer()
                
                // Notification görseli
                Image("notificationExample")
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .padding(.horizontal, 20)
                
                Spacer()
                
                // Başlık ve açıklama
                Text("Stay on top of\nyour schedule")
                    .font(.system(size: 32, weight: .bold))
                    .multilineTextAlignment(.center)
                    .foregroundColor(.white)
                    .padding(.horizontal, 40)
                    .padding(.bottom, 20)
                
                Text("We'll keep notifications minimal. Deep is\nmade to help you focus, not distract you.")
                    .font(.body)
                    .multilineTextAlignment(.center)
                    .foregroundColor(.gray)
                    .padding(.horizontal, 40)
                    .padding(.bottom, 40)
                
                // Allow Notifications butonu
                Button(action: {
                    isRequesting = true
                    Task {
                        let center = UNUserNotificationCenter.current()
                        do {
                            try await center.requestAuthorization(options: [.alert, .sound])
                            isRequesting = false
                            notificationsEnabled = true
                            onContinue()
                        } catch {
                            isRequesting = false
                            notificationsEnabled = false
                        }
                    }
                }) {
                    HStack {
                        if isRequesting {
                            ProgressView()
                                .tint(.black)
                                .padding(.trailing, 5)
                        }
                        Text("Allow Notifications")
                            .font(.headline)
                        if !isRequesting {
                            Image(systemName: "chevron.right")
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.white)
                    .foregroundColor(.black)
                    .clipShape(RoundedRectangle(cornerRadius: 30))
                }
                .disabled(isRequesting)
                .padding(.horizontal, 20)
                
                // Maybe later butonu
                Button(action: onSkip) {
                    Text("Maybe later")
                        .font(.headline)
                        .foregroundColor(.gray)
                }
                .padding(.vertical, 20)
                .padding(.bottom, 30)
            }
        }
    }
}

#Preview {
    OnboardingView()
} 
