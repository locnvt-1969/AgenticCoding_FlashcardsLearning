//
//  DeckServiceTests.swift
//  FlashcardsLearningTests
//
//  Created by Speckit on 2026-02-09.
//  Task: T092-T094 (Deck service tests for User Story 3)
//

import XCTest
import CoreData
@testable import FlashcardsLearning

/// Tests for DeckService CRUD operations
class DeckServiceTests: XCTestCase {
    var sut: DeckService!
    var mockPersistence: MockPersistenceController!
    var context: NSManagedObjectContext!
    
    override func setUp() {
        super.setUp()
        mockPersistence = MockPersistenceController()
        context = mockPersistence.container.viewContext
        sut = DeckService(persistenceController: mockPersistence)
    }
    
    override func tearDown() {
        sut = nil
        context = nil
        mockPersistence = nil
        super.tearDown()
    }
    
    // MARK: - T092: Create Deck Tests
    
    func test_createDeck() throws {
        // Given: Valid deck name
        let deckName = "Spanish Vocabulary"
        
        // When: Creating a deck
        let deck = try sut.createDeck(name: deckName, context: context)
        
        // Then: Deck should be created successfully
        XCTAssertNotNil(deck.id, "Deck should have an ID")
        XCTAssertEqual(deck.name, deckName, "Deck name should match input")
        XCTAssertNotNil(deck.createdAt, "Deck should have creation date")
        
        // Verify persistence
        let fetchRequest: NSFetchRequest<Deck> = Deck.fetchRequest()
        let decks = try context.fetch(fetchRequest)
        XCTAssertEqual(decks.count, 1, "Should have exactly one deck")
        XCTAssertEqual(decks.first?.name, deckName, "Persisted deck should match")
    }
    
    func test_createDeck_trimWhitespace() throws {
        // Given: Deck name with leading/trailing whitespace
        let deckName = "  Math Formulas  "
        
        // When: Creating a deck
        let deck = try sut.createDeck(name: deckName, context: context)
        
        // Then: Name should be trimmed
        XCTAssertEqual(deck.name, "Math Formulas", "Whitespace should be trimmed")
    }
    
    func test_createDeck_emptyName_throwsError() {
        // Given: Empty deck name
        let deckName = ""
        
        // When/Then: Creating deck should throw error
        XCTAssertThrowsError(try sut.createDeck(name: deckName, context: context)) { error in
            XCTAssertTrue(error is DeckServiceError, "Should throw DeckServiceError")
            XCTAssertEqual(error as? DeckServiceError, .invalidName, "Should be invalidName error")
        }
    }
    
    func test_createDeck_nameTooShort_throwsError() {
        // Given: Deck name below minimum length (if minimum > 0)
        let deckName = "" // assuming min length is 1
        
        // When/Then: Creating deck should throw error
        XCTAssertThrowsError(try sut.createDeck(name: deckName, context: context)) { error in
            XCTAssertTrue(error is DeckServiceError, "Should throw DeckServiceError")
        }
    }
    
    func test_createDeck_nameTooLong_throwsError() {
        // Given: Deck name exceeding maximum length
        let deckName = String(repeating: "A", count: 101) // assuming max length is 100
        
        // When/Then: Creating deck should throw error
        XCTAssertThrowsError(try sut.createDeck(name: deckName, context: context)) { error in
            XCTAssertTrue(error is DeckServiceError, "Should throw DeckServiceError")
            XCTAssertEqual(error as? DeckServiceError, .nameTooLong, "Should be nameTooLong error")
        }
    }
    
    // MARK: - T093: Rename Deck Tests
    
    func test_renameDeck() throws {
        // Given: Existing deck
        let originalName = "Original Name"
        let deck = try sut.createDeck(name: originalName, context: context)
        
        // When: Renaming the deck
        let newName = "Updated Name"
        try sut.updateDeck(deck, name: newName, context: context)
        
        // Then: Deck name should be updated
        XCTAssertEqual(deck.name, newName, "Deck name should be updated")
        
        // Verify persistence
        context.refresh(deck, mergeChanges: false)
        XCTAssertEqual(deck.name, newName, "Updated name should persist")
    }
    
    func test_renameDeck_invalidName_throwsError() throws {
        // Given: Existing deck
        let deck = try sut.createDeck(name: "Valid Name", context: context)
        
        // When/Then: Renaming with empty name should throw error
        XCTAssertThrowsError(try sut.updateDeck(deck, name: "", context: context)) { error in
            XCTAssertTrue(error is DeckServiceError, "Should throw DeckServiceError")
        }
        
        // Original name should remain unchanged
        XCTAssertEqual(deck.name, "Valid Name", "Name should not change on error")
    }
    
    func test_renameDeck_trimWhitespace() throws {
        // Given: Existing deck
        let deck = try sut.createDeck(name: "Original", context: context)
        
        // When: Renaming with whitespace
        try sut.updateDeck(deck, name: "  Trimmed  ", context: context)
        
        // Then: Name should be trimmed
        XCTAssertEqual(deck.name, "Trimmed", "Whitespace should be trimmed")
    }
    
    // MARK: - T094: Delete Deck Tests
    
