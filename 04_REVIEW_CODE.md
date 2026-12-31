# Review code

Chạy trước khi gộp nhánh. Khi nhờ Claude review: **chỉ báo lỗi, không tự sửa**, trừ khi được yêu cầu.

## Cách làm
1. Đọc mô tả việc và `03_RULES.md`.
2. Xem thay đổi: `git diff main...HEAD`.
3. Chạy mục "Kiểm tra nhanh" trong `06_CHECK_BUG.md`.
4. Chơi thử đúng phần vừa sửa ít nhất 2 phút.
5. Đi qua danh sách dưới, ghi kết quả theo mẫu.

## Mức lỗi
Dùng chung với sổ lỗi trong `06_CHECK_BUG.md`.

| Mức | Nghĩa |
|---|---|
| **Chặn** | Văng game, kẹt không chơi tiếp được, mất dữ liệu, dính bản quyền |
| **Nặng** | Sai so với thiết kế, giật, khó bảo trì |
| **Nhẹ** | Lỗi nhỏ không ảnh hưởng ván chơi, hoặc góp ý cho gọn, đẹp hơn |

## Danh sách
**Chạy đúng**
- [ ] Đúng thiết kế trong Tổng quan
- [ ] Thử cả trường hợp xấu: bấm liên tục, hết đồ, hai việc cùng lúc
- [ ] Chết rồi chơi lại 3 lần, trạng thái về đúng ban đầu

**Cốt truyện**
- [ ] Câu đố giải được từ đầu tới cuối, không có thứ tự nào làm kẹt
- [ ] Lưu rồi tải lại: đồ, cửa, câu đố, jumpscare đã xảy ra đều đúng
- [ ] Jumpscare chỉ chạy một lần và không làm thua ngay

**Code**
- [ ] Không dùng node đã bị `queue_free()`
- [ ] Signal không bị nối hai lần
- [ ] Sau `await` có kiểm tra node còn tồn tại
- [ ] Chuyển động không phụ thuộc số khung hình
- [ ] Không có số bí ẩn; số cân bằng nằm trong `@export`
- [ ] Không còn `print` thử, code chết

**Chừa đường chơi mạng (Rules 3b)**
- [ ] Input và AI chỉ tạo ý định, không trực tiếp đổi vị trí hay kết quả
- [ ] Không giả định chỉ có một người chơi
- [ ] Không có code mạng khi còn ở giai đoạn 1

**AI Lão Khang**
- [ ] Mọi trạng thái đều có đường thoát ra
- [ ] Không biết vị trí người chơi khi chưa thấy hoặc nghe
- [ ] Không kẹt cửa, góc tường, cầu thang
- [ ] Người chơi luôn có tín hiệu báo trước

**Hiệu năng**
- [ ] Không quét cả cảnh hoặc tìm đường mới ở mỗi khung hình
- [ ] Không vượt số đèn có bóng trong Rules

**Tài nguyên**
- [ ] File tải về là CC0 (font: CC0 hoặc OFL), đã ghi vào bảng nguồn
- [ ] Mô hình đúng tỉ lệ, đúng giới hạn tam giác

## Mẫu kết quả
```
Việc:                  Ngày:
Kết luận: Đạt / Cần sửa
- [Chặn] file:dòng – lỗi – cách tái hiện
- [Nặng] ...
Chưa kiểm tra được: ...
```
