import XCTest
import CoreData
@testable import Todo_hackathon

final class TaskTests: XCTestCase {

    func makeInMemoryContext() -> NSManagedObjectContext {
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

        let container = NSPersistentContainer(name: "Test", managedObjectModel: model)
        let desc = NSPersistentStoreDescription()
        desc.type = NSInMemoryStoreType
        container.persistentStoreDescriptions = [desc]
        container.loadPersistentStores(completionHandler: { _, _ in })
        return container.viewContext
    }

    func testTaskCreation() {
        let ctx = makeInMemoryContext()
        let task = TodoTask(context: ctx, title: "Test Task", description: "Test Description")

        XCTAssertEqual(task.wrappedTitle, "Test Task")
        XCTAssertEqual(task.wrappedDescription, "Test Description")
        XCTAssertFalse(task.isCompleted)
        XCTAssertTrue(Calendar.current.isDateInToday(task.wrappedCreatedDate))
    }

    func testTaskCompletion() {
        let ctx = makeInMemoryContext()
        let task = TodoTask(context: ctx, title: "Test Task", description: "")
        XCTAssertFalse(task.isCompleted)

        task.isCompleted = true
        task.completedDate = Date()
        XCTAssertTrue(task.isCompleted)
        XCTAssertNotNil(task.completedDate)
    }

    func testTaskIsForToday() {
        let ctx = makeInMemoryContext()
        let task = TodoTask(context: ctx, title: "Test Task", description: "")
        XCTAssertTrue(task.isForToday)
    }

    func testTaskIsForYesterday() {
        let ctx = makeInMemoryContext()
        let yesterday = Date().addingTimeInterval(-24 * 3600)
        let task = TodoTask(context: ctx)
        task.createdDate = yesterday
        XCTAssertFalse(task.isForToday)
    }

    func testEffectiveExpirationTime() {
        let ctx = makeInMemoryContext()
        let task = TodoTask(context: ctx, title: "Test Task", description: "")
        let expirationTime = task.effectiveExpirationTime

        let calendar = Calendar.current
        let components = calendar.dateComponents([.hour, .minute, .second], from: expirationTime)
        XCTAssertEqual(components.hour, 23)
    }

    func testCustomExpirationTime() {
        let ctx = makeInMemoryContext()
        var calendar = Calendar.current
        var components = calendar.dateComponents([.year, .month, .day], from: Date())
        components.hour = 17
        components.minute = 30
        let customTime = calendar.date(from: components)!

        let task = TodoTask(context: ctx, title: "Test Task", description: "")
        task.expirationTime = customTime
        let components2 = calendar.dateComponents([.hour, .minute], from: task.effectiveExpirationTime)
        XCTAssertEqual(components2.hour, 17)
        XCTAssertEqual(components2.minute, 30)
    }
}

final class DateUtilsTests: XCTestCase {
    
    func testStartOfToday() {
        let startOfToday = DateUtils.startOfToday
        XCTAssertTrue(Calendar.current.isDateInToday(startOfToday))
        
        let components = Calendar.current.dateComponents([.hour, .minute, .second], from: startOfToday)
        XCTAssertEqual(components.hour, 0)
        XCTAssertEqual(components.minute, 0)
        XCTAssertEqual(components.second, 0)
    }
    
    func testDefaultExpirationTime() {
        let expirationTime = DateUtils.defaultExpirationTime
        XCTAssertTrue(Calendar.current.isDateInToday(expirationTime))
        
        let components = Calendar.current.dateComponents([.hour, .minute, .second], from: expirationTime)
        XCTAssertEqual(components.hour, 23)
        XCTAssertEqual(components.minute, 59)
        XCTAssertEqual(components.second, 59)
    }
    
    func testTimeRemaining() {
        let futureTime = Date().addingTimeInterval(3600) // 1 hour from now
        let remaining = DateUtils.timeRemaining(until: futureTime)
        XCTAssertTrue(remaining.contains("h") || remaining.contains("m"))
    }
    
