//
//  StudySessionViewModel.swift
//  FlashcardsLearning
//
//  Created by Speckit on 2026-02-08.
//  Task: T043-T044, T079-T083, T091 (StudySession ViewModel with rating and interruption handling)
//

import Foundation
import Combine
import CoreData
import UIKit // T091 - for app lifecycle notifications

/// ViewModel for managing active study sessions
/// Handles card presentation, answer reveal, rating, and statistics
class StudySessionViewModel: ObservableObject {
    // MARK: - Published Properties
    
    @Published var currentCard: Card?
    @Published var remainingCardsCount: Int = 0
    @Published var isAnswerRevealed: Bool = false
    @Published var sessionState: SessionState = .notStarted
    
    // Session Statistics (T082)
    @Published var cardsReviewed: Int = 0
    @Published var againCount: Int = 0
    @Published var hardCount: Int = 0
    @Published var goodCount: Int = 0
    @Published var easyCount: Int = 0
    @Published var successRate: Double = 0.0
    
    // MARK: - Types
    
    enum SessionState {
        case notStarted
        case active
        case completed
        case paused
    }
    
    // MARK: - Private Properties
    
    private var reviewQueue: [Card] = []
    private let persistenceController: PersistenceController
    private let cardService: CardService
    private let spacedRepetitionService: SpacedRepetitionService
    private let reviewQueueService: ReviewQueueService
    private let context: NSManagedObjectContext
    
    private var deck: Deck?
    private var reviewSession: ReviewSession?
    private var sessionStartTime: Date?
    private var cardStartTime: Date?
    
    // MARK: - Initialization
    
    init(
        deck: Deck? = nil,
        cardService: CardService,
        spacedRepetitionService: SpacedRepetitionService,
        reviewQueueService: ReviewQueueService,
        context: NSManagedObjectContext
    ) {
        self.deck = deck
        self.cardService = cardService
        self.spacedRepetitionService = spacedRepetitionService
        self.reviewQueueService = reviewQueueService
        self.context = context
        self.persistenceController = PersistenceController.shared
        
        // T091 - Setup interruption handling (save on app backgrounding per FR-035)
        setupInterruptionHandling()
    }
    
    convenience init(
        deck: Deck? = nil,
        cardService: CardService = CardService(),
        persistenceController: PersistenceController = .shared
    ) {
        let spacedRepService = SpacedRepetitionServiceImpl(persistenceController: persistenceController)
        let queueService = ReviewQueueServiceImpl(persistenceController: persistenceController)
        self.init(
            deck: deck,
            cardService: cardService,
            spacedRepetitionService: spacedRepService,
            reviewQueueService: queueService,
            context: persistenceController.container.viewContext
        )
    }
    
    deinit {
        // T091 - Cleanup notification observers
        NotificationCenter.default.removeObserver(self)
    }
    
    // MARK: - Private Setup
    
    /// Setup interruption handling to save progress when app backgrounds (T091)
    private func setupInterruptionHandling() {
        // Listen for app backgrounding events (FR-035)
        NotificationCenter.default.addObserver(
            forName: UIApplication.willResignActiveNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            self?.handleAppBackgrounding()
        }
        
        NotificationCenter.default.addObserver(
            forName: UIApplication.didEnterBackgroundNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            self?.handleAppBackgrounding()
        }
    }
    
    /// Handle app backgrounding by saving progress (T091)
    private func handleAppBackgrounding() {
        guard sessionState == .active else { return }
        
        // Save current progress before app backgrounds
        // If we're in the middle of a session, we'll save the review session state
        reviewSession?.endedAt = Date()
        
        // Attempt to save (use try? to prevent crashes on background)
        try? context.save()
    }
    
    // MARK: - Session Control
    
    /// Start a new study session
    /// - Parameter deck: Deck to study (loads cards from this deck)
    func startSession(for deck: Deck) throws {
        self.deck = deck
        try startSession()
    }
    
    /// Start a new study session (using deck from initializer)
    func startSession() throws {
        guard let deck = deck else {
            throw StudySessionError.noDeckSelected
        }
        
        // Create ReviewSession entity to track this session
        let session = ReviewSession(context: context)
        session.id = UUID()
        session.startedAt = Date()
        session.deckId = deck.id
        session.cardsReviewed = 0
        session.againCount = 0
        session.hardCount = 0
        session.goodCount = 0
        session.easyCount = 0
        self.reviewSession = session
        
        // Fetch due and new cards using ReviewQueueService (T080)
        let dueCards = try reviewQueueService.fetchDueCards(deck: deck, limit: 50)
        let newCards = try reviewQueueService.fetchNewCards(deck: deck, limit: 20)
        
        // Combine queues (due cards first, then new cards)
        reviewQueue = dueCards + newCards
        remainingCardsCount = reviewQueue.count
        
        // Load first card
        loadNextCard()
        
        // Update state
        sessionState = .active
        sessionStartTime = Date()
        cardStartTime = Date()
        
        // Save context
        try context.save()
    }
    
