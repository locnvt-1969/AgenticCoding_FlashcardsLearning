---
description: "Implementation tasks for Flashcards Learning with Spaced Repetition"
---

# Tasks: Flashcards Learning with Spaced Repetition

**Branch**: `001-flashcard-spaced-repetition`  
**Input**: Design documents from `/specs/001-flashcard-spaced-repetition/`  
**Prerequisites**: ✅ plan.md, ✅ spec.md, ✅ research.md, ✅ data-model.md, ✅ contracts/viewmodel-contracts.md

**Tests**: Per constitution (NON-NEGOTIABLE): TDD mandatory for all business logic. Tests written → Approved → Fail → Implement → Pass

**Organization**: Tasks are grouped by user story to enable independent implementation and MVP delivery

## Format: `- [ ] [ID] [P?] [Story] Description`

- **[P]**: Parallelizable (different files, no dependencies)
- **[Story]**: User story label (US1=Priority P1, US2=Priority P2, etc.)
- **File paths**: Based on structure in plan.md

---

## Phase 1: Setup (Shared Infrastructure)

**Purpose**: Initialize Xcode project and foundational structure  
**Duration**: ~2 hours  
**Blocking**: Must complete before any other phase

- [X] T001 Create Xcode project FlashcardsLearning.xcodeproj with iOS 15.0+ deployment target
- [X] T002 Configure project structure per plan.md (App/, Models/, Services/, ViewModels/, Views/, Coordinators/, Utilities/)
- [X] T003 [P] Create directory structure for FlashcardsLearningTests/ and FlashcardsLearningUITests/
- [X] T004 [P] Configure SwiftLint with .swiftlint.yml (line length: 120, disabled: trailing_whitespace)
- [X] T005 [P] Setup .gitignore for Xcode (add xcuserdata/, DerivedData/, *.xcworkspace)
- [X] T006 Create FlashcardsLearningApp.swift with @main entry point
- [X] T007 Setup initial ContentView.swift as app root

**Checkpoint**: ✅ Project builds successfully, runs on simulator

---

## Phase 2: Foundational (Blocking Prerequisites)

**Purpose**: Core infrastructure required by ALL user stories  
**Duration**: ~8 hours  
**Blocking**: Must complete before user story implementation begins

⚠️ **CRITICAL**: No user story work until this phase is complete

### CoreData Foundation

- [X] T008 Create FlashcardsModel.xcdatamodeld schema file in Models/CoreData/
- [X] T009 Define Card entity with attributes per data-model.md (id, question, answer, createdAt, lastReviewedAt, nextReviewDate, easeFactor, intervalDays, repetitions, learningState)
- [X] T010 [P] Define Deck entity with attributes (id, name, createdAt)
- [X] T011 [P] Define ReviewSession entity with attributes (id, startedAt, endedAt, deckId, cardsReviewed, againCount, hardCount, goodCount, easyCount)
- [X] T012 [P] Define ReviewRecord entity with attributes (id, reviewedAt, rating, previousInterval, newInterval, timeSpentSeconds)
- [X] T013 [P] Define Statistics entity (singleton) with attributes (id, currentStreak, longestStreak, totalReviewsAllTime, totalStudyTimeSeconds, lastStudyDate)
- [X] T014 [P] Define AppSettings entity (singleton) with attributes (id, dailyNewCardLimit, dailyReviewLimit, notificationsEnabled, preferredTheme)
- [X] T015 Setup entity relationships: Deck ↔ Cards (1:N), Card ↔ ReviewRecords (1:N), ReviewSession ↔ ReviewRecords (1:N)
- [X] T016 Add indexes: Card.nextReviewDate, Card.learningState, ReviewRecord.reviewedAt
- [X] T017 Generate NSManagedObject subclasses: Card+CoreDataClass.swift, Deck+CoreDataClass.swift, ReviewSession+CoreDataClass.swift, ReviewRecord+CoreDataClass.swift
- [X] T018 Implement PersistenceController.swift in Services/Persistence/ with shared singleton and preview context
- [X] T019 Create MigrationManager.swift in Services/Persistence/ with backup and migration validation

### Domain Models

