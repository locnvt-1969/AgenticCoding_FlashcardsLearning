//
//  CardEditorView.swift
//  FlashcardsLearning
//
//  Created by Speckit on 2026-02-08.
//  Task: T045 (Card Editor View implementation)
//

import SwiftUI

/// View for creating and editing flashcards
/// Presents text fields for question/answer with validation feedback
struct CardEditorView: View {
    @ObservedObject var viewModel: CardEditorViewModel
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Card Content")) {
                    // Question field
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Question")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        
                        TextEditor(text: $viewModel.question)
                            .frame(minHeight: 100)
                            .overlay(
                                RoundedRectangle(cornerRadius: 8)
                                    .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                            )
                    }
                    
                    // Answer field
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Answer")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        
                        TextEditor(text: $viewModel.answer)
                            .frame(minHeight: 100)
                            .overlay(
                                RoundedRectangle(cornerRadius: 8)
                                    .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                            )
                    }
                }
                
                // Character count
                Section {
                    HStack {
                        Text("Question: \(viewModel.question.count)/\(Constants.maxCardTextLength)")
                            .font(.caption)
                            .foregroundColor(viewModel.question.count > Constants.maxCardTextLength ? .red : .secondary)
                        
                        Spacer()
                        
                        Text("Answer: \(viewModel.answer.count)/\(Constants.maxCardTextLength)")
                            .font(.caption)
                            .foregroundColor(viewModel.answer.count > Constants.maxCardTextLength ? .red : .secondary)
                    }
                }
                
                // Error message
                if let errorMessage = viewModel.errorMessage {
                    Section {
                        Text(errorMessage)
                            .foregroundColor(.red)
                            .font(.caption)
                    }
                }
            }
            .navigationTitle("Create Card")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        Task {
                            do {
                                _ = try await viewModel.save()
                                dismiss()
                            } catch {
                                // Error message is already set in viewModel
                            }
                        }
                    }
                    .disabled(!viewModel.isValid || viewModel.isSaving)
                }
            }
        }
    }
}

//#Preview {
//    let mockPersistence = MockPersistenceController(inMemory: true)
//    let deck = Deck(context: mockPersistence.container.viewContext)
//    deck.id = UUID()
//    deck.name = "Preview Deck"
//    
//    return CardEditorView(
//        viewModel: CardEditorViewModel(
//            deck: deck,
//            persistenceController: mockPersistence
//        )
//    )
//}
