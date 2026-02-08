# ViewModel Contracts: Flashcards Learning with Spaced Repetition

**Branch**: `001-flashcard-spaced-repetition`  
**Date**: 2026-02-08  
**Purpose**: Define ViewModel interfaces and responsibilities for MVVM architecture

## Overview

This document specifies the contracts (interfaces) for all ViewModels in the application. Each ViewModel follows MVVM principles with clear separation between presentation logic (ViewModel) and UI (SwiftUI Views).

## Architecture Principles

1. **ViewModels are ObservableObjects**: Use `@Published` properties for reactive UI updates
2. **ViewModels don't reference Views**: Navigation via Coordinator pattern
3. **ViewModels delegate domain logic to Services**: No business logic in ViewModels
4. **ViewModels are testable**: Can be tested without UI framework
5. **No CoreData in ViewModels**: Use services that abstract persistence

---

## DeckListViewModel

**Purpose**: Manage deck listing, creation, and deletion

### Published Properties

```swift
class DeckListViewModel: ObservableObject {
    // MARK: - Published Properties (Observable by View)
    
    @Published var decks: [Deck] = []
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    @Published var showingCreateDeckSheet: Bool = false
    @Published var deckToDelete: Deck?
    @Published var showingDeleteConfirmation: Bool = false
}
```

### Inputs (Methods called from View)

```swift
// MARK: - Inputs
    
/// Load all decks from persistence
/// - Complexity: O(n) where n is number of decks
/// - Side effects: Updates `decks` and `isLoading`
func loadDecks()

/// Create a new deck with given name
/// - Parameter name: Deck name (1-100 characters)
/// - Throws: ValidationError if name is empty or duplicate
/// - Side effects: Adds deck to `decks`, dismisses sheet
func createDeck(name: String)

/// Prepare to delete a deck (shows confirmation dialog)
/// - Parameter deck: Deck to delete
/// - Side effects: Sets `deckToDelete` and `showingDeleteConfirmation`
func confirmDelete(deck: Deck)

/// Delete the confirmed deck
/// - Side effects: Removes deck from `decks`, resets confirmation state
func deleteDeck()

/// Cancel deck deletion
/// - Side effects: Resets `deckToDelete` and `showingDeleteConfirmation`
func cancelDelete()
```

### Dependencies (Injected)

```swift
// MARK: - Dependencies
    
private let persistenceController: PersistenceController
private let deckService: DeckService

init(persistenceController: PersistenceController, deckService: DeckService) {
    self.persistenceController = persistenceController
    self.deckService = deckService
    loadDecks()
}
```

### Testing Contract

```swift
// MARK: - Test Interface

/// For testing: Inject mock services
protocol DeckServiceProtocol {
    func fetchAllDecks() -> [Deck]
    func createDeck(name: String) throws -> Deck
    func deleteDeck(_ deck: Deck) throws
}

// Test example:
func testCreateDeckAddsToList() {
    let mockService = MockDeckService()
    let viewModel = DeckListViewModel(
        persistenceController: mockPersistence,
        deckService: mockService
    )
    
    viewModel.createDeck(name: "Test Deck")
    
    XCTAssertEqual(viewModel.decks.count, 1)
    XCTAssertEqual(viewModel.decks.first?.name, "Test Deck")
}
```

---

## CardListViewModel

**Purpose**: Display and manage cards within a specific deck

### Published Properties

```swift
class CardListViewModel: ObservableObject {
    // MARK: - Published Properties
    
    @Published var cards: [Card] = []
    @Published var deck: Deck
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    @Published var showingCardEditor: Bool = false
    @Published var cardToEdit: Card?
    @Published var searchText: String = ""
    
    /// Filtered cards based on search text
    var filteredCards: [Card] {
        guard !searchText.isEmpty else { return cards }
        return cards.filter { 
            $0.question.localizedCaseInsensitiveContains(searchText) ||
            $0.answer.localizedCaseInsensitiveContains(searchText)
        }
    }
}
```

### Inputs

```swift
// MARK: - Inputs
    
/// Load all cards for the current deck
func loadCards()

/// Create a new card
/// - Side effects: Shows card editor sheet
func createNewCard()

/// Edit an existing card
/// - Parameter card: Card to edit
/// - Side effects: Sets `cardToEdit` and shows editor sheet
func editCard(_ card: Card)

/// Delete a card
/// - Parameter card: Card to delete
/// - Side effects: Removes card from `cards`
func deleteCard(_ card: Card)

/// Move card to another deck
/// - Parameters:
///   - card: Card to move
///   - destinationDeck: Target deck
/// - Side effects: Removes card from `cards`
func moveCard(_ card: Card, to destinationDeck: Deck)
```

### Dependencies

```swift
// MARK: - Dependencies
    
private let cardService: CardService
private let persistenceController: PersistenceController

init(deck: Deck, 
     cardService: CardService,
     persistenceController: PersistenceController) {
    self.deck = deck
    self.cardService = cardService
    self.persistenceController = persistenceController
    loadCards()
}
```

---

## CardEditorViewModel