- [X] T020 [P] Create CardRating.swift enum in Models/Domain/ (Again, Hard, Good, Easy)
- [X] T021 [P] Create LearningState.swift enum in Models/Domain/ (New, Learning, Review, Mastered)
- [X] T022 [P] Create ReviewInterval.swift value type in Models/Domain/
- [X] T023 [P] Create Date+Extensions.swift in Utilities/Extensions/ with helper methods for date calculations
- [X] T024 [P] Create Constants.swift in Utilities/ with app-wide constants (default EF, max interval, etc.)

### Test Infrastructure

- [X] T025 [P] Create MockPersistenceController.swift in FlashcardsLearningTests/TestHelpers/ with in-memory CoreData stack
- [X] T026 [P] Create TestDataFactory.swift in FlashcardsLearningTests/TestHelpers/ with methods to generate test Cards, Decks, Sessions

**Checkpoint**: ✅ CoreData stack initialized, domain models ready, test infrastructure in place

---

## Phase 3: User Story 1 - Create and Study Basic Flashcards (Priority: P1) 🎯 MVP

**Goal**: Users can create flashcards and study them by flipping to see answers  
**Independent Test**: Create a card, start study session, flip card to see answer - delivers basic flashcard functionality  
**Duration**: ~12 hours

### Tests for User Story 1 (TDD - Write First) ⚠️

> **CRITICAL**: Write these tests FIRST, verify they FAIL, then implement

#### Service Tests (100% coverage required)

- [X] T027 [P] [US1] Write test_createCard in FlashcardsLearningTests/Services/CardServiceTests.swift
- [X] T028 [P] [US1] Write test_fetchCards in FlashcardsLearningTests/Services/CardServiceTests.swift
- [X] T029 [P] [US1] Write test_updateCard in FlashcardsLearningTests/Services/CardServiceTests.swift
- [X] T030 [P] [US1] Write test_deleteCard in FlashcardsLearningTests/Services/CardServiceTests.swift

#### ViewModel Tests (≥80% coverage required)

- [X] T031 [P] [US1] Write test_createCardUpdatesViewModel in FlashcardsLearningTests/ViewModels/CardEditorViewModelTests.swift
- [X] T032 [P] [US1] Write test_validationRules in FlashcardsLearningTests/ViewModels/CardEditorViewModelTests.swift
- [ ] T033 [P] [US1] Write test_loadCards in FlashcardsLearningTests/ViewModels/CardListViewModelTests.swift
- [ ] T034 [P] [US1] Write test_startSessionLoadsFirstCard in FlashcardsLearningTests/ViewModels/StudySessionViewModelTests.swift
- [ ] T035 [P] [US1] Write test_revealAnswerChangesState in FlashcardsLearningTests/ViewModels/StudySessionViewModelTests.swift

**Verify tests FAIL** ❌ before proceeding to implementation

### Implementation for User Story 1

#### Services Layer

- [X] T036 [US1] Implement CardService protocol in Services/Cards/CardService.swift (createCard, fetchCards, updateCard, deleteCard)
- [X] T037 [US1] Implement DeckService protocol in Services/Decks/DeckService.swift (createDeck, fetchDecks, updateDeck, deleteDeck)

#### ViewModels Layer

- [X] T038 [US1] Implement CardEditorViewModel in ViewModels/CardEditorViewModel.swift with @Published properties (question, answer, isValid, isSaving)
- [X] T039 [US1] Add validation logic to CardEditorViewModel per contracts (question/answer not empty, ≤1000 chars)
- [X] T040 [US1] Implement save() method in CardEditorViewModel with async/await
- [X] T041 [US1] Implement CardListViewModel in ViewModels/CardListViewModel.swift with @Published properties (cards, deck, isLoading, searchText)
- [X] T042 [US1] Add loadCards() and filteredCards computed property to CardListViewModel
- [X] T043 [US1] Implement StudySessionViewModel in ViewModels/StudySessionViewModel.swift with @Published properties (currentCard, isAnswerRevealed, sessionState)
- [X] T044 [US1] Add startSession(deck:) and revealAnswer() methods to StudySessionViewModel

#### Views Layer

