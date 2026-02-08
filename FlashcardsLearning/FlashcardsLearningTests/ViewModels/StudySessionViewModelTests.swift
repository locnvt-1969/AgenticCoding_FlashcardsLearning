//
//  StudySessionViewModelTests.swift
//  FlashcardsLearningTests
//
//  Created on 2026-02-08.
//  Tests for StudySessionViewModel including rating functionality
//

import XCTest
import CoreData
import Combine
@testable import FlashcardsLearning

final class StudySessionViewModelTests: XCTestCase {
    var sut: StudySessionViewModel!
    var mockPersistence: MockPersistenceController!
    var context: NSManagedObjectContext!
    var cardService: CardService!
    var spacedRepetitionService: SpacedRepetitionService!
    var reviewQueueService: ReviewQueueService!
    var testDeck: Deck!
    var cancellables: Set<AnyCancellable>!
    
    override func setUp() {
        super.setUp()
        mockPersistence = MockPersistenceController(inMemory: true)
        context = mockPersistence.container.viewContext
        cardService = CardService(persistenceController: mockPersistence)
        spacedRepetitionService = SpacedRepetitionServiceImpl(persistenceController: mockPersistence)
        reviewQueueService = ReviewQueueServiceImpl(persistenceController: mockPersistence)
        cancellables = []
        
        // Create test deck
        testDeck = Deck(context: context)
        testDeck.id = UUID()
        testDeck.name = "Test Deck"
        testDeck.createdAt = Date()
        try? context.save()
        
        sut = StudySessionViewModel(
            deck: testDeck,
            cardService: cardService,
            spacedRepetitionService: spacedRepetitionService,
            reviewQueueService: reviewQueueService,
            context: context
        )
    }
    
    override func tearDown() {
        cancellables = nil
        sut = nil
        cardService = nil
        spacedRepetitionService = nil
        reviewQueueService = nil
        testDeck = nil
        mockPersistence = nil
        context = nil
        super.tearDown()
    }
    
    // MARK: - T034: Test starting session loads first card
    
    func test_startSessionLoadsFirstCard() throws {
        // Given: Deck with cards
        let card1 = try cardService.createCard(
            question: "Question 1",
            answer: "Answer 1",
            deckId: testDeck.id!
        )
        
        let card2 = try cardService.createCard(
            question: "Question 2",
            answer: "Answer 2",
            deckId: testDeck.id!
        )
        
        // When: Start session
        try sut.startSession()
        
        // Then: Current card should be loaded
        XCTAssertNotNil(sut.currentCard, "Current card should be loaded")
        XCTAssertFalse(sut.isAnswerRevealed, "Answer should not be revealed initially")
        XCTAssertEqual(sut.sessionState, .active, "Session should be active")
    }
    
    // MARK: - T035: Test revealing answer changes state
    
    func test_revealAnswerChangesState() throws {
        // Given: Started session with a card
        let card = try cardService.createCard(
            question: "Test Question",
            answer: "Test Answer",
            deckId: testDeck.id!
        )
        
        try sut.startSession()
        XCTAssertFalse(sut.isAnswerRevealed, "Answer should not be revealed initially")
        
        // When: Reveal answer
        sut.revealAnswer()
        
        // Then: Answer should be revealed
        XCTAssertTrue(sut.isAnswerRevealed, "Answer should be revealed after calling revealAnswer()")
    }
    
    // MARK: - T065: Test rating card updates interval
    
    func test_rateCardUpdatesInterval() throws {
        // Given: Session with a new card
        let card = try cardService.createCard(
            question: "Test Question",
            answer: "Test Answer",
            deckId: testDeck.id!
        )
        
        try sut.startSession()
        sut.revealAnswer()
        
        // Verify initial state
        XCTAssertEqual(card.intervalDays, 0, "New card should have 0 interval")
        XCTAssertEqual(card.repetitions, 0, "New card should have 0 repetitions")
        
        // When: Rate card as Good
        let expectation = XCTestExpectation(description: "Card rated")
        
        try sut.rateCard(.good)
        
        // Allow async operations to complete
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            // Then: Card should be updated with new interval
            self.context.refresh(card, mergeChanges: true)
            
            XCTAssertGreaterThan(card.intervalDays, 0, "Interval should be updated after rating")
            XCTAssertEqual(card.intervalDays, 1, "First Good rating should give 1 day interval")
            XCTAssertEqual(card.repetitions, 1, "Repetitions should be incremented")
            XCTAssertNotNil(card.nextReviewDate, "Next review date should be set")
            XCTAssertNotNil(card.lastReviewedAt, "Last reviewed date should be set")
            
            expectation.fulfill()
        }
        
