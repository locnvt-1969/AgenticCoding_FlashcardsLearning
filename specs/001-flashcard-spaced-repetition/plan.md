# Implementation Plan: Flashcards Learning with Spaced Repetition

**Branch**: `001-flashcard-spaced-repetition` | **Date**: 2026-02-08 | **Spec**: [spec.md](spec.md)
**Input**: Feature specification from `/specs/001-flashcard-spaced-repetition/spec.md`

**Note**: This template is filled in by the `/speckit.plan` command. See `.specify/templates/commands/plan.md` for the execution workflow.

## Summary

Build an iOS mobile flashcards learning application that implements spaced repetition for optimal memory retention. Users create flashcard decks, study in sessions, and rate their recall quality (Again/Hard/Good/Easy) to automatically schedule optimal review times using the SuperMemo 2 algorithm. The app operates entirely offline with local CoreData storage, following MVVM architecture with 60fps performance targets.

## Technical Context

**Language/Version**: Swift 5.9+  
**Primary Dependencies**: SwiftUI (UI framework), CoreData (persistence), Combine (reactive programming), XCTest (unit testing), XCUITest (UI testing)  
**Storage**: CoreData with SQLite backend for local persistence  
**Testing**: XCTest for unit tests (domain logic, algorithm), XCUITest for UI automation  
**Target Platform**: iOS 15.0+
**Project Type**: Mobile (iOS native application)  
**Architecture**: MVVM (Model-View-ViewModel) + Coordinator pattern for navigation  
**Performance Goals**: 60fps UI (16ms/frame), <200ms review queue load (1000 cards), <2s cold launch, <300ms data refresh on view appearance  
**Constraints**: Offline-capable (no network required), <100MB memory during sessions, battery-efficient background processing  
**Scale/Scope**: Single-device usage, ~10 screens (cards list, deck list, study session, statistics, settings), support up to 10,000 cards per device  
**Data Refresh Strategy**: Views must reload data on appearance using `.onAppear` lifecycle, ViewModels expose `loadData()` methods, CoreData queries optimized with fetch batching and predicates

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

### Principle I: Offline-First Architecture ✅
- **Status**: PASS
- **Compliance**: All core functionality (card creation, study sessions, scheduling, statistics) operates without network dependency (FR-042 through FR-044)
- **Implementation**: CoreData provides local persistence, SuperMemo 2 algorithm runs entirely on device
- **Data Consistency**: Automatic data refresh on view appearance (FR-038 through FR-041) ensures UI reflects latest state without manual refresh

### Principle II: Spaced Repetition Algorithm Integrity (NON-NEGOTIABLE) ✅
- **Status**: PASS
- **Compliance**: FR-017 explicitly requires SuperMemo 2 (SM-2) as baseline algorithm with deterministic, testable behavior
- **Testing Requirements**: 
  - Must implement reference test cases from SM-2 specification
  - Algorithm isolated in dedicated SpacedRepetitionService module
  - 100% unit test coverage required for scheduling logic (constitution requirement)
- **Research Needed**: SM-2 algorithm implementation details, reference test vectors

### Principle III: Test-First Development (NON-NEGOTIABLE) ✅
- **Status**: PASS
- **Compliance**: TDD mandated for all business logic (scheduling, review queue, statistics calculations)
- **Workflow**: Tests → Approval → Red → Green → Refactor
- **Coverage Targets**: Domain logic 100%, ViewModels ≥80%, UI tests selective

### Principle IV: Performance & Battery Efficiency ✅
- **Status**: PASS
- **Compliance**: Explicit performance targets defined (SC-004 through SC-007)
  - Card flip: <16ms (60fps)
  - Review queue: <200ms for 1000 cards
  - Memory: <100MB during sessions
  - Cold launch: <2s
- **Testing Requirements**: Instruments profiling mandatory before each release

### Principle V: Data Persistence & Migration Safety ✅
- **Status**: PASS
- **Compliance**: FR-034 through FR-037 mandate immediate saves, graceful interruption handling, migration validation, and automatic backups
- **Testing Requirements**: Test migrations with real-world datasets, minimum 50 test migrations in beta (SC-016)
- **Data Refresh**: FR-038 through FR-041 require automatic data refresh on view appearance with <300ms performance target (SC-015)