- [X] T045 [P] [US1] Create CardEditorView.swift in Views/Cards/ with question/answer text fields and save button
- [X] T046 [P] [US1] Create CardView.swift in Views/Cards/ with flip animation (question on front, answer on back)
- [X] T047 [P] [US1] Create CardListView.swift in Views/Cards/ with List displaying cards, search bar, create button
- [X] T048 [US1] Create StudySessionView.swift in Views/Study/ with CardView and reveal button
- [X] T049 [US1] Implement card flip animation in CardFlipView.swift using .transition() and .animation()

#### Integration

- [X] T050 [US1] Wire CardEditorViewModel to CardEditorView with @ObservedObject
- [X] T051 [US1] Wire CardListViewModel to CardListView with @ObservedObject
- [X] T052 [US1] Wire StudySessionViewModel to StudySessionView with @ObservedObject
- [X] T053 [US1] Setup navigation from CardListView to CardEditorView (create/edit)
- [X] T054 [US1] Setup navigation from CardListView to StudySessionView (start study)
- [X] T054A [US1] Add .onAppear lifecycle to CardListView to reload cards when returning from child views (FR-040)

**Verify tests PASS** ✅

**Checkpoint**: ✅ User Story 1 complete - users can create cards and study by flipping

---

## Phase 4: User Story 2 - Rate Memory and Schedule Reviews (Priority: P2)

**Goal**: Implement spaced repetition algorithm with Again/Hard/Good/Easy ratings  
**Independent Test**: Rate cards with different difficulties, verify next review dates calculated correctly  
**Duration**: ~16 hours

### Tests for User Story 2 (TDD - Write First) ⚠️

#### Algorithm Tests (100% coverage MANDATORY per constitution)

- [X] T055 [P] [US2] Write test_newCardWithGoodRatings (SM-2 reference test case 1) in FlashcardsLearningTests/Services/SpacedRepetitionServiceTests.swift
- [X] T056 [P] [US2] Write test_cardWithFailure (SM-2 reference test case 2) in FlashcardsLearningTests/Services/SpacedRepetitionServiceTests.swift
- [X] T057 [P] [US2] Write test_easyAnswersBoostInterval (SM-2 reference test case 3) in FlashcardsLearningTests/Services/SpacedRepetitionServiceTests.swift
- [X] T058 [P] [US2] Write test_hardAnswersDecreaseEase (SM-2 reference test case 4) in FlashcardsLearningTests/Services/SpacedRepetitionServiceTests.swift
- [X] T059 [P] [US2] Write test_easeFactor_capped_at_1_3 in SpacedRepetitionServiceTests.swift
- [X] T060 [P] [US2] Write test_interval_capped_at_365_days in SpacedRepetitionServiceTests.swift
- [X] T061 [P] [US2] Write test_deterministic_same_inputs_same_outputs in SpacedRepetitionServiceTests.swift

#### Review Queue Tests

- [X] T062 [P] [US2] Write test_fetchDueCards in FlashcardsLearningTests/Services/ReviewQueueServiceTests.swift
- [X] T063 [P] [US2] Write test_prioritizeOverdueCards in ReviewQueueServiceTests.swift
- [X] T064 [P] [US2] Write test_respectDailyLimits in ReviewQueueServiceTests.swift

#### ViewModel Tests

- [X] T065 [P] [US2] Write test_rateCardUpdatesInterval in FlashcardsLearningTests/ViewModels/StudySessionViewModelTests.swift
- [X] T066 [P] [US2] Write test_rateCardCreatesReviewRecord in StudySessionViewModelTests.swift
- [X] T067 [P] [US2] Write test_sessionSummaryCalculatesStats in StudySessionViewModelTests.swift

**Verify tests FAIL** ❌ before proceeding

### Implementation for User Story 2

#### Core Algorithm (CRITICAL)