**Purpose**: Create or edit a single card

### Published Properties

```swift
class CardEditorViewModel: ObservableObject {
    // MARK: - Published Properties
    
    @Published var question: String = ""
    @Published var answer: String = ""
    @Published var isValid: Bool = false
    @Published var isSaving: Bool = false
    @Published var errorMessage: String?
    
    private let cardToEdit: Card?
    private let deck: Deck
}
```

### Inputs

```swift
// MARK: - Inputs
    
/// Validate current input
/// - Updates: `isValid` based on question and answer content
func validate()

/// Save the card (create or update)
/// - Returns: Saved Card
/// - Throws: ValidationError if inputs invalid
/// - Side effects: Creates/updates card in persistence
func save() async throws -> Card

/// Cancel editing
/// - Side effects: Dismisses editor (via coordinator)
func cancel()
```

### Validation Rules

```swift
// MARK: - Validation
    
private func isInputValid() -> Bool {
    !question.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
    !answer.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
    question.count <= 1000 &&
    answer.count <= 1000
}
```

---

## StudySessionViewModel

**Purpose**: Manage active study session with card reviews and ratings

### Published Properties

```swift
class StudySessionViewModel: ObservableObject {
    // MARK: - Published Properties
    
    @Published var currentCard: Card?
    @Published var remainingCardsCount: Int = 0
    @Published var isAnswerRevealed: Bool = false
    @Published var sessionState: SessionState = .notStarted
    @Published var sessionStats: SessionStats?
    
    enum SessionState {
        case notStarted
        case inProgress
        case completed
        case paused
    }
    
    struct SessionStats {
        let cardsReviewed: Int
        let againCount: Int
        let hardCount: Int
        let goodCount: Int
        let easyCount: Int
        let duration: TimeInterval
        
        var successRate: Double {
            guard cardsReviewed > 0 else { return 0 }
            return Double(goodCount + easyCount) / Double(cardsReviewed) * 100
        }
    }
    
    private var reviewQueue: [Card] = []
    private var sessionStartTime: Date?
}
```

### Inputs

```swift
// MARK: - Inputs
    
/// Start a new study session
/// - Parameter deck: Optional deck to study (nil = all decks)
/// - Side effects: Loads review queue, sets first card, starts timer
func startSession(for deck: Deck?)

/// Reveal the answer on current card
/// - Side effects: Sets `isAnswerRevealed` to true
func revealAnswer()

/// Rate the current card and move to next
/// - Parameter rating: User's rating (Again/Hard/Good/Easy)
/// - Side effects: 
///   - Updates card's SM-2 parameters
///   - Saves review record
///   - Loads next card or completes session
func rateCard(_ rating: CardRating)

/// Pause the session
/// - Side effects: Saves progress, sets state to paused
func pauseSession()

/// Resume paused session
/// - Side effects: Reloads queue, continues from last card
func resumeSession()

/// End session early
/// - Side effects: Saves final stats, sets state to completed
func endSession()

/// Restart session from beginning
/// - Side effects: Reloads original queue, resets stats
func restartSession()
```

### Dependencies

```swift
// MARK: - Dependencies
    
private let spacedRepetitionService: SpacedRepetitionService
private let reviewQueueService: ReviewQueueService
private let persistenceController: PersistenceController

init(spacedRepetitionService: SpacedRepetitionService,
     reviewQueueService: ReviewQueueService,
     persistenceController: PersistenceController) {
    self.spacedRepetitionService = spacedRepetitionService
    self.reviewQueueService = reviewQueueService
    self.persistenceController = persistenceController
}
```

### Business Logic Delegation

```swift
// MARK: - Private Helpers (Delegate to Services)
    
private func loadReviewQueue(for deck: Deck?) {
    // Delegate to ReviewQueueService
    reviewQueue = reviewQueueService.fetchDueCards(
        deck: deck,
        limit: dailyReviewLimit
    )
    remainingCardsCount = reviewQueue.count
}

private func updateCardAfterReview(card: Card, rating: CardRating) {
    // Delegate SM-2 calculation to SpacedRepetitionService
    let result = spacedRepetitionService.calculateNextReview(
        for: card,
        rating: rating
    )
    
    // Update card in persistence
    persistenceController.updateCard(card, with: result)
    
    // Create review record
    persistenceController.createReviewRecord(
        card: card,
        rating: rating,
        previousInterval: card.intervalDays,
        newInterval: result.newInterval
    )
}
```

---

## StatisticsViewModel

**Purpose**: Display aggregated learning statistics and progress

### Published Properties

```swift
class StatisticsViewModel: ObservableObject {
    // MARK: - Published Properties
    
    @Published var statistics: Statistics?
    @Published var cardsBreakdown: CardsBreakdown?
    @Published var reviewForecast: [DateForecast] = []
    @Published var recentSessions: [ReviewSession] = []
    @Published var isLoading: Bool = false
    
    struct CardsBreakdown {
        let newCards: Int
        let learning: Int
        let review: Int
        let mastered: Int
        
        var total: Int { newCards + learning + review + mastered }
    }
    
    struct DateForecast {
        let date: Date
        let dueCardsCount: Int
    }
}
```

