# Flashcards Learning - User Guide

**Version**: 1.0  
**Last Updated**: February 9, 2026

---

## 📚 Giới thiệu

**Flashcards Learning** là ứng dụng học tập thông minh sử dụng phương pháp **Spaced Repetition** (ôn tập ngắt quãng) để giúp bạn ghi nhớ kiến thức hiệu quả và lâu dài. 

### 🎯 Tại sao nên dùng Flashcards Learning?

- **Khoa học**: Dựa trên thuật toán SuperMemo 2 (SM-2) được chứng minh về khả năng tối ưu hóa trí nhớ
- **Thông minh**: Tự động lên lịch ôn tập dựa trên mức độ nhớ của bạn
- **Linh hoạt**: Tổ chức học liệu theo chủ đề với hệ thống Deck
- **Offline**: Hoạt động hoàn toàn ngoại tuyến, dữ liệu lưu trên thiết bị

### 🧠 Spaced Repetition là gì?

Spaced Repetition là kỹ thuật học tập dựa trên việc ôn lại kiến thức vào các khoảng thời gian ngày càng dài. Thay vì học lại mọi thứ hàng ngày, bạn sẽ:
- Ôn lại **sớm** những gì bạn **khó nhớ**
- Ôn lại **muộn hơn** những gì bạn **dễ nhớ**
- Giảm thời gian học nhưng **tăng hiệu quả ghi nhớ dài hạn**

---

## 🚀 Bắt đầu nhanh

### Bước 1: Tạo Deck đầu tiên
1. Mở app, nhấn nút **"+"** ở góc trên
2. Nhập tên Deck (ví dụ: "Từ vựng tiếng Anh")
3. Nhấn **"Create"**

### Bước 2: Thêm Flashcard
1. Chọn Deck vừa tạo
2. Nhấn nút **"+"** để tạo thẻ mới
3. Nhập:
   - **Question** (câu hỏi): "What is the capital of France?"
   - **Answer** (câu trả lời): "Paris"
4. Nhấn **"Save"**

### Bước 3: Bắt đầu học
1. Nhấn nút **"Study"** hoặc biểu tượng **não 🧠**
2. Đọc câu hỏi, suy nghĩ về câu trả lời
3. Nhấn **"Reveal Answer"** để xem đáp án
4. Đánh giá mức độ nhớ của bạn (xem phần tiếp theo)

---

## 🎴 Các tính năng chính

### 1. 📑 Quản lý Decks (Bộ thẻ)

Deck là tập hợp các flashcard theo chủ đề. Ví dụ:
- "Tiếng Anh căn bản"
- "Hóa học lớp 10"
- "Lịch sử Việt Nam"

**Thao tác với Deck:**
- ➕ **Tạo mới**: Nhấn "+" trên màn hình chính
- ✏️ **Xem chi tiết**: Chạm vào Deck
- 🗑️ **Xóa**: Vuốt sang trái và chọn "Delete"

**Thông tin hiển thị:**
- 🔵 **Total**: Tổng số thẻ trong Deck
- 🟠 **Due**: Số thẻ đến hạn ôn hôm nay
- 🟢 **New**: Số thẻ chưa học lần nào

---

### 2. 📝 Tạo và quản lý Flashcards

**Tạo thẻ mới:**
1. Vào Deck
2. Nhấn "+"
3. Điền Question và Answer
4. Nhấn "Save"

**Chỉnh sửa thẻ:**
- Vuốt sang trái và chọn "Edit"
- Hoặc chạm vào thẻ để xem chi tiết

**Xóa thẻ:**
- Vuốt sang phải và chọn "Delete"
- Xác nhận xóa

**Tips:**
- Question nên ngắn gọn, rõ ràng
- Answer không nên quá dài (tối đa 1000 ký tự)
- Mỗi thẻ nên tập trung vào 1 khái niệm

---

### 3. 🎯 Study Session (Phiên học)

Study Session là nơi bạn ôn luyện các thẻ. App sẽ hiển thị:
- Các thẻ **mới chưa học**
- Các thẻ **đến hạn ôn tập**

**Quy trình học:**

1. **Xem câu hỏi** (Question)
   - Đọc kỹ câu hỏi
   - Suy nghĩ về câu trả lời trong đầu

2. **Nhấn "Reveal Answer"**
   - Xem đáp án đúng
   - So sánh với câu trả lời của bạn

3. **Đánh giá mức độ nhớ** (chọn 1 trong 4 nút):

   | Nút | Ý nghĩa | Khi nào dùng | Lịch ôn lại |
   |-----|---------|--------------|-------------|
   | 🔴 **Again** | Hoàn toàn quên | Không nhớ gì hoặc nhớ sai | 1 phút (trong phiên), hoặc ~1 ngày |
   | 🟡 **Hard** | Nhớ khó khăn | Nghĩ lâu mới nhớ, hoặc gần đúng | Khoảng x1.2 lần thời gian trước |
   | 🟢 **Good** | Nhớ chính xác | Nghĩ một chút là nhớ | Khoảng x2.5 lần thời gian trước |
   | 🟣 **Easy** | Nhớ rất dễ | Nhớ ngay lập tức | Khoảng x4 lần thời gian trước |

