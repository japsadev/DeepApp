import SwiftUI
import RevenueCat
import RevenueCatUI
import Shimmer

class PurchaseProductDetails: ObservableObject, Identifiable {
    let id: UUID
    
    @Published var price: String
    @Published var productId: String
    @Published var duration: String
    @Published var durationPlanName: String
    @Published var hasTrial: Bool
    @Published var package: Package?
    
    init(price: String = "", productId: String = "", duration: String = "", durationPlanName: String = "", hasTrial: Bool = false, package: Package? = nil) {
        self.id = UUID()
        self.price = price
        self.productId = productId
        self.duration = duration
        self.durationPlanName = durationPlanName
        self.hasTrial = hasTrial
        self.package = package
    }
}

struct CustomPaywallView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var premiumManager: PremiumManager
    let displayCloseButton: Bool
    @State private var showCloseButton = false
    @State private var selectedPlan = "weekly"
    @State private var freeTrialEnabled = true
    @State private var isLoading = false
    @State private var progress: CGFloat = 0.0
    @State private var offering: Offering?
    @State private var productDetails: [PurchaseProductDetails] = []
    @State private var showRestoreAlert = false
    @State private var restoreMessage = ""
    @State private var isRestoring = false
    
    var onDismiss: (() -> Void)? = nil
    private let allowCloseAfter: CGFloat = 5.0
    
    var body: some View {
        ZStack {
            // Background with Deep gradient
            LinearGradient(
                gradient: Gradient(colors: [
                    Color.black,  
                    Color(red: 0.1, green: 0.1, blue: 0.15)   // Very dark blue-black
                ]),
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            
            // Background stars/particles
            StarsBackgroundView()
            
            ScrollView {
                VStack(spacing: 20) {
                    // App Logo
                    if let iconsDictionary = Bundle.main.infoDictionary?["CFBundleIcons"] as? [String: Any],
                       let primaryIconsDictionary = iconsDictionary["CFBundlePrimaryIcon"] as? [String: Any],
                       let iconFiles = primaryIconsDictionary["CFBundleIconFiles"] as? [String],
                       let lastIcon = iconFiles.last,
                       let iconImage = UIImage(named: lastIcon) {
                        Image(uiImage: iconImage)
                            .resizable()
                            .frame(width: 80, height: 80)
                            .shimmering(
                                active: true,
                                animation: .easeInOut(duration: 1.5).repeatForever(autoreverses: false),
                                gradient: Gradient(stops: [
                                    .init(color: .white.opacity(0.7), location: 0),
                                    .init(color: .white, location: 0.5),
                                    .init(color: .white.opacity(0.7), location: 1)
                                ]),
                                bandSize: 0.3
                            )
                            .cornerRadius(16)
                            .padding(.top, 20)
                    }
                    
                    // Title
                    VStack(spacing: 8) {
                        Text("Deep Premium")
                            .font(.system(size: 32, weight: .bold))
                            .foregroundColor(.white)
                            .multilineTextAlignment(.center)
                            .shimmering(
                                active: true,
                                animation: .easeInOut(duration: 1.5).repeatForever(autoreverses: false),
                                gradient: Gradient(stops: [
                                    .init(color: .white.opacity(0.7), location: 0),
                                    .init(color: .white, location: 0.5),
                                    .init(color: .white.opacity(0.7), location: 1)
                                ]),
                                bandSize: 0.3
                            )
                            .padding(.bottom, 4)

                        // Subtitle
                        Text("Enhance your focus and achieve deeper productivity")
                            .font(.system(size: 17))
                            .foregroundColor(.white.opacity(0.7))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                    }

                    // Features
                    VStack(spacing: 20) {
                        featureRow(icon: "chart.bar.fill", title: "Advanced Analytics", subtitle: "Track your focus trends over time")
                        featureRow(icon: "hourglass.circle.fill", title: "Unlimited Sessions", subtitle: "Create as many focus sessions as you need")
                        featureRow(icon: "shield.fill", title: "App Blocking", subtitle: "Block distracting apps during focus")
                        featureRow(icon: "paintpalette.fill", title: "Custom Themes", subtitle: "Personalize with unique app icons")
                    }
                    .padding(.vertical)
                    .frame(maxWidth: .infinity, alignment: .center)
                    
                    // Free Trial Toggle
                    HStack {
                        VStack(alignment: .leading) {
                            Text("Enable Free Trial")
                                .font(.headline)
                                .foregroundColor(.white)
                            Text("Not sure yet? Try first")
                                .font(.subheadline)
                                .foregroundColor(.white.opacity(0.7))
                        }
                        Spacer()
                        Toggle("", isOn: $freeTrialEnabled)
                            .tint(Color.blue)
                            .onChange(of: freeTrialEnabled) { newValue in
                                withAnimation {
                                    selectedPlan = newValue ? "weekly" : "yearly"
                                }
                            }
                    }
                    .padding()
                    .background(Color.white.opacity(0.1))
                    .cornerRadius(12)
                    .padding(.horizontal)
                    
                    // Pricing Options
                    if !productDetails.isEmpty {
                        VStack(spacing: 10) {
                            ForEach(productDetails) { product in
                                Button {
                                    withAnimation {
                                        selectedPlan = product.duration == "week" ? "weekly" : "yearly"
                                    }
                                    freeTrialEnabled = product.hasTrial
                                } label: {
                                    HStack {
                                        VStack(alignment: .leading) {
                                            Text(product.durationPlanName)
                                                .font(.headline.bold())
                                            if product.hasTrial {
                                                Text("then \(product.price) per \(product.duration)")
                                                    .opacity(0.8)
                                            } else {
                                                HStack(spacing: 0) {
                                                    if let weeklyProduct = productDetails.first(where: { $0.duration == "week" }),
                                                       let yearlyFullPrice = calculateYearlyFromWeekly(weeklyPrice: weeklyProduct.price) {
                                                        Text(yearlyFullPrice)
                                                            .strikethrough()
                                                            .opacity(0.4)
                                                    }
                                                    Text(" \(product.price) per \(product.duration)")
                                                }
                                                .opacity(0.8)
                                            }
                                        }
                                        Spacer()
                                        
                                        if product.hasTrial {
                                            Text("FREE")
                                                .font(.headline.bold())
                                                .foregroundColor(.white)
                                                .padding(.horizontal, 8)
                                                .padding(.vertical, 4)
                                                .cornerRadius(8)
                                        } else {
                                            Text("SAVE \(calculateSavingsPercentage())%")
                                                .font(.caption.bold())
                                                .foregroundColor(.white)
                                                .padding(.horizontal, 8)
                                                .padding(.vertical, 4)
                                                .background(Color.blue)
                                                .cornerRadius(8)
                                        }
                                        
                                        ZStack {
                                            Image(systemName: (selectedPlan == (product.duration == "week" ? "weekly" : "yearly")) ? "circle.fill" : "circle")
                                                .foregroundColor((selectedPlan == (product.duration == "week" ? "weekly" : "yearly")) ? .blue : Color.primary.opacity(0.15))
                                            
                                            if selectedPlan == (product.duration == "week" ? "weekly" : "yearly") {
                                                Image(systemName: "checkmark")
                                                    .foregroundColor(.white)
                                                    .scaleEffect(0.7)
                                            }
                                        }
                                        .font(.title3.bold())
                                    }
                                    .padding()
                                    .background(selectedPlan == (product.duration == "week" ? "weekly" : "yearly") ? Color.blue.opacity(0.15) : Color.white.opacity(0.1))
                                    .cornerRadius(12)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12)
                                            .stroke(selectedPlan == (product.duration == "week" ? "weekly" : "yearly") ? Color.blue : Color.primary.opacity(0.15), lineWidth: 1)
                                    )
                                }
                                .foregroundColor(.white)
                            }
                        }
                        .padding(.horizontal)
                    } else {
                        // Loading indicator for product details
                        ProgressView()
                            .tint(.white)
                            .scaleEffect(1.2)
                            .padding()
                    }
                    
                    // Continue Button
                    Button {
                        guard let selectedProduct = productDetails.first(where: { $0.duration == (selectedPlan == "weekly" ? "week" : "year") }),
                              let package = selectedProduct.package else { return }
                        
                        isLoading = true
                        Task {
                            do {
                                try await Purchases.shared.purchase(package: package)
                                await premiumManager.checkPremiumStatus()
                                if premiumManager.isPremium {
                                    dismiss()
                                    onDismiss?()
                                }
                            } catch {
                                print("Purchase failed: \(error)")
                            }
                            isLoading = false
                        }
                    } label: {
                        HStack {
                            if isLoading {
                                ProgressView()
                                    .tint(.white)
                            } else {
                                Text(freeTrialEnabled ? "Start Free Trial" : "Continue")
                                    .font(.headline.bold())
                                    .foregroundColor(.white)
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(LinearGradient(
                            gradient: Gradient(colors: [Color.blue, Color.blue.opacity(0.8)]),
                            startPoint: .leading,
                            endPoint: .trailing
                        ))
                        .cornerRadius(12)
                        .shadow(color: Color.blue.opacity(0.4), radius: 8, x: 0, y: 4)
                    }
                    .padding(.horizontal)
                    .padding(.vertical, 8)
                    .disabled(isLoading)
                    
                    // Footer Links - Privacy, Restore, Terms yan yana
                    HStack(spacing: 30) {
                        Button {
                            if let url = URL(string: "https://kamiapp.framer.website/page/privacy-policy") {
                                UIApplication.shared.open(url)
                            }
                        } label: {
                            Text("Privacy")
                                .foregroundColor(.white.opacity(0.7))
                        }
                        
                        Button {
                            isRestoring = true
                            Task {
                                let restored = await premiumManager.restorePurchases()
                                isRestoring = false
                                restoreMessage = restored ? "Purchases restored successfully!" : "No purchases to restore."
                                showRestoreAlert = true
                                if restored {
                                    dismiss()
                                    onDismiss?()
                                }
                            }
                        } label: {
                            HStack {
                                if isRestoring {
                                    ProgressView()
                                        .tint(.white.opacity(0.7))
                                        .scaleEffect(0.8)
                                }
                                Text("Restore")
                                    .foregroundColor(.white.opacity(0.7))
                            }
                        }
                        
                        Button {
                            if let url = URL(string: "https://kamiapp.framer.website/page/terms-conditions") {
                                UIApplication.shared.open(url)
                            }
                        } label: {
                            Text("Terms")
                                .foregroundColor(.white.opacity(0.7))
                        }
                    }
                    .font(.footnote)
                    .padding(.bottom, 30)
                }
                .padding(.bottom, 30)
            }
            
            // Close button at top if needed
            if displayCloseButton && showCloseButton {
                VStack {
                    HStack {
                        Button {
                            dismiss()
                            onDismiss?()
                        } label: {
                            Image(systemName: "xmark")
                                .foregroundColor(.white.opacity(0.6))
                                .padding()
                                .background(Color.black.opacity(0.2))
                                .clipShape(Circle())
                        }
                        .padding(.top, 50)
                        .padding(.leading, 20)
                        
                        Spacer()
                    }
                    Spacer()
                }
            }
        }
        .onAppear {
            loadOfferings()
            if displayCloseButton {
                withAnimation(.easeIn(duration: 0.5).delay(allowCloseAfter)) {
                    showCloseButton = true
                }
            }
        }
        .alert(restoreMessage, isPresented: $showRestoreAlert) {
            Button("OK", role: .cancel) { }
        }
    }
    
    private func loadOfferings() {
        Task {
            do {
                let offerings = try await Purchases.shared.offerings()
                await MainActor.run {
                    self.offering = offerings.current
                    if let offering = offerings.current {
                        createProductDetails(from: offering)
                    }
                }
            } catch {
                print("Error fetching offerings: \(error)")
            }
        }
    }
    
    private func createProductDetails(from offering: Offering) {
        var details: [PurchaseProductDetails] = []
        
        for package in offering.availablePackages {
            let product = package.storeProduct
            let priceString = product.localizedPriceString
            let packageType = package.packageType
            
            var duration = ""
            var durationName = ""
            var hasTrial = false
            
            if product.subscriptionPeriod?.unit == .week {
                duration = "week"
                durationName = "3-Day Trial"
                hasTrial = true
            } else if product.subscriptionPeriod?.unit == .month {
                duration = "month"
                durationName = "Monthly Plan"
            } else if product.subscriptionPeriod?.unit == .year {
                duration = "year"
                durationName = "Yearly Plan"
            } else {
                continue
            }
            
            if freeTrialEnabled && packageType == .weekly {
                hasTrial = product.introductoryDiscount != nil
            }
            
            let detail = PurchaseProductDetails(
                price: priceString,
                productId: product.productIdentifier,
                duration: duration,
                durationPlanName: durationName,
                hasTrial: hasTrial,
                package: package
            )
            
            details.append(detail)
        }
        
        // Sort details: weekly first, then monthly, then yearly
        self.productDetails = details.sorted { (a, b) -> Bool in
            let order: [String: Int] = ["week": 1, "month": 2, "year": 3]
            return (order[a.duration] ?? 0) < (order[b.duration] ?? 0)
        }
    }
    
    private func calculateYearlyFromWeekly(weeklyPrice: String) -> String? {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        
        // Extract the currency symbol and numeric value
        guard let currencySymbol = weeklyPrice.first(where: { $0 == "$" || $0 == "€" || $0 == "£" || $0 == "¥" || $0 == "₺" }),
              let priceString = weeklyPrice.components(separatedBy: CharacterSet.decimalDigits.inverted).joined().filter({ !$0.isWhitespace }).nilIfEmpty,
              let weeklyValue = Double(priceString) else {
            return nil
        }
        
        let yearlyPrice = weeklyValue * 52
        formatter.currencySymbol = String(currencySymbol)
        
        return formatter.string(from: NSNumber(value: yearlyPrice))
    }
    
    private func calculateSavingsPercentage() -> Int {
        guard let weeklyProduct = productDetails.first(where: { $0.duration == "week" }),
              let yearlyProduct = productDetails.first(where: { $0.duration == "year" }) else {
            return 0
        }
        
        // Extract numeric values from price strings
        let weeklyPriceString = weeklyProduct.price.components(separatedBy: CharacterSet.decimalDigits.inverted).joined().filter { !$0.isWhitespace }
        let yearlyPriceString = yearlyProduct.price.components(separatedBy: CharacterSet.decimalDigits.inverted).joined().filter { !$0.isWhitespace }
        
        guard let weeklyPrice = Double(weeklyPriceString),
              let yearlyPrice = Double(yearlyPriceString) else {
            return 0
        }
        
        let annualWeeklyPrice = weeklyPrice * 52
        let savings = (annualWeeklyPrice - yearlyPrice) / annualWeeklyPrice * 100
        
        return Int(savings)
    }
    
    func featureRow(icon: String, title: String, subtitle: String) -> some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.system(size: 20))
                .foregroundColor(.blue)
                .frame(width: 40, height: 40)
                .background(Color.blue.opacity(0.2))
                .clipShape(Circle())
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                Text(subtitle)
                    .font(.system(size: 14))
                    .foregroundColor(.white.opacity(0.7))
            }
            
            Spacer()
        }
        .padding(.horizontal, 24)
    }
}

