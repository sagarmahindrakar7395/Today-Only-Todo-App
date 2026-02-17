import SwiftUI
import CoreData

struct ContentView: View {
    @StateObject private var viewModel: TodoViewModel
    @EnvironmentObject var themeManager: ThemeManager
    @State private var showThemeSettings = false
    @Environment(\.managedObjectContext) private var managedObjectContext
    
    init(context: NSManagedObjectContext? = nil) {
        let vm = TodoViewModel(context: context)
        _viewModel = StateObject(wrappedValue: vm)
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Background
                LinearGradient(
                    gradient: Gradient(colors: [
                        themeManager.currentTheme.color.opacity(0.1),
                        themeManager.getSecondaryColor()
                    ]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // Header
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Today")
                                    .font(.title2)
                                    .fontWeight(.bold)
                                
                                Text(Date().formatted(date: .abbreviated, time: .omitted))
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                            
                            Spacer()
                            
                            Button(action: { showThemeSettings = true }) {
                                Image(systemName: "paintpalette.fill")
                                    .font(.title3)
                                    .foregroundColor(themeManager.currentTheme.color)
                                    .padding(12)
                                    .background(Color(.systemBackground))
                                    .clipShape(Circle())
                            }
                        }
                        
                        // Stats
                        HStack(spacing: 16) {
                            StatCard(
                                label: "Completed",
                                value: "\(viewModel.completedCount)",
                                color: .green
                            )
                            
                            StatCard(
                                label: "Remaining",
                                value: "\(viewModel.remainingCount)",
                                color: themeManager.currentTheme.color
                            )
                            
                            Spacer()
                        }
                    }
                    .padding(16)
                    .background(Color(.systemBackground))
                    
                    Divider()
                    
                    // Content
                    if viewModel.tasks.isEmpty {
                        emptyStateView
                    } else {
                        ScrollView {
                            VStack(spacing: 12) {
                                // Incomplete tasks
                                if !viewModel.incompleteTasks.isEmpty {
                                    VStack(alignment: .leading, spacing: 8) {
                                        Text("Tasks")
                                            .font(.headline)
                                            .padding(.horizontal, 16)
                                        
                                        VStack(spacing: 8) {
                                            ForEach(viewModel.incompleteTasks) { task in
                                                TaskRowView(
                                                    task: task,
                                                    onToggle: {
                                                        withAnimation(.easeInOut) {
                                                            viewModel.toggleTaskCompletion(task)
                                                        }
                                                    },
                                                    onDelete: {
                                                        viewModel.deleteTask(task)
                                                    }
                                                )
                                            }
                                        }
                                        .padding(.horizontal, 16)
                                    }
                                }
                                
                                // Completed tasks (if any)
                                if !viewModel.completedTasks.isEmpty {
                                    VStack(alignment: .leading, spacing: 8) {
                                        Text("Completed")
                                            .font(.headline)
                                            .padding(.horizontal, 16)
                                            .foregroundColor(.secondary)
                                        
                                        VStack(spacing: 8) {
                                            ForEach(viewModel.completedTasks) { task in
                                                TaskRowView(
                                                    task: task,
                                                    onToggle: {
                                                        withAnimation(.easeInOut) {
                                                            viewModel.toggleTaskCompletion(task)
                                                        }
                                                    },
                                                    onDelete: {
                                                        viewModel.deleteTask(task)
                                                    }
                                                )
                                                .opacity(0.7)
                                            }
                                        }
                                        .padding(.horizontal, 16)
                                    }
                                }
                                
                                // Celebration when all done
                                if viewModel.allTasksCompleted && !viewModel.tasks.isEmpty {
                                    VStack(spacing: 12) {
                                        Text("🎉")
                                            .font(.system(size: 48))
                                        
                                        Text("All tasks completed!")
                                            .font(.headline)
                                        
                                        Text("Enjoy your rest of the day")
                                            .font(.caption)
                                            .foregroundColor(.secondary)
                                    }
                                    .frame(maxWidth: .infinity)
                                    .padding(24)
                                }
                            }
                            .padding(.vertical, 16)
                        }
                    }
                    
                    Spacer()
                    
                    // Add task button
                    Button(action: { viewModel.isShowingAddTask = true }) {
                        HStack(spacing: 8) {
                            Image(systemName: "plus.circle.fill")
                                .font(.title3)
                            Text("Add Task")
                                .fontWeight(.semibold)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(14)
                        .background(themeManager.currentTheme.color)
                        .foregroundColor(.white)
                        .cornerRadius(12)
                        .shadow(color: themeManager.currentTheme.color.opacity(0.3), radius: 8, x: 0, y: 4)
                    }
                    .padding(16)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .sheet(isPresented: $viewModel.isShowingAddTask) {
                AddTaskView(viewModel: viewModel)
                    .environmentObject(themeManager)
            }
            .onDisappear {
                             // Refresh tasks when sheet is dismissed (iOS 16 compatible)
                             DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                                 viewModel.loadTasks()
                             }
                         }
            .sheet(isPresented: $showThemeSettings) {
                ThemeSettingsView()
                    .environmentObject(themeManager)
            }
            .onAppear {
                if viewModel.managedObjectContext == nil {
                    viewModel.managedObjectContext = managedObjectContext
                }
                viewModel.loadTasks()
                Task {
                    await viewModel.checkForNewDay()
                }
            }
        }
    }
    
    @ViewBuilder
    private var emptyStateView: some View {
        VStack(spacing: 20) {
            VStack(spacing: 12) {
                Image(systemName: "checkmark.circle")
                    .font(.system(size: 64))
                    .foregroundColor(themeManager.currentTheme.color.opacity(0.3))
                
                VStack(spacing: 4) {
                    Text("No tasks yet")
                        .font(.title3)
                        .fontWeight(.semibold)
                    
                    Text("You're all set for today! Create one to get started.")
                        .font(.body)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                }
            }
            .padding(24)
            
            Button(action: { viewModel.isShowingAddTask = true }) {
                HStack(spacing: 8) {
                    Image(systemName: "plus.circle.fill")
                        .font(.title3)
                    Text("Create Your First Task")
                        .fontWeight(.semibold)
                }
                .frame(maxWidth: .infinity)
                .padding(14)
                .background(themeManager.currentTheme.color)
                .foregroundColor(.white)
                .cornerRadius(12)
            }
            .padding(16)
            
            Spacer()
        }
        .frame(maxHeight: .infinity, alignment: .top)
        .padding(.top, 40)
    }
}

