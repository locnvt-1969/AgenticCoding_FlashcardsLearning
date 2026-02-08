//
//  DeckListView.swift
//  FlashcardsLearning
//
//  Created by Speckit on 2026-02-08.
//

import SwiftUI

/// Main view displaying list of decks - app's entry point
struct DeckListView: View {
    @StateObject var viewModel: DeckListViewModel
    @State private var newDeckName = ""
    @State private var selectedDeck: Deck?
    
    var body: some View {
        NavigationView {
            VStack {
                if viewModel.isLoading {
                    ProgressView("Loading decks...")
                        .padding()
                } else if viewModel.decks.isEmpty {
                    emptyState
                } else {
                    decksList
                }
            }
            .navigationTitle("My Decks")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button(action: {
                        viewModel.showingCreateDeckSheet = true
                    }) {
                        Label("Add Deck", systemImage: "plus")
                    }
                }
            }
            .sheet(isPresented: $viewModel.showingCreateDeckSheet) {
                createDeckSheet
            }
            .alert("Delete Deck", isPresented: $viewModel.showingDeleteConfirmation, presenting: viewModel.deckToDelete) { deck in
                Button("Delete", role: .destructive) {
                    viewModel.deleteDeck()
                }
                Button("Cancel", role: .cancel) {
                    viewModel.deckToDelete = nil
                }
            } message: { deck in
                Text("Are you sure you want to delete '\(deck.name)' and all its cards?")
            }
            .alert("Error", isPresented: .constant(viewModel.errorMessage != nil)) {
                Button("OK") {
                    viewModel.errorMessage = nil
                }
            } message: {
                Text(viewModel.errorMessage ?? "")
            }
            .onAppear {
                // T111A: Refresh deck list and statistics when returning from child views (FR-038, FR-039, FR-040)
                viewModel.loadDecks()
            }
        }
    }
    
    // MARK: - Subviews
    
    private var decksList: some View {
        List {
            ForEach(viewModel.decks, id: \.id) { deck in
                NavigationLink(destination: destinationView(for: deck)) {
                    DeckRowView(deck: deck, viewModel: viewModel)
                }
                .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                    Button(role: .destructive) {
                        viewModel.confirmDelete(deck: deck)
                    } label: {
                        Label("Delete", systemImage: "trash")
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
    }
    
    private func destinationView(for deck: Deck) -> some View {
        CardListView(
            viewModel: CardListViewModel(deck: deck)
        )
    }
    
    private var emptyState: some View {
        VStack(spacing: 20) {
            Image(systemName: "rectangle.stack.badge.plus")
                .font(.system(size: 60))
                .foregroundColor(.gray)
            
            Text("No Decks Yet")
                .font(.title2)
                .fontWeight(.semibold)
            
            Text("Create your first deck to start learning")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
            
            Button(action: {
                viewModel.showingCreateDeckSheet = true
            }) {
                Label("Create Deck", systemImage: "plus.circle.fill")
                    .font(.headline)
                    .padding()
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(10)
            }
        }
        .padding()
    }
    
    private var createDeckSheet: some View {
        NavigationView {
            Form {
                Section(header: Text("Deck Name")) {
                    TextField("Enter deck name", text: $newDeckName)
                        .autocapitalization(.words)
                }
                
                Section {
                    Text("A deck is a collection of flashcards on a specific topic")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            .navigationTitle("New Deck")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        newDeckName = ""
                        viewModel.showingCreateDeckSheet = false
                    }
                }
                
                ToolbarItem(placement: .confirmationAction) {
                    Button("Create") {
                        viewModel.createDeck(name: newDeckName)
                        newDeckName = ""
                    }
                    .disabled(newDeckName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
    }
}

/// Row view for individual deck in list
struct DeckRowView: View {
    let deck: Deck
    let viewModel: DeckListViewModel
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            // Deck name
            Text(deck.name ?? "")
                .font(.headline)
            
            // Statistics
            HStack(spacing: 16) {
                let stats = viewModel.getDeckStats(for: deck)
                
                StatBadge(value: stats.total, label: "Total", color: .blue)
                StatBadge(value: stats.due, label: "Due", color: .orange)
                StatBadge(value: stats.new, label: "New", color: .green)
            }
        }
        .padding(.vertical, 4)
    }
}

/// Small badge showing a statistic
struct StatBadge: View {
    let value: Int
    let label: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 4) {
            Text("\(value)")
                .font(.caption)
                .fontWeight(.bold)
            Text(label)
                .font(.caption2)
                .foregroundColor(.secondary)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(color.opacity(0.15))
        .cornerRadius(6)
    }
}

//#Preview {
//    let mockPersistence = MockPersistenceController(inMemory: true)
//    
//    // Create sample decks
//    for i in 1...3 {
//        let deck = Deck(context: mockPersistence.container.viewContext)
//        deck.id = UUID()
//        deck.name = "Deck \(i)"
//        deck.createdAt = Date()
//        
//        // Add some cards
//        for j in 1...5 {
//            let card = Card(context: mockPersistence.container.viewContext)
//            card.id = UUID()
//            card.question = "Question \(j)"
//            card.answer = "Answer \(j)"
//            card.learningState = "New"
//            card.createdAt = Date()
//            card.nextReviewDate = Date()
//            card.easeFactor = 2.5
//            card.intervalDays = 0
//            card.repetitions = 0
//            card.deck = deck
//        }
//    }
//    
//    try? mockPersistence.container.viewContext.save()
//    
//    return DeckListView(
//        viewModel: DeckListViewModel(persistenceController: mockPersistence)
//    )
//}