- [X] T068 [US2] Create SpacedRepetitionService protocol in Services/SpacedRepetition/SpacedRepetitionService.swift
- [X] T069 [US2] Implement calculateNextReview(card:rating:) with SM-2 algorithm per research.md
- [X] T070 [US2] Implement ease factor calculation: EF' = EF + (0.1 - (5-q) * (0.08 + (5-q) * 0.02))
- [X] T071 [US2] Implement interval calculation with multipliers: Again(reset), Hard(1.2x), Good(2.5x), Easy(4x)
- [X] T072 [US2] Add interval capping logic (max 365 days per constitution)
- [X] T073 [US2] Add ease factor capping (min 1.3, max 3.0)
- [X] T074 [US2] Implement learning state transitions (New→Learning→Review→Mastered)

#### Review Queue Management

- [X] T075 [US2] Implement ReviewQueueService protocol in Services/SpacedRepetition/ReviewQueueService.swift
- [X] T076 [US2] Implement fetchDueCards(deck:limit:) with CoreData query (nextReviewDate <= Date())
- [X] T077 [US2] Add prioritization logic (overdue first, then due today, then new cards)
- [X] T078 [US2] Implement daily limits enforcement (new cards limit, review limit from AppSettings)

#### ViewModels Updates

- [X] T079 [US2] Add rateCard(_:) method to StudySessionViewModel
- [X] T080 [US2] Integrate SpacedRepetitionService into StudySessionViewModel
- [X] T081 [US2] Add createReviewRecord() logic in StudySessionViewModel
- [X] T082 [US2] Implement SessionStats calculation (cardsReviewed, rating breakdown, successRate)
- [X] T083 [US2] Add session summary generation when queue empty

#### Views Updates

- [X] T084 [P] [US2] Create RatingButtonsView.swift in Views/Components/ with 4 buttons (Again/Hard/Good/Easy)
- [X] T085 [P] [US2] Create SessionSummaryView.swift in Views/Study/ displaying stats (cards reviewed, success rate, next review forecast)
- [X] T086 [US2] Add RatingButtonsView to StudySessionView (shown after answer revealed)
- [X] T087 [US2] Wire rating buttons to StudySessionViewModel.rateCard()
- [X] T088 [US2] Add due cards count display on home screen

#### Data Persistence

- [X] T089 [US2] Implement immediate save after card rating (within 1 second per FR-034)
- [X] T090 [US2] Add background context for non-blocking saves in PersistenceController
- [X] T091 [US2] Implement interruption handling (save progress on app backgrounding per FR-035)
- [X] T091A [US2] Add .onAppear lifecycle to StudySessionView to automatically start session when view appears (fix session not starting issue)

**Verify tests PASS** ✅

**Checkpoint**: ✅ User Story 2 complete - spaced repetition algorithm working, cards scheduled intelligently

---

## Phase 5: User Story 3 - Organize Cards into Decks (Priority: P3)

**Goal**: Create multiple decks to organize cards by topic  
**Independent Test**: Create decks, assign cards to decks, study specific decks independently  
**Duration**: ~8 hours

### Tests for User Story 3 (TDD - Write First) ⚠️

- [X] T092 [P] [US3] Write test_createDeck in FlashcardsLearningTests/Services/DeckServiceTests.swift
- [X] T093 [P] [US3] Write test_renameDeck in DeckServiceTests.swift
- [X] T094 [P] [US3] Write test_deleteDeck in DeckServiceTests.swift
- [X] T095 [P] [US3] Write test_moveCardBetweenDecks in CardServiceTests.swift
- [X] T096 [P] [US3] Write test_loadDecksWithCounts in FlashcardsLearningTests/ViewModels/DeckListViewModelTests.swift
- [X] T097 [P] [US3] Write test_studySpecificDeck in FlashcardsLearningTests/ViewModels/StudySessionViewModelTests.swift

**Verify tests FAIL** ❌

### Implementation for User Story 3

#### ViewModels

- [X] T098 [US3] Implement DeckListViewModel in ViewModels/DeckListViewModel.swift with @Published properties (decks, isLoading, showingCreateDeckSheet)
- [X] T099 [US3] Add createDeck(name:), confirmDelete(deck:), deleteDeck() methods per contracts
- [X] T100 [US3] Update CardListViewModel to support deck filtering
- [X] T101 [US3] Add moveCard(to:) method in CardListViewModel
- [X] T102 [US3] Update StudySessionViewModel.startSession(for deck:) to filter by deck

#### Views

