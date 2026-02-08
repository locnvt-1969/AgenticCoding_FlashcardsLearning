//
//  RatingButtonsView.swift
//  FlashcardsLearning
//
//  Created on 2026-02-08.
//  Task: T084 - Rating buttons component for spaced repetition
//

import SwiftUI

/// View displaying four rating buttons for self-assessment
/// Again, Hard, Good, Easy correspond to different difficulty levels
struct RatingButtonsView: View {
    let onRate: (CardRating) -> Void
    
    var body: some View {
        VStack(spacing: 12) {
            Text("How well did you remember?")
                .font(.headline)
                .foregroundColor(.secondary)
                .padding(.bottom, 4)
            
            HStack(spacing: 12) {
                // Again Button (Red)
                RatingButton(
                    title: "Again",
                    subtitle: "Forgot",
                    color: .red,
                    rating: .again,
                    onTap: onRate
                )
                
                // Hard Button (Orange)
                RatingButton(
                    title: "Hard",
                    subtitle: "Difficult",
                    color: .orange,
                    rating: .hard,
                    onTap: onRate
                )
                
                // Good Button (Green)
                RatingButton(
                    title: "Good",
                    subtitle: "Correct",
                    color: .green,
                    rating: .good,
                    onTap: onRate
                )
                
                // Easy Button (Blue)
                RatingButton(
                    title: "Easy",
                    subtitle: "Perfect",
                    color: .blue,
                    rating: .easy,
                    onTap: onRate
                )
            }
        }
        .padding()
    }
}

/// Individual rating button component
struct RatingButton: View {
    let title: String
    let subtitle: String
    let color: Color
    let rating: CardRating
    let onTap: (CardRating) -> Void
    
    var body: some View {
        Button(action: {
            onTap(rating)
        }) {
            VStack(spacing: 4) {
                Text(title)
                    .font(.headline)
                    .fontWeight(.semibold)
                
                Text(subtitle)
                    .font(.caption)
                    .opacity(0.8)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(color.opacity(0.15))
            .foregroundColor(color)
            .cornerRadius(10)
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .stroke(color, lineWidth: 2)
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Preview

struct RatingButtonsView_Previews: PreviewProvider {
    static var previews: some View {
        VStack {
            Spacer()
            
            RatingButtonsView { rating in
                print("Selected rating: \(rating)")
            }
            
            Spacer()
        }
        .padding()
    }
}
