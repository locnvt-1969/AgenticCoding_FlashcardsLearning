//
//  TestDataFactory.swift
//  FlashcardsLearningTests
//
//  Created by Speckit on 2026-02-08.
//

import CoreData
import Foundation

/// Factory for generating test data
/// Provides consistent test fixtures for unit and integration tests
@testable import FlashcardsLearning

class TestDataFactory {
    private let context: NSManagedObjectContext
    
    init(context: NSManagedObjectContext) {
        self.context = context
    }
    
    // MARK: - Deck Factory Methods
    
    /// Create a test deck with default values
    func createDeck(
        name: String = "Test Deck",
        createdAt: Date = Date()
    ) -> Deck {
        let deck = Deck(context: context)
        deck.id = UUID()
        deck.name = name
        deck.createdAt = createdAt
        return deck
    }
    
    /// Create multiple test decks
    func createDecks(count: Int) -> [Deck] {
        return (1...count).map { index in
            createDeck(name: "Deck \(index)")
        }
    }
    
    // MARK: - Card Factory Methods
    
    /// Create a test card with default values
    func createCard(
        question: String = "What is 2+2?",
        answer: String = "4",
        deck: Deck? = nil,
        learningState: String = "New",
        easeFactor: Float = 2.5,
        intervalDays: Int32 = 0,
        repetitions: Int32 = 0,
        nextReviewDate: Date = Date()
    ) -> Card {
        let card = Card(context: context)
        card.id = UUID()
        card.question = question
        card.answer = answer
        card.createdAt = Date()
        card.learningState = learningState
        card.easeFactor = easeFactor
        card.intervalDays = intervalDays
        card.repetitions = repetitions
        card.nextReviewDate = nextReviewDate
        card.deck = deck
        return card
    }
    
    /// Create multiple test cards
    func createCards(count: Int, inDeck deck: Deck? = nil) -> [Card] {
        return (1...count).map { index in
            createCard(
                question: "Question \(index)?",
                answer: "Answer \(index)",
                deck: deck
            )
        }
    }
    
    /// Create a card with "Learning" state
    func createLearningCard(deck: Deck? = nil) -> Card {
        return createCard(
            question: "Learning card question",
            answer: "Learning card answer",
            deck: deck,
            learningState: "Learning",
            intervalDays: 6,
            repetitions: 2,
            nextReviewDate: Date().addingTimeInterval(6 * 86400)
        )
    }
    
    /// Create a card with "Review" state
    func createReviewCard(deck: Deck? = nil) -> Card {
        return createCard(
            question: "Review card question",
            answer: "Review card answer",
            deck: deck,
            learningState: "Review",
            intervalDays: 30,
            repetitions: 5,
            nextReviewDate: Date().addingTimeInterval(30 * 86400)
        )
    }
    
    /// Create a card with "Mastered" state
    func createMasteredCard(deck: Deck? = nil) -> Card {
        return createCard(
            question: "Mastered card question",
            answer: "Mastered card answer",
            deck: deck,
            learningState: "Mastered",
            easeFactor: 2.8,
            intervalDays: 90,
            repetitions: 10,
            nextReviewDate: Date().addingTimeInterval(90 * 86400)
        )
    }
    
    /// Create due cards (for review queue testing)
    func createDueCards(count: Int, inDeck deck: Deck? = nil) -> [Card] {
        return (1...count).map { index in
            createCard(
                question: "Due card \(index)?",
                answer: "Due answer \(index)",
                deck: deck,
                learningState: "Learning",
                intervalDays: 3,
                repetitions: 1,
                nextReviewDate: Date().addingTimeInterval(-86400) // 1 day overdue
            )
        }
    }
    
    // MARK: - ReviewSession Factory Methods
    
    /// Create a test review session
    func createReviewSession(
        startedAt: Date = Date(),
        endedAt: Date? = nil,
        deckId: UUID? = nil,
        cardsReviewed: Int32 = 10,
        againCount: Int32 = 1,
        hardCount: Int32 = 2,
        goodCount: Int32 = 5,
        easyCount: Int32 = 2
    ) -> ReviewSession {
        let session = ReviewSession(context: context)
        session.id = UUID()
        session.startedAt = startedAt
        session.endedAt = endedAt
        session.deckId = deckId
        session.cardsReviewed = cardsReviewed
        session.againCount = againCount
        session.hardCount = hardCount
        session.goodCount = goodCount
        session.easyCount = easyCount
        return session
    }
    
    // MARK: - ReviewRecord Factory Methods
    
    /// Create a test review record
    func createReviewRecord(
        card: Card,
        session: ReviewSession,
        rating: String = "Good",
        previousInterval: Int32 = 1,
        newInterval: Int32 = 6,
        timeSpentSeconds: Int32 = 15
    ) -> ReviewRecord {
        let record = ReviewRecord(context: context)
        record.id = UUID()
        record.reviewedAt = Date()
        record.rating = rating
        record.previousInterval = previousInterval
        record.newInterval = newInterval
        record.timeSpentSeconds = timeSpentSeconds
        record.card = card
        record.session = session
        return record
    }
    
    // MARK: - Statistics Factory Methods
    
    /// Create test statistics (singleton)
    func createStatistics(
        currentStreak: Int32 = 5,
        longestStreak: Int32 = 10,
        totalCardsStudied: Int64 = 50,
        totalReviews: Int64 = 100,
        totalStudyTimeSeconds: Int32 = 3600,
        lastStudyDate: Date = Date()
    ) -> Statistics {
        let stats = Statistics(context: context)
        stats.id = UUID()
        stats.currentStreak = currentStreak
        stats.longestStreak = longestStreak
        stats.totalCardsStudied = totalCardsStudied
        stats.totalReviews = totalReviews
        stats.totalStudyTimeSeconds = totalStudyTimeSeconds
        stats.lastStudyDate = lastStudyDate
        return stats
    }
    
    // MARK: - AppSettings Factory Methods
    
    /// Create test app settings (singleton)
    func createAppSettings(
        dailyNewCardLimit: Int32 = 20,
        dailyReviewLimit: Int32 = 200,
        notificationsEnabled: Bool = true,
        preferredTheme: String = "System"
    ) -> AppSettings {
        let settings = AppSettings(context: context)
        settings.id = UUID()
        settings.dailyNewCardLimit = dailyNewCardLimit
        settings.dailyReviewLimit = dailyReviewLimit
        settings.notificationsEnabled = notificationsEnabled
        settings.preferredTheme = preferredTheme
        return settings
    }
    
    // MARK: - Complex Scenarios
    
    /// Create a complete test scenario with deck, cards, and session
    func createCompleteScenario() -> (deck: Deck, cards: [Card], session: ReviewSession) {
        let deck = createDeck(name: "Complete Test Deck")
        let cards = createCards(count: 5, inDeck: deck)
        let session = createReviewSession(deckId: deck.id)
        
        // Add review records for first 3 cards
        for card in cards.prefix(3) {
            _ = createReviewRecord(card: card, session: session)
        }
        
        return (deck, cards, session)
    }
}