- [X] T103 [P] [US3] Create DeckListView.swift in Views/Decks/ with List of decks, create button
- [X] T104 [P] [US3] Create DeckDetailView.swift in Views/Decks/ showing deck name, card counts (total, due, new)
- [X] T105 [US3] Add deck selection to CardEditorView (dropdown or picker)
- [X] T106 [US3] Add deck selector to StudySessionView (study specific deck or all decks)
- [X] T107 [US3] Implement deck deletion confirmation dialog

#### Integration

- [X] T108 [US3] Setup DeckCoordinator.swift in Coordinators/ for deck navigation flow
- [X] T109 [US3] Wire DeckListView to DeckListViewModel
- [X] T110 [US3] Setup navigation: DeckListView → DeckDetailView → CardListView → StudySessionView
- [X] T111 [US3] Add tab bar or navigation menu to switch between DeckList and All Cards
- [X] T111A [US3] Add .onAppear lifecycle to DeckListView to refresh deck list and statistics when returning from child views (FR-038, FR-039, FR-040)
- [X] T111B [US3] Verify deck statistics update within 300ms on view appearance per performance target (SC-015)

**Verify tests PASS** ✅

**Checkpoint**: ✅ User Story 3 complete - users can organize cards into topic-based decks

---

## Phase 6: User Story 4 - View Learning Progress (Priority: P4)

**Goal**: Display learning statistics for motivation and progress tracking  
**Independent Test**: Study cards over multiple days, verify statistics accurately reflect activity  
**Duration**: ~10 hours

### Tests for User Story 4 (TDD - Write First) ⚠️

- [X] T112 [P] [US4] Write test_calculateStreak in FlashcardsLearningTests/Services/StatisticsServiceTests.swift
- [X] T113 [P] [US4] Write test_updateTotals in StatisticsServiceTests.swift
- [X] T114 [P] [US4] Write test_reviewForecast in StatisticsServiceTests.swift
- [X] T115 [P] [US4] Write test_cardsBreakdown in StatisticsServiceTests.swift
- [X] T116 [P] [US4] Write test_loadStatistics in FlashcardsLearningTests/ViewModels/StatisticsViewModelTests.swift

**Verify tests FAIL** ❌

### Implementation for User Story 4

#### Services

- [X] T117 [US4] Implement StatisticsService protocol in Services/Statistics/StatisticsService.swift
- [X] T118 [US4] Implement calculateStreak(lastStudyDate:) method
- [X] T119 [US4] Implement fetchCardsBreakdown() with CoreData queries by learningState
- [X] T120 [US4] Implement generateReviewForecast(days:) calculating cards due per day
- [X] T121 [US4] Add updateStatistics() method called after each session

#### ViewModels

- [X] T122 [US4] Implement StatisticsViewModel in ViewModels/StatisticsViewModel.swift with @Published properties (statistics, cardsBreakdown, reviewForecast)
- [X] T123 [US4] Add loadStatistics() method integrating StatisticsService
- [X] T124 [US4] Implement refresh() for manual stats reload
- [X] T125 [US4] Add computed properties for derived metrics (total cards, mastery rate)

#### Views

- [X] T126 [P] [US4] Create StatisticsView.swift in Views/Statistics/ with sections for streak, totals, breakdown
- [X] T127 [P] [US4] Add review forecast chart/list showing next 7 days
- [X] T128 [P] [US4] Create ProgressBar.swift in Views/Components/ for visual progress indicators
- [X] T129 [US4] Add cards breakdown pie chart or bar chart (New/Learning/Review/Mastered)
- [X] T130 [US4] Display recent sessions list with tap-to-view-details

#### Integration

- [X] T131 [US4] Wire StatisticsViewModel to StatisticsView
- [X] T132 [US4] Add Statistics tab to main navigation
- [X] T133 [US4] Link session completion to statistics update (trigger updateStatistics())

**Verify tests PASS** ✅

**Checkpoint**: ✅ User Story 4 complete - comprehensive learning statistics displayed

---

## Phase 7: Polish & Cross-Cutting Concerns

**Purpose**: Performance optimization, error handling, UI polish  
**Duration**: ~12 hours

### Performance Optimization (MANDATORY per constitution)

