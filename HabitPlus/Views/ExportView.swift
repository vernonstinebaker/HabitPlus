import SwiftUI
import SwiftData
import UniformTypeIdentifiers

struct ExportView: View {
    @Query(sort: \Habit.name) var habits: [Habit]
    @State private var showingShareSheet = false
    @State private var exportURL: URL?
    @State private var showingError = false
    @State private var errorMessage = ""
    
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
                .listRowBackground(Color.white.opacity(0.45))
                
                Section("About Export") {
                    Text("JSON export includes all habit data including completion history. CSV export includes habit summaries only.")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .listRowBackground(Color.white.opacity(0.45))
                
                Section("Statistics") {
                    StatRow(title: "Total Habits", value: "\(habits.count)")
                    StatRow(title: "Active Habits", value: "\(habits.filter { !$0.isArchived }.count)")
                    StatRow(title: "Archived Habits", value: "\(habits.filter { $0.isArchived }.count)")
                    StatRow(title: "Total Completions", value: "\(habits.flatMap { $0.completion }.count)")
                }
                .listRowBackground(Color.white.opacity(0.45))
            }
            .appFormBackground()
            .navigationTitle("Export Data")
            .navigationBarTitleDisplayMode(.inline)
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
            let url = try ExportManager.shared.exportHabits(habits, format: format)
            exportURL = url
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
                .foregroundColor(.secondary)
                .fontWeight(.semibold)
        }
    }
}

struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]
    
    func makeUIViewController(context: Context) -> UIActivityViewController {
        let controller = UIActivityViewController(activityItems: items, applicationActivities: nil)
        return controller
    }
    
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

#Preview {
    ExportView()
        .modelContainer(for: Habit.self, inMemory: true)
}
