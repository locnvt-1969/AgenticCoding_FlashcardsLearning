//
//  DeckListViewModelTests.swift
//  FlashcardsLearningTests
//
//  Created by Speckit on 2026-02-09.
//  Task: T096 (DeckListViewModel tests for User Story 3)
//

import XCTest
import CoreData
import Combine
@testable import FlashcardsLearning

/// Tests for DeckListViewModel
class DeckListViewModelTests: XCTestCase {
    var sut: DeckListViewModel!
    var mockPersistence: MockPersistenceController!
    var deckService: DeckService!
    var cancellables: Set<AnyCancellable>!
    
    override func setUp() {
        super.setUp()
        mockPersistence = MockPersistenceController()
        deckService = DeckService(persistenceController: mockPersistence)
        sut = DeckListViewModel(
            deckService: deckService,
            persistenceController: mockPersistence
        )
        cancellables = []
    }
    
    override func tearDown() {
        cancellables = nil
        sut = nil
        deckService = nil
        mockPersistence = nil
        super.tearDown()
    }
    
    // MARK: - T096: Load Decks With Counts Tests
    
    func test_loadDecksWithCounts() throws {
        // Given: Multiple decks with different card counts
        let deck1 = try deckService.createDeck(
            name: "Deck One",
            context: mockPersistence.container.viewContext
        )
        let deck2 = try deckService.createDeck(
            name: "Deck Two",
            context: mockPersistence.container.viewContext
        )
        let deck3 = try deckService.createDeck(
            name: "Empty Deck",
            context: mockPersistence.container.viewContext
        )
        
        // Add cards to deck1
        for i in 1...5 {
            let card = Card(context: mockPersistence.container.viewContext)
            card.id = UUID()
            card.question = "Question \(i)"
            card.answer = "Answer \(i)"
            card.deck = deck1
            card.learningState = LearningState.new.rawValue
            card.nextReviewDate = Date()
            card.createdAt = Date()
        }
        
        // Add cards to deck2 (some due, some new)
        let dueCard = Card(context: mockPersistence.container.viewContext)
        dueCard.id = UUID()
        dueCard.question = "Due Question"
        dueCard.answer = "Due Answer"
        dueCard.deck = deck2
        dueCard.learningState = LearningState.review.rawValue
        dueCard.nextReviewDate = Date().addingTimeInterval(-3600) // 1 hour ago
        dueCard.createdAt = Date()
        
        let newCard = Card(context: mockPersistence.container.viewContext)
        newCard.id = UUID()
        newCard.question = "New Question"
        newCard.answer = "New Answer"
        newCard.deck = deck2
        newCard.learningState = LearningState.new.rawValue
        newCard.nextReviewDate = Date()
        newCard.createdAt = Date()
        
        try mockPersistence.container.viewContext.save()
        
        // When: Loading decks
        sut.loadDecks()
        
        // Then: All decks should be loaded with correct counts
        XCTAssertEqual(sut.decks.count, 3, "Should load 3 decks")
        XCTAssertFalse(sut.isLoading, "Should not be loading")
        XCTAssertNil(sut.errorMessage, "Should have no errors")
        
        // Verify deck1 stats
        let stats1 = sut.getDeckStats(for: deck1)
        XCTAssertEqual(stats1.total, 5, "Deck1 should have 5 total cards")
        XCTAssertEqual(stats1.new, 5, "Deck1 should have 5 new cards")
        
        // Verify deck2 stats
        let stats2 = sut.getDeckStats(for: deck2)
        XCTAssertEqual(stats2.total, 2, "Deck2 should have 2 total cards")
        XCTAssertEqual(stats2.due, 1, "Deck2 should have 1 due card")
        XCTAssertEqual(stats2.new, 1, "Deck2 should have 1 new card")
        
        // Verify deck3 stats (empty)
        let stats3 = sut.getDeckStats(for: deck3)
        XCTAssertEqual(stats3.total, 0, "Empty deck should have 0 cards")
        XCTAssertEqual(stats3.due, 0, "Empty deck should have 0 due cards")
        XCTAssertEqual(stats3.new, 0, "Empty deck should have 0 new cards")
    }
    
    func test_loadDecks_initialLoad() {
        // Given: ViewModel initialized (setup already called loadDecks())
        
        // Then: Decks should be empty initially (no decks created yet)
        XCTAssertEqual(sut.decks.count, 0, "Should have no decks initially")
        XCTAssertFalse(sut.isLoading, "Should not be loading")
    }
    
    func test_loadDecks_sortedAlphabetically() throws {
        // Given: Decks with non-alphabetical creation order
        try deckService.createDeck(name: "Zebra", context: mockPersistence.container.viewContext)
        try deckService.createDeck(name: "Alpha", context: mockPersistence.container.viewContext)
        try deckService.createDeck(name: "Beta", context: mockPersistence.container.viewContext)
        
        // When: Loading decks
        sut.loadDecks()
        
        // Then: Decks should be sorted alphabetically
        XCTAssertEqual(sut.decks.count, 3, "Should have 3 decks")
        XCTAssertEqual(sut.decks[0].name, "Alpha", "First should be Alpha")
        XCTAssertEqual(sut.decks[1].name, "Beta", "Second should be Beta")
        XCTAssertEqual(sut.decks[2].name, "Zebra", "Third should be Zebra")
    }
    
    // MARK: - Create Deck Tests
    