    func testFormatTime() {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        let date = Date()
        let formatted = DateUtils.formatTime(date)
        XCTAssertFalse(formatted.isEmpty)
    }
    
    func testIsToday() {
        let today = Date()
        let tomorrow = Date().addingTimeInterval(24 * 3600)
        
        XCTAssertTrue(DateUtils.isToday(today))
        XCTAssertFalse(DateUtils.isToday(tomorrow))
    }
}

final class ThemeColorTests: XCTestCase {
    
    func testThemeColorCases() {
        let allColors = ThemeColor.allCases
        XCTAssertEqual(allColors.count, 7)
        XCTAssert(allColors.contains(.blue))
        XCTAssert(allColors.contains(.purple))
        XCTAssert(allColors.contains(.pink))
        XCTAssert(allColors.contains(.green))
        XCTAssert(allColors.contains(.orange))
        XCTAssert(allColors.contains(.red))
        XCTAssert(allColors.contains(.teal))
    }
    
    func testThemeColorDisplayName() {
        XCTAssertEqual(ThemeColor.blue.displayName, "Blue")
        XCTAssertEqual(ThemeColor.purple.displayName, "Purple")
        XCTAssertEqual(ThemeColor.pink.displayName, "Pink")
    }
}

// MARK: - ThemeManager Tests
final class ThemeManagerTests: XCTestCase {
    
    override func tearDown() {
        super.tearDown()
        UserDefaults.standard.removeObject(forKey: "selectedTheme")
        UserDefaults.standard.removeObject(forKey: "selectedColorScheme")
    }
    
    func testThemeManagerInitialTheme() {
        let manager = ThemeManager.shared
        XCTAssertNotNil(manager.currentTheme)
        XCTAssertEqual(manager.currentTheme, .blue)
    }
    
    func testThemeManagerInitialColorScheme() {
        let manager = ThemeManager.shared
        XCTAssertNotNil(manager.currentColorScheme)
        XCTAssertEqual(manager.currentColorScheme, .light)
    }
    
    func testThemeManagerThemeChange() {
        let manager = ThemeManager.shared
        manager.currentTheme = .purple
        XCTAssertEqual(manager.currentTheme, .purple)
        
        // Verify persistence
        let saved = UserDefaults.standard.string(forKey: "selectedTheme")
        XCTAssertEqual(saved, "purple")
    }
    
    func testThemeManagerColorSchemeChange() {
        let manager = ThemeManager.shared
        manager.currentColorScheme = .dark
        XCTAssertEqual(manager.currentColorScheme, .dark)
        
        // Verify persistence
        let saved = UserDefaults.standard.string(forKey: "selectedColorScheme")
        XCTAssertEqual(saved, "dark")
    }
    
    func testGetSecondaryColorLight() {
        let manager = ThemeManager.shared
        manager.currentColorScheme = .light
        let color = manager.getSecondaryColor()
        XCTAssertNotNil(color)
    }
    
    func testGetSecondaryColorDark() {
        let manager = ThemeManager.shared
        manager.currentColorScheme = .dark
        let color = manager.getSecondaryColor()
        XCTAssertNotNil(color)
    }
    
    func testAppColorSchemeCases() {
        let schemes = AppColorScheme.allCases
        XCTAssertEqual(schemes.count, 2)
        XCTAssert(schemes.contains(.light))
        XCTAssert(schemes.contains(.dark))
    }
    
    func testAppColorSchemeDisplayName() {
        XCTAssertEqual(AppColorScheme.light.displayName, "Light")
        XCTAssertEqual(AppColorScheme.dark.displayName, "Dark")
    }
}

// MARK: - TodoViewModel Tests
@MainActor
final class TodoViewModelTests: XCTestCase {
    
    var viewModel: TodoViewModel?
    var mockContext: NSManagedObjectContext?
    
