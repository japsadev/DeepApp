import SwiftUI

struct TagView: View {
    let tag: Tag
    let isSelected: Bool

    var body: some View {
        HStack {
            Text(tag.emoji)
                .font(.system(size: 24))
            Text(tag.name)
            Spacer()
            if isSelected {
                Image(systemName: "checkmark")
                    .foregroundColor(tag.color)
            }
        }
        .padding(10)
        .background(tag.color.opacity(0.3))
        .foregroundColor(tag.color)
        .font(.system(size: 16, weight: .bold, design: .rounded))
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
    }
} 