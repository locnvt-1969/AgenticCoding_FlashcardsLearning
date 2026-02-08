# Build Checklist - Before Testing

⚠️ **IMPORTANT**: Complete these steps before running tests

---

## 1. Add Source Files to Xcode Target ✅

Open Xcode and verify these files are in the project (should appear in Project Navigator with folder structure):

### Models/Domain
- [ ] `CardRating.swift`
- [ ] `LearningState.swift`
- [ ] `ReviewInterval.swift`

### Services
- [ ] `Services/Cards/CardService.swift`
- [ ] `Services/Decks/DeckService.swift`
- [ ] `Services/Persistence/PersistenceController.swift`
- [ ] `Services/Persistence/MigrationManager.swift`

### ViewModels
- [ ] `CardEditorViewModel.swift`
- [ ] `CardListViewModel.swift`
- [ ] `StudySessionViewModel.swift`
- [ ] `DeckListViewModel.swift`

### Views
- [ ] `Views/Cards/CardEditorView.swift`
- [ ] `Views/Cards/CardView.swift`
- [ ] `Views/Cards/CardListView.swift`
- [ ] `Views/Study/StudySessionView.swift`
- [ ] `Views/Decks/DeckListView.swift`

### Utilities
- [ ] `Utilities/Constants.swift`
- [ ] `Utilities/Extensions/Date+Extensions.swift`

### App Entry
- [ ] `FlashcardsLearningApp.swift` (updated)

---

## 2. Verify CoreData Files Generated ✅

Check that these exist in `Models/CoreData/`:
- [ ] `Card+CoreDataClass.swift`
- [ ] `Card+CoreDataProperties.swift`
- [ ] `Deck+CoreDataClass.swift`
- [ ] `Deck+CoreDataProperties.swift`
- [ ] `ReviewSession+CoreDataClass.swift`
- [ ] `ReviewSession+CoreDataProperties.swift`
- [ ] `ReviewRecord+CoreDataClass.swift`
- [ ] `ReviewRecord+CoreDataProperties.swift`
- [ ] `Statistics+CoreDataClass.swift`
- [ ] `Statistics+CoreDataProperties.swift`
- [ ] `AppSettings+CoreDataClass.swift`
- [ ] `AppSettings+CoreDataProperties.swift`

---

## 3. Add Test Files to Test Target ✅

Verify in `FlashcardsLearningTests` target:
- [ ] `TestHelpers/MockPersistenceController.swift`
- [ ] `TestHelpers/TestDataFactory.swift`
- [ ] `Services/CardServiceTests.swift`
- [ ] `ViewModels/CardEditorViewModelTests.swift`

---

## 4. Quick Build Test

1. **Clean**: ⌘⇧K (Cmd+Shift+K)
2. **Build**: ⌘B (Cmd+B)
3. **Check for errors**: ⌘4 (Issue Navigator)

---

## 5. If Files Are Missing from Xcode

### To add files manually:
1. In Xcode Project Navigator, right-click `FlashcardsLearning` folder
2. Select "Add Files to FlashcardsLearning..."
3. Navigate to the file/folder location
4. **IMPORTANT**: 
   - ✅ Check "Copy items if needed"
   - ✅ Select target: `FlashcardsLearning`
   - ✅ Create groups (not folder references)
5. Click Add

### For test files:
- Same process but select target: `FlashcardsLearningTests`

---

## 6. Common Build Errors

### Error: "Cannot find type 'Deck'"
**Cause**: CoreData entities not generated  
**Fix**: See `COREDATA_SETUP_GUIDE.md` Step 5

### Error: "No such module 'FlashcardsLearning'"
**Cause**: Test files can't import main module  
**Fix**: 
1. Select test file
2. File Inspector (⌘⌥1)
3. Target Membership: Check `FlashcardsLearningTests`

### Error: "Use of unresolved identifier 'Constants'"
**Cause**: File not in target  
**Fix**: Add `Constants.swift` to Xcode project

---

## 7. Final Verification

Run this command in terminal to count files:
```bash
find FlashcardsLearning/FlashcardsLearning -name "*.swift" -type f | wc -l
```

**Expected**: ~30 files

---

## ✅ Ready to Test!

Once all checkboxes are marked:
1. Open `MVP_TESTING_GUIDE.md`
2. Follow testing steps
3. Report results

---

**Status**: 
- [ ] All files added to Xcode
- [ ] Build succeeds (no errors)
- [ ] Ready to run tests