        wait(for: [expectation], timeout: 2.0)
    }
    
    // MARK: - T066: Test rating card creates review record
    
    func test_rateCardCreatesReviewRecord() throws {
        // Given: Session with a card
        let card = try cardService.createCard(
            question: "Test Question",
            answer: "Test Answer",
            deckId: testDeck.id!
        )
        
        try sut.startSession()
        sut.revealAnswer()
        
        // When: Rate card as Good
        let expectation = XCTestExpectation(description: "Review record created")
        
        try sut.rateCard(.good)
        
        // Allow async operations to complete
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            // Then: ReviewRecord should be created
            let fetchRequest: NSFetchRequest<ReviewRecord> = ReviewRecord.fetchRequest()
            fetchRequest.predicate = NSPredicate(format: "card == %@", card)
            
            do {
                let records = try self.context.fetch(fetchRequest)
                XCTAssertEqual(records.count, 1, "Should create one review record")
                
                if let record = records.first {
                    XCTAssertEqual(record.rating, CardRating.good.rawValue, "Record should have Good rating")
                    XCTAssertNotNil(record.reviewedAt, "Record should have review timestamp")
                    XCTAssertEqual(record.previousInterval, 0, "Previous interval should be 0 for new card")
                    XCTAssertEqual(record.newInterval, 1, "New interval should be 1 day")
                    XCTAssertGreaterThan(record.timeSpentSeconds, 0, "Should track time spent")
                }
                
                expectation.fulfill()
            } catch {
                XCTFail("Failed to fetch review records: \(error)")
            }
        }
        
        wait(for: [expectation], timeout: 2.0)
    }
    
    // MARK: - T067: Test session summary calculates stats
    
    func test_sessionSummaryCalculatesStats() throws {
        // Given: Session with multiple cards
        for i in 1...5 {
            try cardService.createCard(
                question: "Question \(i)",
                answer: "Answer \(i)",
                deckId: testDeck.id!
            )
        }
        
        try sut.startSession()
        
        // When: Rate cards with different ratings
        sut.revealAnswer()
        try sut.rateCard(.again)  // Card 1: Again
        
        sut.revealAnswer()
        try sut.rateCard(.hard)   // Card 2: Hard
        
        sut.revealAnswer()
        try sut.rateCard(.good)   // Card 3: Good
        
        sut.revealAnswer()
        try sut.rateCard(.good)   // Card 4: Good
        
        sut.revealAnswer()
        try sut.rateCard(.easy)   // Card 5: Easy
        
        // Then: Session stats should be calculated correctly
        let expectation = XCTestExpectation(description: "Session completed")
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            XCTAssertEqual(self.sut.cardsReviewed, 5, "Should have reviewed 5 cards")
            XCTAssertEqual(self.sut.againCount, 1, "Should have 1 Again rating")
            XCTAssertEqual(self.sut.hardCount, 1, "Should have 1 Hard rating")
            XCTAssertEqual(self.sut.goodCount, 2, "Should have 2 Good ratings")
            XCTAssertEqual(self.sut.easyCount, 1, "Should have 1 Easy rating")
            
            // Success rate = (good + easy) / total = (2 + 1) / 5 = 60%
            XCTAssertEqual(self.sut.successRate, 0.6, accuracy: 0.01, "Success rate should be 60%")
            
            expectation.fulfill()
        }
        
        wait(for: [expectation], timeout: 2.0)
    }
    
    // MARK: - Additional Tests
    
    func test_rateCardWithAgainResetsProgress() throws {
        // Given: Card with some progress
        let card = try cardService.createCard(
            question: "Test Question",
            answer: "Test Answer",
            deckId: testDeck.id!
        )
        card.intervalDays = 15
        card.repetitions = 3
        card.easeFactor = 2.5
        try context.save()
        
        try sut.startSession()
        sut.revealAnswer()
        
        // When: Rate as Again
        try sut.rateCard(.again)
        
        let expectation = XCTestExpectation(description: "Card reset")
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            self.context.refresh(card, mergeChanges: true)
            
            // Then: Progress should be reset
            XCTAssertEqual(card.intervalDays, 1, "Interval should reset to 1 day")
            XCTAssertEqual(card.repetitions, 0, "Repetitions should reset to 0")
            XCTAssertLessThan(card.easeFactor, 2.5, "Ease factor should decrease")
            
            expectation.fulfill()
        }
        
        wait(for: [expectation], timeout: 2.0)
    }
    
    func test_cannotRateBeforeRevealingAnswer() throws {
        // Given: Session with card not yet revealed
        try cardService.createCard(
            question: "Test Question",
            answer: "Test Answer",
            deckId: testDeck.id!
        )
        
        try sut.startSession()        XCTAssertFalse(sut.isAnswerRevealed)
        
        // When/Then: Attempting to rate should throw or be ignored
        XCTAssertThrowsError(try sut.rateCard(.good)) { error in
            // Verify it's the expected error
            XCTAssertTrue(error is StudySessionError)
        }
    }
    
    // MARK: - T097: Study Specific Deck Tests
    
    func test_studySpecificDeck() throws {
        // Given: Two decks with cards
        let deck1 = Deck(context: mockPersistence.container.viewContext)
        deck1.id = UUID()
        deck1.name = "Deck 1"
        deck1.createdAt = Date()
        
        let deck2 = Deck(context: mockPersistence.container.viewContext)
        deck2.id = UUID()
        deck2.name = "Deck 2"
        deck2.createdAt = Date()
        
        // Add cards to deck1
        for i in 1...3 {
            let card = Card(context: mockPersistence.container.viewContext)
            card.id = UUID()
            card.question = "Deck1 Question \(i)"
            card.answer = "Deck1 Answer \(i)"
            card.deck = deck1
            card.learningState = LearningState.new.rawValue
            card.nextReviewDate = Date()
            card.createdAt = Date()
        }
        
        // Add cards to deck2
        for i in 1...2 {
            let card = Card(context: mockPersistence.container.viewContext)
            card.id = UUID()
            card.question = "Deck2 Question \(i)"
            card.answer = "Deck2 Answer \(i)"
            card.deck = deck2
            card.learningState = LearningState.new.rawValue
            card.nextReviewDate = Date()
            card.createdAt = Date()
        }
        
        try mockPersistence.container.viewContext.save()
        
        // When: Starting session for deck1
        try sut.startSession(for: deck1)
        
        // Then: Only cards from deck1 should be loaded
        XCTAssertEqual(sut.remainingCardsCount, 3, "Should have 3 cards from deck1")
        XCTAssertNotNil(sut.currentCard, "Should have a current card")
        XCTAssertTrue(
            sut.currentCard?.question?.starts(with: "Deck1") ?? false,
            "Card should be from deck1"
        )
        XCTAssertEqual(sut.currentCard?.deck, deck1, "Card should belong to deck1")
        
        // Verify deck2 cards are not included
        var cardQuestions: [String] = []
        if let current = sut.currentCard {
            cardQuestions.append(current.question ?? "")
        }
        
        // All questions should be from deck1
        for question in cardQuestions {
            XCTAssertTrue(question.starts(with: "Deck1"), "All cards should be from deck1")
        }
    }
    
    func test_studySpecificDeck_onlyLoadsDueCards() throws {
        // Given: Deck with due and not-due cards
        let deck = Deck(context: mockPersistence.container.viewContext)
        deck.id = UUID()
        deck.name = "Test Deck"
        deck.createdAt = Date()
        
        // Add due card
        let dueCard = Card(context: mockPersistence.container.viewContext)
        dueCard.id = UUID()
        dueCard.question = "Due Question"
        dueCard.answer = "Due Answer"
        dueCard.deck = deck
        dueCard.learningState = LearningState.review.rawValue
        dueCard.nextReviewDate = Date().addingTimeInterval(-3600) // 1 hour ago
        dueCard.createdAt = Date()
        
        // Add future card (not due yet)
        let futureCard = Card(context: mockPersistence.container.viewContext)
        futureCard.id = UUID()
        futureCard.question = "Future Question"
        futureCard.answer = "Future Answer"
        futureCard.deck = deck
        futureCard.learningState = LearningState.review.rawValue
        futureCard.nextReviewDate = Date().addingTimeInterval(86400) // tomorrow
        futureCard.createdAt = Date()
        
        // Add new card (should be included)
        let newCard = Card(context: mockPersistence.container.viewContext)
        newCard.id = UUID()
        newCard.question = "New Question"
        newCard.answer = "New Answer"
        newCard.deck = deck
        newCard.learningState = LearningState.new.rawValue
        newCard.nextReviewDate = Date()
        newCard.createdAt = Date()
        
        try mockPersistence.container.viewContext.save()
        
        // When: Starting session for deck
        try sut.startSession(for: deck)
        
        // Then: Should include due and new cards, but not future cards
        // Due card + new card = 2 cards (future card excluded)
        XCTAssertGreaterThanOrEqual(sut.remainingCardsCount, 1, "Should have at least due or new cards")
        XCTAssertLessThanOrEqual(sut.remainingCardsCount, 2, "Should not include future cards")
    }
    
    func test_studyEmptyDeck() throws {
        // Given: Empty deck
        let emptyDeck = Deck(context: mockPersistence.container.viewContext)
        emptyDeck.id = UUID()
        emptyDeck.name = "Empty Deck"
        emptyDeck.createdAt = Date()
        try mockPersistence.container.viewContext.save()
        
        // When: Starting session for empty deck
        try sut.startSession(for: emptyDeck)
        
        // Then: Session should complete immediately
        XCTAssertEqual(sut.remainingCardsCount, 0, "Should have no cards")
        XCTAssertEqual(sut.sessionState, .completed, "Session should be completed")
        XCTAssertNil(sut.currentCard, "Should have no current card")
    }
}
