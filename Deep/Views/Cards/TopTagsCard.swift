import SwiftUI

struct TopTagsCard: View {
    let sessions: [Session]

    var body: some View {
        VStack(alignment: .leading) {
            Text("Top Tags")
                .font(.headline)
                .fontDesign(.rounded)

            ForEach(topTags.prefix(3), id: \.0) { tag, count in
                HStack {
                    Text(tag)
                    Spacer()
                    Text("\(count)")
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.gray.opacity(0.1))
        .cornerRadius(20)
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(Color.gray.opacity(0.3), lineWidth: 1)
        )
    }

    var topTags: [(String, Int)] {
        let tagCounts = sessions.reduce(into: [:]) { counts, session in
            counts[session.tagName, default: 0] += 1
        }
        return tagCounts.sorted { $0.value > $1.value }
    }
}

struct LogList: View {
    let sessions: [Session]

    var body: some View {
        VStack(alignment: .leading) {
            Text("Session Logs")
                .font(.headline)
                .padding(.bottom)

            ForEach(sessions.sorted(by: { $0.date > $1.date })) { session in
                HStack {
                    Text(session.emoji)
                    Text(session.tagName)
                    Spacer()
                    Text(formattedDate(session.date))
                    Text(formattedDuration(session.duration))
                }
                .padding(.vertical, 4)
                Divider()
            }
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.gray.opacity(0.1))
        .cornerRadius(20)
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(Color.gray.opacity(0.3), lineWidth: 1)
        )
    }

    func formattedDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }

    func formattedDuration(_ duration: TimeInterval) -> String {
        let formatter = DateComponentsFormatter()
        formatter.allowedUnits = [.hour, .minute]
        formatter.unitsStyle = .abbreviated
        return formatter.string(from: duration) ?? "0m"
    }
} 