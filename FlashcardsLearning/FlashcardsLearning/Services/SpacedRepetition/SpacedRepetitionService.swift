//
//  SpacedRepetitionService.swift
//  FlashcardsLearning
//
//  Created on 2026-02-08.
//  Service for calculating spaced repetition intervals using SuperMemo 2 algorithm
//

import Foundation
import CoreData

/// Result of spaced repetition calculation
struct SchedulingResult {
    let intervalDays: Int32
    let easeFactor: Double
    let repetitions: Int32
    let learningState: LearningState
    let nextReviewDate: Date
}

/// Protocol for spaced repetition services
protocol SpacedRepetitionService {
    /// Calculate next review schedule based on card state and rating
    /// - Parameters:
    ///   - card: The card being reviewed
    ///   - rating: User's self-assessment rating
    /// - Returns: Scheduling result with updated parameters
    /// - Throws: ServiceError if calculation fails
    func calculateNextReview(card: Card, rating: CardRating) throws -> SchedulingResult
}

/// Implementation of SuperMemo 2 (SM-2) spaced repetition algorithm
final class SpacedRepetitionServiceImpl: SpacedRepetitionService {
    private let persistenceController: PersistenceController
    
    // Constants per research.md and constitution
    private let minEaseFactor: Double = 1.3
    private let maxEaseFactor: Double = 3.0
    private let maxIntervalDays: Int32 = 365
    private let defaultEaseFactor: Double = 2.5
    
    init(persistenceController: PersistenceController = .shared) {
        self.persistenceController = persistenceController
    }
    
    func calculateNextReview(card: Card, rating: CardRating) throws -> SchedulingResult {
        // Get current card state
        let currentInterval = card.intervalDays
        let currentEF = card.easeFactor
        let currentReps = card.repetitions
        let currentState = LearningState(rawValue: card.learningState ?? "") ?? .new
        
        // Calculate new ease factor using SM-2 formula
        let newEF = calculateEaseFactor(currentEF: Double(currentEF), rating: rating)
        
        // Calculate new interval based on rating and current state
        let newInterval = calculateInterval(
            currentInterval: currentInterval,
            repetitions: currentReps,
            easeFactor: newEF,
            rating: rating
        )
        
        // Calculate new repetition count
        let newRepetitions = calculateRepetitions(
            currentRepetitions: currentReps,
            rating: rating
        )
        
        // Determine new learning state
        let newState = calculateLearningState(
            currentState: currentState,
            newRepetitions: newRepetitions,
            rating: rating
        )
        
        // Calculate next review date
        let nextReviewDate = Calendar.current.date(
            byAdding: .day,
            value: Int(newInterval),
            to: Date()
        ) ?? Date()
        
        return SchedulingResult(
            intervalDays: newInterval,
            easeFactor: newEF,
            repetitions: newRepetitions,
            learningState: newState,
            nextReviewDate: nextReviewDate
        )
    }
    
    // MARK: - Private Helper Methods
    
    /// Calculate ease factor using SM-2 formula
    /// EF' = EF + (0.1 - (5-q) * (0.08 + (5-q) * 0.02))
    private func calculateEaseFactor(currentEF: Double, rating: CardRating) -> Double {
        let quality = ratingToQuality(rating)
        
        // SM-2 formula for ease factor adjustment
        let adjustment = 0.1 - Double(5 - quality) * (0.08 + Double(5 - quality) * 0.02)
        var newEF = currentEF + adjustment
        
        // Apply caps per constitution
        newEF = max(minEaseFactor, min(maxEaseFactor, newEF))
        
        return newEF
    }
    
    /// Calculate interval based on SM-2 algorithm
    private func calculateInterval(
        currentInterval: Int32,
        repetitions: Int32,
        easeFactor: Double,
        rating: CardRating
    ) -> Int32 {
        var newInterval: Int32
        
        switch rating {
        case .again, .hard:
            // Reset interval to 1 day for failures or hard cards
            newInterval = 1
            
        case .good:
            if repetitions == 0 {
                // First review after learning
                newInterval = 1
            } else if repetitions == 1 {
                // Second review
                newInterval = 6
            } else {
                // Subsequent reviews: interval = previous_interval * EF
                newInterval = Int32(Double(currentInterval) * easeFactor)
            }
            
        case .easy:
            if repetitions == 0 {
                // First review with Easy
                newInterval = 4
            } else if repetitions == 1 {
                // Second review with Easy
                newInterval = 10
            } else {
                // Easy bonus: interval * EF * 1.3
                let easyMultiplier = 1.3
                newInterval = Int32(Double(currentInterval) * easeFactor * easyMultiplier)
            }
        }
        
        // Apply maximum interval cap per constitution
        newInterval = min(newInterval, maxIntervalDays)
        
        // Ensure minimum interval of 1 day
        newInterval = max(1, newInterval)
        
        return newInterval
    }
    
    /// Calculate new repetition count
    private func calculateRepetitions(
        currentRepetitions: Int32,
        rating: CardRating
    ) -> Int32 {
        switch rating {
        case .again, .hard:
            // Reset repetitions to 0 for failures
            return 0
        case .good, .easy:
            // Increment repetitions
            return currentRepetitions + 1
        }
    }
    
    /// Determine learning state based on progress
    private func calculateLearningState(
        currentState: LearningState,
        newRepetitions: Int32,
        rating: CardRating
    ) -> LearningState {
        // If rated Again or Hard, revert to Learning
        if rating == .again || rating == .hard {
            return .learning
        }
        
        // State transitions based on repetitions
        switch newRepetitions {
        case 0:
            return .new
        case 1:
            return .learning
        case 2...4:
            return .review
        default:
            return .mastered
        }
    }
    
    /// Map CardRating to SM-2 quality scale (0-5)
    private func ratingToQuality(_ rating: CardRating) -> Int {
        switch rating {
        case .again:
            return 0  // Complete failure
        case .hard:
            return 2  // Barely remembered
        case .good:
            return 4  // Correct response
        case .easy:
            return 5  // Perfect response
        }
    }
}

/// Errors that can occur in spaced repetition service
enum ServiceError: LocalizedError {
    case invalidCard
    case calculationFailed
    case persistenceFailed
    
    var errorDescription: String? {
        switch self {
        case .invalidCard:
            return "Invalid card data"
        case .calculationFailed:
            return "Failed to calculate next review"
        case .persistenceFailed:
            return "Failed to save changes"
        }
    }
}
