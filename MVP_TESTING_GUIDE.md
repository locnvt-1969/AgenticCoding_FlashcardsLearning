# MVP Testing Guide

**Date**: February 8, 2026  
**Phase**: User Story 1 - MVP Testing  
**Objective**: Build and verify basic flashcard functionality works

---

## ✅ Pre-Test Checklist

Before testing, ensure:
- [x] Xcode project created: `FlashcardsLearning.xcodeproj`
- [x] CoreData model defined: `FlashcardsModel.xcdatamodeld` with 6 entities
- [x] NSManagedObject subclasses generated (12 files in Models/CoreData/)
- [x] All Swift source files added to Xcode target
- [x] Build settings configured: iOS 15.0+ deployment

---

## 🔧 Build Configuration

### Step 1: Add Files to Xcode Target

**If you haven't added the new files to Xcode:**

1. Open `FlashcardsLearning.xcodeproj` in Xcode
2. Right-click `FlashcardsLearning` group in Project Navigator
3. Select **"Add Files to FlashcardsLearning..."**
4. Navigate to and select these directories:
   - `Models/Domain/` (3 files)
   - `Services/Cards/` (1 file)
   - `Services/Decks/` (1 file)
   - `Services/Persistence/` (2 files)
   - `ViewModels/` (4 files)
   - `Views/Cards/` (3 files)
   - `Views/Decks/` (1 file)
   - `Views/Study/` (1 file)
   - `Utilities/` (2 files)
5. **Important**: Check "Copy items if needed" and ensure target `FlashcardsLearning` is selected
6. Click **Add**

### Step 2: Verify Build Errors

1. **Clean Build Folder**: ⌘⇧K (Cmd+Shift+K)
2. **Build**: ⌘B (Cmd+B)
3. **Check for errors** in Issue Navigator (⌘4)

**Common Build Errors & Fixes:**

#### Error: "Cannot find type 'Deck' in scope"
**Fix**: Ensure CoreData entities were generated:
- Select `FlashcardsModel.xcdatamodeld`
- Editor → Create NSManagedObject Subclass
- Verify files exist in `Models/CoreData/`

#### Error: "Use of undeclared type 'MockPersistenceController'"
**Fix**: Add test files to test target:
- Select `FlashcardsLearningTests` in Project Navigator
- Add files from `FlashcardsLearningTests/TestHelpers/`
- Ensure target is `FlashcardsLearningTests` (not main app)

#### Error: "Cannot find 'Constants' in scope"
**Fix**: Verify `Utilities/Constants.swift` is in Xcode target

---

## 🧪 Testing Flow

### Test 1: App Launch (5 minutes)

**Goal**: Verify app launches without crash

1. **Select simulator**: iPhone 15 Pro (or any iOS 15.0+)
2. **Run app**: ⌘R (Cmd+R)
3. **Expected result**:
   - App launches successfully
   - Shows "My Decks" navigation title
   - Empty state displayed: "No Decks Yet" with create button

**✅ Pass Criteria:**
- No crashes
- UI renders correctly
- "Create Deck" button visible

**❌ If app crashes:**
- Check crash log in Console (⌘⇧C)
- Verify CoreData model loaded: Look for "Failed to load CoreData" error
- Check `PersistenceController` initialization

---

### Test 2: Create Deck (5 minutes)

**Goal**: Test deck creation flow

**Steps:**
1. Tap **"+"** button (or "Create Deck" in empty state)
2. Enter deck name: **"Test Deck"**
3. Tap **"Create"**

**Expected result:**
- Sheet dismisses
- "Test Deck" appears in list
- Shows stats: "0 Total, 0 Due, 0 New"

**✅ Pass Criteria:**
- Deck created successfully
- Deck persists (quit and relaunch app - deck should still exist)
- No error alerts

**❌ Troubleshooting:**
- If save fails: Check CoreData context is valid
- If deck disappears: Check persistence controller singleton

---

### Test 3: Create Flashcard (10 minutes)

**Goal**: Test card creation and editing

**Steps:**
1. Tap on **"Test Deck"** in list
2. Tap **"+"** button in toolbar
3. Enter question: **"What is SwiftUI?"**
4. Enter answer: **"A declarative UI framework"**
5. Tap **"Save"**

**Expected result:**
- Sheet dismisses
- Card appears in list
- Shows question text and answer preview
- Badge shows "New" state

**✅ Pass Criteria:**
- Card created successfully
- Text fields accept input
- Validation works (empty fields should disable Save button)
- Card persists after save

**Test Validation:**
1. Try saving with empty question → Save button should be disabled
2. Enter 1001 characters → Save button should be disabled
3. Valid input → Save button enabled

---

### Test 4: Edit Card (5 minutes)

**Goal**: Test card editing flow

**Steps:**
1. In card list, tap on the card you created
2. Modify question to: **"What is SwiftUI used for?"**
3. Tap **"Save"**

