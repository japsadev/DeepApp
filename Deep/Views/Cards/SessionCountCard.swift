import SwiftUI

struct SessionCountCard: View {
    let sessions: [Session]
    let tagColor: Color

    var body: some View {
        StatCard(title: "Total Sessions", value: "\(sessions.count)", icon: "number", tagColor: tagColor)
    }
}

struct AverageSessionDurationCard: View {
    let sessions: [Session]
    let tagColor: Color

    var body: some View {
        StatCard(title: "Average Duration", value: formattedAverageDuration, icon: "clock", tagColor: tagColor)
    }

    var averageDuration: TimeInterval {
        guard !sessions.isEmpty else { return 0 }
        return sessions.reduce(0) { $0 + $1.duration } / Double(sessions.count)
    }

    var formattedAverageDuration: String {
        let formatter = DateComponentsFormatter()
        formatter.allowedUnits = [.hour, .minute]
        formatter.unitsStyle = .abbreviated
        return formatter.string(from: averageDuration) ?? "0m"
    }
}

struct StatCard: View {
    let title: String
    let value: String
    let icon: String
    let tagColor: Color
    
    @State private var isShowingIcon = false
    @State private var isShowingTitle = false
    @State private var isShowingValue = false

    var body: some View {
        HStack {
            Image(systemName: icon)
                .font(.title)
                .fontDesign(.rounded)
                .frame(width: 50)
                .opacity(isShowingIcon ? 1 : 0)
                .offset(x: isShowingIcon ? 0 : -20)

            VStack(alignment: .leading) {
                Text(title)
                    .font(.headline)
                    .fontDesign(.rounded)
                    .opacity(isShowingTitle ? 0.8 : 0)
                    .offset(y: isShowingTitle ? 0 : 10)
                
                Text(value)
                    .font(.title)
                    .fontWeight(.bold)
                    .fontDesign(.rounded)
                    .foregroundColor(tagColor)
                    .opacity(isShowingValue ? 1 : 0)
                    .blur(radius: isShowingValue ? 0 : 5)
                    .scaleEffect(isShowingValue ? 1 : 0.8)
            }

            Spacer()
        }
        .padding(.vertical, 30)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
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
            isShowingIcon = false
            isShowingTitle = false
            isShowingValue = false
            
            try? await Task.sleep(nanoseconds: 100_000_000)
            withAnimation(.spring(response: 0.4, dampingFraction: 0.5)) {
                isShowingIcon = true
            }
            
            try? await Task.sleep(nanoseconds: 100_000_000)
            withAnimation(.spring(response: 0.4, dampingFraction: 0.4, blendDuration: 1.0)) {
                isShowingValue = true
            }
            
            try? await Task.sleep(nanoseconds: 100_000_000)
            withAnimation(.spring(response: 0.4, dampingFraction: 0.4, blendDuration: 1.0)) {
                isShowingTitle = true
            }
        }
    }
    
    private func resetAnimations() {
        isShowingIcon = false
        isShowingTitle = false
        isShowingValue = false
    }
} 