- [X] T134 [P] Add NSFetchedResultsController to CardListView for efficient large lists
- [X] T135 [P] Implement lazy loading in DeckListView with fetchBatchSize = 20
- [X] T136 [P] Add relationship prefetching to review queue query: relationshipKeyPathsForPrefetching = ["deck"]
- [X] T137 Profile card flip animation with Instruments Time Profiler - verify <16ms (60fps)
- [X] T138 Profile review queue load with 1000 test cards - verify <200ms per SC-005
- [X] T139 Profile memory usage during 50-card session - verify <100MB per SC-006
- [X] T140 Profile cold app launch - verify <2s per SC-007
- [X] T141 Optimize CoreData queries with proper indexes (verify nextReviewDate, learningState indexes exist)
- [X] T142 Implement background context saves to prevent UI blocking

### Error Handling & Data Safety

- [X] T143 [P] Implement error handling in all ViewModels with @Published errorMessage
- [X] T144 [P] Add validation errors for all user inputs (show inline error messages)
- [X] T145 Add retry logic for failed CoreData saves
- [X] T146 Implement automatic backup before schema migration per MigrationManager
- [X] T147 Add rollback mechanism for failed migrations
- [X] T148 Test interruption handling: simulate phone call during study session, verify progress saved

### UI/UX Polish

- [X] T149 [P] Add empty states for DeckListView, CardListView (when no data)
- [X] T150 [P] Add loading indicators during async operations
- [X] T151 [P] Implement swipe gestures for card flip (alternative to tap)
- [X] T152 [P] Add haptic feedback for rating button taps
- [X] T153 Add dark mode support (verify colors work in both light/dark themes)
- [X] T154 Add accessibility labels for VoiceOver support
- [X] T155 Implement keyboard shortcuts for rating (1=Again, 2=Hard, 3=Good, 4=Easy)

### Settings & Configuration

- [X] T156 [P] Create SettingsView.swift in Views/Settings/ with daily limits, theme selection
- [X] T157 [P] Implement AppSettingsViewModel
- [X] T158 Wire settings to AppSettings entity (singleton)
- [X] T159 Apply daily limits in ReviewQueueService

### UI Tests (Selective - Critical Flows Only)

- [X] T160 Write StudySessionUITests.swift: test complete study session flow (create card → study → rate → verify scheduled)
- [X] T161 Write CardCreationUITests.swift: test card creation validation
- [X] T162 Write DeckManagementUITests.swift: test deck creation, card assignment, deletion

### Documentation

- [X] T163 [P] Add inline documentation comments to SpacedRepetitionService (algorithm explanation)
- [X] T164 [P] Document CoreData entity relationships and constraints
- [X] T165 [P] Create README.md with setup instructions and architecture overview

**Final Checkpoint**: ✅ All features complete, performance targets met, app ready for beta testing

---

## Dependency Graph

### User Story Completion Order

```
Setup (Phase 1)
    ↓
Foundational (Phase 2) [BLOCKING ALL]
    ↓
    ├─→ US1 (P1) - Create & Study Flashcards [MVP - can ship alone]
    ├─→ US2 (P2) - Spaced Repetition [depends on US1 - builds on study flow]
    ├─→ US3 (P3) - Deck Organization [independent of US2, depends on US1]
    └─→ US4 (P4) - Statistics [depends on US2 - needs review data]
    ↓
Polish (Phase 7) [after all user stories]
```

### Critical Path

**MVP Path** (Minimum shippable product):
```
T001-T007 (Setup) → T008-T026 (Foundation) → T027-T054 (US1) = Basic flashcards app
```

**Full Feature Path**:
```
MVP → T055-T091 (US2) → T092-T111 (US3) → T112-T133 (US4) → T134-T165 (Polish)
```

### Parallel Execution Opportunities

**Phase 1 (Setup)**: T003, T004, T005 can run in parallel

**Phase 2 (Foundation)**:
- T010, T011, T012, T013, T014 (entities) can be parallel
- T020, T021, T022, T023, T024 (domain models) can be parallel
- T025, T026 (test infrastructure) can be parallel

**Phase 3 (US1 Tests)**: T027-T030 (service tests) parallel, T031-T035 (VM tests) parallel

