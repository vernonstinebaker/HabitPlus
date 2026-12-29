import SwiftData
import SwiftUI

struct ExportView: View {
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \Habit.name) private var habits: [Habit]

    @State private var showingShareSheet = false
    @State private var exportURL: URL?
    @State private var showingError = false
    @State private var errorMessage = ""

    private let appVersion = AppVersion.current()

    var body: some View {
        NavigationStack {
            Form {
                Section("Export Options") {
                    Button {
                        exportHabits(format: .json)
                    } label: {
                        Label("Export as JSON", systemImage: "doc.text")
                    }

                    Button {
                        exportHabits(format: .csv)
                    } label: {
                        Label("Export as CSV", systemImage: "tablecells")
                    }
                }
                .glassRow()

                Section("About Export") {
                    Text(
                        "JSON export includes all habit metadata and completion history (with notes). " +
                            "CSV export includes habit summaries only."
                    )
                    .font(.caption)
                    .foregroundStyle(.secondary)

                    StatRow(title: "Version", value: appVersion.displayString)
                }
                .glassRow()

                Section("Statistics") {
                    StatRow(title: "Total Habits", value: "\(habits.count)")
                    StatRow(title: "Active Habits", value: "\(habits.count(where: { !$0.isArchived }))")
                    StatRow(title: "Archived Habits", value: "\(habits.count(where: \.isArchived))")
                    StatRow(title: "Total Completions", value: "\(habits.reduce(0) { $0 + $1.completion.count })")
                }
                .glassRow()
            }
            .appFormBackground()
            .navigationTitle("Export Data")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
            .sheet(isPresented: $showingShareSheet) {
                if let url = exportURL {
                    ShareSheet(items: [url])
                }
            }
            .alert("Export Error", isPresented: $showingError) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(errorMessage)
            }
        }
    }

    private func exportHabits(format: ExportManager.ExportFormat) {
        do {
            exportURL = try ExportManager.shared.exportHabits(habits, format: format, appVersion: appVersion)
            showingShareSheet = true
        } catch {
            errorMessage = error.localizedDescription
            showingError = true
        }
    }
}

struct StatRow: View {
    let title: String
    let value: String

    var body: some View {
        HStack {
            Text(title)
            Spacer()
            Text(value)
                .foregroundStyle(.secondary)
                .fontWeight(.semibold)
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
    }
}

struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]

    func makeUIViewController(context _: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }

    func updateUIViewController(_: UIActivityViewController, context _: Context) {}
}

#Preview {
    ExportView()
        .modelContainer(for: [Habit.self, HabitEntry.self], inMemory: true)
}
