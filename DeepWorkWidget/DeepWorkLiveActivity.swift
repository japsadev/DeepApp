import ActivityKit
import WidgetKit
import SwiftUI

struct DeepWorkAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        var timeRemaining: TimeInterval
        var taskName: String
        var totalDuration: TimeInterval? = nil
    }
    
    var taskTitle: String
}

struct DeepWorkLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: DeepWorkAttributes.self) { context in
            // Lock screen/banner UI goes here
            VStack(spacing: 12) {
                // Top section
                HStack {
                    // Deep logo and text
                    HStack(spacing: 4) {
                        Image(.liveActivityIcon)
                            .resizable()
                            .frame(width: 20, height: 20)
                        Text("in Deep Work")
                            .font(.system(size: 16, weight: .semibold))
                    }
                    
                    Spacer()
                    
                    // Time indicator with circle
                    HStack(spacing: 6) {
                        Text(context.state.timeRemaining > 0 ? "Remaining" : "Duration")
                            .font(.system(size: 14, weight: .medium))
                        
                        // Progress circle - oransal hesaplama güncellenmiş
                        ZStack {
                            Circle()
                                .stroke(Color.gray.opacity(0.3), lineWidth: 2)
                            Circle()
                                .trim(from: 0, to: calculateProgress(context: context))
                                .stroke(Color.primary, lineWidth: 2)
                                .rotationEffect(.degrees(-90))
                        }
                        .frame(width: 16, height: 16)
                    }
                }
                
                // Bottom section
                HStack {
                    // Session title and emoji
                    HStack(spacing: 8) {
                        Text(context.state.taskName)
                            .font(.system(size: 18, weight: .bold))
                        Text(context.attributes.taskTitle)
                            .font(.system(size: 18))
                    }
                    
                    Spacer()
                    
                    // Time display - changed to custom time format
                    Text(formatTime(seconds: Int(abs(context.state.timeRemaining))))
                        .font(.system(.title3, design: .monospaced, weight: .semibold))
                        .foregroundColor(.primary)
                }
            }
            .padding()
            
        } dynamicIsland: { context in
            // Dynamic Island UI goes here
            DynamicIsland {
                // Expanded UI
                DynamicIslandExpandedRegion(.leading) {
                    HStack(spacing: 4) {
                        Image(.liveActivityIcon)
                            .resizable()
                            .frame(width: 20, height: 20)
                        Text("Deep Work")
                            .font(.system(size: 14, weight: .semibold))
                    }
                }
                
                DynamicIslandExpandedRegion(.trailing) {
                    // Changed to custom time format
                    Text(formatTime(seconds: Int(abs(context.state.timeRemaining))))
                        .font(.system(.body, design: .monospaced))
                        .foregroundColor(.primary)
                }
                
                DynamicIslandExpandedRegion(.center) {
                    Text(context.state.taskName)
                        .font(.system(size: 14))
                }
                
                DynamicIslandExpandedRegion(.bottom) {
                    // Progress bar - oransal hesaplama güncellenmiş
                    ProgressView(value: calculateProgress(context: context))
                        .tint(.primary)
                }
            } compactLeading: {
                Image("LiveActivityIcon", bundle: .main)
                    .resizable()
                    .frame(width: 16, height: 16)
            } compactTrailing: {
                // Changed to custom time format
                Text(formatTime(seconds: Int(abs(context.state.timeRemaining))))
                    .font(.system(size: 14, design: .monospaced))
            } minimal: {
                // Changed to custom time format
                Text(formatTime(seconds: Int(abs(context.state.timeRemaining))))
                    .font(.system(size: 12, design: .monospaced))
            }
        }
    }
    
    // Custom function to format time as MM:SS or HH:MM:SS
    private func formatTime(seconds: Int) -> String {
        let hours = seconds / 3600
        let minutes = (seconds % 3600) / 60
        let seconds = seconds % 60
        
        if hours > 0 {
            return String(format: "%02d:%02d:%02d", hours, minutes, seconds)
        } else {
            return String(format: "%02d:%02d", minutes, seconds)
        }
    }
    
    // Progress hesaplama fonksiyonu - kalan süreyi toplam süreye oranlar
    private func calculateProgress(context: ActivityViewContext<DeepWorkAttributes>) -> CGFloat {
        // Timer modu ve pozitif kalan süre kontrolü
        guard context.state.timeRemaining > 0 else {
            // Stopwatch modunda 1.0 (tam daire) döndür
            return 1.0
        }
        
        // Total süre varsa kullan, yoksa varsayılan 1 saat (3600 saniye)
        let totalDuration = context.state.totalDuration ?? 3600
        
        // İlerleme hesaplama
        let progress = context.state.timeRemaining / totalDuration
        
        // 0.0-1.0 arasında sınırla
        return min(max(CGFloat(progress), 0.0), 1.0)
    }
} 
