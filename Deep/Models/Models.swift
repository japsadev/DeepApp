import SwiftUI

struct Tag: Identifiable, Equatable, Codable {
    let id: UUID
    var name: String
    var emoji: String
    var color: Color
    var order: Int

    enum CodingKeys: String, CodingKey {
        case id, name, emoji, color, order
    }

    init(id: UUID = UUID(), name: String, emoji: String, color: Color, order: Int) {
        self.id = id
        self.name = name
        self.emoji = emoji
        self.color = color
        self.order = order
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        name = try container.decode(String.self, forKey: .name)
        emoji = try container.decode(String.self, forKey: .emoji)
        let colorComponents = try container.decode([CGFloat].self, forKey: .color)
        color = Color(.sRGB, red: colorComponents[0], green: colorComponents[1], blue: colorComponents[2], opacity: colorComponents[3])
        order = try container.decode(Int.self, forKey: .order)
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(name, forKey: .name)
        try container.encode(emoji, forKey: .emoji)
        let colorComponents = color.components
        try container.encode(colorComponents, forKey: .color)
        try container.encode(order, forKey: .order)
    }
}

struct Session: Identifiable, Codable, Equatable {
    let id: UUID
    let duration: TimeInterval
    let tagName: String
    let date: Date
    let emoji: String
    let color: Color

    enum CodingKeys: String, CodingKey {
        case id, duration, tagName, date, emoji, color
    }

    init(id: UUID = UUID(), duration: TimeInterval, tagName: String, date: Date, emoji: String, color: Color) {
        self.id = id
        self.duration = duration
        self.tagName = tagName
        self.date = date
        self.emoji = emoji
        self.color = color
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        duration = try container.decode(TimeInterval.self, forKey: .duration)
        tagName = try container.decode(String.self, forKey: .tagName)
        date = try container.decode(Date.self, forKey: .date)
        emoji = try container.decode(String.self, forKey: .emoji)
        let colorComponents = try container.decode([CGFloat].self, forKey: .color)
        color = Color(.sRGB, red: colorComponents[0], green: colorComponents[1], blue: colorComponents[2], opacity: colorComponents[3])
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(duration, forKey: .duration)
        try container.encode(tagName, forKey: .tagName)
        try container.encode(date, forKey: .date)
        try container.encode(emoji, forKey: .emoji)
        let colorComponents = color.components
        try container.encode(colorComponents, forKey: .color)
    }

    static func == (lhs: Session, rhs: Session) -> Bool {
        return lhs.id == rhs.id
    }
}

extension Color {
    var components: [CGFloat] {
        let uiColor = UIColor(self)
        var red: CGFloat = 0
        var green: CGFloat = 0
        var blue: CGFloat = 0
        var alpha: CGFloat = 0
        uiColor.getRed(&red, green: &green, blue: &blue, alpha: &alpha)
        return [red, green, blue, alpha]
    }
}

class SessionManager: ObservableObject {
    @Published var sessions: [Session] = []
    static let shared = SessionManager()
    
    init() {
        loadSessions()
    }
    
    func loadSessions() {
        if let savedSessions = UserDefaults.standard.data(forKey: "savedSessions"),
           let decodedSessions = try? JSONDecoder().decode([Session].self, from: savedSessions) {
            self.sessions = decodedSessions
        }
    }
    
    func addSession(_ session: Session) {
        print("DEBUG: Adding session to array with ID: \(session.id), duration: \(session.duration), tagName: \(session.tagName)")
        sessions.append(session)
        print("DEBUG: Current session count: \(sessions.count)")
        saveSessions()
    }
    
    func updateSession(_ updatedSession: Session) {
        if let index = sessions.firstIndex(where: { $0.id == updatedSession.id }) {
            sessions[index] = updatedSession
            saveSessions()
        }
    }
    
    func deleteSession(_ session: Session) {
        sessions.removeAll { $0.id == session.id }
        saveSessions()
    }
    
    func saveSessions() {
        print("DEBUG: Saving sessions to UserDefaults, count: \(sessions.count)")
        if let encoded = try? JSONEncoder().encode(sessions) {
            print("DEBUG: Successfully encoded sessions")
            UserDefaults.standard.set(encoded, forKey: "savedSessions")
            print("DEBUG: Saved to UserDefaults with key 'savedSessions'")
            objectWillChange.send()
            // Post notification for stats update
            NotificationCenter.default.post(name: NSNotification.Name("SessionsUpdated"), object: nil)
            print("DEBUG: Posted SessionsUpdated notification")
        } else {
            print("DEBUG: Failed to encode sessions")
        }
    }
} 