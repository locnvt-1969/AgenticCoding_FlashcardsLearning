//
//  ReviewQueueService.swift
//  FlashcardsLearning
//
//  Created on 2026-02-08.
//  Service for managing review queues and fetching due cards
//

import Foundation
import CoreData

/// Protocol for review queue services
protocol ReviewQueueService {
    /// Fetch cards that are due for review
    /// - Parameters:
    ///   - deck: The deck to fetch cards from
    ///   - limit: Maximum number of cards to fetch
    /// - Returns: Array of due cards, sorted by priority (most overdue first)
    /// - Throws: ServiceError if fetch fails
    func fetchDueCards(deck: Deck, limit: Int) throws -> [Card]
    
    /// Fetch new cards that haven't been studied yet
    /// - Parameters:
    ///   - deck: The deck to fetch cards from
    ///   - limit: Maximum number of new cards to fetch
    /// - Returns: Array of new cards
    /// - Throws: ServiceError if fetch fails
    func fetchNewCards(deck: Deck, limit: Int) throws -> [Card]
    
    /// Fetch combined queue of due and new cards based on daily limits
    /// - Parameters:
    ///   - deck: The deck to fetch cards from
    ///   - reviewLimit: Maximum number of due cards
    ///   - newCardLimit: Maximum number of new cards
    /// - Returns: Array of cards for today's session
    /// - Throws: ServiceError if fetch fails
    func fetchTodayQueue(deck: Deck, reviewLimit: Int, newCardLimit: Int) throws -> [Card]
}

/// Implementation of review queue service
final class ReviewQueueServiceImpl: ReviewQueueService {
    private let persistenceController: PersistenceController
    
    init(persistenceController: PersistenceController = .shared) {
        self.persistenceController = persistenceController
    }
    
    func fetchDueCards(deck: Deck, limit: Int) throws -> [Card] {
        let context = persistenceController.container.viewContext
        let fetchRequest: NSFetchRequest<Card> = Card.fetchRequest()
        
        // Fetch cards that are due for review (nextReviewDate <= now)
        // Exclude "New" cards as they are fetched separately via fetchNewCards
        let now = Date()
        fetchRequest.predicate = NSPredicate(
            format: "deck == %@ AND nextReviewDate != nil AND nextReviewDate <= %@ AND learningState != %@",
            deck, now as NSDate, LearningState.new.rawValue
        )
        
        // Sort by nextReviewDate ascending (most overdue first)
        fetchRequest.sortDescriptors = [
            NSSortDescriptor(key: "nextReviewDate", ascending: true)
        ]
        
        fetchRequest.fetchLimit = limit
        
        do {
            let cards = try context.fetch(fetchRequest)
            return cards
        } catch {
            throw ServiceError.persistenceFailed
        }
    }
    
    func fetchNewCards(deck: Deck, limit: Int) throws -> [Card] {
        let context = persistenceController.container.viewContext
        let fetchRequest: NSFetchRequest<Card> = Card.fetchRequest()
        
        // Fetch cards that haven't been studied yet (state = New)
        fetchRequest.predicate = NSPredicate(
            format: "deck == %@ AND learningState == %@",
            deck, LearningState.new.rawValue
        )
        
        // Sort by creation date (oldest first)
        fetchRequest.sortDescriptors = [
            NSSortDescriptor(key: "createdAt", ascending: true)
        ]
        
        fetchRequest.fetchLimit = limit
        
        do {
            let cards = try context.fetch(fetchRequest)
            return cards
        } catch {
            throw ServiceError.persistenceFailed
        }
    }
    
    func fetchTodayQueue(deck: Deck, reviewLimit: Int, newCardLimit: Int) throws -> [Card] {
        // Fetch due cards (reviews) with priority
        let dueCards = try fetchDueCards(deck: deck, limit: reviewLimit)
        
        // Fetch new cards to fill remaining capacity
        let newCards = try fetchNewCards(deck: deck, limit: newCardLimit)
        
        // Combine with priority: due cards first, then new cards
        var queue: [Card] = []
        queue.append(contentsOf: dueCards)
        queue.append(contentsOf: newCards)
        
        return queue
    }
    
    // MARK: - Helper Methods
    
    /// Get count of due cards for a deck
    func getDueCardsCount(deck: Deck) throws -> Int {
        let context = persistenceController.container.viewContext
        let fetchRequest: NSFetchRequest<Card> = Card.fetchRequest()
        
        // Exclude "New" cards - they are counted separately
        let now = Date()
        fetchRequest.predicate = NSPredicate(
            format: "deck == %@ AND nextReviewDate != nil AND nextReviewDate <= %@ AND learningState != %@",
            deck, now as NSDate, LearningState.new.rawValue
        )
        
        do {
            let count = try context.count(for: fetchRequest)
            return count
        } catch {
            throw ServiceError.persistenceFailed
        }
    }
    
    /// Get count of new cards for a deck
    func getNewCardsCount(deck: Deck) throws -> Int {
        let context = persistenceController.container.viewContext
        let fetchRequest: NSFetchRequest<Card> = Card.fetchRequest()
        
        fetchRequest.predicate = NSPredicate(
            format: "deck == %@ AND learningState == %@",
            deck, LearningState.new.rawValue
        )
        
        do {
            let count = try context.count(for: fetchRequest)
            return count
        } catch {
            throw ServiceError.persistenceFailed
        }
    }
}
