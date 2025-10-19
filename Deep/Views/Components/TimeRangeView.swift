import SwiftUI

struct TimeRangeView: View {
    @Binding var timeRange: StatsView.TimeRange
    @Binding var selectedDate: Date

    private let pickerHeight: CGFloat = 20

    var body: some View {
        VStack {
            Picker("Time Range", selection: $timeRange) {
                ForEach(StatsView.TimeRange.allCases, id: \.self) { range in
                    Text(range.rawValue).tag(range)
                }
            }
            .pickerStyle(SegmentedPickerStyle())

            HStack {
                switch timeRange {
                case .day:
                    HStack {
                        Text("Select Day")
                            .foregroundColor(.primary)
                        Spacer()
                        DatePicker("", selection: $selectedDate, displayedComponents: .date)
                            .datePickerStyle(CompactDatePickerStyle())
                            .labelsHidden()
                    }
                    .frame(height: pickerHeight)
                case .week:
                    WeekPicker(selectedDate: $selectedDate)
                        .frame(height: pickerHeight)
                case .month:
                    MonthYearPicker(selectedDate: $selectedDate)
                        .frame(height: pickerHeight)
                case .year:
                    YearPicker(selectedDate: $selectedDate)
                        .frame(height: pickerHeight)
                }
            }
            .padding()
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color.gray.opacity(0.1))
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.gray.opacity(0.3), lineWidth: 1)
            )
        }
    }
}

struct MonthYearPicker: View {
    @Binding var selectedDate: Date

    var body: some View {
        HStack {
            Picker("Month", selection: Binding(
                get: { Calendar.current.component(.month, from: selectedDate) },
                set: { newMonth in
                    var components = Calendar.current.dateComponents([.year, .month], from: selectedDate)
                    components.month = newMonth
                    selectedDate = Calendar.current.date(from: components) ?? selectedDate
                }
            )) {
                ForEach(1...12, id: \.self) { month in
                    Text(DateFormatter().monthSymbols[month - 1]).tag(month)
                }
            }
            .pickerStyle(MenuPickerStyle())

            Picker("Year", selection: Binding(
                get: { Calendar.current.component(.year, from: selectedDate) },
                set: { newYear in
                    var components = Calendar.current.dateComponents([.year, .month], from: selectedDate)
                    components.year = newYear
                    selectedDate = Calendar.current.date(from: components) ?? selectedDate
                }
            )) {
                ForEach((Calendar.current.component(.year, from: Date()) - 10)...(Calendar.current.component(.year, from: Date())), id: \.self) { year in
                    Text(String(year)).tag(year)
                }
            }
            .pickerStyle(MenuPickerStyle())
        }
    }
}

struct YearPicker: View {
    @Binding var selectedDate: Date

    var body: some View {
        Picker("Year", selection: Binding(
            get: { Calendar.current.component(.year, from: selectedDate) },
            set: { newYear in
                var components = Calendar.current.dateComponents([.year], from: selectedDate)
                components.year = newYear
                selectedDate = Calendar.current.date(from: components) ?? selectedDate
            }
        )) {
            ForEach((Calendar.current.component(.year, from: Date()) - 10)...(Calendar.current.component(.year, from: Date())), id: \.self) { year in
                Text(String(year)).tag(year)
            }
        }
        .pickerStyle(MenuPickerStyle())
    }
}

struct WeekPicker: View {
    @Binding var selectedDate: Date

    var body: some View {
        HStack {
            Button(action: { moveWeek(by: -1) }) {
                Image(systemName: "chevron.left")
            }

            Text(weekRangeString)

            Button(action: { moveWeek(by: 1) }) {
                Image(systemName: "chevron.right")
            }
        }
    }

    var weekRangeString: String {
        let calendar = Calendar.current
        let weekStart = calendar.date(from: calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: selectedDate))!
        let weekEnd = calendar.date(byAdding: .day, value: 6, to: weekStart)!
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "MMM d"
        return "\(dateFormatter.string(from: weekStart)) - \(dateFormatter.string(from: weekEnd))"
    }

    func moveWeek(by numberOfWeeks: Int) {
        if let newDate = Calendar.current.date(byAdding: .weekOfYear, value: numberOfWeeks, to: selectedDate) {
            selectedDate = newDate
        }
    }
} 