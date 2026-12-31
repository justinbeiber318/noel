# Đêm 24 – Tổng quan

> Tên tạm. Mục ghi **(mặc định)** là Claude chọn tạm vì chưa chốt; đổi ở đây trước rồi mới đổi code.

## Một câu
Bốn nhân viên kẹt ở khu nghỉ dưỡng trên núi đêm Giáng sinh, bị một ông già Noel truy sát. Trốn, gom đồ, thoát ra trước khi bị gạch tên.

## Đã chốt và còn chờ
| Mục | Hiện tại |
|---|---|
| Thể loại | Kinh dị sinh tồn 3D, kiểu một kẻ săn nhiều người |
| Dựng mô hình | Blender 5.3 (Claude viết script) và mô hình CC0 trên mạng |
| Engine | Godot 4.7.2 **(mặc định)**. Cả dự án dùng đúng phiên bản này |
| Số người chơi | Giai đoạn 1: 1 người. Giai đoạn 2: 3–4 người. Giai đoạn 3: người chơi làm Noel. **Đã chốt 31/12/2026** |
| Góc nhìn | Thứ nhất. **Đã chốt 31/12/2026** |
| Đồ họa | Tả thực, vật liệu PBR, **không low-poly**. **Đã chốt 31/12/2026** |
| Tông | Kinh dị nghiêm túc, ít máu me **(mặc định)** |
| Nền tảng | Windows **(mặc định)** |

## Cốt truyện
- **Bối cảnh:** khu nghỉ dưỡng Thông Già, vùng cao phía Bắc Việt Nam, kiểu Sa Pa, Cao Bằng. Sương dày, băng tuyết, đường sạt lở, mất điện.
- **Quá khứ:** 20 năm trước, ông Khang đóng Noel phát quà. Đêm 24, chủ khu nghỉ khóa cửa kho để giấu một vụ cháy, ông chết bên trong. Năm người ký giấy im lặng; năm chữ ký thành **Danh Sách**.
- **Hiện tại:** đêm 24 nào lò sưởi chính được đốt, ông trở lại gạch tên người trong Danh Sách và con cháu họ.
- **Cú lật:** cả bốn nhân vật là con cháu người đã ký. Quản lý là người thứ năm, gọi họ tới để chết thay mình.

## Lão Khang
Áo đỏ cháy sém, mặt nạ Noel bằng gỗ nứt, kéo bao tải. Không nói, chỉ có tiếng chuông.

| Kỹ năng | Hoạt động | Cách đối phó |
|---|---|---|
| Chuông | Càng gần càng rõ | Nhỏ dần: lão đi xa. Đang rõ mà tắt đột ngột: lão đang rình, lúc đó còn nghe tiếng gỗ hoặc tiếng kéo bao tải |
| Ống khói | Đi tắt giữa các lò sưởi | Đốt lửa để chặn, tốn củi |
| Danh Sách | Đuổi dai một mục tiêu. Chơi một mình: mỗi mảnh Danh Sách người chơi nhặt làm lão tìm lâu hơn | Trốn, cắt tầm nhìn |
| Hộp quà | Đặt quà giả làm bẫy | Quà giả có tiếng tích tắc |
| Bao tải | Bắt người vác về kho cháy | Có thời gian ngắn để thoát |

**Trạng thái của AI**


| Đang ở | Khi | Chuyển sang |
|---|---|---|
| TUẦN TRA | Nghe tiếng | KIỂM TRA |
| TUẦN TRA | Thấy người ở gần | ĐUỔI |
| TUẦN TRA | Thấy người ở xa | RÌNH |
| KIỂM TRA | Thấy người | ĐUỔI |
| KIỂM TRA | Hết giờ, không thấy gì | TUẦN TRA |
| RÌNH | Tới đủ gần, hoặc người chơi bỏ chạy | ĐUỔI |
| RÌNH | Mất dấu | TÌM |
| ĐUỔI | Chạm người | BẮT |
| ĐUỔI | Mất dấu | TÌM |
| TÌM | Thấy lại | ĐUỔI |
| TÌM | Nghe tiếng | KIỂM TRA |
| TÌM | Hết giờ | NGHỈ |
| BẮT | Người chơi thoát khỏi bao tải | CHOÁNG |
| BẮT | Vác tới kho cháy | NGHỈ (chơi một mình: ván kết thúc) |
| Trạng thái bất kỳ, trừ BẮT | Bị Long đẩy lùi | CHOÁNG |
| CHOÁNG | Hết giờ | TÌM |
| NGHỈ | Hết giờ | TUẦN TRA |

