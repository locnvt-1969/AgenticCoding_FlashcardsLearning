//
//  StatisticsServiceTests.swift
//  FlashcardsLearningTests
//
//  Created by Speckit on 2026-02-09.
//  Task: T112-T115 (Statistics service tests for User Story 4)
//

import XCTest
import CoreData
@testable import FlashcardsLearning

/// Tests for StatisticsService
class StatisticsServiceTests: XCTestCase {
    var sut: StatisticsService!
    var mockPersistence: MockPersistenceController!
    var context: NSManagedObjectContext!
    var statistics: Statistics!
    
    override func setUp() {
        super.setUp()
        mockPersistence = MockPersistenceController()
        context = mockPersistence.container.viewContext
        sut = StatisticsServiceImpl(persistenceController: mockPersistence)
        
        // Create statistics entity
        statistics = Statistics(context: context)
        statistics.id = UUID()
        statistics.totalCardsStudied = 0
        statistics.totalReviews = 0
        statistics.currentStreak = 0
        statistics.longestStreak = 0
        statistics.lastStudyDate = nil
        
        try? context.save()
    }
    
    override func tearDown() {
        statistics = nil
        sut = nil
        context = nil
        mockPersistence = nil
        super.tearDown()
    }
    
    // MARK: - T112: Calculate Streak Tests
    
    func test_calculateStreak_continuousStudy() throws {
        // Given: Study dates for consecutive days
        let today = Date()
        let yesterday = Calendar.current.date(byAdding: .day, value: -1, to: today)!
        let twoDaysAgo = Calendar.current.date(byAdding: .day, value: -2, to: today)!
        
        // Set last study date to yesterday
        statistics.lastStudyDate = yesterday
        statistics.currentStreak = 2
        
        // When: Calculating streak with today's study
        let streak = try sut.calculateStreak(lastStudyDate: yesterday, newStudyDate: today)
        
        // Then: Streak should increment
        XCTAssertEqual(streak, 3, "Streak should increment for consecutive days")
    }
    
    func test_calculateStreak_missedDay_resetsToOne() throws {
        // Given: Last study was 5 days ago
        let today = Date()
        let fiveDaysAgo = Calendar.current.date(byAdding: .day, value: -5, to: today)!
        
        statistics.lastStudyDate = fiveDaysAgo
        statistics.currentStreak = 10
        
        // When: Calculating streak after missing days
        let streak = try sut.calculateStreak(lastStudyDate: fiveDaysAgo, newStudyDate: today)
        
        // Then: Streak should reset to 1
        XCTAssertEqual(streak, 1, "Streak should reset to 1 after missing days")
    }
    
    func test_calculateStreak_sameDayStudy() throws {
        // Given: Studying multiple times on same day
        let today = Date()
        
        statistics.lastStudyDate = today
        statistics.currentStreak = 5
        
        // When: Studying again on same day
        let streak = try sut.calculateStreak(lastStudyDate: today, newStudyDate: today)
        
        // Then: Streak should remain same
        XCTAssertEqual(streak, 5, "Streak should not change for same-day study")
    }
    
    func test_calculateStreak_firstStudy() throws {
        // Given: No previous study date
        let today = Date()
        statistics.lastStudyDate = nil
        statistics.currentStreak = 0
        
        // When: First study session
        let streak = try sut.calculateStreak(lastStudyDate: nil, newStudyDate: today)
        
        // Then: Streak should be 1
        XCTAssertEqual(streak, 1, "First study should set streak to 1")
    }
    
    // MARK: - T113: Update Totals Tests
    
    func test_updateTotals() throws {
        // Given: Statistics with initial values
        statistics.totalCardsStudied = 10
        statistics.totalReviews = 50
        try context.save()
        
        // When: Updating with new session data
        let cardsStudied = 5
        let reviews = 7
        try sut.updateTotals(statistics: statistics, cardsStudied: cardsStudied, reviews: reviews, context: context)
        
        // Then: Totals should be incremented
        XCTAssertEqual(statistics.totalCardsStudied, 15, "Total cards should increment by 5")
        XCTAssertEqual(statistics.totalReviews, 57, "Total reviews should increment by 7")
    }
    
    func test_updateTotals_firstSession() throws {
        // Given: New statistics entity
        let newStats = Statistics(context: context)
        newStats.id = UUID()
        newStats.totalCardsStudied = 0
        newStats.totalReviews = 0
        
        // When: First session
        try sut.updateTotals(statistics: newStats, cardsStudied: 10, reviews: 10, context: context)
        
        // Then: Values should match session
        XCTAssertEqual(newStats.totalCardsStudied, 10)
        XCTAssertEqual(newStats.totalReviews, 10)
    }
    
