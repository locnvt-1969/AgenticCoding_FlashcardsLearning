//
//  DeckListViewModel.swift
//  FlashcardsLearning
//
//  Created by Speckit on 2026-02-08.
//

import Foundation
import Combine
import CoreData

/// ViewModel for displaying and managing list of decks
/// Entry point for the app's main navigation
class DeckListViewModel: ObservableObject {
    // MARK: - Published Properties
    
    @Published var decks: [Deck] = []
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    @Published var showingCreateDeckSheet: Bool = false
    @Published var deckToDelete: Deck?
    @Published var showingDeleteConfirmation: Bool = false
    
    // MARK: - Private Properties
    
    private let deckService: DeckService
    private let persistenceController: PersistenceController
    
    // MARK: - Initialization
    
    init(
        deckService: DeckService = DeckService(),
        persistenceController: PersistenceController = .shared
    ) {
        self.deckService = deckService
        self.persistenceController = persistenceController
        
        // Load decks on initialization
        loadDecks()
    }
    
    // MARK: - Actions
    
    /// Load all decks from persistence
    func loadDecks() {
        // T111B: Measure performance to verify deck statistics update within 300ms (SC-015)
        let startTime = CFAbsoluteTimeGetCurrent()
        
        isLoading = true
        errorMessage = nil
        
        do {
            // Refresh context to ensure we get fresh data including relationships
            persistenceController.container.viewContext.refreshAllObjects()
            
            decks = try deckService.fetchDecks(
                context: persistenceController.container.viewContext
            )
            isLoading = false
            
            // T111B: Verify performance target (SC-015)
            let timeElapsed = (CFAbsoluteTimeGetCurrent() - startTime) * 1000 // Convert to milliseconds
            #if DEBUG
            if timeElapsed > 300 {
                print("⚠️ Performance Warning: loadDecks took \(String(format: "%.1f", timeElapsed))ms (target: <300ms)")
            } else {
                print("✅ Performance OK: loadDecks completed in \(String(format: "%.1f", timeElapsed))ms")
            }
            #endif
        } catch {
            errorMessage = "Failed to load decks: \(error.localizedDescription)"
            isLoading = false
        }
    }
    
    /// Create a new deck
    /// - Parameter name: Name of the new deck
    func createDeck(name: String) {
        do {
            _ = try deckService.createDeck(
                name: name,
                context: persistenceController.container.viewContext
            )
            loadDecks() // Refresh list
            showingCreateDeckSheet = false
        } catch {
            errorMessage = "Failed to create deck: \(error.localizedDescription)"
        }
    }
    
    /// Show delete confirmation for a deck
    /// - Parameter deck: Deck to delete
    func confirmDelete(deck: Deck) {
        deckToDelete = deck
        showingDeleteConfirmation = true
    }
    
    /// Delete a deck
    func deleteDeck() {
        guard let deck = deckToDelete else { return }
        
        do {
            try deckService.deleteDeck(
                deck,
                deleteCards: true, // Delete cards with deck
                context: persistenceController.container.viewContext
            )
            loadDecks() // Refresh list
            deckToDelete = nil
            showingDeleteConfirmation = false
        } catch {
            errorMessage = "Failed to delete deck: \(error.localizedDescription)"
        }
    }
    
    /// Get statistics for a deck
    /// - Parameter deck: Deck to get stats for
    /// - Returns: Tuple with card counts
    func getDeckStats(for deck: Deck) -> (total: Int, due: Int, new: Int) {
        let context = persistenceController.container.viewContext
        let total = deckService.getCardCount(for: deck, context: context)
        let due = (try? deckService.getDueCardsCount(for: deck, context: context)) ?? 0
        let new = (try? deckService.getNewCardsCount(for: deck, context: context)) ?? 0
        return (total, due, new)
    }
}