Khi NGHỈ, lão đi ra xa và không bắt đầu đuổi.

## Nhân vật
| | Mạnh | Yếu |
|---|---|---|
| Vy, lễ tân | Lối tắt, chìa khóa phụ | Mau hết hơi |
| Đạt, thợ điện | Sửa nhanh | Gây tiếng ồn |
| Hạnh, đầu bếp | Hồi máu | Chậm |
| Long, bảo vệ | Đẩy lùi lão một lần | Khó trốn |

## Một ván (10–15 phút)
Yên tĩnh → Đi săn → Nửa đêm (lão nhanh hơn, đèn tắt dần) → Thoát hoặc bị bắt.

**Luật chơi**
- **Trốn:** trong tủ, gầm giường, sau cây. Lão thấy lúc chui vào thì lôi ra được.
- **Mang đồ:** 3 ô. Ắc quy chiếm 2 ô, các món khác 1 ô.
- **Sức khỏe:** 2 mức, Khỏe và Bị thương. Bị thương thì chạy chậm hơn và để lại dấu máu nhỏ.
- **Bị thương khi:** dính quà giả, hoặc vừa thoát khỏi bao tải. Chữa bằng túi cứu thương; Hạnh chữa được một lần mỗi ván không cần túi.
- **Bị bắt:** hai lần đầu có thể giãy thoát trên đường về kho cháy; đang Bị thương thì có ít thời gian hơn.
- **Thua khi:** bị vác tới kho cháy, hoặc bị bắt lần thứ ba.

**Lối thoát**
1. Xe tuyết: ắc quy, xăng, chìa khóa.
2. Cứu hộ: bật máy phát, sửa bộ đàm, cầm cự.
3. Kết thật: đủ 5 mảnh Danh Sách, đốt ở kho cháy.

## Hình ảnh
3D chi tiết, không low-poly: bề mặt cong mượt, vật liệu PBR (gỗ, vải, tuyết, kim loại có vân và độ nhám thật). Vật trong tầm tay phải đẹp khi nhìn sát vì chơi góc nhìn thứ nhất. Tối, nhiều sương, tương phản mạnh.

**Kiến trúc vùng cao (mặc định):** nhà trình tường đất vàng, mái ngói âm dương, cột gỗ kê đá, bờ rào đá xếp, ngô treo dưới mái, gùi tre, ruộng bậc thang, núi đá vôi, rừng thông. Tuyết mỏng và loang lổ, không dày kiểu châu Âu. Nhà nào có lò sưởi thì có **ống khói đá**, vì đó là đường đi tắt của Lão Khang. Mất điện nên chỉ có đèn dầu và lửa. Dấu Giáng sinh ít và cũ: vòng lá thông, chuông, hộp quà giấy nâu. **Màu đỏ để dành cho áo Lão Khang.**

Tuyết và trời xanh lạnh; chỉ cửa sổ vàng ấm và áo đỏ của lão nổi lên.

| Dùng cho | Màu |
|---|---|
| Trời, bóng tối | `#0B1420` |
| Tuyết trong bóng | `#5C7A99` |
| Cửa sổ, lửa | `#FFB347` |
| Áo Lão Khang | `#8E1B1B` |
| Gỗ cháy | `#2A211C` |

## Lộ trình
Giai đoạn trước chưa đạt thì không làm giai đoạn sau.

### Giai đoạn 1 – Một người chơi (đang làm)
Máy điều khiển Lão Khang.

| Mốc | Nội dung | Đạt khi |
|---|---|---|
| **1.0 – Một cảnh đẹp** | Sân tuyết, một nhà trình tường sáng đèn, lão đứng trong sương | Nhìn ảnh chụp là ưng |
| **1.1 – Khối thô chơi được** | Đi lại, trốn, lão tuần tra và đuổi, 1 lối thoát, toàn khối xám | Người chơi thử thấy căng |
| **1.2 – Nhà chính hoàn chỉnh** | Mô hình thật, âm thanh, đèn | Chơi trọn 1 ván không lỗi Chặn |
| **1.3 – Đủ nội dung** | Cả bản đồ, 4 nhân vật, 3 lối thoát, đủ kỹ năng của lão | Cả 3 kết thúc đều tới được |

