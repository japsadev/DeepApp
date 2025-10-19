import SwiftUI

struct SessionDetailCard: View {
    let session: Session

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(session.emoji)
                    .font(.title)
                Text(session.tagName)
                    .font(.title2)
                    .fontWeight(.bold)
                Spacer()
            }

            HStack {
                Image(systemName: "clock")
                Text(formatDate(session.date))
            }
            .foregroundColor(.secondary)

            HStack {
                Image(systemName: "hourglass")
                Text(formatDuration(session.duration))
            }
            .foregroundColor(.secondary)
        }
        .padding()
        .background(session.color.opacity(0.1))
        .cornerRadius(12)
    }

    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }

    private func formatDuration(_ duration: TimeInterval) -> String {
        let minutes = Int(duration) / 60
        let hours = minutes / 60
        if hours > 0 {
            return "\(hours)h \(minutes % 60)m"
        } else {
            return "\(minutes)m"
        }
    }
} 
