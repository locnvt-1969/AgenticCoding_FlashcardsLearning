//
//  Date+Extensions.swift
//  FlashcardsLearning
//
//  Created by Speckit on 2026-02-08.
//

import Foundation

extension Date {
    /// Check if date is today
    var isToday: Bool {
        return Calendar.current.isDateInToday(self)
    }
    
    /// Check if date is in the past
    var isPast: Bool {
        return self < Date()
    }
    
    /// Check if date is in the future
    var isFuture: Bool {
        return self > Date()
    }
    
    /// Start of day (00:00:00)
    var startOfDay: Date {
        return Calendar.current.startOfDay(for: self)
    }
    
    /// End of day (23:59:59)
    var endOfDay: Date {
        var components = DateComponents()
        components.day = 1
        components.second = -1
        return Calendar.current.date(byAdding: components, to: startOfDay) ?? self
    }
    
    /// Add days to date
    func addingDays(_ days: Int) -> Date {
        return Calendar.current.date(byAdding: .day, value: days, to: self) ?? self
    }
    
    /// Add hours to date
    func addingHours(_ hours: Int) -> Date {
        return Calendar.current.date(byAdding: .hour, value: hours, to: self) ?? self
    }
    
    /// Number of days between two dates
    func daysBetween(_ otherDate: Date) -> Int {
        let calendar = Calendar.current
        let components = calendar.dateComponents([.day], from: self.startOfDay, to: otherDate.startOfDay)
        return abs(components.day ?? 0)
    }
    
    /// Check if date is same day as another date
    func isSameDay(as otherDate: Date) -> Bool {
        return Calendar.current.isDate(self, inSameDayAs: otherDate)
    }
    
    /// Format date for display
    func formatted(style: DateFormatter.Style = .medium) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = style
        formatter.timeStyle = .none
        return formatter.string(from: self)
    }
    
    /// Relative time description (e.g., "2 hours ago", "in 3 days")
    var relativeDescription: String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .full
        return formatter.localizedString(for: self, relativeTo: Date())
    }
    
    /// Format for review schedule display
    var reviewScheduleText: String {
        if isToday {
            return "Today"
        } else if isSameDay(as: Date().addingDays(1)) {
            return "Tomorrow"
        } else {
            let days = Date().daysBetween(self)
            if isPast {
                return "\(days) day\(days > 1 ? "s" : "") overdue"
            } else {
                return "In \(days) day\(days > 1 ? "s" : "")"
            }
        }
    }
}