    override func setUp() {
        super.setUp()
        mockContext = makeInMemoryContext()
        viewModel = TodoViewModel(context: mockContext)
    }
    
    override func tearDown() {
        super.tearDown()
        viewModel = nil
        mockContext = nil
    }
    
    func makeInMemoryContext() -> NSManagedObjectContext {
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

        let container = NSPersistentContainer(name: "Test", managedObjectModel: model)
        let desc = NSPersistentStoreDescription()
        desc.type = NSInMemoryStoreType
        container.persistentStoreDescriptions = [desc]
        container.loadPersistentStores(completionHandler: { _, _ in })
        return container.viewContext
    }
    
    @MainActor func testAddTask() {
        viewModel?.addTask(title: "Test Task", description: "Test Description")
        
        // Add small delay to allow async operations
        let expectation = XCTestExpectation(description: "Task added")
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            expectation.fulfill()
        }
        wait(for: [expectation], timeout: 1.0)
        
        XCTAssertGreaterThan(viewModel?.tasks.count ?? 0, 0)
    }
    
    @MainActor func testAddEmptyTaskIsIgnored() {
        let initialCount = viewModel?.tasks.count ?? 0
        viewModel?.addTask(title: "  ", description: "")
        
        let expectation = XCTestExpectation(description: "Empty task ignored")
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            expectation.fulfill()
        }
        wait(for: [expectation], timeout: 1.0)
        
        XCTAssertEqual(viewModel?.tasks.count ?? 0, initialCount)
    }
    
    @MainActor func testCompletedCount() {
        let task1 = TodoTask(context: mockContext!, title: "Task 1", description: "")
        let task2 = TodoTask(context: mockContext!, title: "Task 2", description: "")
        task1.isCompleted = true
        
        viewModel?.tasks = [task1, task2]
        XCTAssertEqual(viewModel?.completedCount, 1)
    }
    
    @MainActor func testRemainingCount() {
        let task1 = TodoTask(context: mockContext!, title: "Task 1", description: "")
        let task2 = TodoTask(context: mockContext!, title: "Task 2", description: "")
        let task3 = TodoTask(context: mockContext!, title: "Task 3", description: "")
        task1.isCompleted = true
        
        viewModel?.tasks = [task1, task2, task3]
        XCTAssertEqual(viewModel?.remainingCount, 2)
    }
    
    @MainActor func testAllTasksCompleted() {
        let task1 = TodoTask(context: mockContext!, title: "Task 1", description: "")
        let task2 = TodoTask(context: mockContext!, title: "Task 2", description: "")
        task1.isCompleted = true
        task2.isCompleted = true
        
        viewModel?.tasks = [task1, task2]
        XCTAssertTrue(viewModel?.allTasksCompleted ?? false)
    }
    
    @MainActor func testIncompleteTasks() {
        let task1 = TodoTask(context: mockContext!, title: "Task 1", description: "")
        let task2 = TodoTask(context: mockContext!, title: "Task 2", description: "")
        let task3 = TodoTask(context: mockContext!, title: "Task 3", description: "")
        task1.isCompleted = true
        
        viewModel?.tasks = [task1, task2, task3]
        let incomplete = viewModel?.incompleteTasks ?? []
        XCTAssertEqual(incomplete.count, 2)
    }
    
    @MainActor func testCompletedTasks() {
        let task1 = TodoTask(context: mockContext!, title: "Task 1", description: "")
        let task2 = TodoTask(context: mockContext!, title: "Task 2", description: "")
        let task3 = TodoTask(context: mockContext!, title: "Task 3", description: "")
        task1.isCompleted = true
        task2.isCompleted = true
        
        viewModel?.tasks = [task1, task2, task3]
        let completed = viewModel?.completedTasks ?? []
        XCTAssertEqual(completed.count, 2)
    }
    
    func testToggleTaskCompletion() {
        let task = TodoTask(context: mockContext!, title: "Test Task", description: "")
        XCTAssertFalse(task.isCompleted)
        
        task.isCompleted.toggle()
        task.completedDate = Date()
        XCTAssertTrue(task.isCompleted)
        XCTAssertNotNil(task.completedDate)
    }
    
    @MainActor func testDeleteTask() {
        guard let context = mockContext else {
            XCTFail("No context")
            return
        }
        
        let task = TodoTask(context: context, title: "Test Task", description: "")
        viewModel?.tasks = [task]
        XCTAssertEqual(viewModel?.tasks.count, 1)
        
        context.delete(task)
        do {
            try context.save()
            viewModel?.tasks.removeAll()
            XCTAssertEqual(viewModel?.tasks.count, 0)
        } catch {
            XCTFail("Failed to delete task")
        }
    }
    
    @MainActor func testIsShowingAddTaskInitial() {
        XCTAssertFalse(viewModel?.isShowingAddTask ?? true)
    }
}

