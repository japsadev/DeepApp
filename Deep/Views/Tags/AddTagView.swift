import SwiftUI
import MCEmojiPicker
import RevenueCat
import RevenueCatUI

struct AddTagView: View {
    @StateObject private var premiumManager = PremiumManager.shared
    @Binding var isPresented: Bool
    @Binding var tags: [Tag]
    @State private var emoji = ""
    @State private var name = ""
    @State private var color: Color = .blue
    @State private var isEmojiPickerPresented = false
    @State private var showPremiumAlert = false
    @State private var showPaywall = false

    let colors: [Color] = [.red, .blue, .green, .yellow, .orange, .purple, .pink, .indigo, .cyan]

    var body: some View {
        ZStack {
            Color(.systemBackground).edgesIgnoringSafeArea(.all)

            VStack(spacing: 20) {
                VStack(spacing: 10) {
                    Text("Add New Tag")
                        .font(.system(size: 18, weight: .bold, design: .rounded))
                        .opacity(0.7)
                }
                .padding(.top)

                // Tag preview
                HStack {
                    Text(emoji.isEmpty ? "🏷" : emoji)
                        .font(.system(size: 40))
                    Text(name.isEmpty ? "New Tag" : name)
                        .font(.system(size: 24, weight: .bold, design: .rounded))
                    Spacer()
                }
                .padding()
                .frame(maxWidth: .infinity)
                .background(color.opacity(0.2))
                .cornerRadius(20)
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(color, lineWidth: 2))
                .padding(.horizontal)

                // Input fields
                HStack {
                    Button(action: {
                        isEmojiPickerPresented = true
                    }) {
                        Text(emoji.isEmpty ? "🏷" : emoji)
                            .font(.system(size: 30))
                            .frame(width: 50, height: 50)
                            .background(Color(.systemGray5))
                            .cornerRadius(10)
                    }
                    .emojiPicker(
                        isPresented: $isEmojiPickerPresented,
                        selectedEmoji: $emoji
                    )

                    TextField("Enter tag name", text: $name)
                        .padding()
                        .frame(height: 50)
                        .background(Color(.systemGray5))
                        .cornerRadius(10)
                }
                .padding(.horizontal)

                // Color selection
                HStack {
                    Text("Color")
                        .foregroundColor(.secondary)
                    Spacer()
                    HStack(spacing: 8) {
                        ForEach(colors, id: \.self) { colorOption in
                            Circle()
                                .fill(colorOption)
                                .frame(width: 30, height: 30)
                                .overlay(
                                    Circle()
                                        .stroke(Color.primary, lineWidth: color == colorOption ? 2 : 0)
                                )
                                .onTapGesture {
                                    color = colorOption
                                }
                        }
                    }
                }
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(20)
                .padding(.horizontal)

                // Save button
                Button(action: {
                    if canAddNewTag {
                        saveTag()
                    } else {
                        showPaywall = true
                    }
                }) {
                    Text("Save")
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(
                            RoundedRectangle(cornerRadius: 20)
                                .fill(isInputValid && canAddNewTag ? color : Color.gray)
                        )
                }
                .disabled(!isInputValid || !canAddNewTag)
                .padding(.horizontal)

                Spacer()
            }
        }
        .fullScreenCover(isPresented: $showPaywall) {
            CustomPaywallView(displayCloseButton: true)
        }
        .onAppear {
            Task {
                await premiumManager.checkPremiumStatus()
                if !premiumManager.isPremium {
                    showPaywall = true
                }
            }
        }
    }

    private var canAddNewTag: Bool {
        premiumManager.isPremium || tags.count < 1
    }

    private func saveTag() {
        // Mevcut tag'leri yükle
        var currentTags: [Tag] = []
        if let savedTags = UserDefaults.standard.data(forKey: "savedTags"),
           let decodedTags = try? JSONDecoder().decode([Tag].self, from: savedTags) {
            currentTags = decodedTags
        }
        
        // Yeni tag'i ekle
        let newTag = Tag(
            name: name,
            emoji: emoji,
            color: color,
            order: currentTags.count // Yeni tag'in sırası mevcut tag sayısı kadar olacak
        )
        currentTags.append(newTag)
        
        // Tüm tag'leri kaydet
        if let encoded = try? JSONEncoder().encode(currentTags) {
            UserDefaults.standard.set(encoded, forKey: "savedTags")
            tags = currentTags // Binding'i güncelle
        }
        
        isPresented = false
    }

    var isInputValid: Bool {
        !emoji.isEmpty && !name.isEmpty
    }
} 