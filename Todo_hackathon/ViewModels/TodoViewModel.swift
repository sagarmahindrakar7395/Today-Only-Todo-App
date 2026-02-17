import SwiftUI
import CoreData
import Combine

@MainActor
class TodoViewModel: ObservableObject {
    @Published var tasks: [TodoTask] = []
    @Published var isShowingAddTask = false
    @Published var selectedTheme: ThemeColor = .blue
    
    var managedObjectContext: NSManagedObjectContext?
    
    private var lastDayCheck: Date?
    
    init(context: NSManagedObjectContext? = nil) {
        self.managedObjectContext = context
        // Async startup work is triggered from the app or ContentView onAppear.
        // Avoid launching a Task from init to prevent compiler inference issues.
    }
    
    // MARK: - Task Management
    
    /// Load all tasks for today
    func loadTasks() {
        guard let context = managedObjectContext else {
            print("Managed object context not available")
            return
        }

        let request: NSFetchRequest<TodoTask> = TodoTask.fetchRequest()
        let start = DateUtils.startOfToday
        let end = DateUtils.endOfToday
        
        print("DEBUG: loadTasks() called")
        print("DEBUG: Start of today: \(start)")
        print("DEBUG: End of today: \(end)")
        
        // Refresh the context to see latest changes
        context.refreshAllObjects()
        
        request.predicate = NSPredicate(format: "createdDate >= %@ AND createdDate <= %@", start as NSDate, end as NSDate)
        request.sortDescriptors = [
            NSSortDescriptor(key: "isCompleted", ascending: true),
            NSSortDescriptor(key: "createdDate", ascending: false)
        ]

        do {
            let fetched = try context.fetch(request)
            print("DEBUG: Fetched \(fetched.count) tasks from database")
            
            for (index, task) in fetched.enumerated() {
                print("DEBUG: Task \(index): \(task.wrappedTitle) - Created: \(task.wrappedCreatedDate) - Expired: \(task.hasExpired)")
            }
            
            let filtered = fetched.filter { !$0.hasExpired }
            print("DEBUG: After filtering expired: \(filtered.count) tasks")
            
            DispatchQueue.main.async {
                self.tasks = filtered
                print("DEBUG: tasks array updated with \(self.tasks.count) items")
            }
        } catch {
            print("Failed to fetch tasks: \(error.localizedDescription)")
        }
    }
    
    /// Add a new task
    func addTask(title: String, description: String = "", expirationTime: Date? = nil) {
        guard !title.trimmingCharacters(in: .whitespaces).isEmpty else { return }
        guard let context = managedObjectContext else {
            print("ERROR: managedObjectContext is nil in addTask")
            return
        }

        print("DEBUG: addTask() called with title: \(title)")
        
        let newTask = TodoTask(context: context,
                       title: title.trimmingCharacters(in: .whitespaces),
                       description: description.trimmingCharacters(in: .whitespaces),
                       createdDate: Date(),
                       expirationTime: expirationTime ?? DateUtils.defaultExpirationTime)

        print("DEBUG: New task created - Title: \(newTask.wrappedTitle), CreatedDate: \(newTask.wrappedCreatedDate)")
        
        do {
            try context.save()
            print("DEBUG: Context saved successfully")
            print("Task saved successfully: \(newTask.title ?? "Unknown")")
            
            // Refresh tasks immediately
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                print("DEBUG: Calling loadTasks after save")
                self.loadTasks()
            }
            HapticManager.shared.success()
        } catch {
            print("Failed to save task: \(error.localizedDescription)")
        }
    }
    
    /// Toggle task completion
    func toggleTaskCompletion(_ task: TodoTask) {
        guard let context = managedObjectContext else { return }

        task.isCompleted.toggle()
        task.completedDate = task.isCompleted ? Date() : nil

        do {
            try context.save()
            HapticManager.shared.success()
            loadTasks()
        } catch {
            print("Failed to update task: \(error.localizedDescription)")
        }
    }
    
    /// Delete a task
    func deleteTask(_ task: TodoTask) {
        guard let context = managedObjectContext else { return }

        context.delete(task)
        saveChanges()
        HapticManager.shared.lightTap()
    }
    
    /// Update a task
    func updateTask(_ task: TodoTask, title: String, description: String, expirationTime: Date?) {
        guard !title.trimmingCharacters(in: .whitespaces).isEmpty else { return }
        guard let _ = managedObjectContext else { return }

        task.title = title.trimmingCharacters(in: .whitespaces)
        task.taskDescription = description.trimmingCharacters(in: .whitespaces)
        if let expirationTime = expirationTime {
            task.expirationTime = expirationTime
        }

        saveChanges()
    }
    
    // MARK: - Day Management
    
    /// Check if a new day has started and reset if necessary
    func checkForNewDay() async {
        let today = DateUtils.startOfToday
        
        if let lastCheck = lastDayCheck {
            let lastCheckDay = Calendar.current.startOfDay(for: lastCheck)
            if lastCheckDay < today {
                await resetForNewDay()
            }
        } else {
            // First launch, record today
            lastDayCheck = Date()
        }
        
        lastDayCheck = Date()
    }
    
    /// Reset tasks for a new day
    private func resetForNewDay() async {
        guard let context = managedObjectContext else { return }

        let request: NSFetchRequest<TodoTask> = TodoTask.fetchRequest()

        do {
            let allTasks = try context.fetch(request)
            let expiredTasks = allTasks.filter { !$0.isForToday || $0.hasExpired }
            for task in expiredTasks {
                context.delete(task)
            }
            try context.save()
            NotificationManager.shared.cancelAllNotifications()
            loadTasks()
            print("Day reset: \(expiredTasks.count) tasks removed")
        } catch {
            print("Failed to reset day: \(error.localizedDescription)")
        }
    }
    
    /// Get count of completed tasks
    var completedCount: Int {
        tasks.filter { $0.isCompleted }.count
    }
    
    /// Get count of remaining tasks
    var remainingCount: Int {
        tasks.filter { !$0.isCompleted }.count
    }
    
    /// Check if all tasks are completed
    var allTasksCompleted: Bool {
        !tasks.isEmpty && remainingCount == 0
    }
    
    /// Get incomplete tasks
    var incompleteTasks: [TodoTask] {
        tasks.filter { !$0.isCompleted }
    }
    
    /// Get completed tasks
    var completedTasks: [TodoTask] {
        tasks.filter { $0.isCompleted }
    }
    
    // MARK: - Private Helpers
    
    private func saveChanges() {
        guard let context = managedObjectContext else { return }

        do {
            try context.save()
            loadTasks()
        } catch {
            print("Failed to save changes: \(error.localizedDescription)")
        }
    }
    
    private func requestNotificationPermission() async {
        NotificationManager.shared.requestAuthorization()
    }
}

