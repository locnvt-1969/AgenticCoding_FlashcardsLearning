//
//  StatisticsView.swift
//  FlashcardsLearning
//
//  Created by Speckit on 2026-02-09.
//  Task: T126-T130 (StatisticsView for User Story 4)
//

import SwiftUI
import Charts

/// View displaying learning statistics and progress
struct StatisticsView: View {
    @StateObject var viewModel = StatisticsViewModel()
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    if viewModel.isLoading {
                        ProgressView()
                            .padding()
                    } else if let error = viewModel.errorMessage {
                        ErrorView(message: error, retryAction: viewModel.refresh)
                    } else {
                        // Streak Section
                        streakSection
                        
                        // Totals Section
                        totalsSection
                        
                        // Cards Breakdown
                        breakdownSection
                        
                        // Review Forecast
                        forecastSection
                    }
                }
                .padding()
            }
            .navigationTitle("Statistics")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: viewModel.refresh) {
                        Image(systemName: "arrow.clockwise")
                    }
                }
            }
        }
    }
    
    // MARK: - View Components
    
    private var streakSection: some View {
        VStack(spacing: 12) {
            Text("Study Streak")
                .font(.headline)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            HStack(spacing: 30) {
                StreakCard(
                    title: "Current Streak",
                    value: viewModel.currentStreak,
                    icon: "flame.fill",
                    color: .orange
                )
                
                StreakCard(
                    title: "Longest Streak",
                    value: viewModel.longestStreak,
                    icon: "star.fill",
                    color: .yellow
                )
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(radius: 2)
    }
    
    private var totalsSection: some View {
        VStack(spacing: 12) {
            Text("Overall Progress")
                .font(.headline)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            VStack(spacing: 16) {
                StatRow(
                    label: "Total Cards Studied",
                    value: "\(viewModel.totalCardsStudied)",
                    icon: "book.fill",
                    color: .blue
                )
                
                StatRow(
                    label: "Total Reviews",
                    value: "\(viewModel.totalReviews)",
                    icon: "checkmark.circle.fill",
                    color: .green
                )
                
                StatRow(
                    label: "Mastery Rate",
                    value: String(format: "%.1f%%", viewModel.masteryRate * 100),
                    icon: "graduationcap.fill",
                    color: .purple
                )
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(radius: 2)
    }
    
    private var breakdownSection: some View {
        VStack(spacing: 12) {
            Text("Cards by Learning State")
                .font(.headline)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            HStack(spacing: 20) {
                BreakdownCard(
                    title: "New",
                    count: viewModel.cardsBreakdown.new,
                    color: .blue
                )
                
                BreakdownCard(
                    title: "Learning",
                    count: viewModel.cardsBreakdown.learning,
                    color: .orange
                )
                
                BreakdownCard(
                    title: "Review",
                    count: viewModel.cardsBreakdown.review,
                    color: .green
                )
                
                BreakdownCard(
                    title: "Mastered",
                    count: viewModel.cardsBreakdown.mastered,
                    color: .purple
                )
            }
            
            // Progress Bar
            ProgressBar(breakdown: viewModel.cardsBreakdown)
                .frame(height: 20)
                .cornerRadius(10)
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(radius: 2)
    }
    
    private var forecastSection: some View {
        VStack(spacing: 12) {
            Text("7-Day Review Forecast")
                .font(.headline)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            ForEach(0..<min(7, viewModel.reviewForecast.count), id: \.self) { index in
                ForecastRow(day: index, count: viewModel.reviewForecast[index])
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(radius: 2)
    }
}

// MARK: - Supporting Views

struct StreakCard: View {
    let title: String
    let value: Int
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 30))
                .foregroundColor(color)
            
            Text("\(value)")
                .font(.largeTitle)
                .fontWeight(.bold)
            
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(color.opacity(0.1))
        .cornerRadius(12)
    }
}

struct StatRow: View {
    let label: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        HStack {
            Image(systemName: icon)
                .foregroundColor(color)
                .frame(width: 30)
            
            Text(label)
                .font(.body)
            
            Spacer()
            
            Text(value)
                .font(.headline)
                .foregroundColor(color)
        }
    }
}

struct BreakdownCard: View {
    let title: String
    let count: Int
    let color: Color
    
    var body: some View {
        VStack(spacing: 4) {
            Text("\(count)")
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(color)
            
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
    }
}

struct ProgressBar: View {
    let breakdown: CardsBreakdown
    
    var body: some View {
        GeometryReader { geometry in
            HStack(spacing: 0) {
                if breakdown.total > 0 {
                    // New
                    Rectangle()
                        .fill(Color.blue)
                        .frame(width: geometry.size.width * CGFloat(breakdown.new) / CGFloat(breakdown.total))
                    
                    // Learning
                    Rectangle()
                        .fill(Color.orange)
                        .frame(width: geometry.size.width * CGFloat(breakdown.learning) / CGFloat(breakdown.total))
                    
                    // Review
                    Rectangle()
                        .fill(Color.green)
                        .frame(width: geometry.size.width * CGFloat(breakdown.review) / CGFloat(breakdown.total))
                    
                    // Mastered
                    Rectangle()
                        .fill(Color.purple)
                        .frame(width: geometry.size.width * CGFloat(breakdown.mastered) / CGFloat(breakdown.total))
                }
            }
        }
    }
}

struct ForecastRow: View {
    let day: Int
    let count: Int
    
    var body: some View {
        HStack {
            Text(dayLabel)
                .font(.body)
                .frame(width: 80, alignment: .leading)
            
            ZStack(alignment: .leading) {
                // Background
                Rectangle()
                    .fill(Color.gray.opacity(0.2))
                    .frame(height: 30)
                    .cornerRadius(4)
                
                // Foreground
                Rectangle()
                    .fill(count > 0 ? Color.blue : Color.clear)
                    .frame(width: min(CGFloat(count) * 10, 200), height: 30)
                    .cornerRadius(4)
            }
            
            Text("\(count)")
                .font(.headline)
                .foregroundColor(.primary)
                .frame(width: 40, alignment: .trailing)
        }
    }
    
    private var dayLabel: String {
        let calendar = Calendar.current
        if let date = calendar.date(byAdding: .day, value: day, to: Date()) {
            if day == 0 {
                return "Today"
            } else if day == 1 {
                return "Tomorrow"
            } else {
                let formatter = DateFormatter()
                formatter.dateFormat = "EEE"
                return formatter.string(from: date)
            }
        }
        return "Day \(day)"
    }
}

struct ErrorView: View {
    let message: String
    let retryAction: () -> Void
    
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "exclamationmark.triangle")
                .font(.system(size: 50))
                .foregroundColor(.orange)
            
            Text(message)
                .multilineTextAlignment(.center)
                .foregroundColor(.secondary)
            
            Button(action: retryAction) {
                Label("Retry", systemImage: "arrow.clockwise")
                    .padding(.horizontal, 20)
                    .padding(.vertical, 10)
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(8)
            }
        }
        .padding()
    }
}

// MARK: - Preview

struct StatisticsView_Previews: PreviewProvider {
    static var previews: some View {
        StatisticsView()
    }
}
