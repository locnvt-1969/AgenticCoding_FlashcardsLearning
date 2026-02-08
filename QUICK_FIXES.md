# Quick Fixes for Common Issues

**Last Updated**: February 8, 2026

---

## 🔴 Critical Issues

### Issue #1: TestDataFactory Placeholder Classes Conflict

**Problem**: `TestDataFactory.swift` contains placeholder entity classes that conflict with generated CoreData classes

**Error Message**:
```
Invalid redeclaration of 'Deck'
Invalid redeclaration of 'Card'
```

**Fix**:
1. Open `FlashcardsLearningTests/TestHelpers/TestDataFactory.swift`
2. Scroll to bottom (after line ~220)
3. **Delete entire section** titled "MARK: - Placeholder Entity Extensions"
4. **Add this import** at the top after other imports:
   ```swift
   @testable import FlashcardsLearning
   ```

**Updated file header should look like:**
```swift
import CoreData
import Foundation
@testable import FlashcardsLearning  // ADD THIS LINE

/// Factory for generating test data
class TestDataFactory {
    // ... rest of file
}

// DELETE: All placeholder classes at bottom (Deck, Card, ReviewSession, etc.)
```

---

### Issue #2: Missing @testable Import in Test Files

**Problem**: Test files can't access internal types

**Fix**: Add to top of all test files:
```swift
@testable import FlashcardsLearning
```

**Files to update:**
- `CardServiceTests.swift`
- `CardEditorViewModelTests.swift`

---

### Issue #3: CoreData Model Not Found

**Problem**: App crashes with "Model named 'FlashcardsModel' not found"

**Fix**:
1. Select `FlashcardsModel.xcdatamodeld` in Project Navigator
2. Open File Inspector (⌘⌥1)
3. Under "Target Membership", ensure `FlashcardsLearning` is checked
4. Build Phases → Copy Bundle Resources → Verify `.xcdatamodeld` is listed

---

## 🟡 Build Warnings

### Warning: "Immutable value 'card' was never used"

**Fix**: This is informational, can be ignored or remove unused variables

---

### Warning: "Expression implicitly coerced from 'String?' to 'Any'"

**Fix**: Use nil coalescing:
```swift
// Before
print(someOptional)

// After
print(someOptional ?? "nil")
```

---

## 🟢 Performance Issues

### Issue: Slow List Scrolling

**Cause**: Large card lists without proper performance optimization

**Fix** (for later phases):
1. Use `LazyVStack` instead of `VStack`
2. Add `.id()` to ForEach for better identity tracking
3. Limit preview text length in list rows

---

## 🔵 UI Issues

### Issue: Card Flip Animation Stutters

**Possible Causes**:
1. Running on older simulator
2. Debug build (not optimized)
3. Too many views in hierarchy

**Fixes**:
1. Test on newer simulator (iPhone 15 Pro)
2. Build in Release mode for performance testing
3. Use Instruments to profile

---

### Issue: Dark Mode Colors Don't Look Right

**Fix**: Use semantic colors:
```swift
// Instead of
.background(Color.white)

// Use
.background(Color(.systemBackground))
```

---

## 🛠 Build Script Fixes

### Fix File Permissions

If scripts aren't executable:
```bash
cd /Users/nguyen.vuong.thanh.loc/Desktop/Speckit/FlashcardsLearning
chmod +x .specify/scripts/bash/*.sh
```

---

### Clean Derived Data

If build is corrupted:
```bash
rm -rf ~/Library/Developer/Xcode/DerivedData/FlashcardsLearning-*
```

Then in Xcode:
1. Product → Clean Build Folder (⌘⇧K)
2. Product → Build (⌘B)

---

## 📱 Simulator Issues

### Issue: Simulator Doesn't Launch

**Fix**:
1. Quit Simulator completely
2. In Xcode: Window → Devices and Simulators
3. Right-click problematic simulator → Delete
4. Add new simulator with + button
5. Select iOS 15.0+

---

### Issue: Keyboard Doesn't Appear

**Fix**:
- Simulator menu → I/O → Keyboard → Toggle Software Keyboard
- Or press ⌘K in Simulator

---

## 🗄 CoreData Issues

### Issue: "The model used to open the store is incompatible"

**Cause**: CoreData model changed but old store exists

**Fix**:
1. **Delete app from simulator**: Long press app icon → Remove App
2. **Or reset simulator**: Device → Erase All Content and Settings...
3. Build and run again

---

### Issue: Entities Not Saving

**Debug Steps**:
1. Add breakpoint in `PersistenceController.save()`
2. Check `context.hasChanges` is true
3. Verify no throw from `context.save()`
4. Check Console for CoreData errors

**Add logging**:
```swift
do {
    try context.save()
    print("✅ Saved successfully")
} catch {
    print("❌ Save failed: \(error)")
    print("   Error details: \(error.localizedDescription)")
}
```

---

## 🧪 Test Issues

### Issue: Tests Fail with "No such module FlashcardsLearning"

**Fix**:
1. Select test target: `FlashcardsLearningTests`
2. Build Settings → Search "Defines Module"
3. Set to `Yes`
4. Clean and rebuild

---

### Issue: MockPersistenceController Tests Fail

**Cause**: In-memory store not isolating tests

**Fix**: Ensure `setUp()` creates new instance:
```swift
override func setUp() {
    super.setUp()
    mockPersistence = MockPersistenceController(inMemory: true)
    // ... rest of setup
}
```

---

## 🚨 Emergency Reset

If everything is broken:

```bash
# Navigate to project
cd /Users/nguyen.vuong.thanh.loc/Desktop/Speckit/FlashcardsLearning

# Clean everything
rm -rf ~/Library/Developer/Xcode/DerivedData/FlashcardsLearning-*

# In Xcode:
# 1. Close project
# 2. Delete .xcodeproj/xcuserdata/
# 3. Reopen project
# 4. Product → Clean Build Folder
# 5. Product → Build
```

---

## 📞 When to Ask for Help

If you see these errors and fixes don't work:

1. **Linker errors**: "Undefined symbol _OBJC_CLASS_$_..."
2. **Signing errors**: Provisioning profile issues
3. **Swift compiler crashes**: Internal compiler error

**What to provide**:
- Exact error message from Issue Navigator
- Build log (Product → Show Build Log)
- Screenshot of error
- macOS and Xcode version

---

## ✅ Verification Commands

After fixes, run these to verify:

```bash
# Count Swift files (should be ~30)
find FlashcardsLearning/FlashcardsLearning -name "*.swift" | wc -l

# Check CoreData model exists
ls -la FlashcardsLearning/FlashcardsLearning/Models/CoreData/FlashcardsModel.xcdatamodeld

# Verify test files
ls FlashcardsLearningTests/TestHelpers/
```

---

**Remember**: Most issues are fixed by:
1. Clean Build Folder (⌘⇧K)
2. Ensure files are in correct target
3. Verify imports are correct
4. Reset simulator/delete app

Good luck! 🍀
