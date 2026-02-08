//
//  CardEditorViewModel.swift
//  FlashcardsLearning
//
//  Created by Speckit on 2026-02-08.
//  Task: T038-T040 (CardEditor ViewModel implementation)
//

import Foundation
import Combine
import CoreData

/// ViewModel for creating and editing flashcards
/// Handles validation, save operations, and reactive UI updates
class CardEditorViewModel: ObservableObject {
    // MARK: - Published Properties
    
    @Published var question: String = "" {
        didSet { validate() }
    }
    
    @Published var answer: String = "" {
        didSet { validate() }
    }
    
    @Published var isValid: Bool = false
    @Published var isSaving: Bool = false
    @Published var errorMessage: String?
    
    // MARK: - Private Properties
    
    private let deck: Deck
    private let cardToEdit: Card?
    private let cardService: CardService
    private let persistenceController: PersistenceController
    
    // MARK: - Initialization
    
    /// Initialize for creating a new card
    init(
        deck: Deck,
        cardService: CardService = CardService(),
        persistenceController: PersistenceController = .shared
    ) {
        self.deck = deck
        self.cardToEdit = nil
        self.cardService = cardService
        self.persistenceController = persistenceController
    }
    
    /// Initialize for editing an existing card
    init(
        deck: Deck,
        cardToEdit: Card,
        cardService: CardService = CardService(),
        persistenceController: PersistenceController = .shared
    ) {
        self.deck = deck
        self.cardToEdit = cardToEdit
        self.cardService = cardService
        self.persistenceController = persistenceController
        
        // Load existing card data
        self.question = cardToEdit.question ?? ""
        self.answer = cardToEdit.answer ?? ""
        
        // Validate initial state
        self.validate()
    }
    
    // MARK: - Validation
    
    /// Validate current input and update isValid state
    func validate() {
        isValid = isInputValid()
    }
    
    private func isInputValid() -> Bool {
        let trimmedQuestion = question.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedAnswer = answer.trimmingCharacters(in: .whitespacesAndNewlines)
        
        guard !trimmedQuestion.isEmpty else { return false }
        guard !trimmedAnswer.isEmpty else { return false }
        guard trimmedQuestion.count <= Constants.maxCardTextLength else { return false }
        guard trimmedAnswer.count <= Constants.maxCardTextLength else { return false }
        
        return true
    }
    
    // MARK: - Actions
    
    /// Save the card (create or update)
    /// - Returns: Saved Card entity
    /// - Throws: CardEditorError if validation or save fails
    @MainActor
    func save() async throws -> Card {
        // Clear previous error
        errorMessage = nil
        
        // Validate
        guard isValid else {
            errorMessage = "Please fill in all fields correctly"
            throw CardEditorError.invalidInput
        }
        
        // Start saving
        isSaving = true
        defer { isSaving = false }
        
        do {
            let savedCard: Card
            
            if let existingCard = cardToEdit {
                // Update existing card
                try cardService.updateCard(
                    existingCard,
                    question: question,
                    answer: answer,
                    context: persistenceController.container.viewContext
                )
                savedCard = existingCard
            } else {
                // Create new card
                savedCard = try cardService.createCard(
                    question: question,
                    answer: answer,
                    deck: deck,
                    context: persistenceController.container.viewContext
                )
            }
            
            return savedCard
        } catch let error as CardServiceError {
            errorMessage = error.localizedDescription
            throw CardEditorError.saveFailed
        } catch {
            errorMessage = "An unexpected error occurred"
            throw CardEditorError.saveFailed
        }
    }
    
    /// Cancel editing and clear form
    func cancel() {
        question = ""
        answer = ""
        errorMessage = nil
    }
    
    /// Reset form to initial state
    func reset() {
        if let existingCard = cardToEdit {
            question = existingCard.question ?? ""
            answer = existingCard.answer ?? ""
        } else {
            question = ""
            answer = ""
        }
        errorMessage = nil
    }
}

// MARK: - Error Types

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