    // MARK: - T114: Review Forecast Tests
    
    func test_reviewForecast() throws {
        // Given: Cards with various review dates
        let deck = Deck(context: context)
        deck.id = UUID()
        deck.name = "Test Deck"
        deck.createdAt = Date()
        
        let today = Date()
        let tomorrow = Calendar.current.date(byAdding: .day, value: 1, to: today)!
        let in3Days = Calendar.current.date(byAdding: .day, value: 3, to: today)!
        let in7Days = Calendar.current.date(byAdding: .day, value: 7, to: today)!
        
        // Card due today
        let card1 = Card(context: context)
        card1.id = UUID()
        card1.question = "Q1"
        card1.answer = "A1"
        card1.deck = deck
        card1.nextReviewDate = today
        card1.learningState = LearningState.review.rawValue
        card1.createdAt = Date()
        
        // Card due tomorrow
        let card2 = Card(context: context)
        card2.id = UUID()
        card2.question = "Q2"
        card2.answer = "A2"
        card2.deck = deck
        card2.nextReviewDate = tomorrow
        card2.learningState = LearningState.review.rawValue
        card2.createdAt = Date()
        
        // Card due in 3 days
        let card3 = Card(context: context)
        card3.id = UUID()
        card3.question = "Q3"
        card3.answer = "A3"
        card3.deck = deck
        card3.nextReviewDate = in3Days
        card3.learningState = LearningState.review.rawValue
        card3.createdAt = Date()
        
        // Card due in 7 days (beyond forecast window)
        let card4 = Card(context: context)
        card4.id = UUID()
        card4.question = "Q4"
        card4.answer = "A4"
        card4.deck = deck
        card4.nextReviewDate = in7Days
        card4.learningState = LearningState.review.rawValue
        card4.createdAt = Date()
        
        try context.save()
        
        // When: Generating 7-day forecast
        let forecast = try sut.generateReviewForecast(days: 7, context: context)
        
        // Then: Should return correct forecast
        XCTAssertEqual(forecast.count, 7, "Should have 7 days forecast")
        XCTAssertGreaterThanOrEqual(forecast[0], 1, "Day 0 (today) should have at least 1 card")
        XCTAssertGreaterThanOrEqual(forecast[1], 1, "Day 1 (tomorrow) should have at least 1 card")
        XCTAssertGreaterThanOrEqual(forecast[3], 1, "Day 3 should have at least 1 card")
    }
    
    // MARK: - T115: Cards Breakdown Tests
    
    func test_cardsBreakdown() throws {
        // Given: Cards in various learning states
        let deck = Deck(context: context)
        deck.id = UUID()
        deck.name = "Test Deck"
        deck.createdAt = Date()
        
        // Create cards in different states
        // 3 new cards
        for i in 1...3 {
            let card = Card(context: context)
            card.id = UUID()
            card.question = "New \(i)"
            card.answer = "Answer \(i)"
            card.deck = deck
            card.learningState = LearningState.new.rawValue
            card.createdAt = Date()
        }
        
        // 5 learning cards
        for i in 1...5 {
            let card = Card(context: context)
            card.id = UUID()
            card.question = "Learning \(i)"
            card.answer = "Answer \(i)"
            card.deck = deck
            card.learningState = LearningState.learning.rawValue
            card.createdAt = Date()
        }
        
        // 7 review cards
        for i in 1...7 {
            let card = Card(context: context)
            card.id = UUID()
            card.question = "Review \(i)"
            card.answer = "Answer \(i)"
            card.deck = deck
            card.learningState = LearningState.review.rawValue
            card.createdAt = Date()
        }
        
        // 2 mastered cards
        for i in 1...2 {
            let card = Card(context: context)
            card.id = UUID()
            card.question = "Mastered \(i)"
            card.answer = "Answer \(i)"
            card.deck = deck
            card.learningState = LearningState.mastered.rawValue
            card.createdAt = Date()
        }
        
        try context.save()
        
        // When: Fetching cards breakdown
        let breakdown = try sut.fetchCardsBreakdown(context: context)
        
        // Then: Counts should match
        XCTAssertEqual(breakdown.new, 3, "Should have 3 new cards")
        XCTAssertEqual(breakdown.learning, 5, "Should have 5 learning cards")
        XCTAssertEqual(breakdown.review, 7, "Should have 7 review cards")
        XCTAssertEqual(breakdown.mastered, 2, "Should have 2 mastered cards")
        XCTAssertEqual(breakdown.total, 17, "Should have 17 total cards")
    }
}
