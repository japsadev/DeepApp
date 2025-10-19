import SwiftUI

struct TagFilterView: View {
    @Binding var selectedTag: String?
    let sessions: [Session]
    let tags: [Tag]

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack {
                TagButton(tag: nil, selectedTag: $selectedTag, emoji: "🏷", color: .gray, name: "All Tags")
                ForEach(Array(Set(sessions.map { $0.tagName })).sorted(), id: \.self) { tagName in
                    if let tag = tags.first(where: { $0.name == tagName }) {
                        TagButton(tag: tagName, selectedTag: $selectedTag, emoji: tag.emoji, color: tag.color, name: tagName)
                    }
                }
            }
        }
    }
}

struct TagButton: View {
    let tag: String?
    @Binding var selectedTag: String?
    let emoji: String
    let color: Color
    let name: String
    @AppStorage("hapticFeedbackEnabled") private var hapticFeedbackEnabled: Bool = true

    var body: some View {
        Button(action: {
            selectedTag = tag
            if hapticFeedbackEnabled {
                let impactFeedback = UIImpactFeedbackGenerator(style: .medium)
                impactFeedback.impactOccurred()
            }
        }) {
            HStack {
                Text(emoji)
                Text(name)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(selectedTag == tag ? color : color.opacity(0.2))
            .foregroundColor(selectedTag == tag ? .white : .primary)
            .cornerRadius(20)
        }
    }
} 