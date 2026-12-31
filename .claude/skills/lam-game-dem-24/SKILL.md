---
name: lam-game-dem-24
description: Quy trình làm game kinh dị 3D "Đêm 24" bằng Godot và Blender. Dùng khi viết code, dựng cảnh, chỉnh ánh sáng, làm AI Lão Khang, âm thanh hoặc thêm vật thể cho game này.
---

# Skill làm game Đêm 24

## Bắt đầu mỗi phiên
1. Đọc `01_TONG_QUAN.md`, nhất là mục "Đang ở đâu", và `03_RULES.md`.
2. Xác định **một** việc của phiên. Việc thuộc giai đoạn hoặc mốc sau thì dừng lại hỏi.
3. Đọc thêm theo việc:

| Việc | File |
|---|---|
| Dựng hoặc tìm mô hình | `05_TAO_3D.md` |
| Duyệt code | `04_REVIEW_CODE.md` |
| Tìm và sửa lỗi | `06_CHECK_BUG.md` |

## Viết tính năng
1. Tìm xem đã có node hay hệ thống tương tự chưa.
2. Làm bản chạy được bằng khối xám trước.
3. Đưa số cần chỉnh ra `@export` để chỉnh trong Godot, không phải sửa code.
4. Chạy kiểm tra trong `06_CHECK_BUG.md`.
5. Ghi lại vào "Đang ở đâu".

## AI Lão Khang
- Một máy trạng thái, mỗi lúc đúng một trạng thái, đổi qua một hàm duy nhất.
- AI nằm ở `nao_ai`, chỉ gửi ý định cho thân `lao_khang` (xem Rules 3b), để giai đoạn 3 người chơi thay vào được.
- Đường đi: `NavigationAgent3D`. Nhìn: góc nhìn + khoảng cách + tia raycast từ mắt. Nghe: nhận sự kiện từ hệ thống tiếng ồn, có vị trí và độ to.
- Lão chỉ biết những gì đã thấy hoặc nghe. Không đọc thẳng vị trí người chơi khi mất dấu.
- Phải công bằng: có tiếng chuông báo trước, có khoảng nghỉ sau mỗi lần đuổi, không hiện ra ngay sau lưng.
- Các số để chỉnh: tốc độ đi, tốc độ đuổi, tầm nhìn, góc nhìn, tầm nghe, thời gian tìm, thời gian nghỉ.

## Câu đố và kể chuyện
- Mỗi câu đố trả lời được: người chơi biết thêm gì về đêm cháy?
- Trước khi viết code, ghi ra: đồ cần có, manh mối nằm ở đâu, thứ tự giải, chỗ có thể bị kẹt.
- Không để mất vĩnh viễn đồ cần thiết. Tải lại điểm lưu thì trạng thái câu đố phải đúng.
- Kể bằng cảnh vật, giấy tờ, âm thanh trước; lời thoại sau.

## Làm cho sợ
- Nghe trước, thấy sau. Tiếng chuông, tiếng kéo bao tải, tiếng gỗ kẽo kẹt.
- Im lặng cũng là tín hiệu: tắt nhạc nền vài giây trước khi lão xuất hiện.
- Cho thấy bóng, dấu chân, cửa vừa hé. Jumpscare theo luật trong Tổng quan, mục "Chế độ cốt truyện": đặt sẵn, thưa, có gây căng trước và khoảng thở sau.
- Người chơi luôn có việc phải làm khi đang sợ.

## Làm cho đẹp
Làm theo đúng thứ tự, bước đầu ăn điểm nhiều nhất:
1. **Bố cục:** một điểm sáng ấm giữa khung cảnh lạnh.
2. **Ánh sáng:** một đèn trăng yếu, vài đèn vàng có bóng đổ. Đừng thêm đèn để "cho dễ thấy".
3. **Sương:** `WorldEnvironment` với volumetric fog (cần renderer Forward+).
4. **Màu:** tonemap, glow nhẹ, chỉnh màu theo bảng màu trong Tổng quan.
5. **Hạt:** tuyết rơi, hơi thở, tro bay.
6. **Chi tiết:** dấu chân, tuyết trên mái, đèn chập chờn.

Sau mỗi vòng, chụp màn hình cùng một góc, nhìn ảnh, so với ảnh trước rồi mới chỉnh tiếp. Người làm game duyệt cuối: Claude không tự kết luận là "đẹp".

## Khi báo xong
Nói rõ: đã làm gì, đã kiểm tra bằng cách nào, phần nào **chưa** chạy thử, cần người chơi thử điều gì.
