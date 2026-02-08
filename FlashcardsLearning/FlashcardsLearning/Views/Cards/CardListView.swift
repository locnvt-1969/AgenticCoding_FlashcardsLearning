//
//  CardListView.swift
//  FlashcardsLearning
//
//  Created by Speckit on 2026-02-08.
//  Task: T047 (Card List View implementation)
//

import SwiftUI

/// View displaying list of cards in a deck with search and CRUD operations
struct CardListView: View {
    @ObservedObject var viewModel: CardListViewModel
    @State private var showingDeleteConfirmation = false
    @State private var cardToDelete: Card?
    @State private var showingStudySession = false
    
    var body: some View {
        VStack {
            if viewModel.isLoading {
                ProgressView("Loading cards...")
                    .padding()
            } else if viewModel.filteredCards.isEmpty {
                emptyState
            } else {
                cardsList
            }
        }
        .navigationTitle(viewModel.deck.name ?? "")
        .searchable(text: $viewModel.searchText, prompt: "Search cards")
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button(action: {
                    viewModel.createNewCard()
                }) {
                    Label("Add Card", systemImage: "plus")
                }
            }
            
            ToolbarItem(placement: .secondaryAction) {
                Button(action: {
                    showingStudySession = true
                }) {
                    Label("Study", systemImage: "brain")
                }
                .disabled(viewModel.cards.isEmpty)
            }
        }
        .sheet(isPresented: $viewModel.showingCardEditor) {
            if let cardToEdit = viewModel.cardToEdit {
                // Edit existing card
                CardEditorView(
                    viewModel: CardEditorViewModel(
                        deck: viewModel.deck,
                        cardToEdit: cardToEdit
                    )
                )
                .onDisappear {
                    viewModel.refreshAfterEdit()
                }
            } else {
                // Create new card
                CardEditorView(
                    viewModel: CardEditorViewModel(
                        deck: viewModel.deck
                    )
                )
                .onDisappear {
                    viewModel.refreshAfterEdit()
                }
            }
        }
        .alert("Delete Card", isPresented: $showingDeleteConfirmation, presenting: cardToDelete) { card in
            Button("Delete", role: .destructive) {
                viewModel.deleteCard(card)
            }
            Button("Cancel", role: .cancel) {}
        } message: { card in
            Text("Are you sure you want to delete this card?\n\n\(card.question)")
        }
        .sheet(isPresented: $showingStudySession) {
            NavigationView {
                StudySessionView(viewModel: StudySessionViewModel(deck: viewModel.deck))
            }
        }
        .alert("Error", isPresented: .constant(viewModel.errorMessage != nil)) {
            Button("OK") {
                viewModel.errorMessage = nil
            }
        } message: {
            Text(viewModel.errorMessage ?? "")
        }
        .onAppear {
            // T054A: Reload cards when view appears to reflect changes from child views (FR-040)
            viewModel.loadCards()
        }
    }
    
    // MARK: - Subviews
    
    private var cardsList: some View {
        List {
            ForEach(viewModel.filteredCards, id: \.id) { card in
                CardRowView(card: card)
                    .contentShape(Rectangle())
                    .onTapGesture {
                        viewModel.editCard(card)
                    }
                    .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                        Button(role: .destructive) {
                            cardToDelete = card
                            showingDeleteConfirmation = true
                        } label: {
                            Label("Delete", systemImage: "trash")
                        }
                    }
                    .swipeActions(edge: .leading) {
                        Button {
                            viewModel.editCard(card)
                        } label: {
                            Label("Edit", systemImage: "pencil")
                        }
                        .tint(.blue)
                    }
            }
        }
        .listStyle(.insetGrouped)
    }
    
    private var emptyState: some View {
        VStack(spacing: 20) {
            Image(systemName: "rectangle.stack.badge.plus")
                .font(.system(size: 60))
                .foregroundColor(.gray)
            
            Text("No Cards Yet")
                .font(.title2)
                .fontWeight(.semibold)
            
            Text("Tap the + button to create your first flashcard")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
            
            Button(action: {
                viewModel.createNewCard()
            }) {
                Label("Create Card", systemImage: "plus.circle.fill")
                    .font(.headline)
                    .padding()
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(10)
            }
        }
        .padding()
    }
}

/// Row view for individual card in list
struct CardRowView: View {
    let card: Card
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            // Question
            Text(card.question ?? "")
                .font(.headline)
                .lineLimit(2)
            
            // Answer preview
            Text(card.answer ?? "")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .lineLimit(1)
            
            // Metadata
            HStack {
                // Learning state badge
                Text(card.learningState ?? "")
                    .font(.caption2)
                    .fontWeight(.semibold)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(learningStateColor(card.learningState ?? "").opacity(0.2))
                    .foregroundColor(learningStateColor(card.learningState ?? ""))
                    .cornerRadius(4)
                
                Spacer()
                
                // Next review date
                if let nextReview = card.nextReviewDate {
                    Text(nextReview.reviewScheduleText)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding(.vertical, 4)
    }
    
    private func learningStateColor(_ state: String) -> Color {
        switch state {
        case "New": return .blue
        case "Learning": return .orange
        case "Review": return .green
        case "Mastered": return .purple
        default: return .gray
        }
    }
}

//#Preview {
//    let mockPersistence = MockPersistenceController(inMemory: true)
//    let deck = Deck(context: mockPersistence.container.viewContext)
//    deck.id = UUID()
//    deck.name = "Preview Deck"
//    
//    // Create sample cards
//    for i in 1...5 {
//        let card = Card(context: mockPersistence.container.viewContext)
//        card.id = UUID()
//        card.question = "Question \(i)?"
//        card.answer = "Answer \(i)"
//        card.learningState = ["New", "Learning", "Review"][i % 3]
//        card.createdAt = Date()
//        card.nextReviewDate = Date()
//        card.easeFactor = 2.5
//        card.intervalDays = 0
//        card.repetitions = 0
//        card.deck = deck
//    }
//    
//    return NavigationView {
//        CardListView(
//            viewModel: CardListViewModel(
//                deck: deck,
//                persistenceController: mockPersistence
//            )
//        )
//    }
//}
