import Foundation
import UserNotifications
import UIKit

class NotificationManager {
    static let shared = NotificationManager()
    
    /// Request user permission for notifications
    func requestAuthorization() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
            if granted {
                DispatchQueue.main.async {
                    UIApplication.shared.registerForRemoteNotifications()
                }
            }
            if let error = error {
                print("Notification authorization error: \(error.localizedDescription)")
            }
        }
    }
    
    /// Schedule a notification for a task expiration
    func scheduleTaskExpirationNotification(for task: TodoTask) {
        let trigger = Calendar.current.dateComponents([.hour, .minute], from: task.effectiveExpirationTime)
        let request = UNNotificationRequest(
            identifier: task.wrappedId,
            content: {
                let content = UNMutableNotificationContent()
                content.title = "Task Expiring"
                content.body = "'\(task.wrappedTitle)' expires soon in 1 hour"
                content.sound = .default
                content.badge = NSNumber(value: UIApplication.shared.applicationIconBadgeNumber + 1)
                return content
            }(),
            trigger: UNCalendarNotificationTrigger(dateMatching: trigger, repeats: false)
        )

        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("Error scheduling notification: \(error.localizedDescription)")
            }
        }
    }
    
    /// Schedule a notification for task completion
    func scheduleTaskCompletedNotification(task: TodoTask) {
        let semaphore = DispatchSemaphore(value: 0)
        let content = UNMutableNotificationContent()
        content.title = "Great Job!"
        content.body = "You completed '\(task.wrappedTitle)'"
        content.sound = .default
        
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
        let request = UNNotificationRequest(identifier: "\(task.wrappedId)-completed", content: content, trigger: trigger)
        
        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("Error scheduling completion notification: \(error.localizedDescription)")
            }
            semaphore.signal()
        }
        
        semaphore.wait()
    }
    
    /// Cancel a notification
    func cancelNotification(for taskId: String) {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [taskId])
    }
    
    /// Cancel all notifications (for day reset)
    func cancelAllNotifications() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
    }
}
