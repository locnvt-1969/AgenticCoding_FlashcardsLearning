//
//  LearningState.swift
//  FlashcardsLearning
//
//  Created by Speckit on 2026-02-08.
//

import Foundation

/// Current learning state of a flashcard
/// Determines scheduling behavior and UI presentation
enum LearningState: String, CaseIterable {
    case new = "New"            // Never reviewed
    case learning = "Learning"  // Interval < 21 days
    case review = "Review"      // Interval >= 21 days
    case mastered = "Mastered"  // Interval >= 21 days, multiple successful reviews
    
    /// State transition rules based on interval and ease factor
    static func determineState(intervalDays: Int, easeFactor: Float, repetitions: Int) -> LearningState {
        if repetitions == 0 {
            return .new
        }
        
        if intervalDays < 21 {
            return .learning
        }
        
        // Mastered: interval >= 21 days AND easeFactor > 2.3
        if intervalDays >= 21 && easeFactor > 2.3 {
            return .mastered
        }
        
        return .review
    }
    
    /// User-facing display color
    var displayColor: String {
        switch self {
        case .new: return "blue"
        case .learning: return "orange"
        case .review: return "green"
        case .mastered: return "purple"
        }
    }
    
    /// Badge text for UI
    var badgeText: String {
        return self.rawValue
    }
}