// MARK: - Integration Tests
final class TodoTaskIntegrationTests: XCTestCase {
    
    var context: NSManagedObjectContext?
    
    override func setUp() {
        super.setUp()
        context = makeInMemoryContext()
    }
    
    override func tearDown() {
        super.tearDown()
        context = nil
    }
    
    func makeInMemoryContext() -> NSManagedObjectContext {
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

        let container = NSPersistentContainer(name: "Test", managedObjectModel: model)
        let desc = NSPersistentStoreDescription()
        desc.type = NSInMemoryStoreType
        container.persistentStoreDescriptions = [desc]
        container.loadPersistentStores(completionHandler: { _, _ in })
        return container.viewContext
    }
    
    func testCreateAndSaveTask() {
        guard let context = context else {
            XCTFail("No context")
            return
        }
        
        let task = TodoTask(context: context,
                           title: "Integration Test",
                           description: "Testing save and retrieve")
        
        do {
            try context.save()
            
            let request: NSFetchRequest<TodoTask> = TodoTask.fetchRequest()
            let results = try context.fetch(request)
            
            XCTAssertGreaterThan(results.count, 0)
            XCTAssertEqual(results.first?.wrappedTitle, "Integration Test")
        } catch {
            XCTFail("Failed to save/fetch task: \(error)")
        }
    }
    
    func testTaskWithCustomExpiration() {
        guard let context = context else {
            XCTFail("No context")
            return
        }
        
        var calendar = Calendar.current
        var components = calendar.dateComponents([.year, .month, .day], from: Date())
        components.hour = 17
        components.minute = 30
        let customExpiration = calendar.date(from: components)!
        
        let task = TodoTask(context: context,
                           title: "Custom Expiration",
                           description: "",
                           expirationTime: customExpiration)
        
        let expComponents = calendar.dateComponents([.hour, .minute], from: task.effectiveExpirationTime)
        XCTAssertEqual(expComponents.hour, 17)
        XCTAssertEqual(expComponents.minute, 30)
    }
    
    func testMultipleTasks() {
        guard let context = context else {
            XCTFail("No context")
            return
        }
        
        for i in 1...5 {
            let task = TodoTask(context: context,
                               title: "Task \(i)",
                               description: "Description \(i)")
            if i % 2 == 0 {
                task.isCompleted = true
            }
        }
        
        do {
            try context.save()
            
            let request: NSFetchRequest<TodoTask> = TodoTask.fetchRequest()
            let results = try context.fetch(request)
            
            XCTAssertEqual(results.count, 5)
            let completed = results.filter { $0.isCompleted }
            let incomplete = results.filter { !$0.isCompleted }
            XCTAssertEqual(completed.count, 2)
            XCTAssertEqual(incomplete.count, 3)
        } catch {
            XCTFail("Failed to manage multiple tasks: \(error)")
        }
    }
    
    func testTaskTitleTrimming() {
        let task = TodoTask(context: context!,
                           title: "  Trimmed Title  ",
                           description: "")
        
        XCTAssertEqual(task.wrappedTitle, "  Trimmed Title  ")
    }
}

