import SwiftUI
import Charts

struct MostFocusedPeriodChart: View {
    let sessions: [Session]
    let tagColor: Color
    @State private var showShareSheet = false
    @State private var chartImage: UIImage?
    @State private var isGeneratingImage = false
    
    @State private var isShowingTitle = false
    @State private var isShowingPeak = false
    @State private var isShowingChart = false
    @State private var animationProgress: CGFloat = 0

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("Most Focused Period of The Day")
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

            if let peak = peakHour {
                HStack {
                    Image(systemName: "clock")
                        .foregroundColor(.primary)
                    Text("Peak time: ")
                        .foregroundColor(.primary) +
                    Text(mostFocusedTime)
                        .foregroundColor(tagColor)
                        .fontWeight(.bold)
                        .fontDesign(.rounded)
                }
                .opacity(isShowingPeak ? 1 : 0)
                .offset(y: isShowingPeak ? 0 : 10)
            }

            Chart {
                ForEach(hourlyData, id: \.hour) { item in
                    LineMark(
                        x: .value("Hour", item.hour),
                        y: .value("Duration", item.duration * animationProgress)
                    )
                    .interpolationMethod(.catmullRom)
                    .foregroundStyle(tagColor)

                    AreaMark(
                        x: .value("Hour", item.hour),
                        y: .value("Duration", item.duration * animationProgress)
                    )
                    .interpolationMethod(.catmullRom)
                    .foregroundStyle(LinearGradient(
                        colors: [tagColor.opacity(0.4), tagColor.opacity(0.1)],
                        startPoint: .top,
                        endPoint: .bottom
                    ))
                }

                if let peak = peakHour {
                    PointMark(
                        x: .value("Hour", peak.hour),
                        y: .value("Duration", peak.duration * animationProgress)
                    )
                    .foregroundStyle(tagColor)
                    .symbolSize(100)
                }
            }
            .chartXAxis {
                AxisMarks(values: .stride(by: 6)) { value in
                    AxisGridLine()
                    AxisTick()
                    AxisValueLabel {
                        if let hour = value.as(Int.self) {
                            Text(String(format: "%02d:00", hour))
                        }
                    }
                }
            }
            .chartYAxis {
                AxisMarks { _ in
                    AxisGridLine()
                    AxisTick()
                    AxisValueLabel()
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
            isShowingPeak = false
            isShowingChart = false
            animationProgress = 0
            
            // Animate title
            try? await Task.sleep(nanoseconds: 100_000_000)
            withAnimation(.spring(response: 0.4, dampingFraction: 0.6)) {
                isShowingTitle = true
            }
            
            // Animate peak time
            try? await Task.sleep(nanoseconds: 100_000_000)
            withAnimation(.spring(response: 0.4, dampingFraction: 0.6)) {
                isShowingPeak = true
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
        isShowingPeak = false
        isShowingChart = false
        animationProgress = 0
    }

    var hourlyData: [(hour: Int, duration: TimeInterval)] {
        var hourlyDurations = [Int: TimeInterval]()
        for session in sessions {
            let hour = Calendar.current.component(.hour, from: session.date)
            hourlyDurations[hour, default: 0] += session.duration
        }
        return (0...23).map { hour in
            (hour: hour, duration: hourlyDurations[hour] ?? 0)
        }
    }

    var peakHour: (hour: Int, duration: TimeInterval)? {
        hourlyData.max(by: { $0.duration < $1.duration })
    }

    var mostFocusedTime: String {
        if let peak = peakHour {
            let dateFormatter = DateFormatter()
            dateFormatter.dateFormat = "HH:mm"
            let date = Calendar.current.date(from: DateComponents(hour: peak.hour))!
            return dateFormatter.string(from: date)
        }
        return "N/A"
    }

    private func createChartForExport() -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Most Focused Period of The Day")
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(.primary)

            Text("Most focused at ")
                .font(.subheadline)
                .foregroundColor(.secondary) +
            Text(mostFocusedTime)
                .font(.subheadline)
                .foregroundColor(tagColor)
                .fontWeight(.bold) +
            Text(" every day in general")
                .font(.subheadline)
                .foregroundColor(.secondary)

            Chart {
                ForEach(hourlyData, id: \.hour) { item in
                    LineMark(
                        x: .value("Hour", item.hour),
                        y: .value("Duration", item.duration * animationProgress)
                    )
                    .interpolationMethod(.catmullRom)
                    .foregroundStyle(tagColor)

                    AreaMark(
                        x: .value("Hour", item.hour),
                        y: .value("Duration", item.duration * animationProgress)
                    )
                    .interpolationMethod(.catmullRom)
                    .foregroundStyle(LinearGradient(
                        colors: [tagColor.opacity(0.4), tagColor.opacity(0.1)],
                        startPoint: .top,
                        endPoint: .bottom
                    ))
                }

                if let peak = peakHour {
                    PointMark(
                        x: .value("Hour", peak.hour),
                        y: .value("Duration", peak.duration * animationProgress)
                    )
                    .foregroundStyle(tagColor)
                    .symbolSize(100)
                }
            }
            .chartXAxis {
                AxisMarks(values: .stride(by: 6)) { value in
                    AxisGridLine()
                    AxisTick()
                    AxisValueLabel {
                        if let hour = value.as(Int.self) {
                            Text(String(format: "%02d:00", hour))
                        }
                    }
                }
            }
            .chartYAxis {
                AxisMarks { _ in
                    AxisGridLine()
                    AxisTick()
                    AxisValueLabel()
                }
            }
            .frame(height: 200)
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

struct MostFocusedDayOfWeekChart: View {
    let sessions: [Session]
    let tagColor: Color
    @State private var showShareSheet = false
    @State private var chartImage: UIImage?
    @State private var isGeneratingImage = false
    
    @State private var isShowingTitle = false
    @State private var isShowingPeak = false
    @State private var isShowingChart = false
    @State private var animationProgress: CGFloat = 0

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("Most Focused Day of The Week")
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

            if let peak = peakDay {
                HStack {
                    Image(systemName: "calendar")
                        .foregroundColor(.primary)
                    Text("Peak day: ")
                        .foregroundColor(.primary) +
                    Text(mostFocusedDay)
                        .foregroundColor(tagColor)
                        .fontWeight(.bold)
                        .fontDesign(.rounded)
                }
                .opacity(isShowingPeak ? 1 : 0)
                .offset(y: isShowingPeak ? 0 : 10)
            }

            Chart {
                ForEach(weeklyData, id: \.day) { item in
                    LineMark(
                        x: .value("Day", item.day),
                        y: .value("Duration", item.duration / 60 * animationProgress)
                    )
                    .interpolationMethod(.catmullRom)
                    .foregroundStyle(tagColor)

                    AreaMark(
                        x: .value("Day", item.day),
                        y: .value("Duration", item.duration / 60 * animationProgress)
                    )
                    .interpolationMethod(.catmullRom)
                    .foregroundStyle(LinearGradient(
                        colors: [tagColor.opacity(0.4), tagColor.opacity(0.1)],
                        startPoint: .top,
                        endPoint: .bottom
                    ))
                }

                if let peak = peakDay {
                    PointMark(
                        x: .value("Day", peak.day),
                        y: .value("Duration", peak.duration / 60 * animationProgress)
                    )
                    .foregroundStyle(tagColor)
                    .symbolSize(100)
                }
            }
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
            isShowingPeak = false
            isShowingChart = false
            animationProgress = 0
            
            // Animate title
            try? await Task.sleep(nanoseconds: 100_000_000)
            withAnimation(.spring(response: 0.4, dampingFraction: 0.6)) {
                isShowingTitle = true
            }
            
            // Animate peak day
            try? await Task.sleep(nanoseconds: 100_000_000)
            withAnimation(.spring(response: 0.4, dampingFraction: 0.6)) {
                isShowingPeak = true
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
        isShowingPeak = false
        isShowingChart = false
        animationProgress = 0
    }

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

    var peakDay: (day: String, duration: TimeInterval)? {
        weeklyData.max(by: { $0.duration < $1.duration })
    }

    var mostFocusedDay: String {
        peakDay?.day ?? "N/A"
    }

    private func createChartForExport() -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Most Focused Day of The Week")
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(.primary)

            Text("Most focused on ")
                .font(.subheadline)
                .foregroundColor(.secondary) +
            Text(mostFocusedDay)
                .font(.subheadline)
                .foregroundColor(tagColor)
                .fontWeight(.bold) +
            Text(" every week in general")
                .font(.subheadline)
                .foregroundColor(.secondary)

            Chart {
                ForEach(weeklyData, id: \.day) { item in
                    LineMark(
                        x: .value("Day", item.day),
                        y: .value("Duration", item.duration / 60 * animationProgress)
                    )
                    .interpolationMethod(.catmullRom)
                    .foregroundStyle(tagColor)

                    AreaMark(
                        x: .value("Day", item.day),
                        y: .value("Duration", item.duration / 60 * animationProgress)
                    )
                    .interpolationMethod(.catmullRom)
                    .foregroundStyle(LinearGradient(
                        colors: [tagColor.opacity(0.4), tagColor.opacity(0.1)],
                        startPoint: .top,
                        endPoint: .bottom
                    ))
                }

                if let peak = peakDay {
                    PointMark(
                        x: .value("Day", peak.day),
                        y: .value("Duration", peak.duration / 60 * animationProgress)
                    )
                    .foregroundStyle(tagColor)
                    .symbolSize(100)
                }
            }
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
                        if let minutes = value.as(Double.self) {
                            Text("\(Int(minutes))m")
                        }
                    }
                }
            }
            .frame(height: 200)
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