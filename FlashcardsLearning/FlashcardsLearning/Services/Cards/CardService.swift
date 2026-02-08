//
//  CardService.swift
//  FlashcardsLearning
//
//  Created by Speckit on 2026-02-08.
//  Task: T036 (Service implementation for User Story 1)
//

import CoreData
import Foundation

/// Service for managing flashcard CRUD operations
/// Follows single responsibility principle - only handles card persistence
class CardService {
    private let persistenceController: PersistenceController
    
    init(persistenceController: PersistenceController = .shared) {
        self.persistenceController = persistenceController
    }
    
    // MARK: - Create
    
    /// Create a new flashcard
    /// - Parameters:
    ///   - question: Question text (1-1000 characters)
    ///   - answer: Answer text (1-1000 characters)
    ///   - deck: Deck to add card to
    ///   - context: CoreData context (defaults to view context)
    /// - Returns: Created Card entity
    /// - Throws: CardServiceError if validation fails or save fails
    func createCard(
        question: String,
        answer: String,
        deck: Deck,
        context: NSManagedObjectContext? = nil
    ) throws -> Card {
        // Validate inputs
        try validateCardText(question: question, answer: answer)
        
        let contextToUse = context ?? persistenceController.container.viewContext
        
        // Create card
        let card = Card(context: contextToUse)
        card.id = UUID()
        card.question = question.trimmingCharacters(in: .whitespacesAndNewlines)
        card.answer = answer.trimmingCharacters(in: .whitespacesAndNewlines)
        card.createdAt = Date()
        card.deck = deck
        
        // Initialize SM-2 values for new card
        card.learningState = LearningState.new.rawValue
        card.easeFactor = Constants.defaultEaseFactor
        card.intervalDays = 0
        card.repetitions = 0
        card.nextReviewDate = Date() // Due immediately for new cards
        card.lastReviewedAt = nil
        
        // Save
        do {
            try contextToUse.save()
            return card
        } catch {
            contextToUse.rollback()
            throw CardServiceError.saveFailed
        }
    }
    
    // MARK: - Read
    
    /// Fetch all cards for a given deck
    /// - Parameters:
    ///   - deck: Deck to fetch cards from
    ///   - context: CoreData context (defaults to view context)
    /// - Returns: Array of cards sorted by creation date (newest first)
    /// - Throws: CoreData fetch errors
    func fetchCards(
        for deck: Deck,
        context: NSManagedObjectContext? = nil
    ) throws -> [Card] {
        let contextToUse = context ?? persistenceController.container.viewContext
        
        let fetchRequest: NSFetchRequest<Card> = Card.fetchRequest()
        fetchRequest.predicate = NSPredicate(format: "deck == %@", deck)
        fetchRequest.sortDescriptors = [
            NSSortDescriptor(key: "createdAt", ascending: false)
        ]
        
        return try contextToUse.fetch(fetchRequest)
    }
    
    /// Fetch all cards across all decks
    /// - Parameter context: CoreData context
    /// - Returns: Array of all cards
    func fetchAllCards(context: NSManagedObjectContext? = nil) throws -> [Card] {
        let contextToUse = context ?? persistenceController.container.viewContext
        
        let fetchRequest: NSFetchRequest<Card> = Card.fetchRequest()
        fetchRequest.sortDescriptors = [
            NSSortDescriptor(key: "createdAt", ascending: false)
        ]
        
        return try contextToUse.fetch(fetchRequest)
    }
    
    // MARK: - Update
    
    /// Update an existing card's question and answer
    /// - Parameters:
    ///   - card: Card to update
    ///   - question: New question text
    ///   - answer: New answer text
    ///   - context: CoreData context
    /// - Throws: CardServiceError if validation or save fails
    func updateCard(
        _ card: Card,
        question: String,
        answer: String,
        context: NSManagedObjectContext? = nil
    ) throws {
        // Validate inputs
        try validateCardText(question: question, answer: answer)
        
        let contextToUse = context ?? persistenceController.container.viewContext
        
        // Update card
        card.question = question.trimmingCharacters(in: .whitespacesAndNewlines)
        card.answer = answer.trimmingCharacters(in: .whitespacesAndNewlines)
        
        // Save
        do {
            try contextToUse.save()
        } catch {
            contextToUse.rollback()
            throw CardServiceError.saveFailed
        }
    }
    
    // MARK: - Delete
    
    /// Delete a card
    /// - Parameters:
    ///   - card: Card to delete
    ///   - context: CoreData context
    /// - Throws: Save errors
    func deleteCard(
        _ card: Card,
        context: NSManagedObjectContext? = nil
    ) throws {
        let contextToUse = context ?? persistenceController.container.viewContext
        
        contextToUse.delete(card)
        
        do {
            try contextToUse.save()
        } catch {
            contextToUse.rollback()
            throw CardServiceError.saveFailed
        }
    }
    
    // MARK: - Move Card (T095 - User Story 3)
    
    /// Move a card to a different deck
    /// - Parameters:
    ///   - card: Card to move
    ///   - deck: Target deck (nil to orphan the card)
    ///   - context: CoreData context
    /// - Throws: Save errors
    func moveCard(
        _ card: Card,
        to deck: Deck?,
        context: NSManagedObjectContext? = nil
    ) throws {
        let contextToUse = context ?? persistenceController.container.viewContext
        
        // Update card's deck relationship
        card.deck = deck
        
        // Save changes
        do {
            try contextToUse.save()
        } catch {
            contextToUse.rollback()
            throw CardServiceError.saveFailed
        }
    }
    
    // MARK: - Validation
    
    private func validateCardText(question: String, answer: String) throws {
        // Check question
        let trimmedQuestion = question.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmedQuestion.isEmpty {
            throw CardServiceError.invalidQuestion
        }
        if trimmedQuestion.count > Constants.maxCardTextLength {
            throw CardServiceError.textTooLong
        }
        
        // Check answer
        let trimmedAnswer = answer.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmedAnswer.isEmpty {
            throw CardServiceError.invalidAnswer
        }
        if trimmedAnswer.count > Constants.maxCardTextLength {
            throw CardServiceError.textTooLong
        }
    }
}

// MARK: - Error Types

enum CardServiceError: Error, LocalizedError {
    case invalidQuestion
    case invalidAnswer
    case textTooLong
    case saveFailed
    
    var errorDescription: String? {
        switch self {
        case .invalidQuestion:
            return "Question cannot be empty"
        case .invalidAnswer:
            return "Answer cannot be empty"
        case .textTooLong:
            return "Text exceeds maximum length of \(Constants.maxCardTextLength) characters"
        case .saveFailed:
            return "Failed to save card"
        }
    }
}
