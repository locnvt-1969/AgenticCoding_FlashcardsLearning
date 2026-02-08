# Feature Specification: Flashcards Learning with Spaced Repetition

**Feature Branch**: `001-flashcard-spaced-repetition`  
**Created**: 2026-02-08  
**Status**: Draft  
**Input**: User description: "Xây dựng app học Flashcards với lịch ôn theo spaced repetition. Người dùng tạo Deck và Card, luyện tập theo phiên (session), chấm mức độ nhớ (Again/Hard/Good/Easy) để hệ thống lên lịch ôn tự động."

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Create and Study Basic Flashcards (Priority: P1)

A learner opens the app, creates their first flashcard with a question and answer, then immediately studies it by flipping the card to check their answer.

**Why this priority**: This is the core value proposition - the ability to create learning materials and practice them. Without this, there is no app. This user story delivers immediate value and can be shipped as a minimal viable product.

**Independent Test**: Can be fully tested by creating a single card, viewing the question, revealing the answer, and verifying the card displays correctly. Delivers value as a basic digital flashcard tool.

**Acceptance Scenarios**:

1. **Given** user has launched the app for the first time, **When** they tap "Create Card" and enter a question "What is the capital of France?" and answer "Paris", **Then** the card is saved and appears in their card list
2. **Given** user has at least one card, **When** they start a study session and see the question, **Then** they can flip the card to reveal the answer
3. **Given** user is viewing a card's answer, **When** they swipe or tap next, **Then** the next card in the session appears
4. **Given** user has created a card, **When** they navigate to the card list, **Then** they can view, edit, or delete the card

---

### User Story 2 - Rate Memory and Schedule Reviews (Priority: P2)

After reviewing a flashcard's answer, the learner rates how well they remembered it (Again/Hard/Good/Easy), and the app automatically calculates when to show that card again based on spaced repetition principles.

**Why this priority**: This transforms the app from a simple flashcard viewer into an intelligent learning system. The spaced repetition algorithm is what makes the app effective for long-term retention. This builds on P1 by adding the "smart scheduling" layer.

**Independent Test**: Can be tested by rating multiple cards with different difficulty levels, waiting for the scheduled review times, and verifying cards reappear at the correct intervals. Delivers the core spaced repetition value proposition.

**Acceptance Scenarios**:

1. **Given** user has revealed a card's answer, **When** they tap "Again" (didn't remember), **Then** the card is scheduled to appear again within the same study session (1 minute interval)
2. **Given** user has revealed a card's answer, **When** they tap "Hard" (remembered with difficulty), **Then** the card is scheduled for review later the same day (default: 6 hours)
3. **Given** user has revealed a card's answer, **When** they tap "Good" (remembered correctly), **Then** the card is scheduled based on its current interval (e.g., 1 day, then 3 days, then 7 days)
4. **Given** user has revealed a card's answer, **When** they tap "Easy" (remembered effortlessly), **Then** the card interval increases significantly (e.g., 4x multiplier)
5. **Given** multiple cards are due for review, **When** user opens the app, **Then** they see the count of cards due today and can start a review session
6. **Given** user completes all due cards, **When** they finish the session, **Then** they see a summary showing how many cards they reviewed and next review schedule

---

### User Story 3 - Organize Cards into Decks (Priority: P3)

A learner creates multiple decks to organize cards by subject (e.g., "Spanish Vocabulary", "Biology Terms", "History Dates") and can study each deck independently.

**Why this priority**: Once users have many cards, organization becomes essential. This enables users to focus study sessions on specific topics and manage larger collections effectively.

**Independent Test**: Can be tested by creating multiple decks, adding cards to different decks, and studying each deck separately. Delivers organizational value for managing multiple learning topics.

**Acceptance Scenarios**:

1. **Given** user is on the home screen, **When** they tap "Create Deck" and enter a name "Spanish Vocabulary", **Then** a new deck is created and appears in the deck list
2. **Given** user is creating a new card, **When** they select which deck to add it to, **Then** the card is associated with that deck
3. **Given** user has multiple decks, **When** they tap on a specific deck, **Then** they see only the cards belonging to that deck
4. **Given** user selects a deck with due cards, **When** they start a study session, **Then** only cards from that deck are included in the session
5. **Given** user has a deck, **When** they long-press or access deck options, **Then** they can rename, delete, or view deck statistics (total cards, due cards)
6. **Given** user has added cards to a deck, **When** they navigate back to the home screen, **Then** the deck list refreshes to show updated card counts and statistics
7. **Given** user has completed a study session, **When** they return to the home screen, **Then** the due cards count is updated to reflect the cards just reviewed

---

### User Story 4 - View Learning Progress and Statistics (Priority: P4)

A learner can view their daily study streak, total cards mastered, upcoming review schedule, and success rates to stay motivated and track their learning journey.

**Why this priority**: Progress tracking provides motivation and helps learners understand their improvement over time. This enhances user engagement but isn't required for core learning functionality.

