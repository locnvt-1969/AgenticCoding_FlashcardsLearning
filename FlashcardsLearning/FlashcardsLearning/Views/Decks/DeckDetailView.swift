//
//  DeckDetailView.swift
//  FlashcardsLearning
//
//  Created by Speckit on 2026-02-09.
//  Task: T104 (DeckDetailView for User Story 3)
//

import SwiftUI
import CoreData

/// Detailed view showing deck statistics and providing navigation to cards/study
struct DeckDetailView: View {
    // MARK: - Properties
    
    @StateObject var viewModel: DeckListViewModel
    let deck: Deck
    @State private var showingCardList = false
    @State private var showingStudySession = false
    
    // MARK: - Body
    
    var body: some View {
        List {
            // Deck Information Section
            Section(header: Text("Deck Information")) {
                deckInfoView
            }
            
            // Card Statistics Section
            Section(header: Text("Statistics")) {
                statisticsView
            }
            
            // Actions Section
            Section(header: Text("Actions")) {
                actionsView
            }
        }
        .navigationTitle(deck.name ?? "Deck")
        .navigationBarTitleDisplayMode(.large)
        .sheet(isPresented: $showingCardList) {
            NavigationView {
                CardListView(viewModel: CardListViewModel(deck: deck))
            }
        }
        .sheet(isPresented: $showingStudySession) {
            NavigationView {
                StudySessionView(viewModel: StudySessionViewModel(deck: deck))
            }
        }
    }
    
    // MARK: - View Components
    
    private var deckInfoView: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Name")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                Spacer()
                Text(deck.name ?? "Unknown")
                    .font(.body)
            }
            
            if let createdAt = deck.createdAt {
                HStack {
                    Text("Created")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    Spacer()
                    Text(createdAt, style: .date)
                        .font(.body)
                }
            }
        }
    }
    
    private var statisticsView: some View {
        let stats = viewModel.getDeckStats(for: deck)
        
        return VStack(spacing: 12) {
            DeckStatRow(label: "Total Cards", value: "\(stats.total)")
            DeckStatRow(label: "Due for Review", value: "\(stats.due)", color: stats.due > 0 ? .orange : .green)
            DeckStatRow(label: "New Cards", value: "\(stats.new)", color: stats.new > 0 ? .blue : .secondary)
            DeckStatRow(label: "Remaining", value: "\(stats.total - stats.due - stats.new)", color: .secondary)
        }
    }
    
    private var actionsView: some View {
        VStack(spacing: 0) {
            // Study Button
            Button(action: {
                showingStudySession = true
            }) {
                HStack {
                    Image(systemName: "brain.head.profile")
                        .foregroundColor(.blue)
                    Text("Study Cards")
                    Spacer()
                    if viewModel.getDeckStats(for: deck).due > 0 {
                        Badge(count: viewModel.getDeckStats(for: deck).due, color: .orange)
                    }
                }
            }
            .disabled(viewModel.getDeckStats(for: deck).total == 0)
            
            Divider()
            
            // View All Cards Button
            Button(action: {
                showingCardList = true
            }) {
                HStack {
                    Image(systemName: "rectangle.stack")
                        .foregroundColor(.green)
                    Text("View All Cards")
                    Spacer()
                    Text("\(viewModel.getDeckStats(for: deck).total)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
        }
    }
}

// MARK: - Supporting Views

struct DeckStatRow: View {
    let label: String
    let value: String
    var color: Color = .primary
    
    var body: some View {
        HStack {
            Text(label)
                .font(.body)
            Spacer()
            Text(value)
                .font(.headline)
                .foregroundColor(color)
        }
    }
}

struct Badge: View {
    let count: Int
    let color: Color
    
    var body: some View {
        Text("\(count)")
            .font(.caption)
            .fontWeight(.bold)
            .foregroundColor(.white)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(color)
            .cornerRadius(10)
    }
}

// MARK: - Preview

struct DeckDetailView_Previews: PreviewProvider {
    static var previews: some View {
        let persistence = PersistenceController.preview
        let context = persistence.container.viewContext
        
        // Create sample deck
        let deck = Deck(context: context)
        deck.id = UUID()
        deck.name = "Spanish Vocabulary"
        deck.createdAt = Date()
        
        // Add sample cards
        for i in 1...10 {
            let card = Card(context: context)
            card.id = UUID()
            card.question = "Question \(i)"
            card.answer = "Answer \(i)"
            card.deck = deck
            card.learningState = i <= 3 ? LearningState.new.rawValue : LearningState.review.rawValue
            card.nextReviewDate = i <= 5 ? Date().addingTimeInterval(-3600) : Date().addingTimeInterval(86400)
            card.createdAt = Date()
        }
        
        try? context.save()
        
        let viewModel = DeckListViewModel(persistenceController: persistence)
        
        return NavigationView {
            DeckDetailView(viewModel: viewModel, deck: deck)
        }
    }
}
