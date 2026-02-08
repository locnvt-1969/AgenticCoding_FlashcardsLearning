//
//  CardView.swift
//  FlashcardsLearning
//
//  Created by Speckit on 2026-02-08.
//  Task: T046 (Card View with flip animation)
//

import SwiftUI

/// Flippable flashcard view showing question on front, answer on back
/// Uses 3D rotation animation for card flip effect
struct CardView: View {
    let card: Card
    @Binding var isRevealed: Bool
    
    var body: some View {
        ZStack {
            // Front (Question)
            CardFaceView(
                text: card.question ?? "",
                label: "Question",
                backgroundColor: .blue
            )
            .opacity(isRevealed ? 0 : 1)
            .rotation3DEffect(
                .degrees(isRevealed ? 180 : 0),
                axis: (x: 0, y: 1, z: 0)
            )
            
            // Back (Answer)
            CardFaceView(
                text: card.answer ?? "",
                label: "Answer",
                backgroundColor: .green
            )
            .opacity(isRevealed ? 1 : 0)
            .rotation3DEffect(
                .degrees(isRevealed ? 0 : -180),
                axis: (x: 0, y: 1, z: 0)
            )
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .onTapGesture {
            withAnimation(.easeInOut(duration: Constants.cardFlipAnimationDuration)) {
                isRevealed.toggle()
            }
        }
    }
}

/// Single face of a flashcard (front or back)
struct CardFaceView: View {
    let text: String
    let label: String
    let backgroundColor: Color
    
    var body: some View {
        VStack(spacing: 20) {
            // Label
            Text(label.uppercased())
                .font(.caption)
                .fontWeight(.semibold)
                .foregroundColor(.white.opacity(0.8))
            
            // Card text
            ScrollView {
                Text(text)
                    .font(.title2)
                    .multilineTextAlignment(.center)
                    .foregroundColor(.white)
                    .padding()
            }
            
            Spacer()
            
            // Tap hint
            Text("Tap to flip")
                .font(.caption)
                .foregroundColor(.white.opacity(0.6))
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(backgroundColor.gradient)
                .shadow(color: .black.opacity(0.2), radius: 10, x: 0, y: 5)
        )
        .padding()
    }
}

//#Preview("Question Side") {
//    let mockPersistence = MockPersistenceController(inMemory: true)
//    let card = Card(context: mockPersistence.container.viewContext)
//    card.question = "What is the capital of France?"
//    card.answer = "Paris"
//    
//    return CardView(card: card, isRevealed: .constant(false))
//}
//
//#Preview("Answer Side") {
//    let mockPersistence = MockPersistenceController(inMemory: true)
//    let card = Card(context: mockPersistence.container.viewContext)
//    card.question = "What is the capital of France?"
//    card.answer = "Paris"
//    
//    return CardView(card: card, isRevealed: .constant(true))
//}