**Expected result:**
- Changes saved
- Updated question shows in list
- Original card ID preserved (not creating new card)

**✅ Pass Criteria:**
- Edits persist
- No duplicate cards created

---

### Test 5: Delete Card (3 minutes)

**Goal**: Test card deletion

**Steps:**
1. In card list, swipe left on card
2. Tap **"Delete"**
3. Confirm deletion

**Expected result:**
- Card removed from list
- Deck stats update
- No crash

---

### Test 6: Study Session (10 minutes)

**Goal**: Test study flow with card flip animation

**Steps:**
1. Create 3 cards in deck (repeat Test 3)
2. From card list, tap **"Study"** button (brain icon)
3. Read question side
4. Tap card to flip → Should show answer
5. Tap **"Reveal Answer"** button
6. Tap **"Next Card"**
7. Repeat for all cards

**Expected result:**
- Session starts with first card
- Card flips with 3D animation (0.6 seconds)
- "Reveal Answer" button shows answer
- "Next Card" navigates to next card
- After last card: "Session Complete!" message
- Progress counter updates: "3 → 2 → 1 → 0"

**✅ Pass Criteria:**
- Smooth 3D flip animation
- All cards displayed
- Session completes without crash
- Can end session early with "End Session" button

---

### Test 7: Search Functionality (5 minutes)

**Goal**: Test card search/filter

**Steps:**
1. Create 5 cards with different questions
2. Pull down to reveal search bar
3. Type search term (e.g., "Swift")
4. Observe filtered results

**Expected result:**
- Search bar appears
- Results filter in real-time
- Matching cards show question/answer highlights
- Clear search shows all cards

---

### Test 8: Dark Mode (2 minutes)

**Goal**: Verify UI works in dark mode

**Steps:**
1. Open Control Center (swipe from top-right)
2. Long-press brightness slider
3. Toggle **"Dark Mode"**
4. Navigate through app

**Expected result:**
- All views render correctly in dark mode
- Card colors readable
- No white backgrounds bleeding through

---

## 🐛 Common Issues & Solutions

### Issue: "App crashes on launch"
**Solutions:**
1. Check CoreData model loads: Add breakpoint in `PersistenceController.init()`
2. Verify `.xcdatamodeld` file is in Xcode target (Build Phases → Copy Bundle Resources)
3. Check Console for CoreData errors

### Issue: "Empty views show but no data persists"
**Solutions:**
1. Verify `PersistenceController.shared` is used consistently
2. Check `context.save()` is called after creating entities
3. Test in-memory persistence: Set breakpoint in service `save()` methods

### Issue: "Card flip animation doesn't work"
**Solutions:**
1. Verify `isRevealed` binding is working
2. Check animation duration constant
3. Test on physical device if simulator has issues

### Issue: "Navigation doesn't work"
**Solutions:**
1. Ensure `NavigationView` wraps views
2. Check `NavigationLink` destination is correct
3. Verify ViewModels are @StateObject or @ObservedObject

---

## 📊 Test Results Summary

After completing all tests, fill in results:

| Test | Status | Notes |
|------|--------|-------|
| 1. App Launch | ⬜ Pass / ⬜ Fail | |
| 2. Create Deck | ⬜ Pass / ⬜ Fail | |
| 3. Create Card | ⬜ Pass / ⬜ Fail | |
| 4. Edit Card | ⬜ Pass / ⬜ Fail | |
| 5. Delete Card | ⬜ Pass / ⬜ Fail | |
| 6. Study Session | ⬜ Pass / ⬜ Fail | |
| 7. Search | ⬜ Pass / ⬜ Fail | |
| 8. Dark Mode | ⬜ Pass / ⬜ Fail | |

---

## 🎯 MVP Success Criteria

**MVP is considered successful if:**
- ✅ App launches without crash
- ✅ Can create/edit/delete decks
- ✅ Can create/edit/delete cards
- ✅ Card flip animation works smoothly
- ✅ Study session navigation works
- ✅ Data persists between app launches

---

## 🚀 Next Steps After Testing

**If all tests pass:**
1. ✅ Mark Phase 3 as complete
2. Proceed to Phase 4: Spaced Repetition Algorithm (SM-2)
3. Implement rating buttons (Again/Hard/Good/Easy)

**If tests fail:**
1. Document specific errors
2. Fix issues one by one
3. Re-run failed tests
4. Consider adding debug logging

---

## 📝 Quick Debug Commands

**View CoreData store location:**
```swift
print(PersistenceController.shared.storeURL?.path ?? "No store URL")
```

**Count entities in database:**
```swift
let deckCount = try? persistenceController.container.viewContext.count(for: Deck.fetchRequest())
print("Decks in DB: \(deckCount ?? 0)")
```

**Test persistence:**
```swift
// In DeckListViewModel.loadDecks()
print("Loaded \(decks.count) decks")
decks.forEach { print("  - \($0.name)") }
```

---

**Good luck with testing! 🎉**

Report back with any issues or if all tests pass!
