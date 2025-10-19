import SwiftUI

struct SessionTimelineView: View {
    let session: Session

    var body: some View {
        HStack {
            Rectangle()
                .fill(session.color)
                .frame(width: 5)
                .cornerRadius(5)

            Text(session.emoji)
                .font(.system(size: 20))

            Text(session.tagName)
                .font(.system(size: 16, weight: .semibold))

            Spacer()

            Text(formatDuration(session.duration))
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(.secondary)
        }
        .padding(.vertical, 8)
        .padding(.horizontal, 12)
        .background(session.color.opacity(0.1))
        .cornerRadius(8)
    }

    private func formatDuration(_ duration: TimeInterval) -> String {
        let minutes = Int(duration) / 60
        let hours = minutes / 60
        if hours > 0 {
            return "\(hours)h"
        } else {
            return "\(minutes)m"
        }
    }
} 