    /// Reveal the answer for current card
    func revealAnswer() {
        guard currentCard != nil else { return }
        isAnswerRevealed = true
    }
    
    /// Rate the current card and schedule next review (T079)
    /// - Parameter rating: User's self-assessment rating
    func rateCard(_ rating: CardRating) throws {
        guard let card = currentCard else {
            throw StudySessionError.noCardToRate
        }
        
        guard isAnswerRevealed else {
            throw StudySessionError.answerNotRevealed
        }
        
        // Calculate next review using SpacedRepetitionService (T080)
        let result = try spacedRepetitionService.calculateNextReview(card: card, rating: rating)
        
        // Update card with new schedule
        card.intervalDays = result.intervalDays
        card.easeFactor = Float(result.easeFactor)
        card.repetitions = result.repetitions
        card.learningState = result.learningState.rawValue
        card.nextReviewDate = result.nextReviewDate
        card.lastReviewedAt = Date()
        
        // Create review record (T081)
        try createReviewRecord(for: card, rating: rating, result: result)
        
        // Update session statistics (T082)
        updateSessionStats(rating: rating)
        
        // Save immediately (T089 - within 1 second per FR-034)
        try context.save()
        
        // Move to next card
        nextCard()
    }
    
    /// Create a review record for the rated card (T081)
    private func createReviewRecord(
        for card: Card,
        rating: CardRating,
        result: SchedulingResult
    ) throws {
        let record = ReviewRecord(context: context)
        record.id = UUID()
        record.reviewedAt = Date()
        record.rating = rating.rawValue
        record.previousInterval = card.intervalDays
        record.newInterval = result.intervalDays
        record.card = card
        record.session = reviewSession
        
        // Calculate time spent on this card
        if let startTime = cardStartTime {
            let timeSpent = Date().timeIntervalSince(startTime)
            record.timeSpentSeconds = Int32(timeSpent)
        }
    }
    
    /// Update session statistics (T082)
    private func updateSessionStats(rating: CardRating) {
        cardsReviewed += 1
        
        switch rating {
        case .again:
            againCount += 1
        case .hard:
            hardCount += 1
        case .good:
            goodCount += 1
        case .easy:
            easyCount += 1
        }
        
        // Update review session entity
        reviewSession?.cardsReviewed = Int32(cardsReviewed)
        reviewSession?.againCount = Int32(againCount)
        reviewSession?.hardCount = Int32(hardCount)
        reviewSession?.goodCount = Int32(goodCount)
        reviewSession?.easyCount = Int32(easyCount)
        
        // Calculate success rate: (good + easy) / total
        if cardsReviewed > 0 {
            successRate = Double(goodCount + easyCount) / Double(cardsReviewed)
        }
    }
    
    /// Move to next card in queue
    func nextCard() {
        // Remove current card from queue
        if !reviewQueue.isEmpty {
            reviewQueue.removeFirst()
        }
        
        // Load next card
        loadNextCard()
        
        // Reset answer revealed state
        isAnswerRevealed = false
        
        // Reset card timer
        cardStartTime = Date()
    }
    
    /// Pause the current session
    func pauseSession() {
        guard sessionState == .active else { return }
        sessionState = .paused
    }
    
    /// Resume a paused session
    func resumeSession() {
        guard sessionState == .paused else { return }
        sessionState = .active
    }
    
    /// End the current session (T083)
    func endSession() {
        // Finalize review session entity
        reviewSession?.endedAt = Date()
        
        // Save final state
        try? context.save()
        
        // Reset state
        currentCard = nil
        reviewQueue = []
        remainingCardsCount = 0
        isAnswerRevealed = false
        sessionState = .completed
    }
    
    // MARK: - Private Helpers
    
    private func loadNextCard() {
        if reviewQueue.isEmpty {
            // No more cards - session complete
            endSession()
        } else {
            currentCard = reviewQueue.first
            remainingCardsCount = reviewQueue.count
        }
    }
}

/// Errors for study session operations
enum StudySessionError: LocalizedError {
    case noDeckSelected
    case noCardToRate
    case answerNotRevealed
    
    var errorDescription: String? {
        switch self {
        case .noDeckSelected:
            return "No deck selected for study session"
        case .noCardToRate:
            return "No card available to rate"
        case .answerNotRevealed:
            return "Answer must be revealed before rating"
        }
    }
}
