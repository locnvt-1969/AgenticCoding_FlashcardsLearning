//
//  CardServiceTests.swift
//  FlashcardsLearningTests
//
//  Created by Speckit on 2026-02-08.
//  Task: T027-T030 (Service Tests for User Story 1)
//

import XCTest
import CoreData
@testable import FlashcardsLearning

class CardServiceTests: XCTestCase {
    var mockPersistence: MockPersistenceController!
    var cardService: CardService!
    var testDeck: Deck!
    
    override func setUp() {
        super.setUp()
        mockPersistence = MockPersistenceController(inMemory: true)
        cardService = CardService(persistenceController: mockPersistence)
        
        // Create test deck
        testDeck = Deck(context: mockPersistence.container.viewContext)
        testDeck.id = UUID()
        testDeck.name = "Test Deck"
        testDeck.createdAt = Date()
        
        try? mockPersistence.container.viewContext.save()
    }
    
    override func tearDown() {
        mockPersistence.clearAllData()
        cardService = nil
        testDeck = nil
        mockPersistence = nil
        super.tearDown()
    }
    
    // MARK: - T027: Test Create Card
    
    func test_createCard() throws {
        // Given
        let question = "What is the capital of France?"
        let answer = "Paris"
        
        // When
        let card = try cardService.createCard(
            question: question,
            answer: answer,
            deck: testDeck,
            context: mockPersistence.container.viewContext
        )
        
        // Then
        XCTAssertNotNil(card.id, "Card should have an ID")
        XCTAssertEqual(card.question, question, "Question should match input")
        XCTAssertEqual(card.answer, answer, "Answer should match input")
        XCTAssertEqual(card.deck, testDeck, "Card should be associated with test deck")
        XCTAssertEqual(card.learningState, "New", "New card should have 'New' learning state")
        XCTAssertEqual(card.easeFactor, Constants.defaultEaseFactor, "New card should have default ease factor")
        XCTAssertEqual(card.intervalDays, 0, "New card should have 0 interval")
        XCTAssertEqual(card.repetitions, 0, "New card should have 0 repetitions")
        XCTAssertNotNil(card.createdAt, "Card should have creation date")
        XCTAssertNotNil(card.nextReviewDate, "Card should have next review date")
        
        // Verify card is saved to context
        let fetchedCards = mockPersistence.fetchAll(Card.self)
        XCTAssertEqual(fetchedCards.count, 1, "Should have exactly 1 card in database")
    }
    
    func test_createCard_withEmptyQuestion_shouldThrowError() {
        // Given
        let emptyQuestion = ""
        let answer = "Valid answer"
        
        // When/Then
        XCTAssertThrowsError(
            try cardService.createCard(
                question: emptyQuestion,
                answer: answer,
                deck: testDeck,
                context: mockPersistence.container.viewContext
            ),
            "Creating card with empty question should throw error"
        ) { error in
            XCTAssertTrue(
                error is CardServiceError,
                "Error should be CardServiceError type"
            )
        }
    }
    
    func test_createCard_withEmptyAnswer_shouldThrowError() {
        // Given
        let question = "Valid question"
        let emptyAnswer = ""
        
        // When/Then
        XCTAssertThrowsError(
            try cardService.createCard(
                question: question,
                answer: emptyAnswer,
                deck: testDeck,
                context: mockPersistence.container.viewContext
            ),
            "Creating card with empty answer should throw error"
        )
    }
    
    func test_createCard_withTooLongText_shouldThrowError() {
        // Given
        let tooLongQuestion = String(repeating: "A", count: Constants.maxCardTextLength + 1)
        let answer = "Valid answer"
        
        // When/Then
        XCTAssertThrowsError(
            try cardService.createCard(
                question: tooLongQuestion,
                answer: answer,
                deck: testDeck,
                context: mockPersistence.container.viewContext
            ),
            "Creating card with text exceeding max length should throw error"
        )
    }
    
    // MARK: - T028: Test Fetch Cards
    
    func test_fetchCards() throws {
        // Given: Create test cards
        let card1 = try cardService.createCard(
            question: "Question 1",
            answer: "Answer 1",
            deck: testDeck,
            context: mockPersistence.container.viewContext
        )
        let card2 = try cardService.createCard(
            question: "Question 2",
            answer: "Answer 2",
            deck: testDeck,
            context: mockPersistence.container.viewContext
        )
        
        // When
        let fetchedCards = try cardService.fetchCards(
            for: testDeck,
            context: mockPersistence.container.viewContext
        )
        
        // Then
        XCTAssertEqual(fetchedCards.count, 2, "Should fetch 2 cards")
        XCTAssertTrue(
            fetchedCards.contains(where: { $0.id == card1.id }),
            "Fetched cards should contain card1"
        )
        XCTAssertTrue(
            fetchedCards.contains(where: { $0.id == card2.id }),
            "Fetched cards should contain card2"
        )
    }
    
    func test_fetchCards_fromEmptyDeck_shouldReturnEmptyArray() throws {
        // Given: Empty deck with no cards
        
        // When
        let fetchedCards = try cardService.fetchCards(
            for: testDeck,
            context: mockPersistence.container.viewContext
        )
        
        // Then
        XCTAssertTrue(fetchedCards.isEmpty, "Should return empty array for deck with no cards")
    }
    
