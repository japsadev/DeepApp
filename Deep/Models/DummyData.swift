import SwiftUI

struct DummyData {
    static let dummyTags: [Tag] = [
        Tag(id: UUID(), name: "Work", emoji: "💼", color: .blue, order: 0),
        Tag(id: UUID(), name: "Study", emoji: "📚", color: .green, order: 1),
        Tag(id: UUID(), name: "Reading", emoji: "📖", color: .orange, order: 2),
        Tag(id: UUID(), name: "Coding", emoji: "💻", color: .purple, order: 3),
        Tag(id: UUID(), name: "Exercise", emoji: "🏃", color: .red, order: 4),
        Tag(id: UUID(), name: "Meditation", emoji: "🧘‍♂️", color: .indigo, order: 5),
        Tag(id: UUID(), name: "Writing", emoji: "✍️", color: .pink, order: 6),
        Tag(id: UUID(), name: "Project", emoji: "📊", color: .cyan, order: 7),
        Tag(id: UUID(), name: "Language", emoji: "🗣", color: .yellow, order: 8),
        Tag(id: UUID(), name: "Art", emoji: "🎨", color: .mint, order: 9),
        Tag(id: UUID(), name: "Music", emoji: "🎵", color: .teal, order: 10),
        Tag(id: UUID(), name: "Morning Routine", emoji: "🌅", color: .orange, order: 11),
        Tag(id: UUID(), name: "Lunch Break", emoji: "🍱", color: .green, order: 12),
        Tag(id: UUID(), name: "Evening Study", emoji: "📖", color: .blue, order: 13),
        Tag(id: UUID(), name: "Night Work", emoji: "🌙", color: .purple, order: 14),
        Tag(id: UUID(), name: "Deep Work", emoji: "🎯", color: .red, order: 15),
        Tag(id: UUID(), name: "Research", emoji: "🔬", color: .indigo, order: 16),
        Tag(id: UUID(), name: "Quick Break", emoji: "☕️", color: .brown, order: 17),
        Tag(id: UUID(), name: "Power Nap", emoji: "😴", color: .gray, order: 18)
    ]

    static let dummySessions: [Session] = {
        let calendar = Calendar.current
        let today = Date()
        
        func createSession(dayOffset: Int, hour: Int, minute: Int = 0, duration: TimeInterval, tagName: String, emoji: String, color: Color) -> Session {
            var dateComponents = calendar.dateComponents([.year, .month, .day], from: calendar.date(byAdding: .day, value: dayOffset, to: today)!)
            dateComponents.hour = hour
            dateComponents.minute = minute
            dateComponents.second = 0
            dateComponents.timeZone = TimeZone.current
            
            guard let date = calendar.date(from: dateComponents) else {
                fatalError("Failed to create date from components")
            }
            return Session(id: UUID(), duration: duration, tagName: tagName, date: date, emoji: emoji, color: color)
        }
        
        var sessions: [Session] = []
        
        // Tomorrow's sessions
        sessions += [
            createSession(dayOffset: 1, hour: 7, duration: 1800, tagName: "Morning Routine", emoji: "🌅", color: .orange),
            createSession(dayOffset: 1, hour: 10, duration: 3600, tagName: "Language", emoji: "🗣", color: .yellow),
            createSession(dayOffset: 1, hour: 12, duration: 2700, tagName: "Lunch Break", emoji: "🍱", color: .green),
            createSession(dayOffset: 1, hour: 15, duration: 5400, tagName: "Project", emoji: "📊", color: .cyan),
            createSession(dayOffset: 1, hour: 19, duration: 3600, tagName: "Music", emoji: "🎵", color: .teal),
            createSession(dayOffset: 1, hour: 22, duration: 3600, tagName: "Art", emoji: "🎨", color: .mint)
        ]
        
        // Today's sessions
        sessions += [
            createSession(dayOffset: 0, hour: 6, duration: 1800, tagName: "Morning Routine", emoji: "🌅", color: .orange),
            createSession(dayOffset: 0, hour: 9, duration: 7200, tagName: "Deep Work", emoji: "🎯", color: .red),
            createSession(dayOffset: 0, hour: 12, duration: 2700, tagName: "Lunch Break", emoji: "🍱", color: .green),
            createSession(dayOffset: 0, hour: 15, duration: 7200, tagName: "Research", emoji: "🔬", color: .indigo),
            createSession(dayOffset: 0, hour: 19, duration: 3600, tagName: "Evening Study", emoji: "📖", color: .blue),
            createSession(dayOffset: 0, hour: 22, duration: 2400, tagName: "Night Work", emoji: "🌙", color: .purple)
        ]
        
        // Yesterday's sessions
        sessions += [
            createSession(dayOffset: -1, hour: 7, duration: 1800, tagName: "Morning Routine", emoji: "🌅", color: .orange),
            createSession(dayOffset: -1, hour: 9, duration: 3600, tagName: "Work", emoji: "💼", color: .blue),
            createSession(dayOffset: -1, hour: 12, duration: 2700, tagName: "Lunch Break", emoji: "🍱", color: .green),
            createSession(dayOffset: -1, hour: 14, duration: 4500, tagName: "Coding", emoji: "💻", color: .purple),
            createSession(dayOffset: -1, hour: 18, duration: 600, tagName: "Power Nap", emoji: "😴", color: .gray),
            createSession(dayOffset: -1, hour: 21, duration: 3600, tagName: "Study", emoji: "📚", color: .green)
        ]
        
        // Day before yesterday's sessions
        sessions += [
            createSession(dayOffset: -2, hour: 7, duration: 1800, tagName: "Morning Routine", emoji: "🌅", color: .orange),
            createSession(dayOffset: -2, hour: 9, duration: 2400, tagName: "Meditation", emoji: "🧘‍♂️", color: .indigo),
            createSession(dayOffset: -2, hour: 13, duration: 2700, tagName: "Lunch Break", emoji: "🍱", color: .green),
            createSession(dayOffset: -2, hour: 15, duration: 3300, tagName: "Writing", emoji: "✍️", color: .pink),
            createSession(dayOffset: -2, hour: 19, duration: 3600, tagName: "Reading", emoji: "📖", color: .orange)
        ]
        
        return sessions
    }()
}
