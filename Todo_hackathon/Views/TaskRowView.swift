import SwiftUI
import CoreData

struct TaskRowView: View {
    let task: TodoTask
    let onToggle: () -> Void
    let onDelete: () -> Void
    @EnvironmentObject var themeManager: ThemeManager
    @State private var isExpanded = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 12) {
                // Checkbox
                Button(action: onToggle) {
                    Image(systemName: task.isCompleted ? "checkmark.circle.fill" : "circle")
                        .font(.system(size: 22))
                        .foregroundColor(task.isCompleted ? themeManager.currentTheme.color : .gray)
                        .id(task.isCompleted)
                        .animation(.easeInOut(duration: 0.18), value: task.isCompleted)
                }
                
                // Task content
                VStack(alignment: .leading, spacing: 4) {
                    Text(task.wrappedTitle)
                        .font(.headline)
                        .strikethrough(task.isCompleted, color: .gray)
                        .foregroundColor(task.isCompleted ? .gray : .primary)
                    
                    if !task.wrappedDescription.isEmpty && isExpanded {
                        Text(task.wrappedDescription)
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .lineLimit(nil)
                    }
                    
                    HStack(spacing: 12) {
                        Label(
                            DateUtils.formatTime(task.effectiveExpirationTime),
                            systemImage: "clock"
                        )
                        .font(.caption)
                        .foregroundColor(.orange)
                        
                        if task.isCompleted, let completedDate = task.completedDate {
                            Label(
                                "Completed",
                                systemImage: "checkmark"
                            )
                            .font(.caption)
                            .foregroundColor(.green)
                        }
                    }
                }
                
                Spacer()
                
                // Remaining time indicator
                if !task.isCompleted {
                    VStack(alignment: .trailing, spacing: 4) {
                        Text(DateUtils.timeRemaining(until: task.effectiveExpirationTime))
                            .font(.caption2)
                            .foregroundColor(.orange)
                        
                        Button(action: onDelete) {
                            Image(systemName: "trash")
                                .font(.caption)
                                .foregroundColor(.red)
                        }
                    }
                } else {
                    Button(action: onDelete) {
                        Image(systemName: "trash")
                            .font(.caption)
                            .foregroundColor(.red)
                    }
                }
            }
        }
        .contentShape(Rectangle())
        .onTapGesture {
            withAnimation(.easeInOut(duration: 0.2)) {
                isExpanded.toggle()
            }
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(.systemBackground))
                .shadow(color: Color.black.opacity(0.05), radius: 2, x: 0, y: 1)
        )
    }
}

    #Preview {
        TaskRowViewPreview.build()
    }

    struct TaskRowViewPreview {
        static func makeInMemoryContext() -> NSManagedObjectContext {
            let model = NSManagedObjectModel()
            let entity = NSEntityDescription()
            entity.name = "TodoTask"
            entity.managedObjectClassName = "TodoTask"

            var properties: [NSAttributeDescription] = []
            func attr(_ name: String, type: NSAttributeType) -> NSAttributeDescription {
                let a = NSAttributeDescription()
                a.name = name
                a.attributeType = type
                a.isOptional = true
                return a
            }

            properties.append(attr("id", type: .stringAttributeType))
            properties.append(attr("title", type: .stringAttributeType))
            properties.append(attr("taskDescription", type: .stringAttributeType))
            properties.append(attr("isCompleted", type: .booleanAttributeType))
            properties.append(attr("createdDate", type: .dateAttributeType))
            properties.append(attr("expirationTime", type: .dateAttributeType))
            properties.append(attr("completedDate", type: .dateAttributeType))

            entity.properties = properties
            model.entities = [entity]

            let container = NSPersistentContainer(name: "Preview", managedObjectModel: model)
            let desc = NSPersistentStoreDescription()
            desc.type = NSInMemoryStoreType
            container.persistentStoreDescriptions = [desc]
            container.loadPersistentStores(completionHandler: { _, _ in })
            return container.viewContext
        }

        static func build() -> some View {
            let ctx = makeInMemoryContext()
            let task = TodoTask(context: ctx, title: "Sample Task", description: "This is a sample task with description")
            return TaskRowView(task: task, onToggle: {}, onDelete: {}).environmentObject(ThemeManager.shared).padding()
        }
    }
