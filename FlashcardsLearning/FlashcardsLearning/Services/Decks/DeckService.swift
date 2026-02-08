//
//  DeckService.swift
//  FlashcardsLearning
//
//  Created by Speckit on 2026-02-08.
//  Task: T037 (Deck service implementation for User Story 1)
//

import CoreData
import Foundation

/// Service for managing deck CRUD operations
/// Handles deck organization and card relationship management
class DeckService {
    private let persistenceController: PersistenceController
    
    init(persistenceController: PersistenceController = .shared) {
        self.persistenceController = persistenceController
    }
    
    // MARK: - Create
    
    /// Create a new deck
    /// - Parameters:
    ///   - name: Deck name (1-100 characters)
    ///   - context: CoreData context (defaults to view context)
    /// - Returns: Created Deck entity
    /// - Throws: DeckServiceError if validation or save fails
    func createDeck(
        name: String,
        context: NSManagedObjectContext? = nil
    ) throws -> Deck {
        // Validate name
        try validateDeckName(name)
        
        let contextToUse = context ?? persistenceController.container.viewContext
        
        // Create deck
        let deck = Deck(context: contextToUse)
        deck.id = UUID()
        deck.name = name.trimmingCharacters(in: .whitespacesAndNewlines)
        deck.createdAt = Date()
        
        // Save
        do {
            try contextToUse.save()
            return deck
        } catch {
            contextToUse.rollback()
            throw DeckServiceError.saveFailed
        }
    }
    
    // MARK: - Read
    
    /// Fetch all decks sorted by name
    /// - Parameter context: CoreData context (defaults to view context)
    /// - Returns: Array of decks sorted alphabetically
    /// - Throws: CoreData fetch errors
    func fetchDecks(context: NSManagedObjectContext? = nil) throws -> [Deck] {
        let contextToUse = context ?? persistenceController.container.viewContext
        
        let fetchRequest: NSFetchRequest<Deck> = Deck.fetchRequest()
        fetchRequest.sortDescriptors = [
            NSSortDescriptor(key: "name", ascending: true)
        ]
        
        return try contextToUse.fetch(fetchRequest)
    }
    
    /// Fetch decks with due cards
    /// - Parameter context: CoreData context
    /// - Returns: Array of decks that have cards due for review
    func fetchDecksWithDueCards(context: NSManagedObjectContext? = nil) throws -> [Deck] {
        let contextToUse = context ?? persistenceController.container.viewContext
        
        let fetchRequest: NSFetchRequest<Deck> = Deck.fetchRequest()
        fetchRequest.predicate = NSPredicate(
            format: "ANY cards.nextReviewDate <= %@",
            Date() as NSDate
        )
        fetchRequest.sortDescriptors = [
            NSSortDescriptor(key: "name", ascending: true)
        ]
        
        return try contextToUse.fetch(fetchRequest)
    }
    
    // MARK: - Update
    
    /// Update deck name
    /// - Parameters:
    ///   - deck: Deck to update
    ///   - name: New deck name
    ///   - context: CoreData context
    /// - Throws: DeckServiceError if validation or save fails
    func updateDeck(
        _ deck: Deck,
        name: String,
        context: NSManagedObjectContext? = nil
    ) throws {
        // Validate name
        try validateDeckName(name)
        
        let contextToUse = context ?? persistenceController.container.viewContext
        
        // Update deck
        deck.name = name.trimmingCharacters(in: .whitespacesAndNewlines)
        
        // Save
        do {
            try contextToUse.save()
        } catch {
            contextToUse.rollback()
            throw DeckServiceError.saveFailed
        }
    }
    
    // MARK: - Delete
    
    /// Delete a deck and optionally its cards
    /// - Parameters:
    ///   - deck: Deck to delete
    ///   - deleteCards: If true, delete all cards in deck; if false, cards become orphaned
    ///   - context: CoreData context
    /// - Throws: Save errors
    func deleteDeck(
        _ deck: Deck,
        deleteCards: Bool = true,
        context: NSManagedObjectContext? = nil
    ) throws {
        let contextToUse = context ?? persistenceController.container.viewContext
        
        if !deleteCards {
            // Remove deck relationship from all cards
            if let cards = deck.cards as? Set<Card> {
                for card in cards {
                    card.deck = nil
                }
            }
        }
        // If deleteCards is true, CoreData cascade delete rule will handle it
        
        contextToUse.delete(deck)
        
        do {
            try contextToUse.save()
        } catch {
            contextToUse.rollback()
            throw DeckServiceError.saveFailed
        }
    }
    
    // MARK: - Statistics
    
    /// Get card count for a deck
    /// - Parameters:
    ///   - deck: Deck to count cards for
    ///   - context: CoreData context
    /// - Returns: Number of cards in deck
    func getCardCount(for deck: Deck, context: NSManagedObjectContext? = nil) -> Int {
        let contextToUse = context ?? persistenceController.container.viewContext
        
        let fetchRequest: NSFetchRequest<Card> = Card.fetchRequest()
        fetchRequest.predicate = NSPredicate(format: "deck == %@", deck)
        
        // Use count(for:) for better performance than fetching all objects
        return (try? contextToUse.count(for: fetchRequest)) ?? 0
    }
    
    /// Get due cards count for a deck
    /// - Parameters:
    ///   - deck: Deck to check
    ///   - context: CoreData context
    /// - Returns: Number of cards due for review (excluding new cards)
    func getDueCardsCount(for deck: Deck, context: NSManagedObjectContext? = nil) throws -> Int {
        let contextToUse = context ?? persistenceController.container.viewContext
        
        // Exclude "New" cards - they are counted separately
        let fetchRequest: NSFetchRequest<Card> = Card.fetchRequest()
        fetchRequest.predicate = NSPredicate(
            format: "deck == %@ AND nextReviewDate <= %@ AND learningState != %@",
            deck,
            Date() as NSDate,
            LearningState.new.rawValue
        )
        
        return try contextToUse.count(for: fetchRequest)
    }
    
    /// Get new cards count for a deck
    /// - Parameters:
    ///   - deck: Deck to check
    ///   - context: CoreData context
    /// - Returns: Number of new (never reviewed) cards
    func getNewCardsCount(for deck: Deck, context: NSManagedObjectContext? = nil) throws -> Int {
        let contextToUse = context ?? persistenceController.container.viewContext
        
        let fetchRequest: NSFetchRequest<Card> = Card.fetchRequest()
        fetchRequest.predicate = NSPredicate(
            format: "deck == %@ AND learningState == %@",
            deck,
            LearningState.new.rawValue
        )
        
        return try contextToUse.count(for: fetchRequest)
    }
    
    // MARK: - Validation
    
    private func validateDeckName(_ name: String) throws {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        
        if trimmedName.isEmpty {
            throw DeckServiceError.invalidName
        }
        
        if trimmedName.count < Constants.minDeckNameLength {
            throw DeckServiceError.nameTooShort
        }
        
        if trimmedName.count > Constants.maxDeckNameLength {
            throw DeckServiceError.nameTooLong
        }
    }
}

// MARK: - Error Types

enum DeckServiceError: Error, LocalizedError {
    case invalidName
    case nameTooShort
    case nameTooLong
    case saveFailed
    
    var errorDescription: String? {
        switch self {
        case .invalidName:
            return "Deck name cannot be empty"
        case .nameTooShort:
            return "Deck name must be at least \(Constants.minDeckNameLength) character"
        case .nameTooLong:
            return "Deck name cannot exceed \(Constants.maxDeckNameLength) characters"
        case .saveFailed:
            return "Failed to save deck"
        }
    }
}