**Independent Test**: Can be tested by studying cards over multiple days, rating them, and verifying statistics accurately reflect learning activity. Delivers motivational value and learning insights.

**Acceptance Scenarios**:

1. **Given** user has studied cards, **When** they navigate to the statistics screen, **Then** they see their current study streak (consecutive days studied)
2. **Given** user has studied cards, **When** they view statistics, **Then** they see total cards created, cards mastered (interval > 21 days), and cards still learning
3. **Given** user is viewing statistics, **When** they check the review forecast, **Then** they see how many cards are due today, tomorrow, and in the next 7 days
4. **Given** user has rated multiple cards, **When** they view session statistics, **Then** they see their success rate (Good/Easy vs Again/Hard ratio) for the session
5. **Given** user views individual card details, **When** they check the card history, **Then** they see the review history with dates and ratings

---

### Edge Cases

- What happens when a user rates a card as "Again" multiple times in the same session? (Reset interval to 1 minute, but track failure count)
- How does the system handle timezone changes or device clock changes? (Use relative timestamps, schedule reviews based on days elapsed)
- What if a user has 500+ cards due on the same day after a long break? (Cap daily review limit to 200 cards, carry over remainder to next day)
- How are deleted decks handled if they contain cards? (Prompt user: move cards to default deck or delete all cards)
- What happens if the app is interrupted mid-session (phone call, app backgrounded)? (Save progress immediately after each card rating, allow resume)
- How does the algorithm handle brand new cards vs. cards being reviewed? (New cards use initial intervals: 1 min, 10 min, 1 day; reviewed cards use their current interval)
- What if a card has been correctly answered 20+ times? (Cap maximum interval at 365 days to ensure periodic review)
- How are duplicate cards within the same deck prevented? (Show warning if identical question already exists in deck)
- What happens if user rapidly navigates between views (home → deck → cards → back → back)? (Data refresh should be debounced/optimized to prevent excessive CoreData queries)
- How does the system handle concurrent data modifications (e.g., background sync while user is viewing)? (CoreData merge policy handles conflicts; UI observes context changes and updates automatically)

## Requirements *(mandatory)*

### Functional Requirements

**Card Management**:
- **FR-001**: System MUST allow users to create flashcards with a question (front) and answer (back)
- **FR-002**: System MUST allow users to edit existing flashcards (question and answer text)
- **FR-003**: System MUST allow users to delete flashcards with confirmation prompt
- **FR-004**: System MUST support basic text formatting for card content (at minimum, plain text; rich text optional)
- **FR-005**: System MUST persist all card data locally using CoreData

**Deck Organization**:
- **FR-006**: System MUST allow users to create named decks to organize cards
- **FR-007**: System MUST allow users to rename and delete decks
- **FR-008**: System MUST assign new cards to a default deck if no deck is specified
- **FR-009**: System MUST display card count for each deck (total cards, due cards, new cards)
- **FR-010**: Users MUST be able to move cards between decks

**Study Sessions**:
- **FR-011**: System MUST present cards one at a time showing the question first
- **FR-012**: System MUST reveal the answer only when user explicitly requests (tap/swipe)
- **FR-013**: System MUST provide four rating buttons after answer is revealed: Again, Hard, Good, Easy
- **FR-014**: System MUST immediately record the rating and calculate next review date
- **FR-015**: System MUST allow users to end a session at any time and save progress
- **FR-016**: System MUST show session summary upon completion (cards reviewed, time spent, accuracy metrics)

**Spaced Repetition Algorithm**:
- **FR-017**: System MUST implement SuperMemo 2 (SM-2) algorithm as the baseline scheduling logic
- **FR-018**: System MUST calculate review intervals based on card difficulty and rating history
- **FR-019**: System MUST use these base intervals for new cards: 1 minute (Again in session), 10 minutes (Good), 1 day (first review)
- **FR-020**: System MUST apply interval multipliers: Again (reset to ~1 day), Hard (1.2x), Good (2.5x), Easy (4x)
- **FR-021**: System MUST maintain an ease factor for each card that adjusts based on performance history
- **FR-022**: System MUST cap maximum review interval at 365 days
- **FR-023**: System MUST schedule reviews based on days elapsed, not absolute time

**Review Queue Management**:
- **FR-024**: System MUST display count of cards due for review today on home screen
- **FR-025**: System MUST prioritize cards in review queue by: overdue cards first, then due today, then new cards
- **FR-026**: System MUST limit new cards per day to a configurable amount (default: 20)
- **FR-027**: System MUST limit total reviews per day to a configurable amount (default: 200)
- **FR-028**: System MUST allow users to study a specific deck or all decks