**Ví dụ lịch ôn:**
```
Ngày 1: Học thẻ mới → Đánh giá "Good"
Ngày 2: Ôn lại → Đánh giá "Good"
Ngày 4: Ôn lại → Đánh giá "Good"
Ngày 11: Ôn lại → Đánh giá "Easy"
Ngày 55: Ôn lại → ...
```

**Kết thúc phiên học:**
- Sau khi ôn hết các thẻ, bạn sẽ thấy **Session Summary**
- Thống kê: Số thẻ đã ôn, tỷ lệ thành công
- Nhấn "Done" để quay về màn hình chính

---

### 4. 📊 Thống kê và theo dõi tiến độ

**Trạng thái của thẻ:**

Mỗi thẻ có 1 trong 4 trạng thái:

| Badge | Trạng thái | Ý nghĩa |
|-------|-----------|---------|
| 🔵 **New** | Mới | Chưa học lần nào |
| 🟠 **Learning** | Đang học | Khoảng cách ôn < 21 ngày |
| 🟢 **Review** | Ôn tập | Khoảng cách ôn ≥ 21 ngày |
| 🟣 **Mastered** | Thuộc lòng | Khoảng cách ôn ≥ 21 ngày và nhớ rất tốt |

**Xem thống kê:**
- **Trên Deck**: Hiển thị Total, Due, New
- **Session Summary**: Hiển thị số lượng Again/Hard/Good/Easy
- **Success Rate**: % thẻ được đánh giá Good/Easy

---

## 💡 Tips & Best Practices

### Tạo thẻ hiệu quả

✅ **NÊN:**
- Mỗi thẻ 1 câu hỏi, 1 đáp án
- Câu hỏi ngắn gọn, rõ ràng
- Sử dụng ví dụ cụ thể
- Tạo thẻ 2 chiều (VD: "Apple → Táo" và "Táo → Apple")

❌ **KHÔNG NÊN:**
- Câu hỏi quá dài, phức tạp
- 1 thẻ nhiều câu hỏi
- Đáp án mơ hồ
- Copy nguyên đoạn văn dài

### Học hiệu quả

✅ **NÊN:**
- Học **đều đặn hàng ngày** (10-30 phút)
- **Trung thực** khi đánh giá mức độ nhớ
- Ôn hết thẻ Due trước khi học thẻ New
- Giới hạn 20-30 thẻ mới mỗi ngày

❌ **KHÔNG NÊN:**
- Học dồn 1 lần rồi bỏ lâu ngày
- Luôn nhấn "Easy" để tránh ôn lại
- Học quá nhiều thẻ mới cùng lúc
- Bỏ qua các thẻ khó

### Tổ chức Deck

✅ **NÊN:**
- Tạo Deck theo chủ đề cụ thể
- Tên Deck rõ ràng, dễ hiểu
- 1 Deck khoảng 50-500 thẻ

❌ **KHÔNG NÊN:**
- 1 Deck quá nhiều chủ đề khác nhau
- Quá nhiều Deck nhỏ lẻ
- Tên Deck chung chung

---

## 🤔 Câu hỏi thường gặp (FAQ)

### ❓ Tại sao thẻ xuất hiện lại quá sớm?

Vì bạn đã đánh giá "Again" hoặc "Hard". Thuật toán sẽ cho thẻ xuất hiện sớm hơn để giúp bạn nhớ tốt hơn.

### ❓ Làm sao để thẻ không xuất hiện nữa?

Không thể tắt hoàn toàn. Nhưng nếu bạn luôn đánh giá "Easy", khoảng thời gian ôn lại sẽ rất dài (tối đa 365 ngày).

### ❓ Tôi có quá nhiều thẻ Due, phải làm sao?

- Ưu tiên ôn các thẻ Due trước
- App giới hạn tối đa 200 thẻ/ngày
- Thẻ còn lại sẽ chuyển sang ngày hôm sau
- Đừng học quá nhiều thẻ mới trong giai đoạn này

### ❓ Xóa thẻ có ảnh hưởng gì không?

Có. Xóa thẻ sẽ:
- Xóa vĩnh viễn thẻ và lịch sử ôn tập
- Giảm số lượng thẻ trong Deck
- **Không thể hoàn tác**

### ❓ Xóa Deck có xóa thẻ không?

Có. Khi xóa Deck, tất cả thẻ trong Deck đó cũng bị xóa. App sẽ hỏi xác nhận trước khi xóa.

### ❓ Dữ liệu có mất khi tắt app không?

Không. Tất cả dữ liệu được lưu tự động và ngay lập tức sau mỗi thao tác.

### ❓ Tôi cần Internet để dùng app không?

Không. App hoạt động 100% offline. Tất cả dữ liệu lưu trên thiết bị của bạn.