struct StarsBackgroundView: View {
    let stars: [StarParticle] = StarParticle.generateStars(count: 50)
    
    var body: some View {
        ZStack {
            ForEach(stars) { star in
                Circle()
                    .fill(Color.white.opacity(star.opacity))
                    .frame(width: star.size, height: star.size)
                    .position(star.position)
                    .blur(radius: star.blur)
                    .opacity(star.opacity)
            }
        }
        .drawingGroup()
    }
}

struct StarParticle: Identifiable {
    let id = UUID()
    let position: CGPoint
    let size: CGFloat
    let opacity: Double
    let blur: CGFloat
    
    static func generateStars(count: Int) -> [StarParticle] {
        var stars: [StarParticle] = []
        let screenWidth = UIScreen.main.bounds.width
        let screenHeight = UIScreen.main.bounds.height
        
        for _ in 0..<count {
            let x = CGFloat.random(in: 0...screenWidth)
            let y = CGFloat.random(in: 0...screenHeight)
            let size = CGFloat.random(in: 1...3)
            let opacity = Double.random(in: 0.3...0.7)
            let blur = CGFloat.random(in: 0...0.5)
            
            stars.append(StarParticle(position: CGPoint(x: x, y: y), size: size, opacity: opacity, blur: blur))
        }
        
        return stars
    }
}

extension String {
    var nilIfEmpty: String? {
        return self.isEmpty ? nil : self
    }
}

struct CustomPaywallView_Previews: PreviewProvider {
    static var previews: some View {
        CustomPaywallView(displayCloseButton: true)
            .environmentObject(PremiumManager.shared)
    }
}
