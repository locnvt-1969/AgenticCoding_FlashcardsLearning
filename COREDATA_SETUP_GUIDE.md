# CoreData Model Setup Guide

**Tasks**: T008-T017 (Phase 2: CoreData Foundation)  
**Status**: Requires manual setup in Xcode  
**Estimated Time**: ~30 minutes

## ⚠️ Important: Manual Steps Required

The CoreData model file (`.xcdatamodeld`) must be created through Xcode's GUI. Follow these steps to complete Tasks T008-T017:

---

## Step 1: Create CoreData Model File (T008)

1. **Open Xcode project**: `FlashcardsLearning.xcodeproj`
2. **Select target**: `FlashcardsLearning` in Project Navigator
3. **Create new file**:
   - File → New → File (⌘N)
   - Select **Data Model** under Core Data section
   - Name: `FlashcardsModel`
   - Target: `FlashcardsLearning`
   - Save location: `FlashcardsLearning/Models/CoreData/`

---

## Step 2: Define Entities (T009-T014)

### Card Entity (T009)

1. Click **"Add Entity"** button (+)
2. Name: `Card`
3. Add attributes:
   - `id`: UUID (not optional)
   - `question`: String (not optional)
   - `answer`: String (not optional)
   - `createdAt`: Date (not optional)
   - `lastReviewedAt`: Date (optional)
   - `nextReviewDate`: Date (not optional)
   - `easeFactor`: Float (not optional)
   - `intervalDays`: Integer 32 (not optional)
   - `repetitions`: Integer 32 (not optional)
   - `learningState`: String (not optional)

4. Set default values (select attribute → Data Model Inspector):
   - `easeFactor`: 2.5
   - `intervalDays`: 0
   - `repetitions`: 0
   - `learningState`: "New"

### Deck Entity (T010)

1. Add new entity: `Deck`
2. Add attributes:
   - `id`: UUID (not optional)
   - `name`: String (not optional)
   - `createdAt`: Date (not optional)

### ReviewSession Entity (T011)

1. Add new entity: `ReviewSession`
2. Add attributes:
   - `id`: UUID (not optional)
   - `startedAt`: Date (not optional)
   - `endedAt`: Date (optional)
   - `deckId`: UUID (optional)
   - `cardsReviewed`: Integer 32 (not optional, default: 0)
   - `againCount`: Integer 32 (not optional, default: 0)
   - `hardCount`: Integer 32 (not optional, default: 0)
   - `goodCount`: Integer 32 (not optional, default: 0)
   - `easyCount`: Integer 32 (not optional, default: 0)

### ReviewRecord Entity (T012)

1. Add new entity: `ReviewRecord`
2. Add attributes:
   - `id`: UUID (not optional)
   - `reviewedAt`: Date (not optional)
   - `rating`: String (not optional)
   - `previousInterval`: Integer 32 (not optional)
   - `newInterval`: Integer 32 (not optional)
   - `timeSpentSeconds`: Integer 32 (optional)

### Statistics Entity (T013)

1. Add new entity: `Statistics`
2. Add attributes:
   - `id`: UUID (not optional)
   - `currentStreak`: Integer 32 (not optional, default: 0)
   - `longestStreak`: Integer 32 (not optional, default: 0)
   - `totalCardsStudied`: Integer 64 (not optional, default: 0) ⚠️ **CRITICAL - Must be Int64**
   - `totalReviews`: Integer 64 (not optional, default: 0) ⚠️ **CRITICAL - Must be Int64**
   - `totalStudyTimeSeconds`: Integer 32 (not optional, default: 0)
   - `lastStudyDate`: Date (optional)

### AppSettings Entity (T014)

1. Add new entity: `AppSettings`
2. Add attributes:
   - `id`: UUID (not optional)
   - `dailyNewCardLimit`: Integer 32 (not optional, default: 20)
   - `dailyReviewLimit`: Integer 32 (not optional, default: 200)
   - `notificationsEnabled`: Boolean (not optional, default: true)
   - `preferredTheme`: String (not optional, default: "System")

