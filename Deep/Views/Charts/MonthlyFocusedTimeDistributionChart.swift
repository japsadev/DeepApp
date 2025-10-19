import SwiftUI
import Charts

struct MonthlyFocusedTimeDistributionChart: View {
    let sessions: [Session]
    let tagColor: Color
    let selectedDate: Date
    @State private var showShareSheet = false
    @State private var chartImage: UIImage?
    @State private var isGeneratingImage = false
    
    @State private var isShowingTitle = false
    @State private var isShowingTotal = false
    @State private var isShowingChart = false
    @State private var animationProgress: CGFloat = 0

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("Monthly Focus Distribution")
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
                ForEach(dailyData, id: \.date) { item in
                    BarMark(
                        x: .value("Date", item.date),
                        y: .value("Duration", item.duration / 60 * animationProgress)
                    )
                    .foregroundStyle(tagColor)
                }
            }
            .chartXAxis {
                AxisMarks(values: .stride(by: .day, count: 7)) { value in
                    if let date = value.as(Date.self) {
                        AxisValueLabel(format: .dateTime.day())
                    }
                }
            }
            .chartYAxis {
                AxisMarks { value in
                    AxisGridLine()
                    AxisTick()
                    AxisValueLabel {
                        if let minutes = value.as(Double.self) {
                            Text("\(Int(minutes))m")
                        }
                    }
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
            Text("Monthly Focus Distribution")
                .font(.title2)
                .fontWeight(.bold)
                .fontDesign(.rounded)
                .foregroundColor(.primary)

            Text("Total focused time: ") +
            Text(totalFocusedTime)
                .foregroundColor(tagColor)
                .fontWeight(.bold)
                .fontDesign(.rounded)

            Chart {
                ForEach(dailyData, id: \.date) { item in
                    BarMark(
                        x: .value("Date", item.date),
                        y: .value("Duration", item.duration / 60)
                    )
                    .foregroundStyle(tagColor)
                }
            }
            .chartXAxis {
                AxisMarks(values: .stride(by: .day, count: 7)) { value in
                    if let date = value.as(Date.self) {
                        AxisValueLabel(format: .dateTime.day())
                    }
                }
            }
            .chartYAxis {
                AxisMarks { value in
                    AxisGridLine()
                    AxisTick()
                    AxisValueLabel {
                        if let minutes = value.as(Double.self) {
                            Text("\(Int(minutes))m")
                        }
                    }
                }
            }
            .frame(height: 250)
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

    var dailyData: [(date: Date, duration: TimeInterval)] {
        let calendar = Calendar.current
        let monthStart = calendar.date(from: calendar.dateComponents([.year, .month], from: selectedDate))!
        let monthEnd = calendar.date(byAdding: DateComponents(month: 1, day: -1), to: monthStart)!

        var dailyDurations: [Date: TimeInterval] = [:]
        var currentDate = monthStart

        while currentDate <= monthEnd {
            dailyDurations[currentDate] = 0
            currentDate = calendar.date(byAdding: .day, value: 1, to: currentDate)!
        }

        for session in sessions {
            let sessionDate = calendar.startOfDay(for: session.date)
            if let duration = dailyDurations[sessionDate] {
                dailyDurations[sessionDate] = duration + session.duration
            }
        }

        return dailyDurations.sorted { $0.key < $1.key }.map { (date: $0.key, duration: $0.value) }
    }

    var totalFocusedTime: String {
        let totalDuration = sessions.reduce(0) { $0 + $1.duration }
        let hours = Int(totalDuration) / 3600
        let minutes = (Int(totalDuration) % 3600) / 60
        return "\(hours) hours \(minutes) mins"
    }
} 