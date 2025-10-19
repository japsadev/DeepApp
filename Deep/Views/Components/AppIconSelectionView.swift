import SwiftUI
import RevenueCat
import RevenueCatUI

struct AppIconSelectionView: View {
    @StateObject private var premiumManager = PremiumManager.shared
    @State private var selectedIcon: String? = UIApplication.shared.alternateIconName
    @State private var showPaywall = false

    let appIcons = [
        AppIcon(name: nil, displayName: "Original", previewImage: "AppIcon", isPremium: false),
        AppIcon(name: "AppIconWhite", displayName: "White", previewImage: "AppIconWhite", isPremium: false),
        AppIcon(name: "AppIconPremium", displayName: "Premium", previewImage: "AppIconPremium", isPremium: true),
        AppIcon(name: "AppIconSun", displayName: "Sun", previewImage: "AppIconSun", isPremium: true),
        AppIcon(name: "AppIconYellow", displayName: "Yellow", previewImage: "AppIconYellow", isPremium: true),
        AppIcon(name: "AppIconRainbow", displayName: "Rainbow", previewImage: "AppIconRainbow", isPremium: true),
        AppIcon(name: "AppIconBlue", displayName: "Blue", previewImage: "AppIconBlue", isPremium: true),
        AppIcon(name: "AppIconGreen", displayName: "Green", previewImage: "AppIconGreen", isPremium: true),
        AppIcon(name: "AppIconLeather", displayName: "Leather", previewImage: "AppIconLeather", isPremium: true),
        AppIcon(name: "AppIconWood", displayName: "Wood", previewImage: "AppIconWood", isPremium: true),
        AppIcon(name: "AppIconMetal", displayName: "Metal", previewImage: "AppIconMetal", isPremium: true),
        AppIcon(name: "AppIconOrange", displayName: "Orange", previewImage: "AppIconOrange", isPremium: true),
        AppIcon(name: "AppIconPink", displayName: "Pink", previewImage: "AppIconPink", isPremium: true),
        AppIcon(name: "AppIconSky", displayName: "Sky", previewImage: "AppIconSky", isPremium: true),
        AppIcon(name: "AppIconSweet", displayName: "Sweet", previewImage: "AppIconSweet", isPremium: true),
        AppIcon(name: "AppIconSkyBlue", displayName: "SkyBlue", previewImage: "AppIconSkyBlue", isPremium: true)
    ]

    var body: some View {
        ScrollView {
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 20) {
                ForEach(appIcons, id: \.displayName) { icon in
                    VStack(spacing: 8) {
                        ZStack(alignment: .topTrailing) {
                            Image(icon.previewImage)
                                .resizable()
                                .aspectRatio(contentMode: .fit)
                                .frame(width: 90, height: 90)
                                .cornerRadius(12)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(selectedIcon == icon.name ? .orange : .clear, lineWidth: 2)
                                )
                                .opacity(icon.isPremium && !premiumManager.isPremium ? 0.5 : 1)

                            if icon.isPremium && !premiumManager.isPremium {
                                Image(systemName: "lock.fill")
                                    .foregroundColor(.white)
                                    .padding(4)
                            }
                        }

                        Text(icon.displayName)
                            .font(.system(size: 16))
                            .foregroundColor(.gray)
                            .fontDesign(.rounded)
                    }
                    .contentShape(Rectangle())
                    .onTapGesture {
                        if icon.isPremium && !premiumManager.isPremium {
                            showPaywall = true
                        } else {
                            changeAppIcon(to: icon.name)
                        }
                    }
                }
            }
            .padding()
        }
        .navigationTitle("App Icon")
        .navigationBarTitleDisplayMode(.inline)
        .fullScreenCover(isPresented: $showPaywall) {
            CustomPaywallView(displayCloseButton: true)
        }
    }

    func changeAppIcon(to iconName: String?) {
        guard UIApplication.shared.supportsAlternateIcons else { return }

        UIApplication.shared.setAlternateIconName(iconName) { error in
            if let error = error {
                print("Error setting alternate icon: \(error.localizedDescription)")
            } else {
                selectedIcon = iconName
            }
        }
    }
}

struct AppIcon {
    let name: String?
    let displayName: String
    let previewImage: String
    let isPremium: Bool
} 
