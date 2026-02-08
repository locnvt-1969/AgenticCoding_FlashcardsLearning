# Data Model: Flashcards Learning with Spaced Repetition

**Branch**: `001-flashcard-spaced-repetition`  
**Date**: 2026-02-08  
**Purpose**: Define CoreData entities, relationships, and constraints

## Overview

This document specifies the CoreData schema for the flashcards learning application. The model supports offline-first architecture with spaced repetition scheduling using the SuperMemo 2 algorithm.

## Entity Relationship Diagram

```
┌─────────────┐
│   Deck      │
│             │
│ - id        │
│ - name      │
│ - createdAt │
└──────┬──────┘
       │
       │ 1:N
       │
       ▼
┌─────────────┐           ┌──────────────────┐
│   Card      │◄──────────┤ ReviewRecord     │
│             │    N:1    │                  │
│ - id        │           │ - id             │
│ - question  │           │ - reviewedAt     │
│ - answer    │           │ - rating         │
│ - ... (SM-2)│           │ - previousInterval│
└──────┬──────┘           │ - newInterval    │
       │                  └─────────┬────────┘
       │ 1:N                        │
       │                            │ N:1
       │                            │
       │                            ▼
       │                  ┌──────────────────┐
       └─────────────────►│ ReviewSession    │
                   N:1    │                  │
                          │ - id             │
                          │ - startedAt      │
                          │ - endedAt        │
                          │ - statistics     │
                          └──────────────────┘

┌──────────────────┐     ┌──────────────────┐
│  Statistics      │     │   AppSettings    │
│  (Singleton)     │     │   (Singleton)    │
│                  │     │                  │
│ - streak info    │     │ - limits         │
│ - totals         │     │ - preferences    │
└──────────────────┘     └──────────────────┘
```

## Entity Definitions

### Deck

**Purpose**: Organize cards by subject or topic (e.g., "Spanish Vocabulary", "Biology Terms")

**Attributes**:
| Attribute | Type | Optional | Default | Constraints | Description |
|-----------|------|----------|---------|-------------|-------------|
| id | UUID | No | UUID() | Primary key, indexed | Unique identifier |
| name | String | No | "" | 1-100 chars | Deck display name |
| createdAt | Date | No | Date() | - | Creation timestamp |

**Relationships**:
- `cards`: To-many relationship with Card (inverse: `deck`)
- Delete rule: Nullify or Cascade (based on user choice in UI)

**Derived Properties** (not stored):
- `cardCount`: Count of cards relationship
- `dueCardsCount`: Count of cards where nextReviewDate <= now()
- `newCardsCount`: Count of cards where learningState == "New"

**Validation Rules**:
- Name must not be empty
- Name must be unique per device (optional constraint)

**Fetch Requests**:
```swift
// All decks sorted by name
fetch.sortDescriptors = [NSSortDescriptor(key: "name", ascending: true)]

// Decks with due cards
fetch.predicate = NSPredicate(format: "ANY cards.nextReviewDate <= %@", Date() as NSDate)
```

---

### Card

**Purpose**: Individual flashcard with question/answer and spaced repetition state

**Attributes**:
| Attribute | Type | Optional | Default | Constraints | Description |
|-----------|------|----------|---------|-------------|-------------|
| id | UUID | No | UUID() | Primary key, indexed | Unique identifier |
| question | String | No | "" | 1-1000 chars | Front of card (question) |
| answer | String | No | "" | 1-1000 chars | Back of card (answer) |
| createdAt | Date | No | Date() | - | Creation timestamp |
| lastReviewedAt | Date | Yes | nil | - | Last review timestamp |
| nextReviewDate | Date | No | Date() | Indexed | Next scheduled review |
| easeFactor | Float | No | 2.5 | 1.3-3.0 | SM-2 ease factor |
| intervalDays | Int32 | No | 0 | ≥0 | Current interval in days |
| repetitions | Int32 | No | 0 | ≥0 | Successful repetition count |
| learningState | String | No | "New" | Enum values | Current learning state |

**Relationships**:
- `deck`: To-one relationship with Deck (inverse: `cards`)
- `reviewRecords`: To-many relationship with ReviewRecord (inverse: `card`)
- Delete rule: Cascade (deleting card deletes its review records)

**Enums**:
```swift
enum LearningState: String {
    case new = "New"              // Never reviewed
    case learning = "Learning"    // interval < 21 days
    case review = "Review"        // interval >= 21 days
    case mastered = "Mastered"    // interval >= 21 days, multiple successful reviews
}
```

**State Transitions**:
- New → Learning: First review with any rating
- Learning → Review: interval reaches 21 days
- Review → Mastered: interval > 21 days AND easeFactor > 2.3
- Any → Learning: Reset on "Again" rating

