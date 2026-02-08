//
//  SessionSummaryView.swift
//  FlashcardsLearning
//
//  Created on 2026-02-08.
//  Task: T085 - Session summary view displaying study statistics
//

import SwiftUI

/// View displaying study session summary and statistics
struct SessionSummaryView: View {
    let cardsReviewed: Int
    let againCount: Int
    let hardCount: Int
    let goodCount: Int
    let easyCount: Int
    let successRate: Double
    let onDismiss: () -> Void
    
    var body: some View {
        VStack(spacing: 24) {
            // Header
            VStack(spacing: 8) {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 60))
                    .foregroundColor(.green)
                
                Text("Session Complete!")
                    .font(.title)
                    .fontWeight(.bold)
                
                Text("Great work on your review session")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            .padding(.top, 32)
            
            // Statistics Cards
            VStack(spacing: 16) {
                // Cards Reviewed
                StatCard(
                    title: "Cards Reviewed",
                    value: "\(cardsReviewed)",
                    icon: "square.stack.3d.up.fill",
                    color: .blue
                )
                
                // Success Rate
                StatCard(
                    title: "Success Rate",
                    value: String(format: "%.0f%%", successRate * 100),
                    icon: "chart.line.uptrend.xyaxis",
                    color: successRateColor
                )
                
                // Rating Breakdown
                VStack(spacing: 12) {
                    Text("Rating Breakdown")
                        .font(.headline)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    
                    HStack(spacing: 12) {
                        RatingStatBadge(
                            title: "Again",
                            count: againCount,
                            color: .red
                        )
                        
                        RatingStatBadge(
                            title: "Hard",
                            count: hardCount,
                            color: .orange
                        )
                        
                        RatingStatBadge(
                            title: "Good",
                            count: goodCount,
                            color: .green
                        )
                        
                        RatingStatBadge(
                            title: "Easy",
                            count: easyCount,
                            color: .blue
                        )
                    }
                }
                .padding()
                .background(Color.secondary.opacity(0.1))
                .cornerRadius(12)
            }
            .padding(.horizontal)
            
            Spacer()
            
            // Action Buttons
            VStack(spacing: 12) {
                Button(action: onDismiss) {
                    Text("Continue")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .cornerRadius(12)
                }
                
                if cardsReviewed > 0 {
                    Text("Next review: Check your due cards")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            .padding(.horizontal)
            .padding(.bottom, 32)
        }
    }
    
    private var successRateColor: Color {
        if successRate >= 0.8 {
            return .green
        } else if successRate >= 0.6 {
            return .orange
        } else {
            return .red
        }
    }
}

/// Statistics card component
struct StatCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.system(size: 32))
                .foregroundColor(color)
                .frame(width: 50)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                
                Text(value)
                    .font(.title2)
                    .fontWeight(.bold)
            }
            
            Spacer()
        }
        .padding()
        .background(Color.secondary.opacity(0.1))
        .cornerRadius(12)
    }
}

/// Rating statistics badge
struct RatingStatBadge: View {
    let title: String
    let count: Int
    let color: Color
    
    var body: some View {
        VStack(spacing: 4) {
            Text("\(count)")
                .font(.title3)
                .fontWeight(.bold)
                .foregroundColor(color)
            
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
        .background(color.opacity(0.15))
        .cornerRadius(8)
    }
}

// MARK: - Preview

struct SessionSummaryView_Previews: PreviewProvider {
    static var previews: some View {
        SessionSummaryView(
            cardsReviewed: 25,
            againCount: 3,
            hardCount: 5,
            goodCount: 12,
            easyCount: 5,
            successRate: 0.68,
            onDismiss: { print("Dismissed") }
        )
    }
}
