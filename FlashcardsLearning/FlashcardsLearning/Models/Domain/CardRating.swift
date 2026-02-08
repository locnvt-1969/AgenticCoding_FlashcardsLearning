//
//  CardRating.swift
//  FlashcardsLearning
//
//  Created by Speckit on 2026-02-08.
//

import Foundation

/// Card rating options for spaced repetition
/// Maps to SM-2 algorithm quality values
enum CardRating: String, CaseIterable {
    case again = "Again"  // Quality: 0 (complete failure)
    case hard = "Hard"    // Quality: 2 (incorrect but remembered)
    case good = "Good"    // Quality: 4 (correct with some effort)
    case easy = "Easy"    // Quality: 5 (perfect recall)
    
    /// Convert rating to SM-2 quality score (0-5)
    var qualityScore: Int {
        switch self {
        case .again: return 0
        case .hard: return 2
        case .good: return 4
        case .easy: return 5
        }
    }
    
    /// User-facing description
    var description: String {
        switch self {
        case .again: return "Review again soon"
        case .hard: return "Difficult to remember"
        case .good: return "Remembered with effort"
        case .easy: return "Easy to remember"
        }
    }
}
