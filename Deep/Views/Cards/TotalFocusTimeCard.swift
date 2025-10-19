import SwiftUI

struct TotalFocusTimeCard: View {
    let sessions: [Session]
    let tagColor: Color
    
    @State private var isShowingLaurels = false
    @State private var isShowingTitle = false
    @State private var isShowingTime = false

    var totalDuration: String {
        let totalSeconds = sessions.reduce(0) { $0 + $1.duration }
        let hours = Int(totalSeconds) / 3600
        let minutes = (Int(totalSeconds) % 3600) / 60
        return "\(hours)h \(minutes)m"
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 0) {
                Image(systemName: "laurel.leading")
                    .resizable()
                    .scaledToFit()
                    .frame(height: 80)
                    .foregroundColor(.primary)
                    .opacity(isShowingLaurels ? 1 : 0)
                    .offset(x: isShowingLaurels ? 0 : 50)

                Spacer()

                Image(systemName: "laurel.trailing")
                    .resizable()
                    .scaledToFit()
                    .frame(height: 80)
                    .foregroundColor(.primary)
                    .opacity(isShowingLaurels ? 1 : 0)
                    .offset(x: isShowingLaurels ? 0 : -50)
            }
            .overlay(
                VStack(spacing: 4) {
                    Text("Total Focus")
                        .font(.system(size: 20, weight: .medium))
                        .foregroundColor(.primary)
                        .fontDesign(.rounded)
                        .opacity(isShowingTitle ? 0.6 : 0)
                        .offset(y: isShowingTitle ? 0 : 50)

                    Text(totalDuration)
                        .font(.system(size: 48, weight: .bold))
                        .foregroundColor(tagColor)
                        .fontDesign(.rounded)
                        .opacity(isShowingTime ? 1 : 0)
                        .blur(radius: isShowingTime ? 0 : 10)
                        .scaleEffect(isShowingTime ? 1 : 1.2)
                }
            )
            .padding(.horizontal, 20)
        }
        .padding(.vertical, 30)
        .frame(maxWidth: .infinity)
        .background(Color.gray.opacity(0.1))
        .cornerRadius(20)
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(Color.gray.opacity(0.3), lineWidth: 1)
        )
        .onAppear {
            animateEntrance()
        }
        .onDisappear {
            resetAnimations()
        }
    }
    
    private func animateEntrance() {
        Task {
            isShowingTime = false
            isShowingLaurels = false
            isShowingTitle = false
            
            try? await Task.sleep(nanoseconds: 100_000_000)
            withAnimation(.spring(response: 0.4, dampingFraction: 0.4, blendDuration: 1.0)) {
                isShowingTime = true
            }
            
            try? await Task.sleep(nanoseconds: 100_000_000)
            withAnimation(.spring(response: 0.4, dampingFraction: 0.5)) {
                isShowingLaurels = true
            }
            
            try? await Task.sleep(nanoseconds: 100_000_000)
            withAnimation(.spring(response: 0.4, dampingFraction: 0.4, blendDuration: 1.0)) {
                isShowingTitle = true
            }
        }
    }
    
    private func resetAnimations() {
        isShowingTime = false
        isShowingLaurels = false
        isShowingTitle = false
    }
} 