    func test_fetchCards_shouldBeSortedByCreationDate() throws {
        // Given: Create cards with different dates
        let oldCard = try cardService.createCard(
            question: "Old",
            answer: "Old answer",
            deck: testDeck,
            context: mockPersistence.container.viewContext
        )
        oldCard.createdAt = Date().addingTimeInterval(-3600) // 1 hour ago
        
        let newCard = try cardService.createCard(
            question: "New",
            answer: "New answer",
            deck: testDeck,
            context: mockPersistence.container.viewContext
        )
        
        try mockPersistence.container.viewContext.save()
        
        // When
        let fetchedCards = try cardService.fetchCards(
            for: testDeck,
            context: mockPersistence.container.viewContext
        )
        
        // Then
        XCTAssertEqual(fetchedCards.first?.id, newCard.id, "Newest card should be first")
        XCTAssertEqual(fetchedCards.last?.id, oldCard.id, "Oldest card should be last")
    }
    
    // MARK: - T029: Test Update Card
    
    func test_updateCard() throws {
        // Given: Create a card
        let card = try cardService.createCard(
            question: "Original question",
            answer: "Original answer",
            deck: testDeck,
            context: mockPersistence.container.viewContext
        )
        
        let newQuestion = "Updated question"
        let newAnswer = "Updated answer"
        
        // When
        try cardService.updateCard(
            card,
            question: newQuestion,
            answer: newAnswer,
            context: mockPersistence.container.viewContext
        )
        
        // Then
        XCTAssertEqual(card.question, newQuestion, "Question should be updated")
        XCTAssertEqual(card.answer, newAnswer, "Answer should be updated")
        
        // Verify changes are persisted
        let fetchedCard = try XCTUnwrap(
            mockPersistence.fetchAll(Card.self).first,
            "Card should exist in database"
        )
        XCTAssertEqual(fetchedCard.question, newQuestion)
        XCTAssertEqual(fetchedCard.answer, newAnswer)
    }
    
    func test_updateCard_withInvalidData_shouldThrowError() throws {
        // Given
        let card = try cardService.createCard(
            question: "Original",
            answer: "Original",
            deck: testDeck,
            context: mockPersistence.container.viewContext
        )
        
        // When/Then
        XCTAssertThrowsError(
            try cardService.updateCard(
                card,
                question: "", // Empty question
                answer: "Valid answer",
                context: mockPersistence.container.viewContext
            ),
            "Updating with empty question should throw error"
        )
        
        // Verify original data is unchanged
        XCTAssertEqual(card.question, "Original", "Original question should be preserved")
    }
    
    // MARK: - T030: Test Delete Card
    
    func test_deleteCard() throws {
        // Given: Create a card
        let card = try cardService.createCard(
            question: "To be deleted",
            answer: "Delete me",
            deck: testDeck,
            context: mockPersistence.container.viewContext
        )
        
        let cardId = card.id
        
        // When
        try cardService.deleteCard(
            card,
            context: mockPersistence.container.viewContext
        )
        
        // Then
        let fetchedCards = mockPersistence.fetchAll(Card.self)
        XCTAssertTrue(fetchedCards.isEmpty, "Card should be deleted from database")
        XCTAssertFalse(
            fetchedCards.contains(where: { $0.id == cardId }),
            "Deleted card should not exist"
        )
    }
    
    func test_deleteCard_shouldRemoveFromDeckRelationship() throws {
        // Given
        let card = try cardService.createCard(
            question: "Question",
            answer: "Answer",
            deck: testDeck,
            context: mockPersistence.container.viewContext
        )
        
        // Verify card is in deck
        XCTAssertTrue(
            testDeck.cards?.contains(card) ?? false,
            "Card should be in deck's cards relationship"
        )
        
        // When
        try cardService.deleteCard(
            card,
            context: mockPersistence.container.viewContext
        )
        
        // Then
        XCTAssertFalse(
            testDeck.cards?.contains(card) ?? false,
            "Card should be removed from deck's cards relationship"
        )
    }
    
    // MARK: - T095: Test Move Card Between Decks
    
    func test_moveCardBetweenDecks() throws {
        // Given: Card in original deck
        let card = try cardService.createCard(
            question: "Test Question",
            answer: "Test Answer",
            deck: testDeck,
            context: mockPersistence.container.viewContext
        )
        
        XCTAssertEqual(card.deck, testDeck, "Card should be in original deck")
        
        // Create target deck
        let targetDeck = Deck(context: mockPersistence.container.viewContext)
        targetDeck.id = UUID()
        targetDeck.name = "Target Deck"
        targetDeck.createdAt = Date()
        try mockPersistence.container.viewContext.save()
        
        // When: Moving card to target deck
        try cardService.moveCard(
            card,
            to: targetDeck,
            context: mockPersistence.container.viewContext
        )
        
        // Then: Card should be in target deck
        XCTAssertEqual(card.deck, targetDeck, "Card should be in target deck")
        XCTAssertTrue(
            targetDeck.cards?.contains(card) ?? false,
            "Target deck should contain card"
        )
        XCTAssertFalse(
            testDeck.cards?.contains(card) ?? false,
            "Original deck should not contain card"
        )
    }
    
    func test_moveCard_toNilDeck() throws {
        // Given: Card in a deck
        let card = try cardService.createCard(
            question: "Test Question",
            answer: "Test Answer",
            deck: testDeck,
            context: mockPersistence.container.viewContext
        )
        
        // When: Moving card to nil (orphan the card)
        try cardService.moveCard(
            card,
            to: nil,
            context: mockPersistence.container.viewContext
        )
        
        // Then: Card should have no deck
        XCTAssertNil(card.deck, "Card should be orphaned (no deck)")
        XCTAssertFalse(
            testDeck.cards?.contains(card) ?? false,
            "Original deck should not contain card"
        )
    }
}

// MARK: - Service Error Types

enum CardServiceError: Error {
    case invalidQuestion
    case invalidAnswer
    case textTooLong
    case saveFailed
}
