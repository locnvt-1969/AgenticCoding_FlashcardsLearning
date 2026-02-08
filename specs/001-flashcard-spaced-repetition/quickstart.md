# Quickstart Guide: Flashcards Learning with Spaced Repetition

**Branch**: `001-flashcard-spaced-repetition`  
**Date**: 2026-02-08  
**Purpose**: Developer onboarding and project setup

## Overview

This guide helps developers set up the development environment and understand the project structure for the Flashcards Learning iOS application.

## Prerequisites

- **macOS**: Ventura 13.0+ or later
- **Xcode**: 14.0+ (Swift 5.9+)
- **iOS Simulator**: iOS 15.0+
- **Git**: For version control
- **SwiftLint** (optional but recommended): `brew install swiftlint`

## Project Setup

### 1. Clone and Open Project

```bash
# Clone repository
git clone <repository-url>
cd FlashcardsLearning

# Open in Xcode
open FlashcardsLearning.xcodeproj
```

### 2. Build Configuration

The project uses standard Xcode build configurations:

```
Debug Configuration:
- Optimization: None (-Onone)
- Swift Compilation Mode: Incremental
- Enable Testability: Yes

Release Configuration:
- Optimization: Aggressive (-O)
- Swift Compilation Mode: Whole Module
- Strip Debug Symbols: Yes
```

### 3. Run the App

```bash
# Select target: FlashcardsLearning
# Select device/simulator: iPhone 14 Pro (iOS 15.0+)
# Press Cmd+R to build and run
```

**First Launch**:
- App creates CoreData stack automatically
- Creates default deck if none exists
- Ready to create cards immediately

---

## Project Architecture

### MVVM + Coordinator Pattern

```
┌─────────────┐
│    View     │ SwiftUI Views (declarative UI)
│  (SwiftUI)  │
└──────┬──────┘
       │ @ObservedObject
       ▼
┌─────────────┐
│  ViewModel  │ Presentation logic, @Published properties
└──────┬──────┘
       │ Delegates to
       ▼
┌─────────────┐
│  Service    │ Business logic (SM-2, review queue, statistics)
└──────┬──────┘
       │ Uses
       ▼
┌─────────────┐
│   Model     │ CoreData entities (Card, Deck, ReviewSession)
└─────────────┘

┌─────────────┐
│ Coordinator │ Navigation flow (presents/dismisses views)
└─────────────┘
```

### Key Components

**Models** (`FlashcardsLearning/Models/`):
- **CoreData**: Entities defined in `.xcdatamodeld`
- **Domain**: Value types and enums (CardRating, LearningState)

**Services** (`FlashcardsLearning/Services/`):
- **SpacedRepetitionService**: SM-2 algorithm implementation
- **ReviewQueueService**: Manages due cards and review prioritization
- **StatisticsService**: Calculates aggregated learning metrics
- **PersistenceController**: CoreData stack and context management

**ViewModels** (`FlashcardsLearning/ViewModels/`):
- **DeckListViewModel**: Deck management
- **StudySessionViewModel**: Study session flow
- **StatisticsViewModel**: Learning progress display

