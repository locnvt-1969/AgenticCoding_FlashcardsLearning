//
//  StudySessionView.swift
//  FlashcardsLearning
//
//  Created by Speckit on 2026-02-08.
//  Task: T048, T086-T087 (Study Session View with rating integration)
//

import SwiftUI

/// View for active study session with card presentation and rating
struct StudySessionView: View {
    @ObservedObject var viewModel: StudySessionViewModel
    @Environment(\.dismiss) var dismiss
    @State private var showingSummary = false
    @State private var errorMessage: String?
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Progress header
                progressHeader
                
                Divider()
                
                // Card display area
                if viewModel.sessionState == .completed {
                    // Show session summary instead of empty state
                    SessionSummaryView(
                        cardsReviewed: viewModel.cardsReviewed,
                        againCount: viewModel.againCount,
                        hardCount: viewModel.hardCount,
                        goodCount: viewModel.goodCount,
                        easyCount: viewModel.easyCount,
                        successRate: viewModel.successRate,
                        onDismiss: {
                            dismiss()
                        }
                    )
                } else if let currentCard = viewModel.currentCard {
                    cardArea(for: currentCard)
                } else {
                    emptyState
                }
                
                if viewModel.sessionState != .completed {
                    Divider()
                    
                    // Action buttons or rating buttons
                    actionButtons
                }
            }
            .navigationTitle("Study Session")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("End Session") {
                        viewModel.endSession()
                        dismiss()
                    }
                }
            }
            .alert("Error", isPresented: .constant(errorMessage != nil)) {
                Button("OK") {
                    errorMessage = nil
                }
            } message: {
                if let error = errorMessage {
                    Text(error)
                }
            }
            .onAppear {
                // Start the study session when view appears
                if viewModel.sessionState == .notStarted {
                    do {
                        try viewModel.startSession()
                    } catch {
                        errorMessage = error.localizedDescription
                    }
                }
            }
        }
    }
    
    // MARK: - Subviews
    
    private var progressHeader: some View {
        HStack {
            // Remaining cards count
            VStack(alignment: .leading) {
                Text("Remaining")
                    .font(.caption)
                    .foregroundColor(.secondary)
                Text("\(viewModel.remainingCardsCount)")
                    .font(.title2)
                    .fontWeight(.bold)
            }
            
            Spacer()
            
            // Session state indicator
            sessionStateIndicator
        }
        .padding()
    }
    
    @ViewBuilder
    private var sessionStateIndicator: some View {
        switch viewModel.sessionState {
        case .active:
            Label("In Progress", systemImage: "play.circle.fill")
                .font(.caption)
                .foregroundColor(.green)
        case .paused:
            Label("Paused", systemImage: "pause.circle.fill")
                .font(.caption)
                .foregroundColor(.orange)
        case .completed:
            Label("Completed", systemImage: "checkmark.circle.fill")
                .font(.caption)
                .foregroundColor(.blue)
        case .notStarted:
            EmptyView()
        }
    }
    
    private func cardArea(for card: Card) -> some View {
        GeometryReader { geometry in
            CardView(card: card, isRevealed: $viewModel.isAnswerRevealed)
                .frame(width: geometry.size.width, height: geometry.size.height)
        }
    }
    
    private var emptyState: some View {
        VStack(spacing: 20) {
            Image(systemName: viewModel.sessionState == .notStarted ? "tray" : "checkmark.circle.fill")
                .font(.system(size: 60))
                .foregroundColor(viewModel.sessionState == .notStarted ? .gray : .green)
            
            Text(viewModel.sessionState == .notStarted ? "No Cards Available" : "All Done!")
                .font(.title)
                .fontWeight(.bold)
            
            Text(viewModel.sessionState == .notStarted 
                 ? "This deck has no cards to study right now."
                 : "You've reviewed all available cards.")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding()
    }
    
    private var actionButtons: some View {
        VStack(spacing: 16) {
            if viewModel.isAnswerRevealed {
                // Show rating buttons after answer revealed (T086-T087)
                RatingButtonsView { rating in
                    handleRating(rating)
                }
            } else {
                // Show reveal button
                Button(action: {
                    viewModel.revealAnswer()
                }) {
                    Label("Reveal Answer", systemImage: "eye")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                }
                .padding()
            }
        }
        .disabled(viewModel.currentCard == nil)
    }
    
    // MARK: - Actions
    
    /// Handle card rating with error handling (T087)
    private func handleRating(_ rating: CardRating) {
        do {
            try viewModel.rateCard(rating)
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
//
//#Preview {
//    let mockPersistence = MockPersistenceController(inMemory: true)
//    let deck = Deck(context: mockPersistence.container.viewContext)
//    deck.id = UUID()
//    deck.name = "Preview Deck"
//    
//    // Create sample card
//    let card = Card(context: mockPersistence.container.viewContext)
//    card.id = UUID()
//    card.question = "What is SwiftUI?"
//    card.answer = "A declarative UI framework for Apple platforms"
//    card.learningState = "New"
//    card.createdAt = Date()
//    card.nextReviewDate = Date()
//    card.easeFactor = 2.5
//    card.intervalDays = 0
//    card.repetitions = 0
//    card.deck = deck
//    
//    let viewModel = StudySessionViewModel(persistenceController: mockPersistence)
//    viewModel.startSession(for: deck)
//    
//    return StudySessionView(viewModel: viewModel)
//}
