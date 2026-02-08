# Research: Flashcards Learning with Spaced Repetition

**Branch**: `001-flashcard-spaced-repetition`  
**Date**: 2026-02-08  
**Purpose**: Resolve technical unknowns and establish implementation approach

## Research Areas

### 1. SuperMemo 2 (SM-2) Algorithm Implementation

**Decision**: Use classic SuperMemo 2 algorithm with standard parameters

**Rationale**: 
- SM-2 is proven effective for spaced repetition (invented 1987, widely validated)
- Deterministic and well-documented with reference implementations
- Simpler than SM-15+ variants while maintaining effectiveness
- No external dependencies required - pure calculation logic

**Algorithm Details**:

```
Core Formula:
- Interval calculation based on ease factor (EF) and previous interval
- EF starts at 2.5, adjusts based on performance
- Quality ratings map to: Again (0-1), Hard (2-3), Good (4), Easy (5)

New Card Intervals:
- First review: 1 day (after initial learning in session)
- Second review (if Good): 6 days
- Subsequent: interval = previous_interval * EF

SM-2 Interval Calculation:
if quality < 3:  # Again or Hard
    interval = 1 day  # Reset
    EF = max(1.3, EF - 0.2)  # Decrease ease
elif quality == 4:  # Good
    if repetition == 0:
        interval = 1 day
    elif repetition == 1:
        interval = 6 days
    else:
        interval = previous_interval * EF
    EF unchanged
else:  # quality == 5 (Easy)
    interval = previous_interval * EF * 1.3  # Bonus multiplier
    EF = min(2.5, EF + 0.1)  # Increase ease

Ease Factor Calculation:
EF' = EF + (0.1 - (5 - quality) * (0.08 + (5 - quality) * 0.02))
where quality is 0-5 scale

Our 4-button mapping:
- Again: quality = 0 (complete failure, reset interval)
- Hard: quality = 2 (barely remembered, slight EF decrease)
- Good: quality = 4 (standard correct answer)
- Easy: quality = 5 (effortless recall, bonus interval)
```

**Reference Test Cases**:

```swift
// Test Case 1: New card with Good ratings
Card: easeFactor = 2.5, interval = 0, repetitions = 0
Rate Good → interval = 1 day, EF = 2.5, reps = 1
Rate Good → interval = 6 days, EF = 2.5, reps = 2
Rate Good → interval = 15 days, EF = 2.5, reps = 3
Rate Good → interval = 37 days, EF = 2.5, reps = 4

// Test Case 2: Card with failure
Card: interval = 15 days, EF = 2.5, reps = 3
Rate Again → interval = 1 day, EF = 2.3, reps = 0 (reset)

// Test Case 3: Easy answers boost interval
Card: interval = 6 days, EF = 2.5, reps = 2
Rate Easy → interval = 20 days, EF = 2.6, reps = 3

// Test Case 4: Hard answers decrease ease
Card: interval = 15 days, EF = 2.5, reps = 3
Rate Hard → interval = 1 day, EF = 2.3, reps = 0
```

**Implementation Requirements**:
- Isolate algorithm in `SpacedRepetitionService`
- Store per-card: easeFactor (Float, default 2.5), interval (Int days), repetitions (Int)
- Cap maximum interval at 365 days (constitution requirement)
- Cap minimum EF at 1.3 to prevent cards from becoming impossibly difficult
- Make algorithm deterministic - same inputs always produce same outputs
- Unit test coverage: 100% (constitution requirement for critical logic)

**Alternatives Considered**:
- SM-15+: Rejected - too complex for initial release, minimal benefit over SM-2 for typical users
- FSRS (Free Spaced Repetition Scheduler): Rejected - requires machine learning, not deterministic
- Anki's modified SM-2: Considered but rejected - want to use pure SM-2 for clarity and testability

---

### 2. CoreData Schema Design for Spaced Repetition

**Decision**: Single CoreData model with 6 entities and relationships optimized for review queries

**Rationale**:
- CoreData provides offline persistence, migrations, and relationship management
- Optimized fetch requests for review queue (critical path)
- Support for background saves to prevent UI blocking
- Migration support for schema evolution

**Schema Design**:

```
Entities:

Deck
- id: UUID (primary key)
- name: String
- createdAt: Date
- cardCount: Int32 (derived, not stored - calculated from relationship)
- cards: [Card] (one-to-many relationship)

Card
- id: UUID (primary key)
- question: String
- answer: String
- createdAt: Date
- lastReviewedAt: Date?
- nextReviewDate: Date (indexed for queue queries)
- easeFactor: Float (default 2.5)
- intervalDays: Int32 (default 0)
- repetitions: Int32 (default 0)
- learningState: String (enum: New, Learning, Review, Mastered)
- deck: Deck (many-to-one relationship)
- reviewRecords: [ReviewRecord] (one-to-many)

ReviewSession
- id: UUID (primary key)
- startedAt: Date
- endedAt: Date?
- deckId: UUID? (nil = all decks)
- cardsReviewed: Int32
- againCount: Int32
- hardCount: Int32
- goodCount: Int32
- easyCount: Int32
- records: [ReviewRecord] (one-to-many)

ReviewRecord
- id: UUID (primary key)
- reviewedAt: Date (indexed for history queries)
- rating: String (Again/Hard/Good/Easy)
- previousInterval: Int32
- newInterval: Int32
- timeSpentSeconds: Int32?
- card: Card (many-to-one)
- session: ReviewSession (many-to-one)

Statistics
- id: UUID (primary key, singleton)
- currentStreak: Int32
- longestStreak: Int32
- totalReviewsAllTime: Int32
- totalStudyTimeSeconds: Int64
- lastStudyDate: Date?
- cardsMastered: Int32 (derived query count)

AppSettings
- id: UUID (primary key, singleton)
- dailyNewCardLimit: Int32 (default 20)
- dailyReviewLimit: Int32 (default 200)
- notificationsEnabled: Bool
- preferredTheme: String
```

**Indexes**:
- `Card.nextReviewDate` - Critical for review queue queries
- `ReviewRecord.reviewedAt` - For statistics and history
- `Card.learningState` - For statistics breakdown

**Fetch Request Optimization**:
```swift
// Review Queue (most performance-critical)
let fetch = Card.fetchRequest()
fetch.predicate = NSPredicate(format: "nextReviewDate <= %@", Date() as NSDate)
fetch.sortDescriptors = [NSSortDescriptor(key: "nextReviewDate", ascending: true)]
fetch.fetchLimit = 200  // Daily review limit

// Include relationship data to prevent faulting
fetch.relationshipKeyPathsForPrefetching = ["deck"]
```

**Migration Strategy**:
- Use lightweight migrations where possible
- Heavy migrations: create MigrationManager with custom mapping models
- Test migrations: create sample data → export → migrate → verify integrity
- Backup before migration: `NSPersistentContainer` copy before migration

**Alternatives Considered**:
- SQLite.swift: Rejected - CoreData provides better Swift integration and migrations
- Realm: Rejected - Less mature iOS support, licensing concerns
- SwiftData: Rejected - iOS 17+ requirement, app targets iOS 15+

---

### 3. MVVM + Combine Architecture for SwiftUI

**Decision**: MVVM with ObservableObject ViewModels using Combine for reactive updates

**Rationale**:
- SwiftUI's @Published and ObservableObject provide natural MVVM integration
- Combine handles async operations and data flow elegantly
- Clear separation: View (presentation) → ViewModel (logic) → Service (domain)
- Testable: ViewModels can be tested without UI

**Architecture Pattern**:

```swift
// Service Layer (Domain Logic)
protocol SpacedRepetitionService {
    func calculateNextReview(for card: Card, rating: CardRating) -> ReviewResult
}

// ViewModel Layer (Presentation Logic)
class StudySessionViewModel: ObservableObject {
    @Published var currentCard: Card?
    @Published var isAnswerRevealed: Bool = false
    @Published var sessionSummary: SessionSummary?
    
    private let spacedRepetitionService: SpacedRepetitionService
    private let persistenceController: PersistenceController
    private var cancellables = Set<AnyCancellable>()
    
    func rateCard(_ rating: CardRating) {
        guard let card = currentCard else { return }
        
        // Business logic delegates to service
        let result = spacedRepetitionService.calculateNextReview(
            for: card, 
            rating: rating
        )
        
        // Update persistence
        persistenceController.updateCard(card, with: result)
        
        // Update UI state
        loadNextCard()
    }
}

// View Layer (SwiftUI)
struct StudySessionView: View {
    @ObservedObject var viewModel: StudySessionViewModel
    
    var body: some View {
        // Declarative UI, no business logic
        if let card = viewModel.currentCard {
            CardFlipView(card: card, isRevealed: viewModel.isAnswerRevealed)
            if viewModel.isAnswerRevealed {
                RatingButtonsView { rating in
                    viewModel.rateCard(rating)
                }
            }
        }
    }
}
```

