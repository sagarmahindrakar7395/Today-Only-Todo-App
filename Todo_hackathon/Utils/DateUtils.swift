import Foundation

struct DateUtils {
    /// Get the start of today
    static var startOfToday: Date {
        Calendar.current.startOfDay(for: Date())
    }
    
    /// Get the end of today (11:59:59 PM)
    static var endOfToday: Date {
        var calendar = Calendar.current
        var components = calendar.dateComponents([.year, .month, .day], from: Date())
        components.hour = 23
        components.minute = 59
        components.second = 59
        return calendar.date(from: components) ?? Date().addingTimeInterval(24 * 3600)
    }
    
    /// Default expiration time (11:59:59 PM - end of day)
    static var defaultExpirationTime: Date {
        var calendar = Calendar.current
        var components = calendar.dateComponents([.year, .month, .day], from: Date())
        components.hour = 23
        components.minute = 59
        components.second = 59
        return calendar.date(from: components) ?? Date().addingTimeInterval(24 * 3600)
    }
    
    /// Format time for display (e.g., "3:00 PM")
    static func formatTime(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
    
    /// Format date for display (e.g., "Today")
    static func formatDate(_ date: Date) -> String {
        if Calendar.current.isDateInToday(date) {
            return "Today"
        } else if Calendar.current.isDateInYesterday(date) {
            return "Yesterday"
        } else {
            let formatter = DateFormatter()
            formatter.dateStyle = .short
            return formatter.string(from: date)
        }
    }
    
    /// Time remaining until expiration
    static func timeRemaining(until date: Date) -> String {
        let timeInterval = date.timeIntervalSince(Date())
        let hours = Int(timeInterval / 3600)
        let minutes = Int((timeInterval.truncatingRemainder(dividingBy: 3600)) / 60)
        
        if hours > 0 {
            return "\(hours)h \(minutes)m left"
        } else if minutes > 0 {
            return "\(minutes)m left"
        } else {
            return "Expires soon"
        }
    }
    
    /// Check if date is today
    static func isToday(_ date: Date) -> Bool {
        Calendar.current.isDateInToday(date)
    }
}

