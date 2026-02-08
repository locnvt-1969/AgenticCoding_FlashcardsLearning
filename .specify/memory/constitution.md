<!--
Sync Impact Report:
Version: 1.0.0 (Initial Constitution)
Modified Principles: N/A (Initial version)
Added Sections: All core principles for mobile flashcards app
Removed Sections: None
Templates Status:
  ✅ plan-template.md - Compatible (Constitution Check section ready)
  ✅ spec-template.md - Compatible (User story structure aligns)
  ✅ tasks-template.md - Compatible (Task organization supports principles)
Follow-up TODOs: None
-->

# FlashcardsLearning Constitution

## Core Principles

### I. Offline-First Architecture

All core functionality MUST work without network connectivity. This includes:
- Card creation, editing, and deletion
- Study sessions and review scheduling
- Progress tracking and statistics
- Spaced repetition algorithm calculations

**Rationale**: Learning should be uninterrupted. Users study in various environments (subway, airplane, areas with poor connectivity). Local-first design ensures consistent user experience and builds trust.

### II. Spaced Repetition Algorithm Integrity (NON-NEGOTIABLE)

The spaced repetition algorithm MUST be:
- Scientifically sound (based on SuperMemo 2 or equivalent proven algorithm)
- Deterministic and testable with known inputs/outputs
- Isolated in dedicated module with comprehensive unit tests
- Never modified without A/B testing and user data validation

**Rationale**: The algorithm is the core value proposition. Any errors directly harm learning outcomes. Changes must be evidence-based and thoroughly validated.

### III. Test-First Development (NON-NEGOTIABLE)

TDD mandatory for all business logic:
1. Write tests defining expected behavior
2. Get user/stakeholder approval on test scenarios
3. Verify tests fail (red phase)
4. Implement to pass tests (green phase)
5. Refactor while keeping tests green

**Rationale**: Complex logic (scheduling algorithms, data migrations, sync) requires confidence. Tests serve as living documentation and prevent regressions in critical paths.

### IV. Performance & Battery Efficiency

Mobile apps MUST be resource-conscious:
- Card rendering: <16ms per frame (60fps), <100ms initial load
- Database queries: Indexed appropriately, <50ms for typical operations
- Background processing: Minimal CPU usage, respect iOS/Android battery optimization
- Memory: Profile regularly, avoid leaks, keep usage under 100MB for typical datasets

**Rationale**: Poor performance creates friction in learning. Battery drain leads to app abandonment. Users should feel the app is lightweight and responsive.

### V. Data Persistence & Migration Safety

Local data is sacred:
- CoreData (or equivalent) migrations MUST be tested with real-world datasets
- Include rollback mechanisms for failed migrations
- Automatic backups before schema changes
- Export functionality must never be broken

**Rationale**: Users invest significant time creating cards and studying. Data loss destroys trust and learning progress. Every migration is high-risk and demands defensive programming.

## Technology Standards

**Platform**: iOS 15.0+ (Swift 5.9+)  
**Architecture**: MVVM + Coordinator pattern for navigation  
**Storage**: CoreData for local persistence  
**Testing**: XCTest + XCUITest for UI automation  
**Dependencies**: Minimize third-party libraries; prefer native frameworks  
**Code Style**: SwiftLint enforced, follow Swift API Design Guidelines

**Security**:
- User data stored encrypted at rest (iOS Data Protection)
- No analytics without explicit user consent
- Open source dependencies audited for vulnerabilities

## Quality Gates

All features MUST pass before merge:
1. **Constitution Compliance**: Review against all principles above
2. **Test Coverage**: Business logic ≥80%, critical paths 100%
3. **Performance**: Instruments profiling shows no regressions
4. **Code Review**: At least one approved review from core team
5. **User Testing**: For UI changes, validated with ≥3 beta testers

**Breaking Changes**: Require major version bump and detailed migration guide.

## Governance

This constitution supersedes all other development practices and guidelines.

**Amendment Process**:
1. Propose change with rationale in issue/discussion
2. Demonstrate need with real-world example or user feedback
3. Update constitution with version bump (semantic versioning)
4. Update all dependent templates and documentation
5. Communicate to all contributors

**Version Semantics**:
- MAJOR: Principle removal/redefinition, architecture changes
- MINOR: New principle added, expanded guidance
- PATCH: Clarifications, typo fixes, non-semantic updates

**Compliance Reviews**: Conducted during code review and before each release. Any deviation from principles requires explicit justification and approval.

**Version**: 1.0.0 | **Ratified**: 2026-02-08 | **Last Amended**: 2026-02-08
