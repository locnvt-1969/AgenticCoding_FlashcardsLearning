//
//  ReviewInterval.swift
//  FlashcardsLearning
//
//  Created by Speckit on 2026-02-08.
//

import Foundation

/// Value type representing a review interval
/// Encapsulates interval validation and conversion logic
struct ReviewInterval: Equatable, Codable {
    /// Interval in days
    let days: Int
    
    /// Maximum allowed interval (per constitution: 365 days)
    static let maxInterval = 365
    
    /// Minimum interval (same day)
    static let minInterval = 0
    
    /// Initialize with validation
    init(days: Int) {
        // Clamp to valid range [0, 365]
        self.days = max(Self.minInterval, min(days, Self.maxInterval))
    }
    
    /// Calculate next review date from given date
    func nextReviewDate(from date: Date = Date()) -> Date {
        return Calendar.current.date(byAdding: .day, value: days, to: date) ?? date
    }
    
    /// Check if interval represents a "learning" state (< 21 days)
    var isLearning: Bool {
        return days < 21
    }
    
    /// Check if interval represents a "review" state (>= 21 days)
    var isReview: Bool {
        return days >= 21
    }
    
    /// Human-readable description
    var displayText: String {
        if days == 0 {
            return "Today"
        } else if days == 1 {
            return "Tomorrow"
        } else if days < 30 {
            return "\(days) days"
        } else if days < 365 {
            let months = days / 30
            return "\(months) month\(months > 1 ? "s" : "")"
        } else {
            return "1 year"
        }
    }
    
    /// Multiply interval by ease factor for next interval
    func multiplied(by easeFactor: Float) -> ReviewInterval {
        let newDays = Int(Float(days) * easeFactor)
        return ReviewInterval(days: newDays)
    }
}
