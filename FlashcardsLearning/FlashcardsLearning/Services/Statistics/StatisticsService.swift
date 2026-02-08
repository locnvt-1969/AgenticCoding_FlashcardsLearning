//
//  StatisticsService.swift
//  FlashcardsLearning
//
//  Created by Speckit on 2026-02-09.
//  Task: T117-T121 (Statistics service for User Story 4)
//

import CoreData
import Foundation

/// Protocol for statistics operations
protocol StatisticsService {
    func calculateStreak(lastStudyDate: Date?, newStudyDate: Date) throws -> Int
    func updateTotals(statistics: Statistics, cardsStudied: Int, reviews: Int, context: NSManagedObjectContext) throws
    func generateReviewForecast(days: Int, context: NSManagedObjectContext) throws -> [Int]
    func fetchCardsBreakdown(context: NSManagedObjectContext) throws -> CardsBreakdown
    func updateStatistics(sessionStats: SessionStats, context: NSManagedObjectContext) throws
    func getOrCreateStatistics(context: NSManagedObjectContext) throws -> Statistics
}

/// Implementation of statistics service
class StatisticsServiceImpl: StatisticsService {
    private let persistenceController: PersistenceController
    
    init(persistenceController: PersistenceController = .shared) {
        self.persistenceController = persistenceController
    }
    
    // MARK: - T118: Calculate Streak
    
    func calculateStreak(lastStudyDate: Date?, newStudyDate: Date) throws -> Int {
        guard let lastDate = lastStudyDate else {
            // First study session
            return 1
        }
        
        let calendar = Calendar.current
        
        // Get day components
        let lastDay = calendar.startOfDay(for: lastDate)
        let newDay = calendar.startOfDay(for: newStudyDate)
        
        // Check if same day
        if calendar.isDate(lastDay, inSameDayAs: newDay) {
            // Same day - return current streak (already set)
            return try getCurrentStreak() ?? 1
        }
        
        // Check if consecutive days
        if let nextDay = calendar.date(byAdding: .day, value: 1, to: lastDay),
           calendar.isDate(nextDay, inSameDayAs: newDay) {
            // Consecutive day - increment streak
            let currentStreak = try getCurrentStreak() ?? 0
            return currentStreak + 1
        }
        
        // Missed days - reset streak
        return 1
    }
    
    private func getCurrentStreak() throws -> Int? {
        let stats = try getOrCreateStatistics(context: persistenceController.container.viewContext)
        return Int(stats.currentStreak)
    }
    
    // MARK: - T113: Update Totals
    
    func updateTotals(statistics: Statistics, cardsStudied: Int, reviews: Int, context: NSManagedObjectContext) throws {
        statistics.totalCardsStudied += Int64(cardsStudied)
        statistics.totalReviews += Int64(reviews)
        
        try context.save()
    }
    
    // MARK: - T114: Review Forecast
    
    func generateReviewForecast(days: Int, context: NSManagedObjectContext) throws -> [Int] {
        var forecast: [Int] = Array(repeating: 0, count: days)
        
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        
        // Fetch all cards with review dates
        let fetchRequest: NSFetchRequest<Card> = Card.fetchRequest()
        fetchRequest.predicate = NSPredicate(format: "nextReviewDate != nil")
        
        let cards = try context.fetch(fetchRequest)
        
        // Count cards for each day
        for card in cards {
            guard let reviewDate = card.nextReviewDate else { continue }
            
            let reviewDay = calendar.startOfDay(for: reviewDate)
            let dayDifference = calendar.dateComponents([.day], from: today, to: reviewDay).day ?? 0
            
            // Only include cards within forecast window
            if dayDifference >= 0 && dayDifference < days {
                forecast[dayDifference] += 1
            }
        }
        
        return forecast
    }
    
    // MARK: - T119: Fetch Cards Breakdown
    
    func fetchCardsBreakdown(context: NSManagedObjectContext) throws -> CardsBreakdown {
        let fetchRequest: NSFetchRequest<Card> = Card.fetchRequest()
        
        var breakdown = CardsBreakdown()
        
        // Count new cards
        fetchRequest.predicate = NSPredicate(format: "learningState == %@", LearningState.new.rawValue)
        breakdown.new = try context.count(for: fetchRequest)
        
        // Count learning cards
        fetchRequest.predicate = NSPredicate(format: "learningState == %@", LearningState.learning.rawValue)
        breakdown.learning = try context.count(for: fetchRequest)
        
        // Count review cards
        fetchRequest.predicate = NSPredicate(format: "learningState == %@", LearningState.review.rawValue)
        breakdown.review = try context.count(for: fetchRequest)
        
        // Count mastered cards
        fetchRequest.predicate = NSPredicate(format: "learningState == %@", LearningState.mastered.rawValue)
        breakdown.mastered = try context.count(for: fetchRequest)
        
        // Total
        breakdown.total = breakdown.new + breakdown.learning + breakdown.review + breakdown.mastered
        
        return breakdown
    }
    
    // MARK: - T121: Update Statistics After Session
    
    func updateStatistics(sessionStats: SessionStats, context: NSManagedObjectContext) throws {
        let statistics = try getOrCreateStatistics(context: context)
        
        // Update totals
        try updateTotals(
            statistics: statistics,
            cardsStudied: sessionStats.cardsReviewed,
            reviews: sessionStats.totalRatings,
            context: context
        )
        
        // Update streak
        let newStreak = try calculateStreak(lastStudyDate: statistics.lastStudyDate, newStudyDate: Date())
        statistics.currentStreak = Int32(Int64(newStreak))
        statistics.lastStudyDate = Date()
        
        // Update longest streak
        if statistics.currentStreak > statistics.longestStreak {
            statistics.longestStreak = statistics.currentStreak
        }
        
        try context.save()
    }
    
    // MARK: - Get or Create Statistics
    
    func getOrCreateStatistics(context: NSManagedObjectContext) throws -> Statistics {
        let fetchRequest: NSFetchRequest<Statistics> = Statistics.fetchRequest()
        fetchRequest.fetchLimit = 1
        
        if let existing = try context.fetch(fetchRequest).first {
            return existing
        }
        
        // Create new statistics entity
        let statistics = Statistics(context: context)
        statistics.id = UUID()
        statistics.totalCardsStudied = 0
        statistics.totalReviews = 0
        statistics.currentStreak = 0
        statistics.longestStreak = 0
        statistics.lastStudyDate = nil
        
        try context.save()
        return statistics
    }
}

// MARK: - Supporting Types

struct CardsBreakdown {
    var new: Int = 0
    var learning: Int = 0
    var review: Int = 0
    var mastered: Int = 0
    var total: Int = 0
    
    var masteryRate: Double {
        guard total > 0 else { return 0 }
        return Double(mastered) / Double(total)
    }
}

struct SessionStats {
    let cardsReviewed: Int
    let againCount: Int
    let hardCount: Int
    let goodCount: Int
    let easyCount: Int
    
    var totalRatings: Int {
        return againCount + hardCount + goodCount + easyCount
    }
    
    var successRate: Double {
        guard totalRatings > 0 else { return 0 }
        return Double(goodCount + easyCount) / Double(totalRatings)
    }
}