### Giai đoạn 2 – 3–4 người chơi cùng nhau
Máy vẫn điều khiển Lão Khang.

| Mốc | Nội dung | Đạt khi |
|---|---|---|
| **2.1 – Kết nối** | Tạo phòng, vào phòng, thấy nhau di chuyển | 4 máy chơi 15 phút không rớt |
| **2.2 – Phối hợp** | Cứu người trong bao tải, hồi máu, góp đồ, Danh Sách chọn mục tiêu | Chơi cùng có lợi hơn chơi lẻ |
| **2.3 – Cân bằng** | Chỉnh lão và lượng đồ theo 3 hoặc 4 người | Cả hai trường hợp đều có thắng có thua |

### Giai đoạn 3 – Người chơi làm ông già Noel
Một người làm Lão Khang, 3–4 người sống sót (tổng 4–5 người).

| Mốc | Nội dung | Đạt khi |
|---|---|---|
| **3.1 – Điều khiển lão** | Đi, bắt, vác bao tải, chui ống khói, đặt quà giả | Chơi hết ván bằng mọi kỹ năng |
| **3.2 – Giao diện của lão** | Dấu vết tiếng ồn, thời gian hồi kỹ năng, Danh Sách | Người mới hiểu mà không cần chỉ |
| **3.3 – Cân bằng hai phe** | Chỉnh theo số liệu các ván thử | Không phe nào thắng áp đảo |

Phòng thiếu người làm Noel thì máy làm thay.

**Bản đồ đầy đủ:** nhà chính, bếp, 4 nhà nghỉ trình tường, kho cháy, rừng thông, hồ băng, trạm phát điện.

## Cấu trúc thư mục
```
dem-24/
├── CLAUDE.md       Claude đọc đầu tiên
├── 01_TONG_QUAN.md, 03_RULES.md … 06_CHECK_BUG.md
├── .claude/skills/lam-game-dem-24/SKILL.md
├── blender/        file .blend và script dựng
│   └── giay_phep/  ảnh chụp giấy phép
├── anh_chup/       ảnh từng mốc để so sánh
└── game/           dự án Godot
    ├── canh/       bản đồ, màn chơi (.tscn)
    ├── nhan_vat/   người chơi, lao_khang
    ├── vat_the/    đồ nhặt, cửa, lò sưởi
    ├── vat_lieu/   shader và vật liệu dùng chung
    ├── he_thong/   tiếng ồn, nhiệm vụ, lưu
    ├── giao_dien/  menu, HUD, font
    ├── models/     GLB, chia tu_dung/ và tai_ve/
    └── am_thanh/
```

## Đang ở đâu
- **Giai đoạn 1, mốc 1.0**, chưa đạt. Góc hiên nhà trình tường `game/canh/goc_hien.tscn` đã dựng, chờ duyệt ảnh trong `anh_chup/goc_hien/`. Cảnh `san_tuyet.tscn` là bản nháp low-poly cũ
- **Việc tiếp theo:** duyệt góc hiên; sau đó làm Lão Khang tả thực, rồi ghép lại cảnh mốc 1.0
- **Cập nhật:** 31/12/2026

| Ngày | Đã xong | Còn dở, lưu ý |
|---|---|---|
| 31/12/2026 | Sửa tài liệu, tạo skill và `CLAUDE.md`, khởi tạo Git | Luật chơi và trạng thái AI đã duyệt cùng ngày |
| 31/12/2026 | Dựng nháp low-poly mốc 1.0: sân tuyết, nhà gỗ, Lão Khang, rừng thông, sương, tuyết rơi | Lão là tượng tự dựng, chưa có xương; mốc cần cử động thì chuyển sang thân Quaternius. Chưa có va chạm, chưa đi lại được. Mới đo tốc độ trên RTX 3060 Laptop |
| 31/12/2026 | Chốt tả thực, máy yếu nhất GTX 1660. Dựng góc hiên, đổi từ nhà gỗ tròn sang nhà trình tường vùng cao; bản nhà gỗ tròn còn trong lịch sử Git | Chưa có va chạm, chưa đi lại được. Rừng nền là ảnh thẻ, không lại gần được. Chưa đo trên GTX 1660 |