### ❓ Làm sao biết thuật toán hoạt động đúng?

App sử dụng **SuperMemo 2 (SM-2)**, thuật toán được nghiên cứu và chứng minh từ năm 1988. Nếu thẻ xuất hiện:
- Quá sớm → Có thể bạn đang đánh giá quá thấp
- Quá muộn → Có thể bạn đang đánh giá quá cao

### ❓ Tôi quên mất một câu trả lời, nên chọn gì?

Chọn "Again" (🔴). Trung thực với mức độ nhớ của bạn sẽ giúp thuật toán lên lịch chính xác hơn.

---

## 🎓 Phương pháp học đề xuất

### Routine hàng ngày (15-20 phút)

**Buổi sáng hoặc trước khi ngủ:**
1. Mở app → Kiểm tra số thẻ Due
2. Ôn hết các thẻ Due
3. Học thêm 10-20 thẻ New (nếu còn thời gian)
4. Xem Session Summary để đánh giá

### Lịch học theo tuần

| Thứ | Hoạt động | Thời gian |
|-----|-----------|-----------|
| T2-T6 | Ôn thẻ Due + 10-20 thẻ New | 15-20 phút |
| T7 | Chỉ ôn thẻ Due, không học thẻ New | 10-15 phút |
| CN | Review thống kê, tạo thẻ mới | 20-30 phút |

### Chiến lược khi quay lại sau nghỉ dài

Nếu bạn nghỉ 1-2 tuần:
1. **Ngày 1-2**: Chỉ ôn 50 thẻ Due/ngày
2. **Ngày 3-5**: Tăng lên 100 thẻ/ngày
3. **Từ ngày 6**: Ôn bình thường theo Due count
4. **Không học thẻ New** cho đến khi ôn hết backlog

---

## 🔧 Khắc phục sự cố

### Vấn đề: App chạy chậm

**Nguyên nhân**: Quá nhiều thẻ trong database  
**Giải pháp**: 
- Xóa các Deck không dùng
- Giới hạn mỗi Deck dưới 1000 thẻ

### Vấn đề: Thẻ không hiển thị khi Study

**Nguyên nhân**: Không có thẻ Due hoặc New  
**Giải pháp**:
- Kiểm tra Due count và New count của Deck
- Thẻ có thể đã được ôn hết, quay lại ngày mai

### Vấn đề: Số liệu không cập nhật

**Nguyên nhân**: UI chưa refresh  
**Giải pháp**:
- Back về màn hình chính
- Chọn lại Deck → UI sẽ tự động refresh

### Vấn đề: Không thể xóa thẻ/Deck

**Nguyên nhân**: Bug hoặc permission  
**Giải pháp**:
- Thử vuốt sang trái (iOS) để xóa
- Restart app và thử lại

---

## 📝 Thuật ngữ

| Thuật ngữ | Giải thích |
|-----------|------------|
| **Flashcard** | Thẻ học tập có mặt trước (câu hỏi) và mặt sau (đáp án) |
| **Deck** | Bộ thẻ, tập hợp các flashcard theo chủ đề |
| **Study Session** | Phiên học, thời gian bạn ôn luyện các thẻ |
| **Spaced Repetition** | Phương pháp ôn tập ngắt quãng với khoảng thời gian tăng dần |
| **Due Cards** | Thẻ đến hạn ôn tập hôm nay |
| **New Cards** | Thẻ chưa được học lần nào |
| **Learning State** | Trạng thái học tập của thẻ (New/Learning/Review/Mastered) |
| **Ease Factor** | Hệ số độ dễ, ảnh hưởng đến tốc độ tăng khoảng thời gian ôn |
| **Interval** | Khoảng thời gian giữa 2 lần ôn lại |
| **SM-2** | SuperMemo 2, thuật toán spaced repetition |

---

## 📞 Hỗ trợ

Nếu bạn gặp vấn đề hoặc có góp ý:
- Kiểm tra FAQ ở trên
- Xem [Technical Documentation](specs/001-flashcard-spaced-repetition/spec.md)
- Liên hệ qua GitHub Issues

---

## 🎯 Mục tiêu học tập

**Ngắn hạn (1-3 tháng):**
- Tạo 100-300 thẻ về chủ đề bạn muốn học
- Ôn đều đặn hàng ngày 15-20 phút
- Duy trì study streak (số ngày học liên tục)

**Trung hạn (3-6 tháng):**
- Đạt 70-80% thẻ ở trạng thái Review hoặc Mastered
- Success rate trên 75%
- Mở rộng sang các chủ đề mới

**Dài hạn (6-12 tháng):**
- Duy trì knowledge base với ít effort (5-10 phút/ngày)
- Hầu hết thẻ ở trạng thái Mastered
- Chỉ cần ôn định kỳ để maintain

---

**Chúc bạn học tập hiệu quả! 🎉**

---

*Document này được tạo dựa trên [Feature Specification](specs/001-flashcard-spaced-repetition/spec.md)*  
*Version: 1.0 | Date: 2026-02-09*
