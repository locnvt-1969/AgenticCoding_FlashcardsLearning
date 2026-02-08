# ⚠️ CRITICAL FIX: Statistics Entity Missing Attributes

## Vấn đề

CoreData model hiện tại của Statistics entity **thiếu 2 attributes quan trọng**:
- ❌ `totalCardsStudied` (KHÔNG TỒN TẠI)
- ❌ `totalReviews` (hiện tại là `totalReviewsAllTime` - tên sai)

Điều này khiến app sẽ **CRASH** khi chạy vì code đang cố gắng access properties không tồn tại trong CoreData.

## ✅ Giải pháp: Cập nhật CoreData Model

### Bước 1: Mở Xcode Data Model

1. Mở project: `FlashcardsLearning.xcodeproj`
2. Navigate đến: `FlashcardsLearning/Models/CoreData/FlashcardsModel.xcdatamodeld`
3. Click vào file để mở Data Model Editor

### Bước 2: Sửa Statistics Entity

1. **Select Statistics entity** trong danh sách entities (bên trái)

2. **Tìm attribute `totalReviewsAllTime`** trong Attributes section

3. **Đổi tên attribute**:
   - Double-click vào `totalReviewsAllTime`
   - Đổi name thành: `totalReviews`
   - **Đổi type từ Integer 32 thành Integer 64** (quan trọng!)

4. **Thêm attribute mới**:
   - Click nút **"+"** trong Attributes section
   - Name: `totalCardsStudied`
   - Type: **Integer 64** (không phải Integer 32!)
   - Optional: **UNCHECKED** (not optional)
   - Default value: `0`

### Bước 3: Verify Schema

Sau khi sửa, Statistics entity phải có các attributes sau:

```
✅ id                      - UUID (not optional)
✅ currentStreak           - Integer 32, default: 0
✅ longestStreak           - Integer 32, default: 0
✅ totalCardsStudied       - Integer 64, default: 0  ⭐ MỚI THÊM
✅ totalReviews            - Integer 64, default: 0  ⭐ ĐÃ ĐỔI TÊN + TYPE
✅ totalStudyTimeSeconds   - Integer 32, default: 0
✅ lastStudyDate           - Date (optional)
```

### Bước 4: Regenerate NSManagedObject Classes

**QUAN TRỌNG**: Phải regenerate classes để Xcode tạo lại properties:

1. **Delete các file cũ**:
   - `Statistics+CoreDataClass.swift`
   - `Statistics+CoreDataProperties.swift`

2. **Regenerate**:
   - Select **Statistics entity** trong Data Model Editor
   - Menu: **Editor → Create NSManagedObject Subclass...**
   - Select model: `FlashcardsModel`
   - **CHỌN CHỈ Statistics entity** (uncheck các entity khác)
   - Target: `FlashcardsLearning`
   - Save to: `FlashcardsLearning/Models/CoreData/`
   - Click **Create**

3. **Verify generated file**:
   Mở `Statistics+CoreDataProperties.swift`, phải thấy:
   ```swift
   @NSManaged public var totalCardsStudied: Int64  // ⭐ MỚI
   @NSManaged public var totalReviews: Int64        // ⭐ ĐÃ SỬA
   ```

### Bước 5: Clean & Rebuild

```bash
# Clean build folder
⌘ + Shift + K (hoặc Product → Clean Build Folder)

# Rebuild
⌘ + B
```

### Bước 6: Delete Old App Data (Nếu Đã Chạy App)

Vì thay đổi schema, bạn phải **xóa app khỏi simulator** để reset CoreData store:

1. **Simulator đang chạy**:
   - Long press app icon
   - Choose "Delete App"
   
2. **Hoặc qua Xcode**:
   - Menu: Window → Devices and Simulators
   - Select simulator
   - Find FlashcardsLearning app
   - Click **"-"** button

3. **Sau đó build & run lại** (⌘ + R)

## 🧪 Test Verification

Sau khi fix, chạy tests để verify:

```bash
cd FlashcardsLearning
xcodebuild test -scheme FlashcardsLearning -destination 'platform=iOS Simulator,name=iPhone 15'
```

Hoặc trong Xcode: **⌘ + U**

Tests cần pass:
- ✅ `StatisticsServiceTests.test_updateTotals` - Verify totalCardsStudied và totalReviews hoạt động
- ✅ `StatisticsViewModelTests` - Verify ViewModel access đúng properties

## ⚠️ Nếu Gặp Migration Error

Nếu app crash với lỗi "The model used to open the store is incompatible with the one used to create the store":

**Option 1: Delete app data** (khuyến nghị cho dev):
```bash
# Reset simulator
xcrun simctl erase all
```

**Option 2: Proper migration** (cho production):
1. Create new model version
2. Add migration mapping
3. See: [CoreData Migration Guide](https://developer.apple.com/documentation/coredata/using_lightweight_migration)

## 📝 Summary

| Attribute | Before | After | Notes |
|-----------|--------|-------|-------|
| totalReviewsAllTime | Integer 32 | **DELETED** | Tên sai |
| totalReviews | ❌ Không có | **Integer 64** | Mới thêm (đổi tên từ totalReviewsAllTime) |
| totalCardsStudied | ❌ Không có | **Integer 64** | Mới thêm |

**Tại sao dùng Integer 64?**
- Integer 32 max: 2,147,483,647
- Integer 64 max: 9,223,372,036,854,775,807
- Đảm bảo không overflow với long-term users

## ✅ Checklist

- [ ] Mở FlashcardsModel.xcdatamodeld
- [ ] Đổi tên `totalReviewsAllTime` → `totalReviews`
- [ ] Đổi type `totalReviews` → Integer 64
- [ ] Thêm attribute mới `totalCardsStudied` (Integer 64)
- [ ] Delete Statistics+CoreDataClass.swift và Statistics+CoreDataProperties.swift cũ
- [ ] Regenerate NSManagedObject classes cho Statistics
- [ ] Verify generated code có Int64
- [ ] Clean build folder (⌘+Shift+K)
- [ ] Delete app from simulator
- [ ] Build & Run (⌘+R)
- [ ] Run tests (⌘+U) - tất cả phải pass

---

**Nếu cần trợ giúp, báo lỗi cụ thể bạn gặp!**
