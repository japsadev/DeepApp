import SwiftUI

struct TagManagementView: View {
    @Binding var tags: [Tag]
    @Binding var selectedTag: Tag?
    @Environment(\.presentationMode) var presentationMode

    var body: some View {
        NavigationView {
            MovableTagListView(tags: $tags, selectedTag: $selectedTag)
                .navigationTitle("Manage Tags")
                .navigationBarTitleDisplayMode(.inline)
        }
    }

    func updateTag(_ tag: Tag) {
        if let index = tags.firstIndex(where: { $0.id == tag.id }) {
            tags[index] = tag
            if let encoded = try? JSONEncoder().encode(tags) {
                UserDefaults.standard.set(encoded, forKey: "savedTags")
                NotificationCenter.default.post(name: Notification.Name("TagsUpdated"), object: nil)
            }
        }
    }
}

struct MovableTagListView: View {
    @Binding var tags: [Tag]
    @Binding var selectedTag: Tag?
    @State private var draggedItem: Tag?
    @State private var tagToEdit: Tag?
    @State private var showingDeleteAlert = false
    @State private var tagToDelete: Tag?

    var body: some View {
        Group {
            if tags.isEmpty {
                VStack(spacing: 10) {
                    Image(systemName: "tag.circle.fill")
                        .font(.system(size: 60))
                        .foregroundColor(.gray)
                        .padding(.bottom, 8)

                    Text("No Tags Yet")
                        .font(.system(size: 20, weight: .bold, design: .rounded))
                        .foregroundColor(.primary)

                    Text("Create tags to organize your focus sessions")
                        .font(.system(size: 16, design: .rounded))
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                }
                .padding()
                .frame(maxHeight: .infinity)
            } else {
                VStack(spacing: 8) {
                    ForEach(tags.sorted(by: { $0.order < $1.order })) { tag in
                        HStack(spacing: 12) {
                            RoundedRectangle(cornerRadius: 3)
                                .fill(tag.color)
                                .frame(width: 5, height: 30)

                            HStack(spacing: 8) {
                                Text(tag.emoji)
                                    .font(.system(size: 20, weight: .medium))
                                Text(tag.name)
                                    .foregroundColor(.primary)
                                    .font(.system(size: 20, weight: .medium))
                                    .fontDesign(.rounded)
                            }

                            Spacer()

                            Button(action: {
                                tagToEdit = tag
                            }) {
                                Image(systemName: "pencil")
                                    .foregroundColor(tag.color)
                                    .font(.system(size: 15))
                                    .bold()
                                    .frame(width: 35, height: 35)
                                    .background(
                                        RoundedRectangle(cornerRadius: 8)
                                            .fill(tag.color.opacity(0.2)))
                            }

                            Button(action: {
                                tagToDelete = tag
                                showingDeleteAlert = true
                            }) {
                                Image(systemName: "trash")
                                    .foregroundColor(.red)
                                    .font(.system(size: 15))
                                    .bold()
                                    .frame(width: 35, height: 35)
                                    .background(
                                        RoundedRectangle(cornerRadius: 8)
                                            .fill(Color.red.opacity(0.2)))
                            }
                        }
                        .padding(.vertical, 12)
                        .padding(.horizontal, 16)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(tag.color.opacity(0.15))
                        )
                        .padding(.horizontal)
                        .onDrag {
                            self.draggedItem = tag
                            return NSItemProvider(object: tag.id.uuidString as NSString)
                        }
                        .onDrop(of: [.text], delegate: DropViewDelegate(item: tag, items: $tags, draggedItem: $draggedItem))
                    }

                    Spacer()
                }
                .padding(.top, 12)
            }
        }
        .sheet(item: $tagToEdit) { tag in
            NavigationView {
                EditTagView(tags: $tags, tagToEdit: tag, selectedTag: $selectedTag)
                    .navigationBarTitleDisplayMode(.inline)
                    .toolbar {
                        ToolbarItem(placement: .navigationBarTrailing) {
                            Button("Done") {
                                tagToEdit = nil
                            }
                        }
                    }
            }
            .presentationDetents([.medium])
            .presentationDragIndicator(.visible)
        }
        .alert("Delete Tag", isPresented: $showingDeleteAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Delete", role: .destructive) {
                if let tagToDelete = tagToDelete,
                   let index = tags.firstIndex(where: { $0.id == tagToDelete.id }) {
                    tags.remove(at: index)
                    if selectedTag?.id == tagToDelete.id {
                        selectedTag = nil
                    }
                    saveTags()
                }
            }
        } message: {
            Text("Are you sure you want to delete this tag? This action cannot be undone.")
        }
    }

    private func saveTags() {
        if let encoded = try? JSONEncoder().encode(tags) {
            UserDefaults.standard.set(encoded, forKey: "savedTags")
        }
    }
}

struct DropViewDelegate: DropDelegate {
    let item: Tag
    @Binding var items: [Tag]
    @Binding var draggedItem: Tag?

    func performDrop(info: DropInfo) -> Bool {
        return true
    }

    func dropEntered(info: DropInfo) {
        guard let draggedItem = self.draggedItem else { return }

        if draggedItem != item {
            let from = items.firstIndex(where: { $0.id == draggedItem.id })!
            let to = items.firstIndex(where: { $0.id == item.id })!

            withAnimation {
                let draggedOrder = items[from].order
                items[from].order = items[to].order
                items[to].order = draggedOrder

                if let encoded = try? JSONEncoder().encode(items) {
                    UserDefaults.standard.set(encoded, forKey: "savedTags")
                }
            }
        }
    }
} 