    func test_deleteDeck_withCards() throws {
        // Given: Deck with cards
        let deck = try sut.createDeck(name: "Test Deck", context: context)
        
        // Create test cards in deck
        for i in 1...3 {
            let card = Card(context: context)
            card.id = UUID()
            card.question = "Question \(i)"
            card.answer = "Answer \(i)"
            card.deck = deck
            card.createdAt = Date()
        }
        try context.save()
        
        // Verify cards exist
        let cardCount = sut.getCardCount(for: deck)
        XCTAssertEqual(cardCount, 3, "Deck should have 3 cards")
        
        // When: Deleting deck with deleteCards = true
        try sut.deleteDeck(deck, deleteCards: true, context: context)
        
        // Then: Deck and cards should be deleted
        let fetchDeckRequest: NSFetchRequest<Deck> = Deck.fetchRequest()
        let decks = try context.fetch(fetchDeckRequest)
        XCTAssertEqual(decks.count, 0, "Deck should be deleted")
        
        let fetchCardRequest: NSFetchRequest<Card> = Card.fetchRequest()
        let cards = try context.fetch(fetchCardRequest)
        XCTAssertEqual(cards.count, 0, "Cards should be deleted with deck")
    }
    
    func test_deleteDeck_keepCards() throws {
        // Given: Deck with cards
        let deck = try sut.createDeck(name: "Test Deck", context: context)
        
        // Create test cards
        var cardIDs: [UUID] = []
        for i in 1...3 {
            let card = Card(context: context)
            card.id = UUID()
            card.question = "Question \(i)"
            card.answer = "Answer \(i)"
            card.deck = deck
            card.createdAt = Date()
            cardIDs.append(card.id!)
        }
        try context.save()
        
        // When: Deleting deck with deleteCards = false
        try sut.deleteDeck(deck, deleteCards: false, context: context)
        
        // Then: Deck should be deleted but cards should remain
        let fetchDeckRequest: NSFetchRequest<Deck> = Deck.fetchRequest()
        let decks = try context.fetch(fetchDeckRequest)
        XCTAssertEqual(decks.count, 0, "Deck should be deleted")
        
        let fetchCardRequest: NSFetchRequest<Card> = Card.fetchRequest()
        let cards = try context.fetch(fetchCardRequest)
        XCTAssertEqual(cards.count, 3, "Cards should remain after deck deletion")
        
        // Cards should become orphaned (no deck)
        for card in cards {
            XCTAssertNil(card.deck, "Card should have no deck (orphaned)")
        }
    }
    
    func test_deleteDeck_emptyDeck() throws {
        // Given: Empty deck
        let deck = try sut.createDeck(name: "Empty Deck", context: context)
        
        // When: Deleting empty deck
        try sut.deleteDeck(deck, deleteCards: true, context: context)
        
        // Then: Deck should be deleted successfully
        let fetchRequest: NSFetchRequest<Deck> = Deck.fetchRequest()
        let decks = try context.fetch(fetchRequest)
        XCTAssertEqual(decks.count, 0, "Empty deck should be deleted")
    }
    
    // MARK: - Fetch Tests
    
    func test_fetchDecks() throws {
        // Given: Multiple decks
        try sut.createDeck(name: "Zebra", context: context)
        try sut.createDeck(name: "Alpha", context: context)
        try sut.createDeck(name: "Beta", context: context)
        
        // When: Fetching all decks
        let decks = try sut.fetchDecks(context: context)
        
        // Then: Should return all decks sorted by name
        XCTAssertEqual(decks.count, 3, "Should return 3 decks")
        XCTAssertEqual(decks[0].name, "Alpha", "Should be sorted alphabetically")
        XCTAssertEqual(decks[1].name, "Beta", "Should be sorted alphabetically")
        XCTAssertEqual(decks[2].name, "Zebra", "Should be sorted alphabetically")
    }
    
    // MARK: - Statistics Tests
    
    func test_getDueCardsCount() throws {
        // Given: Deck with due and not-due cards
        let deck = try sut.createDeck(name: "Test Deck", context: context)
        
        // Create due card
        let dueCard = Card(context: context)
        dueCard.id = UUID()
        dueCard.question = "Due question"
        dueCard.answer = "Due answer"
        dueCard.deck = deck
        dueCard.nextReviewDate = Date().addingTimeInterval(-3600) // 1 hour ago
        dueCard.createdAt = Date()
        
        // Create future card
        let futureCard = Card(context: context)
        futureCard.id = UUID()
        futureCard.question = "Future question"
        futureCard.answer = "Future answer"
        futureCard.deck = deck
        futureCard.nextReviewDate = Date().addingTimeInterval(3600) // 1 hour from now
        futureCard.createdAt = Date()
        
        try context.save()
        
        // When: Getting due cards count
        let dueCount = try sut.getDueCardsCount(for: deck, context: context)
        
        // Then: Should return only due cards
        XCTAssertEqual(dueCount, 1, "Should have 1 due card")
    }
    
    func test_getNewCardsCount() throws {
        // Given: Deck with new and reviewed cards
        let deck = try sut.createDeck(name: "Test Deck", context: context)
        
        // Create new cards
        for i in 1...3 {
            let card = Card(context: context)
            card.id = UUID()
            card.question = "New question \(i)"
            card.answer = "New answer \(i)"
            card.deck = deck
            card.learningState = LearningState.new.rawValue
            card.createdAt = Date()
        }
        
        // Create reviewed card
        let reviewedCard = Card(context: context)
        reviewedCard.id = UUID()
        reviewedCard.question = "Reviewed question"
        reviewedCard.answer = "Reviewed answer"
        reviewedCard.deck = deck
        reviewedCard.learningState = LearningState.review.rawValue
        reviewedCard.createdAt = Date()
        
        try context.save()
        
        // When: Getting new cards count
        let newCount = try sut.getNewCardsCount(for: deck, context: context)
        
        // Then: Should return only new cards
        XCTAssertEqual(newCount, 3, "Should have 3 new cards")
    }
}