**Validation Rules**:
- Question and answer must not be empty
- easeFactor: 1.3 ≤ EF ≤ 3.0
- intervalDays: 0 ≤ interval ≤ 365 (max cap per constitution)
- learningState must be valid enum value

**Indexes**:
- `nextReviewDate`: Critical for review queue queries
- `learningState`: For statistics queries

**Fetch Requests**:
```swift
// Review queue (due cards)
fetch.predicate = NSPredicate(format: "nextReviewDate <= %@", Date() as NSDate)
fetch.sortDescriptors = [
    NSSortDescriptor(key: "nextReviewDate", ascending: true),
    NSSortDescriptor(key: "createdAt", ascending: true)
]
fetch.fetchLimit = 200  // Daily review limit

// Cards by deck
fetch.predicate = NSPredicate(format: "deck == %@", deck)
fetch.sortDescriptors = [NSSortDescriptor(key: "createdAt", ascending: false)]

// New cards
fetch.predicate = NSPredicate(format: "learningState == %@", "New")
fetch.fetchLimit = 20  // Daily new card limit
```

---

### ReviewSession

**Purpose**: Track individual study sessions for statistics and history

**Attributes**:
| Attribute | Type | Optional | Default | Constraints | Description |
|-----------|------|----------|---------|-------------|-------------|
| id | UUID | No | UUID() | Primary key, indexed | Unique identifier |
| startedAt | Date | No | Date() | - | Session start time |
| endedAt | Date | Yes | nil | - | Session end time (nil = ongoing) |
| deckId | UUID | Yes | nil | - | Specific deck (nil = all decks) |
| cardsReviewed | Int32 | No | 0 | ≥0 | Total cards in session |
| againCount | Int32 | No | 0 | ≥0 | Count of "Again" ratings |
| hardCount | Int32 | No | 0 | ≥0 | Count of "Hard" ratings |
| goodCount | Int32 | No | 0 | ≥0 | Count of "Good" ratings |
| easyCount | Int32 | No | 0 | ≥0 | Count of "Easy" ratings |

**Relationships**:
- `records`: To-many relationship with ReviewRecord (inverse: `session`)
- Delete rule: Cascade (deleting session deletes its records)

**Derived Properties**:
- `duration`: endedAt - startedAt (in seconds)
- `successRate`: (goodCount + easyCount) / cardsReviewed * 100

**Validation Rules**:
- startedAt must be before endedAt (when endedAt is set)
- Rating counts must sum to cardsReviewed

**Fetch Requests**:
```swift
// Recent sessions (last 7 days)
let weekAgo = Calendar.current.date(byAdding: .day, value: -7, to: Date())!
fetch.predicate = NSPredicate(format: "startedAt >= %@", weekAgo as NSDate)
fetch.sortDescriptors = [NSSortDescriptor(key: "startedAt", ascending: false)]

// Ongoing session
fetch.predicate = NSPredicate(format: "endedAt == nil")
```

---

### ReviewRecord

**Purpose**: Individual card review within a session for detailed history

**Attributes**:
| Attribute | Type | Optional | Default | Constraints | Description |
|-----------|------|----------|---------|-------------|-------------|
| id | UUID | No | UUID() | Primary key, indexed | Unique identifier |
| reviewedAt | Date | No | Date() | Indexed | Review timestamp |
| rating | String | No | "" | Enum values | User's rating |
| previousInterval | Int32 | No | 0 | ≥0 | Interval before this review |
| newInterval | Int32 | No | 0 | ≥0 | Interval after this review |
| timeSpentSeconds | Int32 | Yes | nil | ≥0 | Time on card (optional) |

**Relationships**:
- `card`: To-one relationship with Card (inverse: `reviewRecords`)
- `session`: To-one relationship with ReviewSession (inverse: `records`)
- Delete rule: Nullify on card delete (keep history even if card deleted)

**Enums**:
```swift
enum CardRating: String {
    case again = "Again"   // Complete failure, need immediate review
    case hard = "Hard"     // Difficult recall, reduce ease factor
    case good = "Good"     // Correct answer, standard interval increase
    case easy = "Easy"     // Effortless recall, boost interval significantly
}
```

**Validation Rules**:
- rating must be valid enum value
- previousInterval and newInterval must be ≥0

**Indexes**:
- `reviewedAt`: For history queries and statistics

**Fetch Requests**:
```swift
// Review history for card
fetch.predicate = NSPredicate(format: "card == %@", card)
fetch.sortDescriptors = [NSSortDescriptor(key: "reviewedAt", ascending: false)]

// Reviews in date range
fetch.predicate = NSPredicate(
    format: "reviewedAt >= %@ AND reviewedAt <= %@",
    startDate as NSDate,
    endDate as NSDate
)
```

---

### Statistics

**Purpose**: Aggregate learning metrics (singleton entity)

