# Rules

## 1. Phạm vi
1. Làm xong mốc này mới sang mốc sau. Ý tưởng mới ghi vào cuối file này, mục "Để sau".
2. Giai đoạn 1 là **chế độ cốt truyện**. Không làm tính năng co-op, **không viết code mạng**, chỉ giữ code theo mục 3b để sau này gắn vào được.
3. Mỗi phiên một việc. Không tiện tay sửa phần khác.

## 2. Bản quyền
1. **Mô hình, texture, âm thanh tải về chỉ dùng CC0.** Không dùng CC BY, NC, ND, SA, "Free", "Editorial" hay loại không ghi giấy phép.
2. Kiểm tra giấy phép **ngay trên trang của mẫu đó**, không tin kết quả tìm kiếm hay tên gói.
3. Không dùng mẫu gắn nhãn **NoAI**, vì dự án này có Claude xử lý file.
4. Không dùng mẫu rút từ game, phim khác, kể cả khi người đăng ghi CC0.
5. Không dùng tên, mặt nạ, nhân vật, nhạc của Friday the 13th; không dùng ông già Noel gắn với một hãng cụ thể.
6. Nhạc Giáng sinh: bài cũ có thể hết bản quyền nhưng **bản thu** thì chưa chắc. Bản thu cũng phải là CC0.
7. Tải về thì ghi ngay vào bảng cuối `05_TAO_3D.md`.
8. **Font:** dùng CC0 hoặc SIL OFL. Font OFL phải kèm file giấy phép trong bản phát hành. Thử đủ dấu tiếng Việt trước khi dùng.

## 3. Code Godot
1. GDScript, có khai báo kiểu. Tên file, hàm, biến: `chu_thuong_khong_dau`. Tên lớp: `VietHoaTungTu`.
2. Mỗi script một nhiệm vụ. Quá 300 dòng thì xem lại để tách.
3. Số để cân bằng game đặt trong `@export`.
4. Gọi xuống bằng hàm, báo lên bằng signal. Không dùng `get_node("../../..")`.
5. Di chuyển nhân vật đặt trong `_physics_process`, và nhân với `delta` khi cần.
6. Node có thể không tồn tại thì phải kiểm tra trước khi dùng.
7. Không tạo hoặc nạp vật thể nặng giữa lúc đang bị đuổi.

## 3b. Chừa đường cho giai đoạn 2 và 3
1. **Tách ý định khỏi hành động.** Bàn phím hoặc AI chỉ tạo "ý định" (hướng đi, bắt, mở cửa); nhân vật nhận ý định rồi thực hiện.
2. **Lão Khang chia hai phần:** `lao_khang` là thân, có tốc độ, kỹ năng, hồi chiêu; `nao_ai` ra quyết định. Giai đoạn 3 thay `nao_ai` bằng người chơi, thân giữ nguyên.
3. Kỹ năng của lão có luật và thời gian hồi như nhau dù máy hay người điều khiển.
4. Không viết cứng "chỉ có một người chơi". Lấy người chơi từ nhóm `nguoi_choi`, kể cả khi nhóm chỉ có một.
5. Trạng thái ván (đồ, cửa, mục tiêu, kết quả) đặt trong `he_thong/`, không nằm trong giao diện hay nhân vật.
6. Giao diện chỉ đọc trạng thái rồi hiển thị, không tự quyết định kết quả.

## 4. Mô hình
1. Đơn vị mét. Người cao khoảng 1,7 m, Lão Khang khoảng 2,1 m, cửa 2,1 m × 1 m.
2. Tên không dấu, nối `_`. Scale 1, 1, 1. Origin ở chân hoặc ở bản lề.
3. Giới hạn tam giác dưới đây đặt cho bản low-poly cũ, **không còn áp dụng**. Đặt lại sau khi đo được trên GTX 1660:

| Loại | Tối đa |
|---|---|
| Lão Khang | 20.000 |
| Đồ nhỏ | 1.500 |
| Đồ lớn, cây | 4.000 |
| Nhà | 15.000 |

4. File gốc tải về không sửa đè. Bản đã sửa lưu tên khác.

## 5. Hiệu năng
1. Mục tiêu 60 khung hình/giây ở 1080p trên GTX 1660 hoặc tương đương.
2. Đèn có bóng đổ: tối đa khoảng 4 cái trong tầm nhìn.
3. Cây và vật lặp lại dùng `MultiMeshInstance3D`.

## 6. Nội dung
1. Truyện có bốn đứa trẻ đã mất, nhưng **chỉ gợi, không bao giờ cho thấy**: không thi thể, không cảnh trẻ em bị hại hay đau đớn. Lão Khang không làm hại trẻ em.
2. Bạo lực gợi là chính: cắt cảnh, bóng, âm thanh. Máu bắn lên màn hình khi bị bắt và vết máu cũ trong nhà thì được, trừ phòng trẻ em. Không tả chi tiết vết thương.
3. Có cảnh báo nội dung và ánh sáng nhấp nháy khi mở game; có tùy chọn giảm nhấp nháy.

## 7. Git
1. Mỗi việc một nhánh, gộp sau khi qua `04_REVIEW_CODE.md`.
2. `.blend`, `.glb`, ảnh, âm thanh dùng Git LFS. Không đưa thư mục `.godot/` lên.
3. Đóng Godot trước khi để Claude sửa file `.tscn`.

## Để sau
- Chế độ co-op 3–4 người (giai đoạn 2) và người chơi làm Noel (giai đoạn 3)
- 
