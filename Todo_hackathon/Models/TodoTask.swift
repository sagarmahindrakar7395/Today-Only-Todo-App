import Foundation
import CoreData

@objc(TodoTask)
public class TodoTask: NSManagedObject {
}

extension TodoTask {
    @nonobjc public class func fetchRequest() -> NSFetchRequest<TodoTask> {
        return NSFetchRequest<TodoTask>(entityName: "TodoTask")
    }

    @NSManaged public var id: String?
    @NSManaged public var title: String?
    @NSManaged public var taskDescription: String?
    @NSManaged public var isCompleted: Bool
    @NSManaged public var createdDate: Date?
    @NSManaged public var expirationTime: Date?
    @NSManaged public var completedDate: Date?

    convenience init(context: NSManagedObjectContext,
                     id: String = UUID().uuidString,
                     title: String = "",
                     description: String = "",
                     isCompleted: Bool = false,
                     createdDate: Date = Date(),
                     expirationTime: Date? = nil,
                     completedDate: Date? = nil) {
        let entity = NSEntityDescription.entity(forEntityName: "TodoTask", in: context)!
        self.init(entity: entity, insertInto: context)
        self.id = id
        self.title = title
        self.taskDescription = description
        self.isCompleted = isCompleted
        self.createdDate = createdDate
        self.expirationTime = expirationTime
        self.completedDate = completedDate
    }

    var wrappedId: String { id ?? UUID().uuidString }
    var wrappedTitle: String { title ?? "" }
    var wrappedDescription: String { taskDescription ?? "" }
    var wrappedCreatedDate: Date { createdDate ?? Date() }

    var isForToday: Bool {
        Calendar.current.isDateInToday(wrappedCreatedDate)
    }

    var effectiveExpirationTime: Date {
        if let expiration = expirationTime {
            return expiration
        }
        var calendar = Calendar.current
        var components = calendar.dateComponents([.year, .month, .day], from: wrappedCreatedDate)
        components.hour = 23
        components.minute = 0
        components.second = 0
        return calendar.date(from: components) ?? wrappedCreatedDate.addingTimeInterval(24 * 3600)
    }

    var hasExpired: Bool {
        Date() > effectiveExpirationTime
    }
}

extension TodoTask: Identifiable {}
