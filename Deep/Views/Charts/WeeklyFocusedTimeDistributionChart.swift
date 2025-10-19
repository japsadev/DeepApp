import SwiftUI
import Charts

struct WeeklyFocusedTimeDistributionChart: View {
    let sessions: [Session]
    let tagColor: Color
    @State private var showShareSheet = false
    @State private var chartImage: UIImage?
    @State private var isGeneratingImage = false
    
    @State private var isShowingTitle = false
    @State private var isShowingTotal = false
    @State private var isShowingChart = false
    @State private var animationProgress: CGFloat = 0

    var weeklyData: [(day: String, duration: TimeInterval)] {
        let calendar = Calendar.current
        let weekdays = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"]
        var dailyDurations = [Int: TimeInterval]()

        for session in sessions {
            var weekday = calendar.component(.weekday, from: session.date)
            weekday = weekday == 1 ? 7 : weekday - 1
            dailyDurations[weekday, default: 0] += session.duration
        }

        return (1...7).map { weekday in
            (day: weekdays[weekday - 1], duration: dailyDurations[weekday] ?? 0)
        }
    }
    
    var totalFocusedTime: String {
        let totalDuration = sessions.reduce(0) { $0 + $1.duration }
        let hours = Int(totalDuration) / 3600
        let minutes = (Int(totalDuration) % 3600) / 60
        return "\(hours) hours \(minutes) mins"
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("Weekly Focus Distribution")
                    .font(.title2)
                    .fontWeight(.bold)
                    .fontDesign(.rounded)
                    .opacity(isShowingTitle ? 1 : 0)
                    .offset(y: isShowingTitle ? 0 : 20)
                
                Spacer()
                
                Button(action: {
                    isGeneratingImage = true
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                        let chartView = createChartForExport()
                        if let renderedImage = chartView.snapshot() {
                            chartImage = renderedImage
                            showShareSheet = true
                        }
                        isGeneratingImage = false
                    }
                }) {
                    if isGeneratingImage {
                        ProgressView()
                            .scaleEffect(0.8)
                    } else {
                        Image(systemName: "square.and.arrow.up")
                            .foregroundColor(.primary)
                    }
                }
                .opacity(isShowingTitle ? 1 : 0)
                .disabled(isGeneratingImage)
            }

            (Text("Total focused time: ")
                .foregroundColor(.primary) +
            Text(totalFocusedTime)
                .foregroundColor(tagColor)
                .fontWeight(.bold)
                .fontDesign(.rounded))
                .opacity(isShowingTotal ? 1 : 0)
                .offset(y: isShowingTotal ? 0 : 10)

            Chart {
                ForEach(weeklyData, id: \.day) { item in
                    BarMark(
                        x: .value("Day", item.day),
                        y: .value("Duration", item.duration / 60 * animationProgress)
                    )
                    .foregroundStyle(tagColor)
                }
            }
            .frame(height: 250)
            .opacity(isShowingChart ? 1 : 0)
            .blur(radius: isShowingChart ? 0 : 5)
        }
        .padding()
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
        .sheet(isPresented: $showShareSheet) {
            if let image = chartImage {
                ShareSheet(items: [image])
            }
        }
    }
    
    private func animateEntrance() {
        Task {
            // Reset all animations
            isShowingTitle = false
            isShowingTotal = false
            isShowingChart = false
            animationProgress = 0
            
            // Animate title
            try? await Task.sleep(nanoseconds: 100_000_000)
            withAnimation(.spring(response: 0.4, dampingFraction: 0.6)) {
                isShowingTitle = true
            }
            
            // Animate total
            try? await Task.sleep(nanoseconds: 100_000_000)
            withAnimation(.spring(response: 0.4, dampingFraction: 0.6)) {
                isShowingTotal = true
            }
            
            // Animate chart appearance
            try? await Task.sleep(nanoseconds: 100_000_000)
            withAnimation(.spring(response: 0.4, dampingFraction: 0.6)) {
                isShowingChart = true
            }
            
            // Animate chart bars
            try? await Task.sleep(nanoseconds: 100_000_000)
            withAnimation(.spring(response: 0.8, dampingFraction: 0.8)) {
                animationProgress = 1
            }
        }
    }
    
    private func resetAnimations() {
        isShowingTitle = false
        isShowingTotal = false
        isShowingChart = false
        animationProgress = 0
    }

    private func createChartForExport() -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Weekly Focus Distribution")
                .font(.title2)
                .fontWeight(.bold)
                .fontDesign(.rounded)
                .foregroundColor(.primary)

            Chart {
                ForEach(weeklyData, id: \.day) { item in
                    BarMark(
                        x: .value("Day", item.day),
                        y: .value("Duration", item.duration / 3600)
                    )
                    .foregroundStyle(tagColor.gradient)
                }
            }
            .frame(height: 200)
            .chartXAxis {
                AxisMarks { _ in
                    AxisValueLabel()
                }
            }
            .chartYAxis {
                AxisMarks { value in
                    AxisGridLine()
                    AxisTick()
                    AxisValueLabel {
                        if let hours = value.as(Double.self) {
                            Text(String(format: "%.1f h", hours))
                        }
                    }
                }
            }
            .foregroundStyle(.primary)

            Spacer()

            // Watermark at the bottom center
            HStack {
                Spacer()
                Image("deep_watermark")
                    .resizable()
                    .frame(width: 80, height: 25)
                Spacer()
            }
            .padding(.bottom, 8)
        }
        .padding(24)
        .frame(width: UIScreen.main.bounds.width - 80)
        .background(Color(.systemBackground))
        .cornerRadius(20)
        .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
        .padding(.vertical, 40)
    }
}