**Attributes**:
| Attribute | Type | Optional | Default | Constraints | Description |
|-----------|------|----------|---------|-------------|-------------|
| id | UUID | No | UUID() | Primary key | Singleton identifier |
| currentStreak | Int32 | No | 0 | ≥0 | Consecutive days studied |
| longestStreak | Int32 | No | 0 | ≥0 | Best streak achieved |
| totalReviewsAllTime | Int32 | No | 0 | ≥0 | Lifetime review count |
| totalStudyTimeSeconds | Int64 | No | 0 | ≥0 | Lifetime study time |
| lastStudyDate | Date | Yes | nil | - | Last day user studied |

**Relationships**: None (singleton)

**Derived Properties** (calculated from queries):
- `cardsMastered`: Count of cards where learningState == "Mastered"
- `cardsLearning`: Count of cards where learningState == "Learning"
- `cardsNew`: Count of cards where learningState == "New"

**Singleton Pattern**:
```swift
static func fetchOrCreate(context: NSManagedObjectContext) -> Statistics {
    let fetch = Statistics.fetchRequest()
    fetch.fetchLimit = 1
    
    if let existing = try? context.fetch(fetch).first {
        return existing
    }
    
    let new = Statistics(context: context)
    new.id = UUID()
    return new
}
```

**Update Rules**:
- Update `currentStreak` daily: Increment if studied today, reset if gap > 1 day
- Update `longestStreak`: max(currentStreak, longestStreak)
- Increment `totalReviewsAllTime` on each card review
- Add session duration to `totalStudyTimeSeconds`

---

### AppSettings

**Purpose**: User preferences and configuration (singleton entity)

**Attributes**:
| Attribute | Type | Optional | Default | Constraints | Description |
|-----------|------|----------|---------|-------------|-------------|
| id | UUID | No | UUID() | Primary key | Singleton identifier |
| dailyNewCardLimit | Int32 | No | 20 | 1-100 | Max new cards per day |
| dailyReviewLimit | Int32 | No | 200 | 1-1000 | Max reviews per day |
| notificationsEnabled | Bool | No | false | - | Enable study reminders |
| preferredTheme | String | No | "System" | Enum values | UI theme preference |

**Relationships**: None (singleton)

**Enums**:
```swift
enum ThemePreference: String {
    case system = "System"   // Follow iOS system setting
    case light = "Light"
    case dark = "Dark"
}
```

**Singleton Pattern**: Same as Statistics entity

**Validation Rules**:
- dailyNewCardLimit: 1 ≤ limit ≤ 100
- dailyReviewLimit: 1 ≤ limit ≤ 1000

---

## Migration Strategy

### Version 1.0 (Initial Schema)

This is the initial schema. No migrations needed.

### Future Migrations

**Lightweight Migration Candidates**:
- Adding optional attributes
- Adding relationships
- Renaming entities/attributes (with renaming identifiers)

**Heavy Migration Candidates** (require custom mapping):
- Changing attribute types (e.g., String → Int)
- Splitting entities
- Complex data transformations

**Migration Testing Checklist**:
1. ✅ Create sample data with old schema
2. ✅ Export data before migration
3. ✅ Run migration on test device
4. ✅ Verify all relationships intact
5. ✅ Verify no data loss
6. ✅ Test app functionality post-migration
7. ✅ Verify automatic backup created

**Backup Strategy**:
```swift
Before migration:
1. Copy .sqlite file to backup location
2. Store backup path in UserDefaults
3. If migration fails, restore from backup
```

---

## Query Performance

### Critical Queries (must be fast)

**Review Queue** (most frequent):
```swift
// Expected: <50ms for 1000 cards
let fetch = Card.fetchRequest()
fetch.predicate = NSPredicate(format: "nextReviewDate <= %@", Date() as NSDate)
fetch.sortDescriptors = [NSSortDescriptor(key: "nextReviewDate", ascending: true)]
fetch.fetchLimit = 200
fetch.relationshipKeyPathsForPrefetching = ["deck"]
```

**Statistics Breakdown**:
```swift
// Expected: <100ms
let fetch = Card.fetchRequest()
fetch.predicate = NSPredicate(format: "learningState == %@", state)
// Use NSFetchRequest.countResultType for count-only queries
```

### Index Strategy

**Required Indexes**:
- `Card.nextReviewDate`: Review queue queries
- `Card.learningState`: Statistics queries
- `ReviewRecord.reviewedAt`: History and date range queries

**Optional Indexes** (add if needed):
- `Card.deck`: If filtering by deck is slow
- `Card.createdAt`: If sorting by creation date is slow

---

## Schema Version Control

**Current Version**: 1.0  
**Last Modified**: 2026-02-08  
**Compatibility**: iOS 15.0+, CoreData framework

**Schema Evolution Plan**:
- Version numbers track with app releases
- Major schema changes require migration plan
- All changes must pass constitution's migration safety requirements
- Test with production-scale data before release
