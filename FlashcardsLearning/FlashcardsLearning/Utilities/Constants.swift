//
//  Constants.swift
//  FlashcardsLearning
//
//  Created by Speckit on 2026-02-08.
//

import Foundation

/// Application-wide constants
enum Constants {
    // MARK: - SM-2 Algorithm Constants
    
    /// Default ease factor for new cards (per SM-2 specification)
    static let defaultEaseFactor: Float = 2.5
    
    /// Minimum ease factor (prevents cards from becoming too difficult)
    static let minEaseFactor: Float = 1.3
    
    /// Maximum ease factor (caps interval growth)
    static let maxEaseFactor: Float = 3.0
    
    /// Threshold for "Again" rating that triggers interval reset
    static let againThreshold = 3
    
    /// Initial interval for new cards (days)
    static let initialInterval = 1
    
    /// Maximum interval cap (per constitution: 365 days)
    static let maxInterval = 365
    
    /// Interval threshold for "Learning" vs "Review" state
    static let learningThreshold = 21
    
    /// Ease factor threshold for "Mastered" state
    static let masteredEaseFactorThreshold: Float = 2.3
    
    // MARK: - App Settings Defaults
    
    /// Default daily limit for new cards
    static let defaultDailyNewCardLimit = 20
    
    /// Default daily limit for review cards
    static let defaultDailyReviewLimit = 200
    
    /// Maximum cards per study session
    static let maxCardsPerSession = 100
    
    // MARK: - Validation Constants
    
    /// Minimum question/answer length
    static let minCardTextLength = 1
    
    /// Maximum question/answer length
    static let maxCardTextLength = 1000
    
    /// Minimum deck name length
    static let minDeckNameLength = 1
    
    /// Maximum deck name length
    static let maxDeckNameLength = 100
    
    // MARK: - Performance Targets (per constitution)
    
    /// Target frame time for 60fps UI (milliseconds)
    static let targetFrameTime = 16
    
    /// Target review queue load time (milliseconds)
    static let targetReviewQueueLoadTime = 200
    
    /// Target memory usage during sessions (MB)
    static let targetMemoryUsage = 100
    
    /// Target cold app launch time (seconds)
    static let targetLaunchTime = 2.0
    
    // MARK: - UI Constants
    
    /// Animation duration for card flip (seconds)
    static let cardFlipAnimationDuration = 0.6
    
    /// Animation duration for fade transitions (seconds)
    static let fadeAnimationDuration = 0.3
    
    // MARK: - CoreData Constants
    
    /// CoreData model name
    static let coreDataModelName = "FlashcardsModel"
    
    /// Batch size for fetch requests
    static let fetchBatchSize = 50
    
    /// Backup file name prefix
    static let backupFilePrefix = "FlashcardsBackup"
}
