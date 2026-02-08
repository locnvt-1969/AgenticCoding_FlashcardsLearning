//
//  SpacedRepetitionServiceTests.swift
//  FlashcardsLearningTests
//
//  Created on 2026-02-08.
//  Tests for SpacedRepetitionService implementing SM-2 algorithm
//

import XCTest
import CoreData
@testable import FlashcardsLearning

final class SpacedRepetitionServiceTests: XCTestCase {
    var sut: SpacedRepetitionService!
    var mockPersistence: MockPersistenceController!
    var context: NSManagedObjectContext!
    
    override func setUp() {
        super.setUp()
        mockPersistence = MockPersistenceController(inMemory: true)
        context = mockPersistence.container.viewContext
        sut = SpacedRepetitionServiceImpl(persistenceController: mockPersistence)
    }
    
    override func tearDown() {
        mockPersistence = nil
        context = nil
        sut = nil
        super.tearDown()
    }
    
    // MARK: - T055: Test Case 1 - New card with Good ratings
    
    func test_newCardWithGoodRatings() throws {
        // Given: New card with default SM-2 parameters
        let card = Card(context: context)
        card.id = UUID()
        card.question = "Test Question"
        card.answer = "Test Answer"
        card.easeFactor = 2.5
        card.intervalDays = 0
        card.repetitions = 0
        card.learningState = LearningState.new.rawValue
        card.createdAt = Date()
        
        // When: Rate Good → interval = 1 day, EF = 2.5, reps = 1
        let result1 = try sut.calculateNextReview(card: card, rating: .good)
        XCTAssertEqual(result1.intervalDays, 1, "First Good rating should give 1 day interval")
        XCTAssertEqual(result1.easeFactor, 2.5, accuracy: 0.01, "EF should remain 2.5")
        XCTAssertEqual(result1.repetitions, 1, "Repetitions should be 1")
        XCTAssertEqual(result1.learningState, .learning, "State should transition to Learning")
        
        // Update card with first result
        card.intervalDays = result1.intervalDays
        card.easeFactor = result1.easeFactor
        card.repetitions = result1.repetitions
        card.learningState = result1.learningState.rawValue
        
        // When: Rate Good again → interval = 6 days, EF = 2.5, reps = 2
        let result2 = try sut.calculateNextReview(card: card, rating: .good)
        XCTAssertEqual(result2.intervalDays, 6, "Second Good rating should give 6 days interval")
        XCTAssertEqual(result2.easeFactor, 2.5, accuracy: 0.01, "EF should remain 2.5")
        XCTAssertEqual(result2.repetitions, 2, "Repetitions should be 2")
        XCTAssertEqual(result2.learningState, .review, "State should transition to Review")
        
        // Update card with second result
        card.intervalDays = result2.intervalDays
        card.easeFactor = result2.easeFactor
        card.repetitions = result2.repetitions
        card.learningState = result2.learningState.rawValue
        
        // When: Rate Good third time → interval = 15 days (6 * 2.5)
        let result3 = try sut.calculateNextReview(card: card, rating: .good)
        XCTAssertEqual(result3.intervalDays, 15, "Third Good rating should give 15 days interval (6 * 2.5)")
        XCTAssertEqual(result3.easeFactor, 2.5, accuracy: 0.01, "EF should remain 2.5")
        XCTAssertEqual(result3.repetitions, 3, "Repetitions should be 3")
        
        // Update card with third result
        card.intervalDays = result3.intervalDays
        card.easeFactor = result3.easeFactor
        card.repetitions = result3.repetitions
        
        // When: Rate Good fourth time → interval = 37 days (15 * 2.5)
        let result4 = try sut.calculateNextReview(card: card, rating: .good)
        XCTAssertEqual(result4.intervalDays, 37, "Fourth Good rating should give 37 days interval (15 * 2.5)")
        XCTAssertEqual(result4.easeFactor, 2.5, accuracy: 0.01, "EF should remain 2.5")
        XCTAssertEqual(result4.repetitions, 4, "Repetitions should be 4")
    }
    