**Phase 3 (US1 Implementation)**: T045, T046, T047 (views) can be parallel

**Phase 4 (US2 Tests)**: T055-T061 (algorithm tests) all parallel, T062-T064 (queue tests) parallel, T065-T067 (VM tests) parallel

**Phase 5 (US3 Tests)**: T092-T097 all parallel

**Phase 6 (US4 Tests)**: T112-T116 all parallel

**Phase 7 (Polish)**: T134-T136 (performance), T143-T144 (errors), T149-T155 (UI), T156-T159 (settings), T163-T165 (docs) - many can run in parallel

---

## Implementation Strategy

### MVP First Approach

**Release 0.1 (MVP)**: Complete Phases 1, 2, and 3 (User Story 1)
- **Value**: Users can create and study flashcards
- **Duration**: ~22 hours
- **Deliverable**: Basic functional flashcard app
- **Test Coverage**: Foundation 100%, US1 80%+

**Release 0.2 (Smart Scheduling)**: Add Phase 4 (User Story 2)
- **Value**: Intelligent spaced repetition scheduling
- **Duration**: +16 hours (total 38h)
- **Deliverable**: App with proven learning algorithm
- **Test Coverage**: Algorithm 100% (constitution requirement)

**Release 0.3 (Organization)**: Add Phase 5 (User Story 3)
- **Value**: Deck-based organization for multiple topics
- **Duration**: +8 hours (total 46h)

**Release 0.4 (Analytics)**: Add Phase 6 (User Story 4)
- **Value**: Progress tracking and motivation
- **Duration**: +10 hours (total 56h)

**Release 1.0 (Polish)**: Add Phase 7 (Polish)
- **Value**: Production-ready performance and UX
- **Duration**: +12 hours (total 68h)
- **Performance**: All constitutional targets met

### Testing Strategy

**TDD Workflow** (MANDATORY per constitution):
1. Write test (T027-T035 for US1)
2. Verify test FAILS ❌
3. Implement minimal code to pass (T036-T054 for US1)
4. Verify test PASSES ✅
5. Refactor while keeping tests green

**Coverage Requirements**:
- Domain logic (SpacedRepetitionService, ReviewQueueService): 100%
- ViewModels: ≥80%
- Views: Selective (critical flows only via UI tests)

---

## Task Summary

**Total Tasks**: 169  
**Parallelizable**: 52 tasks marked with [P]  
**Critical Path**: ~69.5 hours (with parallelization)  
**New Tasks (2026-02-09)**: T054A (US1 data refresh), T091A (US2 auto-start session), T111A+T111B (US3 data refresh)

### Tasks by Phase

| Phase | Task Count | Duration | User Story |
|-------|-----------|----------|------------|
| Phase 1: Setup | 7 | ~2h | - |
| Phase 2: Foundational | 19 | ~8h | - |
| Phase 3: US1 (MVP) | 29 | ~12.5h | P1 |
| Phase 4: US2 | 38 | ~16.5h | P2 |
| Phase 5: US3 | 22 | ~8.5h | P3 |
| Phase 6: US4 | 22 | ~10h | P4 |
| Phase 7: Polish | 32 | ~12h | - |

### Tasks by User Story

| User Story | Priority | Task Range | Count | MVP? |
|------------|----------|------------|-------|------|
| US1: Create & Study | P1 | T027-T054A | 29 | ✅ Yes |
| US2: Spaced Repetition | P2 | T055-T091A | 38 | 🎯 Core |
| US3: Deck Organization | P3 | T092-T111B | 22 | ➕ Nice |
| US4: Statistics | P4 | T112-T133 | 22 | ➕ Nice |

---

**Task Generation Complete**: 2026-02-08  
**Last Updated**: 2026-02-09 - Added data refresh tasks (T054A, T091A, T111A, T111B) per FR-038 to FR-041 and auto-start fix  
**Ready for**: Implementation (start with Phase 1: Setup)  
**Constitution Compliance**: ✅ TDD enforced, 100% algorithm coverage, performance targets defined including <300ms data refresh (SC-015)  
**Next Command**: Begin with `T001: Create Xcode project`