    func test_createDeck() {
        // Given: Valid deck name
        let deckName = "New Deck"
        
        // When: Creating a deck
        sut.createDeck(name: deckName)
        
        // Then: Deck should be created and visible in list
        XCTAssertEqual(sut.decks.count, 1, "Should have 1 deck")
        XCTAssertEqual(sut.decks.first?.name, deckName, "Deck name should match")
        XCTAssertFalse(sut.showingCreateDeckSheet, "Sheet should be dismissed")
        XCTAssertNil(sut.errorMessage, "Should have no errors")
    }
    
    func test_createDeck_invalidName() {
        // Given: Invalid deck name (empty)
        let deckName = ""
        
        // When: Creating a deck with invalid name
        sut.createDeck(name: deckName)
        
        // Then: Error should be set, no deck created
        XCTAssertEqual(sut.decks.count, 0, "Should have no decks")
        XCTAssertNotNil(sut.errorMessage, "Should have error message")
        XCTAssertTrue(
            sut.errorMessage?.contains("Failed to create deck") ?? false,
            "Error should mention deck creation failure"
        )
    }
    
    // MARK: - Delete Deck Tests
    
    func test_deleteDeck() throws {
        // Given: Existing deck
        let deck = try deckService.createDeck(
            name: "To Delete",
            context: mockPersistence.container.viewContext
        )
        sut.loadDecks()
        XCTAssertEqual(sut.decks.count, 1, "Should have 1 deck")
        
        // When: Confirming delete and deleting
        sut.confirmDelete(deck: deck)
        XCTAssertTrue(sut.showingDeleteConfirmation, "Confirmation dialog should show")
        XCTAssertEqual(sut.deckToDelete, deck, "Deck to delete should be set")
        
        sut.deleteDeck()
        
        // Then: Deck should be deleted
        XCTAssertEqual(sut.decks.count, 0, "Should have no decks")
        XCTAssertFalse(sut.showingDeleteConfirmation, "Confirmation should be dismissed")
        XCTAssertNil(sut.deckToDelete, "Deck to delete should be cleared")
        XCTAssertNil(sut.errorMessage, "Should have no errors")
    }
    
    func test_deleteDeck_withCards() throws {
        // Given: Deck with cards
        let deck = try deckService.createDeck(
            name: "Deck With Cards",
            context: mockPersistence.container.viewContext
        )
        
        // Add cards
        for i in 1...3 {
            let card = Card(context: mockPersistence.container.viewContext)
            card.id = UUID()
            card.question = "Question \(i)"
            card.answer = "Answer \(i)"
            card.deck = deck
            card.createdAt = Date()
        }
        try mockPersistence.container.viewContext.save()
        
        sut.loadDecks()
        let stats = sut.getDeckStats(for: deck)
        XCTAssertEqual(stats.total, 3, "Deck should have 3 cards")
        
        // When: Deleting deck
        sut.confirmDelete(deck: deck)
        sut.deleteDeck()
        
        // Then: Deck and cards should be deleted
        XCTAssertEqual(sut.decks.count, 0, "Should have no decks")
        
        // Verify cards are also deleted
        let fetchRequest: NSFetchRequest<Card> = Card.fetchRequest()
        let cards = try mockPersistence.container.viewContext.fetch(fetchRequest)
        XCTAssertEqual(cards.count, 0, "Cards should be deleted with deck")
    }
    
    // MARK: - Deck Statistics Tests
    
    func test_getDeckStats_accuracy() throws {
        // Given: Deck with mixed card states
        let deck = try deckService.createDeck(
            name: "Test Deck",
            context: mockPersistence.container.viewContext
        )
        
        let context = mockPersistence.container.viewContext
        
        // Add new cards
        for i in 1...3 {
            let card = Card(context: context)
            card.id = UUID()
            card.question = "New \(i)"
            card.answer = "Answer \(i)"
            card.deck = deck
            card.learningState = LearningState.new.rawValue
            card.nextReviewDate = Date()
            card.createdAt = Date()
        }
        
        // Add due cards
        for i in 1...2 {
            let card = Card(context: context)
            card.id = UUID()
            card.question = "Due \(i)"
            card.answer = "Answer \(i)"
            card.deck = deck
            card.learningState = LearningState.review.rawValue
            card.nextReviewDate = Date().addingTimeInterval(-3600) // 1 hour ago
            card.createdAt = Date()
        }
        
        // Add future review cards
        let futureCard = Card(context: context)
        futureCard.id = UUID()
        futureCard.question = "Future"
        futureCard.answer = "Answer"
        futureCard.deck = deck
        futureCard.learningState = LearningState.review.rawValue
        futureCard.nextReviewDate = Date().addingTimeInterval(86400) // tomorrow
        futureCard.createdAt = Date()
        
        try context.save()
        
        // When: Getting deck statistics
        let stats = sut.getDeckStats(for: deck)
        
        // Then: Statistics should be accurate
        XCTAssertEqual(stats.total, 6, "Should have 6 total cards")
        XCTAssertEqual(stats.due, 2, "Should have 2 due cards")
        XCTAssertEqual(stats.new, 3, "Should have 3 new cards")
    }
    
    // MARK: - Refresh Tests
    
    func test_loadDecks_refreshesList() throws {
        // Given: Initial decks loaded
        try deckService.createDeck(name: "Initial", context: mockPersistence.container.viewContext)
        sut.loadDecks()
        XCTAssertEqual(sut.decks.count, 1, "Should have 1 deck")
        
        // Create another deck directly
        try deckService.createDeck(name: "Added", context: mockPersistence.container.viewContext)
        
        // When: Refreshing
        sut.loadDecks()
        
        // Then: New deck should appear
        XCTAssertEqual(sut.decks.count, 2, "Should have 2 decks after refresh")
    }
}