**Views** (`FlashcardsLearning/Views/`):
- **Decks/**: Deck list and details
- **Cards/**: Card list, editor, and flip view
- **Study/**: Study session and rating interface
- **Statistics/**: Progress charts and metrics

---

## Running Tests

### Unit Tests

```bash
# Run all unit tests
Cmd+U

# Run specific test class
Cmd+U with test class selected

# Run from command line
xcodebuild test \
  -scheme FlashcardsLearning \
  -destination 'platform=iOS Simulator,name=iPhone 14 Pro'
```

**Test Organization**:
```
FlashcardsLearningTests/
├── Services/
│   ├── SpacedRepetitionServiceTests.swift   # SM-2 algorithm validation
│   ├── ReviewQueueServiceTests.swift
│   └── StatisticsServiceTests.swift
├── ViewModels/
│   ├── StudySessionViewModelTests.swift
│   └── DeckListViewModelTests.swift
└── TestHelpers/
    ├── MockPersistenceController.swift      # In-memory CoreData for tests
    └── TestDataFactory.swift                # Test data generation
```

**Test Coverage Requirements**:
- **Domain logic**: 100% (SpacedRepetitionService, ReviewQueueService)
- **ViewModels**: ≥80%
- **UI**: Selective (critical user flows)

### UI Tests

```bash
# Run UI tests
Cmd+U with UI tests selected

# UI test targets:
# - Card creation flow
# - Study session complete flow
# - Deck management
```

---

## CoreData Setup

### Accessing the Stack

```swift
// In App entry point
@main
struct FlashcardsLearningApp: App {
    let persistenceController = PersistenceController.shared
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, 
                            persistenceController.container.viewContext)
        }
    }
}

// In ViewModels (inject via initializer)
class DeckListViewModel: ObservableObject {
    private let context: NSManagedObjectContext
    
    init(context: NSManagedObjectContext) {
        self.context = context
    }
}
```

### Viewing CoreData in Xcode

1. Run app in simulator
2. Debug → View Debugging → Show Memory Graph
3. Or use `.sqlite` file path from console:
   ```
   // Print in PersistenceController.init
   print("CoreData SQLite path: \(storeURL)")
   ```
4. Open with DB Browser for SQLite or Xcode's CoreData viewer

---

## Key Workflows

### Creating a Card

```swift
// User Flow:
1. Tap "Create Card" button
2. Enter question and answer
3. Select deck (or use default)
4. Tap "Save"

// Technical Flow:
DeckListView
  → CardEditorViewModel.save()
  → CardService.createCard(question:answer:deck:)
  → PersistenceController.save()
  → Card created with default SM-2 parameters (EF=2.5, interval=0)
```

### Study Session

```swift
// User Flow:
1. Tap "Study" on deck (or "Study All")
2. See card question
3. Tap to reveal answer
4. Rate: Again/Hard/Good/Easy
5. Repeat until queue empty
6. View session summary

// Technical Flow:
StudySessionView
  → StudySessionViewModel.startSession(deck:)
  → ReviewQueueService.fetchDueCards(deck:limit:)
  → Display first card
  → User rates → StudySessionViewModel.rateCard(rating:)
  → SpacedRepetitionService.calculateNextReview(card:rating:)
  → Update Card.nextReviewDate, easeFactor, interval
  → PersistenceController.createReviewRecord()
  → Load next card or complete session
```

### Spaced Repetition Calculation

```swift
// Example: Card with interval=6 days, EF=2.5, rated "Good"
let result = spacedRepetitionService.calculateNextReview(
    for: card,
    rating: .good
)

// SM-2 applies:
// newInterval = previousInterval * easeFactor
// newInterval = 6 * 2.5 = 15 days
// easeFactor unchanged for "Good" rating

// Card updated:
card.intervalDays = 15
card.nextReviewDate = Date() + 15 days
card.easeFactor = 2.5  // unchanged
card.repetitions += 1
```

---

## Development Guidelines

### Code Style

**SwiftLint Integration** (if installed):
```yaml
# .swiftlint.yml (create in project root)
disabled_rules:
  - trailing_whitespace
line_length: 120
```

**Naming Conventions**:
- ViewModels: `StudySessionViewModel` (ends with ViewModel)
- Services: `SpacedRepetitionService` (ends with Service)
- Views: `CardListView` (ends with View)
- Models: `Card`, `Deck` (noun, no suffix)

### Git Workflow

```bash
# Feature branch
git checkout -b 001-flashcard-spaced-repetition

# Commit often with clear messages
git commit -m "feat: implement SM-2 algorithm in SpacedRepetitionService"
git commit -m "test: add SM-2 reference test cases"
git commit -m "feat: add card flip animation"

# Before push: run tests
xcodebuild test -scheme FlashcardsLearning

# Push and create PR
git push origin 001-flashcard-spaced-repetition
```

### Testing Strategy

**TDD Workflow** (per constitution):
```swift
// 1. Write failing test
func testRateCardGoodIncreasesInterval() {
    let card = TestDataFactory.createCard(interval: 6, easeFactor: 2.5)
    
    let result = sut.calculateNextReview(for: card, rating: .good)
    
    XCTAssertEqual(result.newInterval, 15)  // 6 * 2.5 = 15
}

// 2. Run test (should fail - RED phase)
// 3. Implement minimal code to pass (GREEN phase)
// 4. Refactor while keeping test green
// 5. Repeat
```

---

## Debugging Tips

### Common Issues

**Issue**: CoreData migration fails
**Solution**: 
```swift
// Delete app from simulator to reset database
// Or use in-memory store for development:
container.persistentStoreDescriptions.first?.url = URL(fileURLWithPath: "/dev/null")
```

**Issue**: Cards not appearing in review queue
**Debug**:
```swift
// Check nextReviewDate
print("Next review: \(card.nextReviewDate)")
print("Current date: \(Date())")

// Verify query predicate
let fetch = Card.fetchRequest()
fetch.predicate = NSPredicate(format: "nextReviewDate <= %@", Date() as NSDate)
let dueCards = try? context.fetch(fetch)
print("Due cards count: \(dueCards?.count ?? 0)")
```

**Issue**: Performance lag during study session
**Profile**:
```bash
# Use Instruments
Product → Profile (Cmd+I)
# Select "Time Profiler" or "Allocations"
# Look for slow fetch requests or memory leaks
```

### Useful Xcode Shortcuts

- **Cmd+B**: Build
- **Cmd+R**: Run
- **Cmd+U**: Test
- **Cmd+I**: Profile with Instruments
- **Cmd+Shift+K**: Clean build folder
- **Cmd+Option+[**: Move line up
- **Cmd+Option+]**: Move line down

---

## Performance Targets

Monitor these metrics during development:

| Metric | Target | How to Measure |
|--------|--------|----------------|
| Card flip animation | <16ms (60fps) | Instruments: Core Animation FPS |
| Review queue load (1000 cards) | <200ms | XCTest measure block |
| Memory usage (50 card session) | <100MB | Instruments: Allocations |
| Cold app launch | <2s | Instruments: App Launch |

**Example Performance Test**:
```swift
func testReviewQueuePerformance() {
    measure {
        let cards = sut.fetchDueCards(deck: nil, limit: 200)
        // Should complete in <200ms
    }
}
```

---

## Useful Resources

### Documentation
- [spec.md](../spec.md) - Feature requirements and user stories
- [data-model.md](../data-model.md) - CoreData schema details
- [research.md](../research.md) - SM-2 algorithm and technical decisions
- [contracts/viewmodel-contracts.md](../contracts/viewmodel-contracts.md) - ViewModel interfaces

### External References
- [SuperMemo 2 Algorithm](https://www.supermemo.com/en/archives1990-2015/english/ol/sm2) - Original SM-2 specification
- [Apple CoreData Guide](https://developer.apple.com/documentation/coredata) - CoreData documentation
- [SwiftUI Documentation](https://developer.apple.com/documentation/swiftui) - SwiftUI framework

---

## Next Steps

After setup completion:

1. ✅ **Explore codebase**: Navigate through Models → Services → ViewModels → Views
2. ✅ **Run tests**: Verify all unit tests pass (`Cmd+U`)
3. ✅ **Run app**: Create a deck, add cards, start study session
4. ✅ **Read architecture docs**: Review [research.md](../research.md) for design decisions
5. ✅ **Pick first task**: See [tasks.md](../tasks.md) for implementation tasks (generated by `/speckit.tasks`)

---

## Support

For questions or issues:
- Check [spec.md](../spec.md) for requirements clarification
- Review [data-model.md](../data-model.md) for schema questions
- Consult [constitution.md](../../.specify/memory/constitution.md) for architectural principles

**Development Status**: Ready for implementation  
**Last Updated**: 2026-02-08  
**Constitution Compliance**: ✅ All principles satisfied
