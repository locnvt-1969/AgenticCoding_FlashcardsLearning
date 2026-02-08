//
//  ReviewQueueServiceTests.swift
//  FlashcardsLearningTests
//
//  Created on 2026-02-08.
//  Tests for ReviewQueueService managing due cards and daily limits
//

import XCTest
import CoreData
@testable import FlashcardsLearning

final class ReviewQueueServiceTests: XCTestCase {
    var sut: ReviewQueueService!
    var mockPersistence: MockPersistenceController!
    var context: NSManagedObjectContext!
    var testDeck: Deck!
    
    override func setUp() {
        super.setUp()
        mockPersistence = MockPersistenceController(inMemory: true)
        context = mockPersistence.container.viewContext
        sut = ReviewQueueServiceImpl(persistenceController: mockPersistence)
        
        // Create test deck
        testDeck = Deck(context: context)
        testDeck.id = UUID()
        testDeck.name = "Test Deck"
        testDeck.createdAt = Date()
        try? context.save()
    }
    
    override func tearDown() {
        mockPersistence = nil
        context = nil
        sut = nil
        testDeck = nil
        super.tearDown()
    }
    
    // MARK: - T062: Fetch due cards
    
    func test_fetchDueCards() throws {
        // Given: Cards with different review dates
        let now = Date()
        let yesterday = Calendar.current.date(byAdding: .day, value: -1, to: now)!
        let tomorrow = Calendar.current.date(byAdding: .day, value: 1, to: now)!
        
        // Due card (yesterday)
        let dueCard = Card(context: context)
        dueCard.id = UUID()
        dueCard.question = "Due Question"
        dueCard.answer = "Due Answer"
        dueCard.nextReviewDate = yesterday
        dueCard.learningState = LearningState.review.rawValue
        dueCard.deck = testDeck
        dueCard.createdAt = now
        
        // Card due today
        let todayCard = Card(context: context)
        todayCard.id = UUID()
        todayCard.question = "Today Question"
        todayCard.answer = "Today Answer"
        todayCard.nextReviewDate = now
        todayCard.learningState = LearningState.review.rawValue
        todayCard.deck = testDeck
        todayCard.createdAt = now
        
        // Future card
        let futureCard = Card(context: context)
        futureCard.id = UUID()
        futureCard.question = "Future Question"
        futureCard.answer = "Future Answer"
        futureCard.nextReviewDate = tomorrow
        futureCard.learningState = LearningState.review.rawValue
        futureCard.deck = testDeck
        futureCard.createdAt = now
        
        // New card (no review date yet)
        let newCard = Card(context: context)
        newCard.id = UUID()
        newCard.question = "New Question"
        newCard.answer = "New Answer"
        newCard.nextReviewDate = nil
        newCard.learningState = LearningState.new.rawValue
        newCard.deck = testDeck
        newCard.createdAt = now
        
        try context.save()
        
        // When: Fetch due cards
        let dueCards = try sut.fetchDueCards(deck: testDeck, limit: 100)
        
        // Then: Should return cards due today or earlier (not future card)
        XCTAssertEqual(dueCards.count, 2, "Should fetch 2 due cards (yesterday + today)")
        XCTAssertTrue(dueCards.contains(dueCard), "Should include card due yesterday")
        XCTAssertTrue(dueCards.contains(todayCard), "Should include card due today")
        XCTAssertFalse(dueCards.contains(futureCard), "Should not include future card")
        XCTAssertFalse(dueCards.contains(newCard), "Should not include new cards in due query")
    }
    
    // MARK: - T063: Prioritize overdue cards
    