### Inputs

```swift
// MARK: - Inputs
    
/// Load all statistics
/// - Side effects: Updates all published properties
func loadStatistics()

/// Refresh statistics (force reload)
func refresh()

/// Load review forecast for next N days
/// - Parameter days: Number of days to forecast (default: 7)
func loadForecast(days: Int = 7)
```

### Dependencies

```swift
// MARK: - Dependencies
    
private let statisticsService: StatisticsService
private let persistenceController: PersistenceController

init(statisticsService: StatisticsService,
     persistenceController: PersistenceController) {
    self.statisticsService = statisticsService
    self.persistenceController = persistenceController
    loadStatistics()
}
```

---

## Common Patterns

### Error Handling

```swift
// All ViewModels use similar error handling pattern
@Published var errorMessage: String?

private func handleError(_ error: Error) {
    switch error {
    case let validationError as ValidationError:
        errorMessage = validationError.localizedDescription
    case let persistenceError as PersistenceError:
        errorMessage = "Failed to save: \(persistenceError.localizedDescription)"
    default:
        errorMessage = "An unexpected error occurred"
    }
}
```

### Async Operations

```swift
// Use async/await with MainActor for UI updates
@MainActor
func performAsyncOperation() async {
    isLoading = true
    defer { isLoading = false }
    
    do {
        // Async work here
        let result = try await service.fetchData()
        // Update published properties
        self.data = result
    } catch {
        handleError(error)
    }
}
```

### Dependency Injection

```swift
// All ViewModels use protocol-based dependency injection for testability
protocol PersistenceControllerProtocol {
    func save() throws
    func fetch<T>(_ request: NSFetchRequest<T>) throws -> [T]
}

// In tests:
class MockPersistenceController: PersistenceControllerProtocol {
    var saveCallCount = 0
    var fetchCallCount = 0
    //... mock implementation
}
```

---

## Testing Requirements

### Unit Test Coverage

- **Target**: ≥80% for all ViewModels (per constitution)
- **Focus Areas**:
  - State management (Published property updates)
  - Input validation
  - Error handling
  - Service delegation (verify correct calls)

### Test Example Template

```swift
class StudySessionViewModelTests: XCTestCase {
    var sut: StudySessionViewModel!
    var mockSpacedRepetitionService: MockSpacedRepetitionService!
    var mockReviewQueueService: MockReviewQueueService!
    var mockPersistence: MockPersistenceController!
    
    override func setUp() {
        super.setUp()
        mockSpacedRepetitionService = MockSpacedRepetitionService()
        mockReviewQueueService = MockReviewQueueService()
        mockPersistence = MockPersistenceController()
        
        sut = StudySessionViewModel(
            spacedRepetitionService: mockSpacedRepetitionService,
            reviewQueueService: mockReviewQueueService,
            persistenceController: mockPersistence
        )
    }
    
    func testRateCardUpdatesStatistics() {
        // Given: Session in progress with card
        let card = TestDataFactory.createCard()
        sut.currentCard = card
        sut.isAnswerRevealed = true
        
        // When: Rate card as Good
        sut.rateCard(.good)
        
        // Then: Stats updated correctly
        XCTAssertEqual(mockSpacedRepetitionService.calculateCallCount, 1)
        XCTAssertEqual(mockPersistence.updateCardCallCount, 1)
        XCTAssertTrue(sut.sessionStats?.goodCount == 1)
    }
}
```

---

## Navigation Contract (Coordinator)

ViewModels never directly present or dismiss views. Navigation is handled by Coordinators.

```swift
// ViewModels expose navigation events via Combine
protocol StudySessionViewModelDelegate: AnyObject {
    func studySessionDidComplete(_ stats: SessionStats)
    func studySessionDidCancel()
}

// Coordinator handles navigation
class StudyCoordinator {
    func showStudySession(for deck: Deck?) {
        let viewModel = StudySessionViewModel(/* dependencies */)
        viewModel.delegate = self
        // Present view...
    }
}

extension StudyCoordinator: StudySessionViewModelDelegate {
    func studySessionDidComplete(_ stats: SessionStats) {
        // Navigate to summary screen
    }
    
    func studySessionDidCancel() {
        // Dismiss and return to previous screen
    }
}
```

---

## Summary

| ViewModel | Key Responsibilities | Critical Inputs |
|-----------|---------------------|-----------------|
| DeckListViewModel | List, create, delete decks | loadDecks(), createDeck(), deleteDeck() |
| CardListViewModel | List, filter, manage cards in deck | loadCards(), createNewCard(), deleteCard() |
| CardEditorViewModel | Create/edit single card | save(), validate() |
| StudySessionViewModel | Conduct study session, ratings | startSession(), rateCard(), revealAnswer() |
| StatisticsViewModel | Display progress and stats | loadStatistics(), loadForecast() |

**Contract Status**: Ready for implementation  
**Testing Ready**: Mock protocols defined for all services  
**Constitution Compliance**: ✅ UI boundaries enforced, business logic in services