**Statistics & Progress**:
- **FR-029**: System MUST track and display daily study streak (consecutive days with at least one card reviewed)
- **FR-030**: System MUST calculate and display total cards in each learning state: New, Learning, Review, Mastered
- **FR-031**: System MUST show review forecast for next 7 days (how many cards due each day)
- **FR-032**: System MUST display per-session statistics: cards reviewed, time spent, ratings breakdown (Again/Hard/Good/Easy counts)
- **FR-033**: System MUST store review history for each card (date reviewed, rating given, interval)

**Data Integrity**:
- **FR-034**: System MUST save card ratings immediately (within 1 second) to prevent data loss
- **FR-035**: System MUST handle app interruptions gracefully (phone calls, backgrounding) without losing session progress
- **FR-036**: System MUST validate CoreData migrations when schema changes occur
- **FR-037**: System MUST create automatic backup before any schema migration

**Data Refresh & Synchronization**:
- **FR-038**: System MUST refresh deck list data when user navigates back to home screen from any other view
- **FR-039**: System MUST update deck statistics (total cards, due cards, new cards) when deck list becomes visible
- **FR-040**: System MUST reflect changes made in child views (card creation, deletion, study sessions) immediately upon return to parent view
- **FR-041**: System MUST re-query CoreData for latest data when view appears to ensure data consistency

**Offline Functionality**:
- **FR-042**: System MUST function entirely offline with no network dependency
- **FR-043**: System MUST store all user data locally on device
- **FR-044**: System MUST persist user preferences and settings locally

### Key Entities *(include if feature involves data)*

- **Card**: Represents a single flashcard. Contains question text, answer text, creation date, last review date, next review date, review count, ease factor (SM-2), interval in days, and current learning state (New/Learning/Review/Mastered). Belongs to exactly one Deck.

- **Deck**: A collection of cards organized by topic or subject. Contains deck name, creation date, card count, and settings (new cards per day limit, review limit). Has many Cards.

- **ReviewSession**: Represents a single study session. Contains session start time, end time, deck studied (or "All Decks"), cards reviewed count, and ratings breakdown (counts for Again/Hard/Good/Easy). Has many ReviewRecords.

- **ReviewRecord**: Individual card review within a session. Contains the Card being reviewed, timestamp of review, rating given (Again/Hard/Good/Easy), time spent on card (optional), previous interval, and new interval calculated. Belongs to ReviewSession and references a Card.

- **StudyStatistics**: Aggregated learning metrics. Contains current study streak, longest streak, total reviews all-time, total study time, cards mastered count, average daily reviews. Calculated from ReviewRecords.

- **AppSettings**: User preferences and configuration. Contains daily new card limit, daily review limit, notification preferences, theme settings (light/dark mode), and study session preferences.

### Assumptions

- Users are studying on a single iOS device (no multi-device sync in this version)
- Card content is primarily text-based (images, audio, and rich formatting can be added in future versions)
- The SuperMemo 2 algorithm is sufficient for initial release (SM-2 is well-documented and proven effective)
- Users study in sessions rather than reviewing individual cards ad-hoc
- Study sessions are relatively short (5-30 minutes typical usage pattern)
- Users understand basic flashcard concepts (question/answer format)
- English language interface initially (internationalization can be added later)

## Success Criteria *(mandatory)*

### Measurable Outcomes

**Core Functionality**:
- **SC-001**: Users can create their first flashcard and complete a study session within 2 minutes of first app launch
- **SC-002**: Card ratings are persisted within 1 second of user input with no data loss
- **SC-003**: Study session can be interrupted and resumed without losing progress

**Performance**:
- **SC-004**: Card flip animation completes within 16ms (60fps) on iPhone 11 or newer
- **SC-005**: Review queue loads and displays card count in under 200ms for collections up to 1000 cards
- **SC-006**: App memory usage remains under 100MB during typical study sessions (50 cards)
- **SC-007**: Cold app launch to ready state completes in under 2 seconds on iPhone 11

**Learning Effectiveness**:
- **SC-008**: 80% of users successfully complete their first study session on first attempt
- **SC-009**: Users can maintain a 7-day study streak without encountering scheduling bugs or missing due cards
- **SC-010**: Spaced repetition algorithm schedules cards with deterministic intervals (same inputs always produce same output)
- **SC-011**: Review intervals for "Good" ratings result in measurably longer retention (validated through user testing after 30 days)

**User Experience**:
- **SC-012**: Users can organize 100+ cards into decks and navigate between them without confusion
- **SC-013**: Users understand the four rating options (Again/Hard/Good/Easy) without requiring external documentation
- **SC-014**: 90% of users can find their study statistics within 10 seconds
- **SC-015**: Deck statistics update within 300ms when user returns to home screen after any data modification

**Reliabi6**: Zero data loss incidents during CoreData migrations in beta testing (minimum 50 test migrations)
- **SC-017**: App successfully handles interruptions (phone calls, notifications) in 100% of test cases
- **SC-018**: App successfully handles interruptions (phone calls, notifications) in 100% of test cases
- **SC-017**: Spaced repetition calculations pass all SM-2 algorithm test cases with known reference outputs
