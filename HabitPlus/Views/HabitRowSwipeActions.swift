import SwiftUI

struct HabitRowSwipeActionsModifier: ViewModifier {
    let habit: Habit
    let sanitizedName: String
    let onEdit: () -> Void
    let onArchive: () -> Void
    let onUnarchive: () -> Void
    let onDelete: () -> Void

    func body(content: Content) -> some View {
        content.swipeActions(edge: .trailing, allowsFullSwipe: false) {
            if habit.isArchived {
                Button(action: onUnarchive) {
                    Label("Unarchive", systemImage: "arrow.up.bin")
                }
                .tint(.green)
                .accessibilityIdentifier("unarchive_button_\(sanitizedName)")

                Button(role: .destructive, action: onDelete) {
                    Label("Delete", systemImage: "trash")
                }
                .accessibilityIdentifier("delete_button_\(sanitizedName)")
            } else {
                Button(action: onArchive) {
                    Label("Archive", systemImage: "archivebox")
                }
                .tint(.gray)
                .accessibilityIdentifier("archive_button_\(sanitizedName)")

                Button(role: .destructive, action: onDelete) {
                    Label("Delete", systemImage: "trash")
                }
                .accessibilityIdentifier("delete_button_\(sanitizedName)")

                Button(action: onEdit) {
                    Label("Edit", systemImage: "pencil")
                }
                .tint(.blue)
                .accessibilityIdentifier("edit_button_\(sanitizedName)")
            }
        }
    }
}
