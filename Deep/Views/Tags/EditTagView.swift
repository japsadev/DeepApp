import SwiftUI
import MCEmojiPicker

struct EditTagView: View {
    @Binding var tags: [Tag]
    let tagToEdit: Tag
    @Binding var selectedTag: Tag?
    @Environment(\.presentationMode) var presentationMode
    @State private var tagName: String
    @State private var tagEmoji: String
    @State private var tagColor: Color
    @State private var isEmojiPickerPresented = false

    let colors: [Color] = [.red, .blue, .green, .yellow, .orange, .purple, .pink, .indigo, .cyan]

    init(tags: Binding<[Tag]>, tagToEdit: Tag, selectedTag: Binding<Tag?>) {
        self._tags = tags
        self.tagToEdit = tagToEdit
        self._selectedTag = selectedTag
        _tagName = State(initialValue: tagToEdit.name)
        _tagEmoji = State(initialValue: tagToEdit.emoji)
        _tagColor = State(initialValue: tagToEdit.color)
    }

    var body: some View {
        ZStack {
            Color(.systemBackground).edgesIgnoringSafeArea(.all)

            VStack(spacing: 20) {
                VStack(spacing: 10) {
                    Text("Edit Tag")
                        .font(.system(size: 18, weight: .bold, design: .rounded))
                        .opacity(0.7)
                }
                .padding(.top)

                // Tag preview
                HStack {
                    Text(tagEmoji.isEmpty ? "🏷" : tagEmoji)
                        .font(.system(size: 40))
                        .frame(width: 50, height: 50)
                        .cornerRadius(10)
                    Text(tagName.isEmpty ? "Tag Name" : tagName)
                        .font(.system(size: 24, weight: .bold, design: .rounded))
                    Spacer()
                }
                .padding()
                .frame(maxWidth: .infinity)
                .background(tagColor.opacity(0.2))
                .cornerRadius(20)
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(tagColor, lineWidth: 2)
                )
                .padding(.horizontal)

                // Input fields
                HStack {
                    Button(action: {
                        isEmojiPickerPresented = true
                    }) {
                        Text(tagEmoji.isEmpty ? "🏷" : tagEmoji)
                            .font(.system(size: 30))
                            .frame(width: 50, height: 50)
                            .background(Color(.systemGray5))
                            .cornerRadius(10)
                    }
                    .emojiPicker(
                        isPresented: $isEmojiPickerPresented,
                        selectedEmoji: $tagEmoji
                    )

                    TextField("Enter tag name", text: $tagName)
                        .padding()
                        .frame(height: 50)
                        .background(Color(.systemGray5))
                        .cornerRadius(10)
                }
                .padding(.horizontal)

                // Color selection
                HStack {
                    Text("Color")
                        .foregroundColor(.secondary)
                    Spacer()
                    HStack(spacing: 8) {
                        ForEach(colors, id: \.self) { colorOption in
                            Circle()
                                .fill(colorOption)
                                .frame(width: 30, height: 30)
                                .overlay(
                                    Circle()
                                        .stroke(Color.primary, lineWidth: tagColor == colorOption ? 2 : 0)
                                )
                                .onTapGesture {
                                    tagColor = colorOption
                                }
                        }
                    }
                }
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(20)
                .padding(.horizontal)

                // Save button
                Button(action: {
                    saveTag()
                }) {
                    Text("Save Changes")
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(
                            RoundedRectangle(cornerRadius: 20)
                                .fill(isInputValid ? tagColor : Color.gray)
                        )
                }
                .disabled(!isInputValid)
                .padding(.horizontal)

                Spacer()
            }
        }
    }

    private func saveTag() {
        if let index = tags.firstIndex(where: { $0.id == tagToEdit.id }) {
            tags[index].name = tagName
            tags[index].emoji = tagEmoji
            tags[index].color = tagColor

            if selectedTag?.id == tagToEdit.id {
                selectedTag = tags[index]
            }

            if let encoded = try? JSONEncoder().encode(tags) {
                UserDefaults.standard.set(encoded, forKey: "savedTags")
            }
        }
        presentationMode.wrappedValue.dismiss()
    }

    var isInputValid: Bool {
        !tagEmoji.isEmpty && !tagName.isEmpty
    }
} 