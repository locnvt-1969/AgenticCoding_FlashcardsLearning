//
//  StatisticsViewModel.swift
//  FlashcardsLearning
//
//  Created by Speckit on 2026-02-09.
//  Task: T122-T125 (StatisticsViewModel for User Story 4)
//

import Foundation
import Combine
import CoreData

/// ViewModel for displaying learning statistics
class StatisticsViewModel: ObservableObject {
    // MARK: - Published Properties (T122)
    
    @Published var statistics: Statistics?
    @Published var cardsBreakdown: CardsBreakdown = CardsBreakdown()
    @Published var reviewForecast: [Int] = []
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    
    // MARK: - Computed Properties (T125)
    
    var totalCards: Int {
        cardsBreakdown.total
    }
    
    var masteryRate: Double {
        cardsBreakdown.masteryRate
    }
    
    var currentStreak: Int {
        Int(statistics?.currentStreak ?? 0)
    }
    
    var longestStreak: Int {
        Int(statistics?.longestStreak ?? 0)
    }
    
    var totalCardsStudied: Int {
        Int(statistics?.totalCardsStudied ?? 0)
    }
    
    var totalReviews: Int {
        Int(statistics?.totalReviews ?? 0)
    }
    
    // MARK: - Private Properties
    
    private let statisticsService: StatisticsService
    private let persistenceController: PersistenceController
    
    // MARK: - Initialization
    
    init(
        statisticsService: StatisticsService = StatisticsServiceImpl(),
        persistenceController: PersistenceController = .shared
    ) {
        self.statisticsService = statisticsService
        self.persistenceController = persistenceController
        
        // Load statistics on init
        loadStatistics()
    }
    
    // MARK: - T123: Load Statistics
    
    func loadStatistics() {
        isLoading = true
        errorMessage = nil
        
        let context = persistenceController.container.viewContext
        
        do {
            // Load main statistics
            statistics = try statisticsService.getOrCreateStatistics(context: context)
            
            // Load cards breakdown
            cardsBreakdown = try statisticsService.fetchCardsBreakdown(context: context)
            
            // Generate 7-day forecast
            reviewForecast = try statisticsService.generateReviewForecast(days: 7, context: context)
            
            isLoading = false
        } catch {
            errorMessage = "Failed to load statistics: \(error.localizedDescription)"
            isLoading = false
        }
    }
    
    // MARK: - T124: Refresh
    
    func refresh() {
        loadStatistics()
    }
}
