//
//  CardListViewModel.swift
//  FlashcardsLearning
//
//  Created by Speckit on 2026-02-08.
//  Task: T041-T042, T100-T101 (CardList ViewModel with deck filtering and move operations)
//

import Foundation
import Combine
import CoreData

/// ViewModel for displaying and managing list of cards in a deck
/// Provides search/filter functionality and CRUD operations
class CardListViewModel: ObservableObject {
    // MARK: - Published Properties
    
    @Published var cards: [Card] = []
    @Published var deck: Deck
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    @Published var showingCardEditor: Bool = false
    @Published var cardToEdit: Card?
    @Published var searchText: String = ""
    
    /// Filtered cards based on search text
    var filteredCards: [Card] {
        guard !searchText.isEmpty else { return cards }
        
        let lowercasedSearch = searchText.lowercased()
        return cards.filter { card in
            card.question?.lowercased().contains(lowercasedSearch) ?? false ||
            ((card.answer?.lowercased().contains(lowercasedSearch)) != nil)
        }
    }
    
    // MARK: - Private Properties
    
    private let cardService: CardService
    private let persistenceController: PersistenceController
    
    // MARK: - Initialization
    
    init(
        deck: Deck,
        cardService: CardService = CardService(),
        persistenceController: PersistenceController = .shared
    ) {
        self.deck = deck
        self.cardService = cardService
        self.persistenceController = persistenceController
        
        // Load cards on initialization
        loadCards()
    }
    
    // MARK: - Actions
    
    /// Load all cards for the current deck
    func loadCards() {
        isLoading = true
        errorMessage = nil
        
        do {
            cards = try cardService.fetchCards(
                for: deck,
                context: persistenceController.container.viewContext
            )
            isLoading = false
        } catch {
            errorMessage = "Failed to load cards: \(error.localizedDescription)"
            isLoading = false
        }
    }
    
    /// Create a new card
    func createNewCard() {
        cardToEdit = nil
        showingCardEditor = true
    }
    
    /// Edit an existing card
    /// - Parameter card: Card to edit
    func editCard(_ card: Card) {
        cardToEdit = card
        showingCardEditor = true
    }
    
    /// Delete a card
    /// - Parameter card: Card to delete
    func deleteCard(_ card: Card) {
        do {
            try cardService.deleteCard(
                card,
                context: persistenceController.container.viewContext
            )
            
            // Remove from local array
            cards.removeAll(where: { $0.id == card.id })
        } catch {
            errorMessage = "Failed to delete card: \(error.localizedDescription)"
        }
    }
    
    /// Delete multiple cards
    /// - Parameter indexSet: Indexes of cards to delete
    func deleteCards(at indexSet: IndexSet) {
        let cardsToDelete = indexSet.map { filteredCards[$0] }
        
        for card in cardsToDelete {
            deleteCard(card)
        }
    }
    
    /// Refresh cards list after edit
    func refreshAfterEdit() {
        showingCardEditor = false
        cardToEdit = nil
        loadCards()
    }
    
    // MARK: - T101: Move Card to Different Deck
    
    /// Move a card to another deck
    /// - Parameters:
    ///   - card: Card to move
    ///   - targetDeck: Destination deck (nil to orphan card)
    func moveCard(_ card: Card, to targetDeck: Deck?) {
        do {
            try cardService.moveCard(
                card,
                to: targetDeck,
                context: persistenceController.container.viewContext
            )
            
            // Remove from current list if moved to different deck
            if targetDeck != deck {
                cards.removeAll(where: { $0.id == card.id })
            }
        } catch {
            errorMessage = "Failed to move card: \(error.localizedDescription)"
        }
    }
}