    // MARK: - T056: Test Case 2 - Card with failure
    
    func test_cardWithFailure() throws {
        // Given: Card with interval = 15 days, EF = 2.5, reps = 3
        let card = Card(context: context)
        card.id = UUID()
        card.question = "Test Question"
        card.answer = "Test Answer"
        card.intervalDays = 15
        card.easeFactor = 2.5
        card.repetitions = 3
        card.learningState = LearningState.review.rawValue
        card.createdAt = Date()
        
        // When: Rate Again (failure)
        let result = try sut.calculateNextReview(card: card, rating: .again)
        
        // Then: interval = 1 day, EF decreased, reps reset to 0
        XCTAssertEqual(result.intervalDays, 1, "Again rating should reset interval to 1 day")
        XCTAssertLessThan(result.easeFactor, 2.5, "EF should decrease after failure")
        XCTAssertEqual(result.easeFactor, 2.3, accuracy: 0.01, "EF should be approximately 2.3")
        XCTAssertEqual(result.repetitions, 0, "Repetitions should reset to 0")
        XCTAssertEqual(result.learningState, .learning, "State should revert to Learning")
    }
    
    // MARK: - T057: Test Case 3 - Easy answers boost interval
    
    func test_easyAnswersBoostInterval() throws {
        // Given: Card with interval = 6 days, EF = 2.5, reps = 2
        let card = Card(context: context)
        card.id = UUID()
        card.question = "Test Question"
        card.answer = "Test Answer"
        card.intervalDays = 6
        card.easeFactor = 2.5
        card.repetitions = 2
        card.learningState = LearningState.review.rawValue
        card.createdAt = Date()
        
        // When: Rate Easy
        let result = try sut.calculateNextReview(card: card, rating: .easy)
        
        // Then: interval should be boosted (6 * 2.5 * 1.3 = 19.5 ≈ 20 days)
        XCTAssertGreaterThan(result.intervalDays, 15, "Easy rating should boost interval beyond Good")
        XCTAssertEqual(result.intervalDays, 19, accuracy: 1, "Easy interval should be ~20 days")
        XCTAssertGreaterThan(result.easeFactor, 2.5, "EF should increase with Easy rating")
        XCTAssertEqual(result.easeFactor, 2.6, accuracy: 0.01, "EF should increase to ~2.6")
        XCTAssertEqual(result.repetitions, 3, "Repetitions should increment")
    }
    
    // MARK: - T058: Test Case 4 - Hard answers decrease ease
    
    func test_hardAnswersDecreaseEase() throws {
        // Given: Card with interval = 15 days, EF = 2.5, reps = 3
        let card = Card(context: context)
        card.id = UUID()
        card.question = "Test Question"
        card.answer = "Test Answer"
        card.intervalDays = 15
        card.easeFactor = 2.5
        card.repetitions = 3
        card.learningState = LearningState.review.rawValue
        card.createdAt = Date()
        
        // When: Rate Hard
        let result = try sut.calculateNextReview(card: card, rating: .hard)
        
        // Then: interval resets to 1 day, EF decreases
        XCTAssertEqual(result.intervalDays, 1, "Hard rating should reset interval to 1 day")
        XCTAssertLessThan(result.easeFactor, 2.5, "EF should decrease with Hard rating")
        XCTAssertEqual(result.easeFactor, 2.3, accuracy: 0.05, "EF should decrease to ~2.3-2.4")
        XCTAssertEqual(result.repetitions, 0, "Repetitions should reset to 0")
        XCTAssertEqual(result.learningState, .learning, "State should revert to Learning")
    }
    
    // MARK: - T059: Ease Factor capping at 1.3 minimum
    