---

## Step 3: Define Relationships (T015)

### Deck ↔ Cards (1:N)

**On Deck entity**:
- Add relationship: `cards`
- Destination: `Card`
- Type: To Many
- Inverse: `deck`
- Delete Rule: Cascade

**On Card entity**:
- Add relationship: `deck`
- Destination: `Deck`
- Type: To One
- Inverse: `cards`
- Delete Rule: Nullify

### Card ↔ ReviewRecords (1:N)

**On Card entity**:
- Add relationship: `reviewRecords`
- Destination: `ReviewRecord`
- Type: To Many
- Inverse: `card`
- Delete Rule: Cascade

**On ReviewRecord entity**:
- Add relationship: `card`
- Destination: `Card`
- Type: To One
- Inverse: `reviewRecords`
- Delete Rule: Nullify

### ReviewSession ↔ ReviewRecords (1:N)

**On ReviewSession entity**:
- Add relationship: `records`
- Destination: `ReviewRecord`
- Type: To Many
- Inverse: `session`
- Delete Rule: Cascade

**On ReviewRecord entity**:
- Add relationship: `session`
- Destination: `ReviewSession`
- Type: To One
- Inverse: `records`
- Delete Rule: Nullify

---

## Step 4: Add Indexes (T016)

### Card Entity Indexes

1. Select `Card` entity
2. Go to **Data Model Inspector** (right panel)
3. Scroll to **Indexes** section
4. Click (+) to add indexes:
   - Index 1: `nextReviewDate`
   - Index 2: `learningState`

### ReviewRecord Entity Index

1. Select `ReviewRecord` entity
2. Add index: `reviewedAt`

---

## Step 5: Generate NSManagedObject Subclasses (T017)

1. **Select all entities** (hold ⌘ and click each: Card, Deck, ReviewSession, ReviewRecord, Statistics, AppSettings)
2. **Generate classes**:
   - Editor → Create NSManagedObject Subclass...
   - Select model: `FlashcardsModel`
   - Select all entities
   - Choose: `FlashcardsLearning` target
   - Save to: `FlashcardsLearning/Models/CoreData/`
   - **IMPORTANT**: Set **Codegen** to `Manual/None` for each entity

This will generate:
- `Card+CoreDataClass.swift`
- `Card+CoreDataProperties.swift`
- `Deck+CoreDataClass.swift`
- `Deck+CoreDataProperties.swift`
- `ReviewSession+CoreDataClass.swift`
- `ReviewSession+CoreDataProperties.swift`
- `ReviewRecord+CoreDataClass.swift`
- `ReviewRecord+CoreDataProperties.swift`
- `Statistics+CoreDataClass.swift`
- `Statistics+CoreDataProperties.swift`
- `AppSettings+CoreDataClass.swift`
- `AppSettings+CoreDataProperties.swift`

---

## Step 6: Update TestDataFactory.swift

After generating NSManagedObject subclasses:

1. Open `FlashcardsLearningTests/TestHelpers/TestDataFactory.swift`
2. **Delete the placeholder entity extensions** at the bottom of the file (lines starting with `class Deck: NSManagedObject`)
3. **Add import** at the top:
   ```swift
   @testable import FlashcardsLearning
   ```

---

## Step 7: Verify Setup

1. **Build project** (⌘B)
2. **Run tests** (⌘U)
3. Verify no CoreData errors in console

---

## Checkpoint ✅

After completing these steps, you should have:
- ✅ CoreData model with 6 entities defined
- ✅ Relationships configured (3 relationships)
- ✅ Indexes added (3 indexes)
- ✅ NSManagedObject subclasses generated (12 files)
- ✅ Project builds successfully

---

## Next Steps

Once CoreData setup is complete, you can proceed with **Phase 3: User Story 1 (MVP)** implementation starting with Task T027.

Let me know when ready to continue!
