import SwiftUI
import Combine

struct AddTaskView: View {
    @ObservedObject var viewModel: TodoViewModel
    @Environment(\.dismiss) var dismiss
    @State private var title: String = ""
    @State private var description: String = ""
    @State private var selectedTime: Date = DateUtils.defaultExpirationTime
    @EnvironmentObject var themeManager: ThemeManager
    
    var body: some View {
        NavigationStack {
            Form {
                Section(header: Text("Task Details")) {
                    TextField("Task title", text: $title)
                        .font(.headline)
                    
                    TextField("Description (optional)", text: $description, axis: .vertical)
                        .lineLimit(3...5)
                }
                
                Section(header: Text("Expiration Time")) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("This task will expire at:")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                        
                        DatePicker(
                            "Expiration time",
                            selection: $selectedTime,
                            displayedComponents: .hourAndMinute
                        )
                        .datePickerStyle(.wheel)
                        
                        HStack {
                            Image(systemName: "clock")
                                .foregroundColor(.orange)
                            Text("Default: End of day (11:59 PM)")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                }
                
                Section(header: Text("Note")) {
                    Label(
                        "All tasks expire at the end of the day",
                        systemImage: "info.circle"
                    )
                    .font(.caption)
                    .foregroundColor(.blue)
                }
            }
            .navigationTitle("Add Task")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") {
                        let expirationDate = buildExpirationDate()
                        viewModel.addTask(
                            title: title,
                            description: description,
                            expirationTime: expirationDate
                        )
                        dismiss()
                    }
                    .disabled(title.trimmingCharacters(in: .whitespaces).isEmpty)
                    .foregroundColor(themeManager.currentTheme.color)
                }
            }
        }
    }
    
    private func buildExpirationDate() -> Date {
        let components = Calendar.current.dateComponents([.hour, .minute], from: selectedTime)
        var calendar = Calendar.current
        var dateComponents = calendar.dateComponents([.year, .month, .day], from: Date())
        dateComponents.hour = components.hour
        dateComponents.minute = components.minute
        dateComponents.second = 0
        return calendar.date(from: dateComponents) ?? DateUtils.defaultExpirationTime
    }
}

#Preview {
    AddTaskView(viewModel: TodoViewModel())
        .environmentObject(ThemeManager.shared)
}