    func test_easeFactor_capped_at_1_3() throws {
        // Given: Card with very low EF close to minimum
        let card = Card(context: context)
        card.id = UUID()
        card.question = "Test Question"
        card.answer = "Test Answer"
        card.easeFactor = 1.35
        card.intervalDays = 5
        card.repetitions = 2
        card.learningState = LearningState.review.rawValue
        card.createdAt = Date()
        
        // When: Rate Again multiple times to try to push EF below 1.3
        let result1 = try sut.calculateNextReview(card: card, rating: .again)
        XCTAssertGreaterThanOrEqual(result1.easeFactor, 1.3, "EF should not go below 1.3")
        
        // Update card and try again
        card.easeFactor = result1.easeFactor
        card.intervalDays = result1.intervalDays
        card.repetitions = result1.repetitions
        
        let result2 = try sut.calculateNextReview(card: card, rating: .again)
        XCTAssertGreaterThanOrEqual(result2.easeFactor, 1.3, "EF should be capped at minimum 1.3")
        XCTAssertEqual(result2.easeFactor, 1.3, accuracy: 0.01, "EF should equal 1.3 when capped")
    }
    
    // MARK: - T060: Interval capping at 365 days maximum
    
    func test_interval_capped_at_365_days() throws {
        // Given: Card with large interval and high EF
        let card = Card(context: context)
        card.id = UUID()
        card.question = "Test Question"
        card.answer = "Test Answer"
        card.easeFactor = 2.8
        card.intervalDays = 200
        card.repetitions = 10
        card.learningState = LearningState.mastered.rawValue
        card.createdAt = Date()
        
        // When: Rate Easy to try to create interval > 365 days (200 * 2.8 * 1.3 = 728)
        let result = try sut.calculateNextReview(card: card, rating: .easy)
        
        // Then: Interval should be capped at 365 days
        XCTAssertLessThanOrEqual(result.intervalDays, 365, "Interval should not exceed 365 days")
        XCTAssertEqual(result.intervalDays, 365, "Interval should be capped at exactly 365 days")
    }
    
    // MARK: - T061: Deterministic behavior - same inputs produce same outputs
    
    func test_deterministic_same_inputs_same_outputs() throws {
        // Given: Two identical cards
        let card1 = Card(context: context)
        card1.id = UUID()
        card1.question = "Test Question"
        card1.answer = "Test Answer"
        card1.easeFactor = 2.5
        card1.intervalDays = 10
        card1.repetitions = 3
        card1.learningState = LearningState.review.rawValue
        card1.createdAt = Date()
        
        let card2 = Card(context: context)
        card2.id = UUID()
        card2.question = "Test Question 2"
        card2.answer = "Test Answer 2"
        card2.easeFactor = 2.5  // Same as card1
        card2.intervalDays = 10  // Same as card1
        card2.repetitions = 3  // Same as card1
        card2.learningState = LearningState.review.rawValue
        card2.createdAt = Date()
        
        // When: Rate both cards with same rating
        let result1 = try sut.calculateNextReview(card: card1, rating: .good)
        let result2 = try sut.calculateNextReview(card: card2, rating: .good)
        
        // Then: Results should be identical
        XCTAssertEqual(result1.intervalDays, result2.intervalDays, "Same inputs should produce same interval")
        XCTAssertEqual(result1.easeFactor, result2.easeFactor, accuracy: 0.001, "Same inputs should produce same EF")
        XCTAssertEqual(result1.repetitions, result2.repetitions, "Same inputs should produce same repetitions")
        XCTAssertEqual(result1.learningState, result2.learningState, "Same inputs should produce same state")
        
        // Test with different rating
        let result3 = try sut.calculateNextReview(card: card1, rating: .easy)
        let result4 = try sut.calculateNextReview(card: card2, rating: .easy)
        
        XCTAssertEqual(result3.intervalDays, result4.intervalDays, "Same inputs with Easy should also be deterministic")
        XCTAssertEqual(result3.easeFactor, result4.easeFactor, accuracy: 0.001, "EF should be deterministic for Easy")
    }
}
