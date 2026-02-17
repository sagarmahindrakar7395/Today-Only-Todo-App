import SwiftUI
import CoreData

@main
struct Todo_hackathonApp: App {
    @StateObject private var themeManager = ThemeManager.shared
    let persistentContainer: NSPersistentContainer

    var body: some Scene {
        WindowGroup {
            ContentView(context: persistentContainer.viewContext)
                .environmentObject(themeManager)
                .environment(\.managedObjectContext, persistentContainer.viewContext)
        }
    }

    init() {
        // Build Core Data model programmatically matching `TodoTask` entity
        let model = NSManagedObjectModel()
        let entity = NSEntityDescription()
        entity.name = "TodoTask"
        entity.managedObjectClassName = "TodoTask"

        func attr(_ name: String, type: NSAttributeType, optional: Bool = true) -> NSAttributeDescription {
            let a = NSAttributeDescription()
            a.name = name
            a.attributeType = type
            a.isOptional = optional
            return a
        }

        var properties: [NSPropertyDescription] = []
        properties.append(attr("id", type: .stringAttributeType))
        properties.append(attr("title", type: .stringAttributeType, optional: false))
        properties.append(attr("taskDescription", type: .stringAttributeType))
        properties.append(attr("isCompleted", type: .booleanAttributeType, optional: false))
        properties.append(attr("createdDate", type: .dateAttributeType, optional: false))
        properties.append(attr("expirationTime", type: .dateAttributeType))
        properties.append(attr("completedDate", type: .dateAttributeType))

        entity.properties = properties
        model.entities = [entity]

        persistentContainer = NSPersistentContainer(name: "Todo_hackathon", managedObjectModel: model)

        // Use SQLite store in Application Support
        let storeURL: URL
        if let appSupport = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first {
            let folder = appSupport.appendingPathComponent("Todo_hackathon", isDirectory: true)
            try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
            storeURL = folder.appendingPathComponent("Todo_hackathon.sqlite")
        } else {
            storeURL = URL(fileURLWithPath: NSTemporaryDirectory()).appendingPathComponent("Todo_hackathon.sqlite")
        }

        let description = NSPersistentStoreDescription(url: storeURL)
        persistentContainer.persistentStoreDescriptions = [description]

        persistentContainer.loadPersistentStores { storeDescription, error in
            if let error = error {
                fatalError("Unresolved Core Data error: \(error)")
            }
        }

        persistentContainer.viewContext.automaticallyMergesChangesFromParent = true

        // Request notification permissions
        NotificationManager.shared.requestAuthorization()
    }
}