**Key Principles**:
- Views are stateless: All state in ViewModel via @Published properties
- ViewModels don't reference Views: Use protocols for navigation (Coordinator)
- No CoreData in Views: Services handle persistence
- Async operations use Combine publishers
- Heavy computations: Dispatch to background queue, publish results on main

**Testing Strategy**:
```swift
// ViewModels are testable without UI
func testRateCardUpdatesInterval() {
    let mockService = MockSpacedRepetitionService()
    let mockPersistence = MockPersistenceController()
    let viewModel = StudySessionViewModel(
        service: mockService,
        persistence: mockPersistence
    )
    
    // Given: Card with known state
    let card = Card(easeFactor: 2.5, interval: 1)
    viewModel.currentCard = card
    
    // When: Rate as Good
    viewModel.rateCard(.good)
    
    // Then: Verify service called and persistence updated
    XCTAssertEqual(mockService.lastRating, .good)
    XCTAssertTrue(mockPersistence.updateCalled)
}
```

**Alternatives Considered**:
- MVI (Model-View-Intent): Rejected - more complex than needed for iOS
- VIPER: Rejected - over-engineered for this scale
- Plain MVC: Rejected - poor testability, violates constitution's architecture boundaries

---

### 4. Performance Optimization Strategies

**Decision**: Implement lazy loading, background context saves, and profiling-driven optimization

**Rationale**: Meet constitutional performance requirements (60fps UI, <200ms queries, <100MB memory)

**Strategies**:

**1. CoreData Performance**:
```swift
// Batch faulting for relationships
fetch.relationshipKeyPathsForPrefetching = ["deck", "reviewRecords"]

// Background context for saves (non-blocking UI)
persistenceController.performBackgroundTask { context in
    // Save operations here
    try? context.save()
}

// Fetch limits for large datasets
fetch.fetchLimit = 200  // Daily review limit
fetch.fetchBatchSize = 20  // Fault in batches

// Use NSFetchedResultsController for table views
let controller = NSFetchedResultsController(
    fetchRequest: fetch,
    managedObjectContext: context,
    sectionNameKeyPath: nil,
    cacheName: "CardsCache"
)
```

**2. UI Performance**:
```swift
// Card flip animation: Use .transition() with spring animation
.transition(.asymmetric(
    insertion: .move(edge: .trailing),
    removal: .move(edge: .leading)
))
.animation(.spring(response: 0.3, dampingFraction: 0.8), value: isFlipped)

// Lazy loading for large lists
LazyVStack {
    ForEach(cards) { card in
        CardRowView(card: card)
    }
}

// Instruments profiling:
// - Time Profiler: Identify slow functions
// - Allocations: Track memory usage
// - Leaks: Detect retain cycles in Combine chains
```

**3. Memory Management**:
```swift
// Combine cancellables: Store in Set, auto-cancel on deinit
private var cancellables = Set<AnyCancellable>()

// CoreData batch deletes for old records
let deleteRequest = NSBatchDeleteRequest(
    fetchRequest: oldRecordsFetch
)

// Limit in-memory card cache size
private var cardCache: [UUID: Card] = [:]  // Max 100 cards
```

**Testing Targets**:
- Card flip: Measure with Instruments, target <16ms
- Review queue: Test with 1000 cards, verify <200ms
- Memory: Profile 50-card session, verify <100MB
- Cold launch: Measure from tap to interactive, target <2s

**Alternatives Considered**:
- Eager loading all cards: Rejected - violates memory constraints
- Synchronous CoreData saves: Rejected - blocks UI thread
- Custom animation framework: Rejected - SwiftUI animations sufficient

---

## Summary of Decisions

| Research Area | Decision | Key Takeaway |
|---------------|----------|--------------|
| Spaced Repetition Algorithm | SuperMemo 2 (SM-2) | Proven, deterministic, testable with reference cases |
| Data Persistence | CoreData with optimized schema | Offline-first, indexed queries, migration support |
| Architecture | MVVM + Combine + Coordinators | Clear separation, testable, SwiftUI-native |
| Performance | Lazy loading + background saves + profiling | Meet 60fps, <200ms, <100MB targets |

## Implementation Readiness

✅ All unknowns resolved  
✅ Technology choices justified  
✅ Constitutional principles satisfied  
✅ Ready for Phase 1: Design (data-model.md, contracts/, quickstart.md)