### Principle VI: UI State & Architecture Boundaries ✅
- **Status**: PASS
- **Compliance**: MVVM architecture enforces separation
  - SwiftUI Views: Stateless and declarative, use `.onAppear` for data refresh triggers
  - ViewModels: Business logic, expose `loadData()` methods, publish data changes via `@Published`
  - Services: Domain logic (scheduling, persistence), optimized CoreData queries
  - No CoreData access from Views
- **View Lifecycle**: Views trigger data reload via ViewModel on `.onAppear`, ensuring fresh data after navigation

### Quality Gates ✅
- **Status**: PASS
- **Requirements Met**:
  - Constitution compliance verified above
  - Test coverage: Domain 100%, ViewModels ≥80%
  - Performance: Instruments profiling planned
  - Code review: Standard practice
  - User testing: Planned for UI changes

### Gate Evaluation: ✅ APPROVED TO PROCEED

All constitutional principles are satisfied. No violations requiring justification. Ready for Phase 0 research.

## Project Structure

### Documentation (this feature)

```text
specs/001-flashcard-spaced-repetition/
├── plan.md              # This file (/speckit.plan command output)
├── research.md          # Phase 0 output (/speckit.plan command)
├── data-model.md        # Phase 1 output (/speckit.plan command)
├── quickstart.md        # Phase 1 output (/speckit.plan command)
├── contracts/           # Phase 1 output (/speckit.plan command)
│   └── viewmodel-contracts.md
└── tasks.md             # Phase 2 output (/speckit.tasks command - NOT created by /speckit.plan)
```

### Source Code (repository root)

```text
FlashcardsLearning/
├── FlashcardsLearning/
│   ├── App/
│   │   ├── FlashcardsLearningApp.swift      # App entry point
│   │   └── AppCoordinator.swift              # Root coordinator
│   ├── Models/
│   │   ├── CoreData/
│   │   │   ├── FlashcardsModel.xcdatamodeld  # CoreData schema
│   │   │   ├── Card+CoreDataClass.swift
│   │   │   ├── Deck+CoreDataClass.swift
│   │   │   ├── ReviewSession+CoreDataClass.swift
│   │   │   └── ReviewRecord+CoreDataClass.swift
│   │   └── Domain/
│   │       ├── CardRating.swift              # Enum: Again/Hard/Good/Easy
│   │       ├── LearningState.swift           # Enum: New/Learning/Review/Mastered
│   │       └── ReviewInterval.swift          # Value type for intervals
│   ├── Services/
│   │   ├── Persistence/
│   │   │   ├── PersistenceController.swift   # CoreData stack
│   │   │   └── MigrationManager.swift        # Schema migrations
│   │   ├── SpacedRepetition/
│   │   │   ├── SpacedRepetitionService.swift # SM-2 algorithm
│   │   │   └── ReviewQueueService.swift      # Queue management
│   │   └── Statistics/
│   │       └── StatisticsService.swift       # Aggregated metrics
│   ├── ViewModels/
│   │   ├── DeckListViewModel.swift
│   │   ├── CardListViewModel.swift
│   │   ├── StudySessionViewModel.swift
│   │   ├── StatisticsViewModel.swift
│   │   └── CardEditorViewModel.swift
│   ├── Views/
│   │   ├── Decks/
│   │   │   ├── DeckListView.swift
│   │   │   └── DeckDetailView.swift
│   │   ├── Cards/
│   │   │   ├── CardListView.swift
│   │   │   ├── CardEditorView.swift
│   │   │   └── CardView.swift                # Flippable card
│   │   ├── Study/
│   │   │   ├── StudySessionView.swift
│   │   │   ├── CardFlipView.swift
│   │   │   └── SessionSummaryView.swift
│   │   ├── Statistics/
│   │   │   └── StatisticsView.swift
│   │   └── Components/
│   │       ├── RatingButtonsView.swift       # Again/Hard/Good/Easy
│   │       └── ProgressBar.swift
│   ├── Coordinators/
│   │   ├── DeckCoordinator.swift
│   │   └── StudyCoordinator.swift
│   └── Utilities/
│       ├── Extensions/
│       │   └── Date+Extensions.swift
│       └── Constants.swift
├── FlashcardsLearningTests/
│   ├── Services/
│   │   ├── SpacedRepetitionServiceTests.swift  # SM-2 algorithm tests
│   │   ├── ReviewQueueServiceTests.swift
│   │   └── StatisticsServiceTests.swift
│   ├── ViewModels/
│   │   ├── StudySessionViewModelTests.swift
│   │   └── DeckListViewModelTests.swift
│   └── TestHelpers/
│       ├── MockPersistenceController.swift
│       └── TestDataFactory.swift
├── FlashcardsLearningUITests/
│   ├── StudySessionUITests.swift
│   ├── CardCreationUITests.swift
│   └── DeckManagementUITests.swift
└── FlashcardsLearning.xcodeproj
```

