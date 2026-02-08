//
//  CardEditorViewModelTests.swift
//  FlashcardsLearningTests
//
//  Created by Speckit on 2026-02-08.
//  Task: T031-T032 (ViewModel Tests for CardEditor)
//

import XCTest
import CoreData
import Combine
@testable import FlashcardsLearning

class CardEditorViewModelTests: XCTestCase {
    var mockPersistence: MockPersistenceController!
    var cardService: CardService!
    var testDeck: Deck!
    var cancellables: Set<AnyCancellable>!
    
    override func setUp() {
        super.setUp()
        mockPersistence = MockPersistenceController(inMemory: true)
        cardService = CardService(persistenceController: mockPersistence)
        cancellables = []
        
        // Create test deck
        testDeck = Deck(context: mockPersistence.container.viewContext)
        testDeck.id = UUID()
        testDeck.name = "Test Deck"
        testDeck.createdAt = Date()
        
        try? mockPersistence.container.viewContext.save()
    }
    
    override func tearDown() {
        cancellables = nil
        mockPersistence.clearAllData()
        cardService = nil
        testDeck = nil
        mockPersistence = nil
        super.tearDown()
    }
    
    // MARK: - T031: Test Create Card Updates ViewModel
    
    func test_createCardUpdatesViewModel() async throws {
        // Given
        let viewModel = CardEditorViewModel(
            deck: testDeck,
            cardService: cardService,
            persistenceController: mockPersistence
        )
        
        viewModel.question = "What is Swift?"
        viewModel.answer = "A programming language by Apple"
        
        // When
        let savedCard = try await viewModel.save()
        
        // Then
        XCTAssertNotNil(savedCard.id, "Saved card should have an ID")
        XCTAssertEqual(savedCard.question, "What is Swift?")
        XCTAssertEqual(savedCard.answer, "A programming language by Apple")
        XCTAssertEqual(savedCard.deck, testDeck)
        
        // Verify isSaving state was managed correctly
        XCTAssertFalse(viewModel.isSaving, "isSaving should be false after save completes")
    }
    
    func test_saveWithEmptyFields_shouldThrowError() async {
        // Given
        let viewModel = CardEditorViewModel(
            deck: testDeck,
            cardService: cardService,
            persistenceController: mockPersistence
        )
        
        viewModel.question = ""
        viewModel.answer = "Some answer"
        
        // When/Then
        do {
            _ = try await viewModel.save()
            XCTFail("Should throw error when question is empty")
        } catch {
            XCTAssertTrue(error is CardEditorError)
        }
    }
    
    func test_editExistingCard_shouldUpdateCard() async throws {
        // Given: Create an existing card
        let existingCard = try cardService.createCard(
            question: "Original question",
            answer: "Original answer",
            deck: testDeck,
            context: mockPersistence.container.viewContext
        )
        
        let viewModel = CardEditorViewModel(
            deck: testDeck,
            cardToEdit: existingCard,
            cardService: cardService,
            persistenceController: mockPersistence
        )
        
        // Verify initial values are loaded
        XCTAssertEqual(viewModel.question, "Original question")
        XCTAssertEqual(viewModel.answer, "Original answer")
        
        // When: Update the card
        viewModel.question = "Updated question"
        viewModel.answer = "Updated answer"
        
        let savedCard = try await viewModel.save()
        
        // Then
        XCTAssertEqual(savedCard.question, "Updated question")
        XCTAssertEqual(savedCard.answer, "Updated answer")
        XCTAssertEqual(savedCard.id, existingCard.id, "Should be same card")
    }
    
    // MARK: - T032: Test Validation Rules
    
    func test_validationRules() {
        // Given
        let viewModel = CardEditorViewModel(
            deck: testDeck,
            cardService: cardService,
            persistenceController: mockPersistence
        )
        
        // Initially invalid (empty fields)
        XCTAssertFalse(viewModel.isValid, "Should be invalid with empty fields")
        
        // When: Enter valid question only
        viewModel.question = "Valid question?"
        XCTAssertFalse(viewModel.isValid, "Should be invalid with empty answer")
        
        // When: Enter valid answer
        viewModel.answer = "Valid answer"
        XCTAssertTrue(viewModel.isValid, "Should be valid with both fields filled")
        
        // When: Clear question
        viewModel.question = ""
        XCTAssertFalse(viewModel.isValid, "Should be invalid when question is cleared")
    }
    
    func test_validation_withWhitespaceOnly_shouldBeInvalid() {
        // Given
        let viewModel = CardEditorViewModel(
            deck: testDeck,
            cardService: cardService,
            persistenceController: mockPersistence
        )
        
        // When: Enter whitespace-only strings
        viewModel.question = "   "
        viewModel.answer = "   "
        
        // Then
        XCTAssertFalse(viewModel.isValid, "Whitespace-only fields should be invalid")
    }
    
    func test_validation_withTextTooLong_shouldBeInvalid() {
        // Given
        let viewModel = CardEditorViewModel(
            deck: testDeck,
            cardService: cardService,
            persistenceController: mockPersistence
        )
        
        // When: Enter text exceeding max length
        viewModel.question = String(repeating: "A", count: Constants.maxCardTextLength + 1)
        viewModel.answer = "Valid answer"
        
        // Then
        XCTAssertFalse(viewModel.isValid, "Text exceeding max length should be invalid")
    }
    
    func test_validation_reactiveUpdates() {
        // Given
        let viewModel = CardEditorViewModel(
            deck: testDeck,
            cardService: cardService,
            persistenceController: mockPersistence
        )
        
        let expectation = XCTestExpectation(description: "isValid should update reactively")
        var validityChanges: [Bool] = []
        
        viewModel.$isValid
            .dropFirst() // Skip initial value
            .sink { isValid in
                validityChanges.append(isValid)
                if validityChanges.count == 2 {
                    expectation.fulfill()
                }
            }
            .store(in: &cancellables)
        
        // When
        viewModel.question = "Question?"
        viewModel.answer = "Answer!"
        
        // Then
        wait(for: [expectation], timeout: 1.0)
        XCTAssertEqual(validityChanges.last, true, "isValid should update to true")
    }
    
    func test_trimWhitespace_whenSaving() async throws {
        // Given
        let viewModel = CardEditorViewModel(
            deck: testDeck,
            cardService: cardService,
            persistenceController: mockPersistence
        )
        
        viewModel.question = "  Question with spaces  "
        viewModel.answer = "  Answer with spaces  "
        
        // When
        let savedCard = try await viewModel.save()
        
        // Then
        XCTAssertEqual(savedCard.question, "Question with spaces", "Whitespace should be trimmed")
        XCTAssertEqual(savedCard.answer, "Answer with spaces", "Whitespace should be trimmed")
    }
    
    func test_errorMessage_shouldBeSetOnSaveFailure() async {
        // Given
        let viewModel = CardEditorViewModel(
            deck: testDeck,
            cardService: cardService,
            persistenceController: mockPersistence
        )
        
        viewModel.question = ""
        viewModel.answer = "Answer"
        
        // When
        do {
            _ = try await viewModel.save()
            XCTFail("Should throw error")
        } catch {
            // Then
            XCTAssertNotNil(viewModel.errorMessage, "Error message should be set")
            XCTAssertFalse(viewModel.errorMessage!.isEmpty)
        }
    }
}

// MARK: - CardEditor Error Types

enum CardEditorError: Error, LocalizedError {
    case invalidInput
    case saveFailed
    
    var errorDescription: String? {
        switch self {
        case .invalidInput:
            return "Please fill in all fields correctly"
        case .saveFailed:
            return "Failed to save card"
        }
    }
}