    func test_prioritizeOverdueCards() throws {
        // Given: Cards with different overdue amounts
        let now = Date()
        let threeDaysAgo = Calendar.current.date(byAdding: .day, value: -3, to: now)!
        let oneDayAgo = Calendar.current.date(byAdding: .day, value: -1, to: now)!
        
        // Very overdue card
        let veryOverdueCard = Card(context: context)
        veryOverdueCard.id = UUID()
        veryOverdueCard.question = "Very Overdue"
        veryOverdueCard.answer = "Answer"
        veryOverdueCard.nextReviewDate = threeDaysAgo
        veryOverdueCard.learningState = LearningState.review.rawValue
        veryOverdueCard.deck = testDeck
        veryOverdueCard.createdAt = now
        
        // Slightly overdue card
        let overdueCard = Card(context: context)
        overdueCard.id = UUID()
        overdueCard.question = "Slightly Overdue"
        overdueCard.answer = "Answer"
        overdueCard.nextReviewDate = oneDayAgo
        overdueCard.learningState = LearningState.review.rawValue
        overdueCard.deck = testDeck
        overdueCard.createdAt = now
        
        // Due today card
        let todayCard = Card(context: context)
        todayCard.id = UUID()
        todayCard.question = "Due Today"
        todayCard.answer = "Answer"
        todayCard.nextReviewDate = now
        todayCard.learningState = LearningState.review.rawValue
        todayCard.deck = testDeck
        todayCard.createdAt = now
        
        try context.save()
        
        // When: Fetch due cards (should be sorted by priority)
        let dueCards = try sut.fetchDueCards(deck: testDeck, limit: 100)
        
        // Then: Most overdue cards should come first
        XCTAssertEqual(dueCards.count, 3)
        XCTAssertEqual(dueCards.first?.id, veryOverdueCard.id, "Most overdue card should be first")
        XCTAssertEqual(dueCards.last?.id, todayCard.id, "Card due today should be last")
    }
    
    // MARK: - T064: Respect daily limits
    
    func test_respectDailyLimits() throws {
        // Given: More cards than the daily limit
        let now = Date()
        let yesterday = Calendar.current.date(byAdding: .day, value: -1, to: now)!
        
        // Create 50 due cards
        for i in 0..<50 {
            let card = Card(context: context)
            card.id = UUID()
            card.question = "Question \(i)"
            card.answer = "Answer \(i)"
            card.nextReviewDate = yesterday
            card.learningState = LearningState.review.rawValue
            card.deck = testDeck
            card.createdAt = now
        }
        
        try context.save()
        
        // When: Fetch due cards with limit of 20
        let dueCards = try sut.fetchDueCards(deck: testDeck, limit: 20)
        
        // Then: Should respect the limit
        XCTAssertEqual(dueCards.count, 20, "Should respect daily limit of 20 cards")
        
        // When: Fetch with limit of 10
        let limitedCards = try sut.fetchDueCards(deck: testDeck, limit: 10)
        
        // Then: Should return only 10 cards
        XCTAssertEqual(limitedCards.count, 10, "Should respect smaller limit of 10 cards")
        
        // When: Fetch with very high limit
        let allCards = try sut.fetchDueCards(deck: testDeck, limit: 1000)
        
        // Then: Should return all available cards (50)
        XCTAssertEqual(allCards.count, 50, "Should return all available cards when limit is higher")
    }
    
    // MARK: - Additional Test: Fetch new cards separate from due cards
    
    func test_fetchNewCards() throws {
        // Given: Mix of new and review cards
        let now = Date()
        
        // New cards
        for i in 0..<10 {
            let card = Card(context: context)
            card.id = UUID()
            card.question = "New Question \(i)"
            card.answer = "Answer \(i)"
            card.nextReviewDate = nil
            card.learningState = LearningState.new.rawValue
            card.deck = testDeck
            card.createdAt = now
        }
        
        // Review cards
        for i in 0..<5 {
            let card = Card(context: context)
            card.id = UUID()
            card.question = "Review Question \(i)"
            card.answer = "Answer \(i)"
            card.nextReviewDate = now
            card.learningState = LearningState.review.rawValue
            card.deck = testDeck
            card.createdAt = now
        }
        
        try context.save()
        
        // When: Fetch new cards
        let newCards = try sut.fetchNewCards(deck: testDeck, limit: 100)
        
        // Then: Should return only new cards
        XCTAssertEqual(newCards.count, 10, "Should fetch all new cards")
        XCTAssertTrue(newCards.allSatisfy { $0.learningState == LearningState.new.rawValue }, "All cards should be in New state")
        
        // When: Fetch with limit
        let limitedNewCards = try sut.fetchNewCards(deck: testDeck, limit: 5)
        
        // Then: Should respect limit
        XCTAssertEqual(limitedNewCards.count, 5, "Should respect new cards daily limit")
    }
}