**Structure Decision**: iOS native mobile application structure following standard Xcode conventions. MVVM architecture with clear separation: Models (CoreData + Domain), Services (business logic), ViewModels (presentation logic), Views (SwiftUI), and Coordinators (navigation). Test targets mirror source structure for unit and UI tests.

## Complexity Tracking

> No constitutional violations detected. All principles satisfied without requiring justification.

---

## Planning Phase Complete

### Phase 0: Research ✅

**Output**: [research.md](research.md)

Key research findings documented:
- SuperMemo 2 (SM-2) algorithm implementation details with reference test cases
- CoreData schema design optimized for review queries
- MVVM + Combine architecture pattern for SwiftUI
- Performance optimization strategies (lazy loading, background saves, profiling)

All technical unknowns resolved and decisions justified.

### Phase 1: Design ✅

**Outputs**: 
- [data-model.md](data-model.md) - CoreData entity definitions with relationships and indexes
- [contracts/viewmodel-contracts.md](contracts/viewmodel-contracts.md) - ViewModel interfaces and testing contracts
- [quickstart.md](quickstart.md) - Developer onboarding guide

Complete technical specification ready for implementation.

### Post-Design Constitution Re-evaluation ✅

All constitutional principles remain satisfied after design phase:
- ✅ Offline-first: CoreData persistence, no network dependencies
- ✅ Algorithm integrity: SM-2 isolated in service with 100% test coverage plan
- ✅ Test-first: TDD workflow defined, mock protocols created
- ✅ Performance: Specific targets and measurement strategies defined (including <300ms data refresh on view appearance)
- ✅ Data safety: Migration strategy and backup procedures specified
- ✅ Architecture boundaries: Clean MVVM separation enforced with view lifecycle data refresh pattern
- ✅ Data refresh: `.onAppear` pattern ensures UI consistency across navigation (FR-038 through FR-041)

**Gate Status**: ✅ APPROVED FOR IMPLEMENTATION

### Artifacts Generated

| Artifact | Purpose | Status |
|----------|---------|--------|
| plan.md | Implementation plan (this file) | ✅ Complete |
| research.md | Technical research findings | ✅ Complete |
| data-model.md | CoreData schema specification | ✅ Complete |
| contracts/viewmodel-contracts.md | ViewModel interfaces | ✅ Complete |
| quickstart.md | Developer setup guide | ✅ Complete |
| .github/agents/copilot-instructions.md | AI agent context | ✅ Updated |

### Next Steps

1. **Run `/speckit.tasks`**: Generate implementation task list from this plan
2. **Create Xcode project**: Initialize FlashcardsLearning.xcodeproj with structure
3. **Begin TDD cycle**: Start with SpacedRepetitionService tests (SM-2 algorithm)
4. **Implement P1**: Focus on User Story 1 (Create and Study Basic Flashcards) for MVP
5. **Implement data refresh**: Add `.onAppear` lifecycle hooks to DeckListView and other navigation entry points

---

**Plan Version**: 1.1 (Updated 2026-02-09)  
**Completed**: 2026-02-08  
**Last Updated**: 2026-02-09 - Added data refresh requirements (FR-038 through FR-041)  
**Branch**: 001-flashcard-spaced-repetition  
**Ready for**: Task generation and implementation

