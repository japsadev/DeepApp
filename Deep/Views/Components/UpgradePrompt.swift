import SwiftUI

struct UpgradePrompt: View {
    @Binding var showPaywall: Bool

    var body: some View {
        HStack {
            Text("This is Demo Data, upgrade to unlock")
                .font(.headline)
                .foregroundColor(.white)
            Spacer()
            Button(action: {
                showPaywall = true
            }) {
                Text("Try Free")
                    .bold()
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(Color.white)
                    .foregroundColor(.purple)
                    .cornerRadius(20)
            }
        }
        .padding()
        .background(Color.purple.gradient)
        .cornerRadius(20)
        .padding(.horizontal)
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