struct StatCard: View {
    let label: String
    let value: String
    let color: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label)
                .font(.caption)
                .foregroundColor(.secondary)
            
            Text(value)
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(color)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(color.opacity(0.1))
        .cornerRadius(8)
    }
}

//#Preview {
//    struct PreviewBuilder {
//        static func makeInMemoryContainer() -> NSPersistentContainer {
//            let model = NSManagedObjectModel()
//            let entity = NSEntityDescription()
//            entity.name = "Task"
//            entity.managedObjectClassName = "Task"
//
//            func attr(_ name: String, type: NSAttributeType, optional: Bool = true) -> NSAttributeDescription {
//                let a = NSAttributeDescription()
//                a.name = name
//                a.attributeType = type
//                a.isOptional = optional
//                return a
//            }
//
//            var properties: [NSPropertyDescription] = []
//            properties.append(attr("id", type: .stringAttributeType))
//            properties.append(attr("title", type: .stringAttributeType, optional: false))
//            properties.append(attr("taskDescription", type: .stringAttributeType))
//            properties.append(attr("isCompleted", type: .booleanAttributeType, optional: false))
//            properties.append(attr("createdDate", type: .dateAttributeType, optional: false))
//            properties.append(attr("expirationTime", type: .dateAttributeType))
//            properties.append(attr("completedDate", type: .dateAttributeType))
//
//            entity.properties = properties
//            model.entities = [entity]
//
//            let container = NSPersistentContainer(name: "Preview", managedObjectModel: model)
//            let desc = NSPersistentStoreDescription()
//            desc.type = NSInMemoryStoreType
//            container.persistentStoreDescriptions = [desc]
//            container.loadPersistentStores(completionHandler: { _, _ in })
//            return container
//        }
//
//        static func build() -> some View {
//            let container = makeInMemoryContainer()
//            let ctx = container.viewContext
//
//            // Sample tasks
//            let _ = TodoTask(context: ctx, title: "Buy groceries", description: "Milk, eggs, bread")
//            let t2 = TodoTask(context: ctx, title: "Walk dog", description: "Evening walk")
//            t2.isCompleted = true
//            try? ctx.save()
//
//            return ContentView(context: ctx)
//                .environmentObject(ThemeManager.shared)
//        }
//    }
//
//    PreviewBuilder.build()
//}
