# Đêm 24 – Tổng quan

> Tên tạm. Mục ghi **(mặc định)** là Claude chọn tạm vì chưa chốt; đổi ở đây trước rồi mới đổi code.

## Một câu
Đêm 24, một nữ nhà báo sắp mất việc lên trại trẻ bỏ hoang trên núi viết bài ma. Vừa trốn một ông già Noel, vừa chụp lại bằng chứng, rồi nhận ra ông không phải kẻ sát nhân.

## Đã chốt và còn chờ
| Mục | Hiện tại |
|---|---|
| Thể loại | Kinh dị 3D theo cốt truyện: **khám phá, giải đố, jumpscare**, xen các đoạn trốn Lão Khang. **Đã chốt 31/12/2026** |
| Dựng mô hình | Blender 5.3 (Claude viết script) và mô hình CC0 trên mạng |
| Engine | Godot 4.7.2 **(mặc định)**. Cả dự án dùng đúng phiên bản này |
| Chế độ | **Làm trước: chế độ cốt truyện, 1 người.** Co-op là chế độ khác, **để sau** (giai đoạn 2, 3). **Đã chốt 31/12/2026** |
| Góc nhìn | Thứ nhất. **Đã chốt 31/12/2026** |
| Đồ họa | Tả thực, vật liệu PBR, **không low-poly**. **Đã chốt 31/12/2026** |
| Tông | Kinh dị nghiêm túc. Máu chỉ bắn lên màn hình khi bị bắt, **đã chốt 31/12/2026**; trong nhà có vết máu cũ trông ghê, **đổi 02/01/2027 theo yêu cầu**. Không tả vết thương, không có máu trong phòng trẻ em. Đó là máu lợn người của trại tạt vào (`07_KICH_BAN.md` mục 4b) |
| Nền tảng | Windows **(mặc định)** |

## Cốt truyện
**Đã chốt 31/12/2026: theo `07_KICH_BAN.md`**, thay hẳn truyện cũ (Vy, khu nghỉ Thông Già, Danh Sách). Lời thoại ở `08_VOICE.md`, chữ trong game ở `09_CHU_VIET_ANH.csv`.
- **Bối cảnh:** căn nhà bỏ hoang xây trên nền trại trẻ Ban Mai, vùng cao phía Bắc Việt Nam, kiểu Sa Pa, Cao Bằng. Sương dày, tuyết, xe chết máy trước cổng.
- **Quá khứ:** 20 năm trước, trại bị cháy, bốn đứa trẻ mất tích. Ông Khang, người đóng ông già Noel, bị đổ tội.
- **Hiện tại:** đêm 24 nào hồn ông cũng sống lại đêm cháy. Ông tưởng ai bước vào cũng là người của trại nên đánh đuổi.
- **Cú lật:** ông chết vì quay lại lấy chìa khóa cứu bọn trẻ.

## Chế độ cốt truyện (đang làm)
Mục ghi **(mặc định)** là Claude đề xuất, chờ duyệt.

**Vòng chơi:** khám phá một khu → gặp chỗ bị chặn → tìm manh mối và đồ → giải đố → mở khu mới, biết thêm một phần sự thật → Lão Khang xuất hiện, trốn hoặc chạy.

**Nhân vật chính:** Hạ An, nhà báo. Dùng máy ảnh để tìm và chụp bằng chứng, sổ tay để ghi, đèn pin để soi.

| Chương | Khu | Việc chính | Biết thêm |
|---|---|---|---|
| Mở đầu | Nhà Hạ An, trên xe | Học dùng máy ảnh, thắp hương | Vì sao cô không thể bỏ bài này |
| 1. Căn nhà không cháy | Cổng, sảnh, phòng khách | Chồng ảnh, trốn lần đầu | Nhà có quỷ |
| 2. Hai người mất tích | Phòng làm việc, phòng trẻ em | Dấu vết ông Lâm và Hải, tranh của Na | Ông bắt trẻ con, giết người |
| 3. Lệch dần | Két, phòng tắm, sân sau, chòi ông Phả | Hồ sơ, phim, hợp đồng, bùa | Có gì đó không đúng |
| 4. Chiếc chìa khóa | Phòng làm việc, cầu thang, sân sau, hầm | Dựng lại vụ án, giơ chìa | Ông vô tội |
| 5. Chạy theo tiếng chuông | Cổng, cả căn nhà lúc cháy | Mở hòm thư, chạy theo tiếng chuông | Ông đang cứu mình |
| 6. Ba tiếng chuông | Hầm, bệnh viện | Rung chuông, chọn bài viết | Ba kết thúc |

Căn nhà là **nhà ông Lâm xây mới trên nền trại cũ**; trại cháy chỉ thấy qua ống kính. Thời lượng ước lượng và phạm vi demo: `10_TIEN_DO_VA_DEMO.md`.

**Câu đố (mặc định):** gắn với đồ vật và chuyện đêm cháy, không phải khóa mã vô cớ (mã hòm thư lấy từ pin của Hải). Manh mối luôn nằm trong khu đang tới được. Đứng lâu không giải được thì có gợi ý nhẹ.

**Jumpscare (mặc định):**
- Đặt sẵn theo kịch bản, khoảng 1–2 lần mỗi chương, không lặp lại một kiểu.
- Có gây căng trước (tiếng động, bóng, đồ vật đổi chỗ), sau đó có khoảng thở.
- Không jumpscare khi đang đọc giấy tờ hoặc giải đố khó. Không làm người chơi thua ngay lập tức.
- Theo luật nhấp nháy ở Rules mục 6, và có tùy chọn giảm âm lượng tiếng hù.

**Tiếng chân (đã chốt 31/12/2026):** đi thường và chạy thì lão nghe thấy và **thường chạy vòng ra sau lưng rồi vồ** (85% số lần, **(mặc định)**; không có đường lén thì chạy thẳng tới chỗ có tiếng; nghe được trong khoảng 6,5 m và 11 m; lão khựng khoảng 0,3 giây rồi mới lao). Giữ Alt đi rón rén, hoặc cúi, thì chậm nhưng lão không nghe; lão vẫn nhìn thấy được. Chỉnh ở `nguoi_choi.gd`.

**Vòng ra sau (đã chốt 31/12/2026):** đang vòng thì chuông **im bặt**, chỉ còn tiếng chân nặng; đó là dấu hiệu để quay lại, chạy hoặc trốn. Lúc lao vào thì chuông rung dồn. Đang vòng mà bị nhìn thấy, hoặc còn cách dưới 2,4 m, thì lão lao thẳng. Chỉnh ở `nao_ai.gd`.

**Thấy là đuổi (đã chốt 31/12/2026):** lão thấy người ở bất cứ khoảng cách nào trong tầm nhìn thì chạy hết tốc độ ngay (4,0 m/s; người chạy 4,7 m/s nhưng có hạn hơi), không đi bộ lại gần, không rình. Chui vào tủ khi lão còn trong 4 m và vừa nhìn thấy thì bị lôi ra. Chỉnh ở `nao_ai.gd` và `lao_khang.gd`.

**Máy ảnh và sổ tay (các con số là mặc định):**
- Giữ chuột phải để giơ máy, chuột trái chụp. Máy **tự lấy nét** (sửa sau khi người làm game chơi thử thấy khó; muốn lấy nét tay bằng cuộn chuột thì tắt `tu_net` trong `may_anh.gd`). Đang ngắm thì đi chậm, không chạy được; tiếng màn trập lão nghe trong 6 m.
- Chỉ ảnh đủ gần, đúng nét, không bị che mới vào sổ. Bằng chứng lưu ngay, bị bắt không mất.
- Pin chỉ nhặt được trong nhà (năm viên dán chữ H, của Hải), chụp ảnh không được thưởng pin. Mỗi viên pin chụp 12 tấm. Hết pin thì ủ 20 giây chụp được thêm một tấm, để không bao giờ kẹt.
- Tab mở sổ, game dừng. Ghi chú đổi nghĩa thì dòng cũ bị gạch, dòng mới viết ra bên dưới.
- Chỉnh ở `may_anh.gd`; bằng chứng là node `bang_chung.gd`, dữ liệu ở `so_tay.gd`.

**Bị bắt (đã chốt 31/12/2026):** Lão Khang vồ tới dí mặt nạ sát mắt, máu bắn lên màn hình, camera rung, tối đen, rồi tỉnh dậy trên sàn sảnh, cửa trước vẫn kẹt (đổi 02/01/2027, trước là dưới cổng), giữ nguyên đồ và bằng chứng **(mặc định)**. **Có máu là đúng truyện:** lão tưởng An là người của trại nên ra tay thật. Cảnh vồ dài khoảng 1,2 giây; độ rung và âm lượng tiếng hù chỉnh được trong tùy chọn. Tự lưu khi giải xong câu đố hoặc vào khu mới.

## Lão Khang
Áo đỏ cháy sém, mặt nạ Noel bằng gỗ nứt, kéo bao tải. Không nói, chỉ có tiếng chuông. Trong cốt truyện chỉ dùng chuông, đuổi và bắt; lão vô tội nên **không đặt bẫy**. Các kỹ năng ghi "Co-op" để sau.

| Kỹ năng | Hoạt động | Cách đối phó |
|---|---|---|
| Chuông | Càng gần càng rõ | Nhỏ dần: lão đi xa. Dồn dập: lão đang chạy. Đang rõ mà tắt đột ngột: lão đang đứng nghe ngóng **hoặc đang vòng ra sau lưng** |
| Ống khói (Co-op) | Đi tắt giữa các lò sưởi | Đốt lửa để chặn, tốn củi |
| Danh Sách (Co-op) | Đuổi dai một mục tiêu | Trốn, cắt tầm nhìn |
| Hộp quà (Co-op) | Đặt quà giả làm bẫy | Quà giả có tiếng tích tắc |
| Bao tải (Co-op) | Bắt người vác về kho cháy | Có thời gian ngắn để thoát |

**Trạng thái của AI**

| Đang ở | Khi | Chuyển sang |
|---|---|---|
| TUẦN TRA, TÌM, NGHỈ | Nghe tiếng | VÒNG (im chuông, chạy ra sau lưng); không vòng được thì KIỂM TRA |
| VÒNG | Tới sau lưng, hoặc quá 11 giây | KIỂM TRA (lao tới chỗ có tiếng) |
| VÒNG | Bị người nhìn thấy, hoặc sát bên | ĐUỔI |
| TUẦN TRA | Thấy người, gần hay xa | ĐUỔI (chạy hết tốc độ ngay) |
| KIỂM TRA | Thấy người | ĐUỔI |
| KIỂM TRA | Hết giờ, không thấy gì | TUẦN TRA |
| ĐUỔI | Chạm người | BẮT |
| ĐUỔI | Mất dấu | TÌM |
| TÌM | Thấy lại | ĐUỔI |
| TÌM | Hết giờ | NGHỈ |
| BẮT | Người chơi thoát khỏi bao tải | CHOÁNG |
| BẮT | Vác tới kho cháy | NGHỈ (cốt truyện: quay lại điểm lưu) |
| Trạng thái bất kỳ, trừ BẮT | Bị Long đẩy lùi | CHOÁNG |
| CHOÁNG | Hết giờ | TÌM |
| NGHỈ | Hết giờ | TUẦN TRA |

Khi NGHỈ, lão đi ra xa và không bắt đầu đuổi.

## Nhân vật
Bảng dưới chỉ dùng cho co-op, viết theo truyện cũ. Khi làm giai đoạn 2 phải viết lại cho khớp truyện mới.

| | Mạnh | Yếu |
|---|---|---|
| Vy, lễ tân | Lối tắt, chìa khóa phụ | Mau hết hơi |
| Đạt, thợ điện | Sửa nhanh | Gây tiếng ồn |
| Hạnh, đầu bếp | Hồi máu | Chậm |
| Long, bảo vệ | Đẩy lùi lão một lần | Khó trốn |

## Một ván co-op (10–15 phút) – để sau
Phần này **không** áp dụng cho chế độ cốt truyện.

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

**Kiến trúc vùng cao (mặc định):** nhà trình tường đất vàng, mái ngói âm dương, cột gỗ kê đá, bờ rào đá xếp, ngô treo dưới mái, gùi tre, ruộng bậc thang, núi đá vôi, rừng thông. Tuyết mỏng và loang lổ, không dày kiểu châu Âu. Nhà nào có lò sưởi thì có **ống khói đá**, vì đó là đường đi tắt của Lão Khang. Mất điện nên chỉ có đèn pin và lửa. Dấu Giáng sinh ít và cũ: vòng lá thông, chuông, hộp quà giấy nâu. **Màu đỏ để dành cho áo Lão Khang.**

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

### Giai đoạn 1 – Chế độ cốt truyện, một người chơi (đang làm)
Máy điều khiển Lão Khang.

| Mốc | Nội dung | Đạt khi |
|---|---|---|
| **1.0 – Một cảnh đẹp** | Sân tuyết, một nhà trình tường sáng đèn, lão đứng trong sương | Nhìn ảnh chụp là ưng |
| **1.1 – Khối thô chơi được** | Đi lại góc nhìn thứ nhất, cầm đèn, nhặt và đọc đồ, 1 câu đố, 1 đoạn trốn lão, 1 jumpscare | Người chơi thử hiểu phải làm gì và thấy sợ |
| **1.2 – Chương 1 hoàn chỉnh** | Chương 1 theo kịch bản mới: máy ảnh, sổ tay, đèn pin, sảnh, phòng khách, âm thanh, lưu game | Chơi trọn chương 1 không lỗi Chặn |
| **1.2b – Bản demo** | Bước D1–D7 ở `10_TIEN_DO_VA_DEMO.md`, dài 15–20 phút **(mặc định)** | Ba người ngoài chơi hết, không lỗi Chặn |
| **1.3 – Đủ truyện** | Phần mở đầu, cả 6 chương, 3 kết | Người mới chơi từ đầu tới cả ba kết |

### Giai đoạn 2 – Chế độ co-op, 3–4 người (để sau)
Chỉ bắt đầu khi giai đoạn 1 đạt. Dùng lại bản đồ và Lão Khang; 4 nhân vật chơi được, 3 lối thoát, luật ván ở mục trên.

Máy vẫn điều khiển Lão Khang.

| Mốc | Nội dung | Đạt khi |
|---|---|---|
| **2.1 – Kết nối** | Tạo phòng, vào phòng, thấy nhau di chuyển | 4 máy chơi 15 phút không rớt |
| **2.2 – Phối hợp** | Cứu người trong bao tải, hồi máu, góp đồ, Danh Sách chọn mục tiêu | Chơi cùng có lợi hơn chơi lẻ |
| **2.3 – Cân bằng** | Chỉnh lão và lượng đồ theo 3 hoặc 4 người | Cả hai trường hợp đều có thắng có thua |

### Giai đoạn 3 – Người chơi làm ông già Noel (để sau)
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
├── 07_KICH_BAN.md, 08_VOICE.md, 09_CHU_VIET_ANH.csv
├── .claude/skills/lam-game-dem-24/SKILL.md
├── blender/        file .blend và script dựng
│   └── giay_phep/  ảnh chụp giấy phép
├── anh_chup/       ảnh từng mốc để so sánh
├── quang_ba/       poster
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
- **Đang làm bản demo (mốc 1.2b)**, xem bước D1–D7 ở `10_TIEN_DO_VA_DEMO.md`. D1–D6 và D6b số 1 (lục nhà tìm chìa), số 2 (trốn tìm với Bo), số 3 (thắp hương cho bố), số 4 (chuyện lạ trong nhà) đã làm, **chờ người làm game chơi và nghe duyệt**
- Bấm chạy là vào Title Screen `game/canh/man_tieu_de.tscn`, bắt đầu thì qua màn đen "hư cấu" rồi tới `game/canh/phong_tro.tscn`, ra cửa thì sang `game/canh/nha_ong_lam.tscn`, chơi tới màn "Hết bản demo". Chương 1 truyện cũ vẫn còn ở `chuong_1.tscn`, mở riêng
- **Kịch bản demo đúng như game đang chạy: `11_KICH_BAN_DEMO.md`.** Đổi lời hay trình tự trong demo thì sửa cả file đó
- Mạch truyện của demo: `game/canh/kich_ban_demo.gd` (mỗi lúc một đoạn, đổi qua `_sang()`). Đường tuần tra và chỗ lão đứng lại là `TUYEN`, `DUNG_MOC` trong đó. Cảnh vồ dùng chung: `game/canh/canh_bat.gd`
- Dựng nhà: `blender/dung_nha_ong_lam.py` (trong nhà), `blender/dung_ngoai_nha.py` (mái, sân, cổng, xe). Phòng trọ: `blender/dung_phong_tro.py`. Tranh của Na: `cong_cu/tao_anh_na.py`
- Title Screen, poster và icon dùng chung một cảnh, một mặt nạ, một logo. Đổi cảnh thì chạy lại: `cong_cu/tao_logo.py` (chữ), `cong_cu/tao_bong_tre.py` (bóng trên tuyết), `cong_cu/chup_poster.gd` (chụp), `cong_cu/ghep_poster.py` (ra `quang_ba/`, icon, màn chờ), rồi `--import`
- **Hai thứ tiếng:** lần đầu mở thì theo ngôn ngữ của máy (`theo_may()` trong `cai_dat.gd`), không phải tiếng Việt thì hiện tiếng Anh; người chơi đổi ở Title Screen thì nhớ lựa chọn đó. Giấy tờ giữ chữ Việt, chơi tiếng Anh thì bản dịch hiện bên cạnh: thêm tờ mới phải thêm dòng `giay_to_<tên ảnh>` trong CSV. **Khi lên Steam:** gắn GodotSteam rồi lấy ngôn ngữ người chơi chọn trong Steam (`getCurrentGameLanguage`) thay cho ngôn ngữ máy. `chuong_1` cũ chưa có tiếng Anh
- Demo lưu ở `user://demo.json`: sau bằng chứng 1, và mỗi lần tỉnh dậy trong sảnh. Giọng thu xong bỏ vào `game/am_thanh/voice/<mã>.wav` là tự phát
- **Việc tiếp theo:** người làm game chơi duyệt D6c (đã làm đủ), sau đó D7: người ngoài chơi thử, đo GTX 1660, đóng gói Windows
- Lão lên lầu: hai vòng `TUYEN` (trệt) và `TUYEN_TREN` trong `kich_ban_demo.gd`, đổi bằng `_dat_tang()`: mỗi lần An tìm thêm được gì, hoặc đi hết `so_vong` vòng. Đồ phòng mới: `blender/dung_do_nha.py`. Tin sếp mỗi lần bị bắt: `TIN_SEP`
- **Số mạng bản chính thức (chốt 01/01/2027): 6**, hiện bằng giờ trong truyện, không có trái tim hay con số trên màn hình. Chi tiết ở `07_KICH_BAN.md` mục 6, chưa làm vào game. Demo không giới hạn
- Máy ảnh hai chế độ: `may_anh.gd`; ảnh phụ: `game/canh/anh_phu.gd`, danh sách `MA_PHU` trong `so_tay.gd`. Làm cũ đồ đạc: cuối `05_TAO_3D.md`. Gương phòng tắm: `game/canh/guong_tam.gd`, dùng chung `kinh_soi.gd` với khung ảnh bố. An trong gương là mô hình 3D: `an_guong.gd`, dựng bằng `blender/dung_an_guong.py`
- Đoạn kết demo: `game/canh/doan_ket.gd` (điện thoại, gác mái, cửa hầm, đèn xe). Chưa có trang Steam nên lời mời chỉ là chữ; có trang rồi thì thêm nút mở trang
- An tự quay mặt: `_giat_minh()` trong `kich_ban_demo.gd`. Không dùng lúc đang bị đuổi, đang trốn hay đang ngắm máy ảnh
- Tiếng khóc và tiếng cào gỗ là tiếng máy tạo tạm: `cong_cu/tao_tieng_khoc.py`
- Lục nhà tìm chìa: `game/canh/tim_chia.gd` (thứ tự, chỗ để, lời), giấy vẽ bằng `cong_cu/tao_anh_lam.py`. Lão đứng canh cuối hành lang 6 giây và nấn ná 7 giây lúc người chơi mới vào (`DUNG_MOC`, `giay_nan_na`): giảm là khó hơn hẳn
- Thắp hương: trình tự và lời ở `_thap_huong()` trong `phong_tro.gd`; hương, khói, lửa, khung ảnh ở `game/canh/thap_huong.gd`. Khung ảnh bố là mesh riêng `khung_anh_bo` trong `ban_tho.glb`
- Ảnh ma của bố: `cong_cu/tao_anh_ma.py` (mắt đen, chảy máu, há miệng, bóng mũ đỏ trong kính). Cú lao ra là `lao_ra()` trong `thap_huong.gd`, rung máy quay là `_rung_mat()` trong `phong_tro.gd`, theo mức rung và âm lượng tiếng hù trong tùy chọn
- Chuyện lạ trong nhà: `game/canh/chuyen_la.gd`, điều kiện từng chuyện ở `_physics_process()`. Mỗi chuyện một lần, cách nhau ít nhất `giay_cach` giây, không xảy ra khi lão đang đuổi hoặc đang chơi với Bo
- Đồ vật hù (chuột, nồi rơi, châu rụng, ghế bập bênh, bóng chạy, hơi thở, tiếng vu vơ): `game/canh/hu_vat.gd`, chung giờ nghỉ với `chuyen_la.gd`. Mô hình: `blender/dung_do_hu.py`; bóng: `cong_cu/tao_bong_chay.py`. Lão không nghe các tiếng này
- Hình ma: `game/canh/bong_ma.gd` (lão giả, mặt cháy, người cháy bò), mô hình từ `blender/dung_ma_chay.py`. Ma chỉ có trong ảnh: `game/canh/anh_ma.gd`, danh sách `CO`. Pin nhặt: `game/canh/pin_nhat.gd`. Ăn gian khi đếm: `hu_an_gian()` trong `kich_ban_demo.gd`
- **Không cho ra khỏi nhà:** cửa trước kẹt từ lúc bước vào, song sắt cửa sổ dựng ở `_dung_song_sat()`, chỗ tỉnh dậy là `CHO_TINH`, cả hai trong `nha_ong_lam.gd`. Chương 5 cần ra hòm thư thì nhớ cho Tí mở cửa
- Easter egg: `game/canh/bi_mat.gd` (gương, vạch đo, tủ), `may_tinh.gd` (ảnh của sếp), `bo_tron_tim.gd` (`SO_LO`), `man_tieu_de.gd` (`_them_bong_an`). Hình vẽ bằng `cong_cu/tao_anh_bi_mat.py` và `cong_cu/tao_anh_trai.py`
- Trốn tìm với Bo: `game/canh/bo_tron_tim.gd` (chỗ trốn `CHO`, thứ tự `TRON`, nhịp gõ). Lão bị cất đi trong lúc chơi, tiếng ủng chỉ để nghe; đúng luật kịch bản mục 6, **không báo cho người chơi biết**. Chương 3 dùng lại trò này để đưa hợp đồng, nhớ đổi chỗ trốn
- **Luật giữ bí mật (đã chốt 01/01/2027):** chỉ khi giải gần hết bằng chứng người chơi mới nhận ra sự thật. Trước đó, mọi giấy tờ, lời thoại, câu đố thêm vào chỉ được làm lão đáng ngờ hơn, không gợi ý lão là người tốt.
- Bàn thờ bố: `blender/dung_ban_tho.py` dựng, `cong_cu/tao_anh_tho.py` vẽ men sứ, gỗ chạm và làm cũ ảnh, `blender/chup_anh_bo.py` chụp chân dung bố (người không có thật). Giấy tờ: `cong_cu/tao_anh_phong.py giay`, bản phóng to ở `game/models/tu_dung/anh/giay/`; thêm tờ mới thì vẽ ở đó rồi thêm một dòng vào `XEM` trong `phong_tro.gd`
- Đồ trong phòng trọ là mô hình Poly Haven: tải bằng `cong_cu/tai_poly_haven.py`, đặt bằng `blender/do_tai_ve.py`
- **Cập nhật:** 02/01/2027

| Ngày | Đã xong | Còn dở, lưu ý |
|---|---|---|
| 31/12/2026 | Sửa tài liệu, tạo skill và `CLAUDE.md`, khởi tạo Git | Luật chơi và trạng thái AI đã duyệt cùng ngày |
| 31/12/2026 | Dựng nháp low-poly mốc 1.0: sân tuyết, nhà gỗ, Lão Khang, rừng thông, sương, tuyết rơi | Lão là tượng tự dựng, chưa có xương; mốc cần cử động thì chuyển sang thân Quaternius. Chưa có va chạm, chưa đi lại được. Mới đo tốc độ trên RTX 3060 Laptop |
| 31/12/2026 | Chốt tả thực, máy yếu nhất GTX 1660. Dựng góc hiên, đổi từ nhà gỗ tròn sang nhà trình tường vùng cao; bản nhà gỗ tròn còn trong lịch sử Git | Chưa có va chạm, chưa đi lại được. Rừng nền là ảnh thẻ, không lại gần được. Chưa đo trên GTX 1660 |
| 31/12/2026 | Chốt làm chế độ cốt truyện trước (khám phá, giải đố, jumpscare), co-op để sau | Nhân vật chính, 5 chương, luật jumpscare mới là mặc định, chưa duyệt |
| 31/12/2026 | Dựng Lão Khang tả thực, đặt cạnh hiên nhà | Tượng đứng yên, chưa có xương và hoạt ảnh. Khoảng 364.000 tam giác, chưa đo trên GTX 1660 |
| 31/12/2026 | Mốc 1.1: đi lại, đèn, đọc, nhặt, câu đố đèn dầu và chìa, AI Lão Khang, tủ trốn, điểm lưu, jumpscare cửa sổ, bảng cảnh báo và tùy chọn, bot chơi thử | Lão chưa có xương, đi bằng cách lắc người. Âm thanh tổng hợp tạm. Điểm lưu chỉ trong bộ nhớ. Họ "Đinh" của Vy và lời trong sổ trực là mặc định |
| 31/12/2026 | Cảnh bị bắt mới: lão dí sát mặt, máu, rung camera, tiếng gầm `vo_mat.wav` | Ngô treo dưới hiên bị giấu trong lúc vồ để không che mặt nạ. Tiếng gầm là âm tổng hợp tạm |
| 31/12/2026 | Đi rón rén, lão nghe tiếng chân; chìa khóa loé sáng, gợi ý sau 45 giây | Cân bằng mới thử bằng bot, chưa thử với người chơi mới |
| 31/12/2026 | Mốc 1.2: Lão Khang có xương và cử động, lục lạc thu thật, tiếng thở, tiếng qua tường nghe đục, lưu tiến trình và tùy chọn ra file, nút Thoát | Ngoài lục lạc, các tiếng khác vẫn là tổng hợp. Chưa ai nghe duyệt. Chưa đo trên GTX 1660 |
| 31/12/2026 | Lão thấy hoặc nghe là chạy ngay, bỏ trạng thái RÌNH. Sau khi bị bắt, lão xuất phát ở mốc khác, xa và khuất | Độ khó mới chỉ thử bằng bot |
| 31/12/2026 | Nhận kịch bản, voice, chữ Việt Anh; chốt thay truyện cũ, giữ máu khi bị bắt | Code chưa đổi theo truyện mới. Luật mất giờ là mặc định, chưa thử |
| 31/12/2026 | Máy ảnh (ngắm, lấy nét, flash, pin), sổ tay bằng chứng, lão chỉ hiện trong ảnh, chữ Việt Anh nạp từ CSV | Chưa có mục chọn ngôn ngữ. Số tiền trong sổ chi tiêu là mặc định. Màn trập là âm tổng hợp. Chưa đo trên GTX 1660 |
| 31/12/2026 | Nhận kịch bản bản 4, chia tiến độ, cắt phạm vi demo. D1: tầng trệt nhà ông Lâm và bản cháy trong ống kính, đèn pin, dấu tay ở bậc thứ bảy | Phạm vi demo và năm 2021 trên lịch là mặc định. `08_VOICE.md` và `09_CHU_VIET_ANH.csv` chưa theo bản 4. Mặt ngoài nhà chưa dựng |
| 31/12/2026 | Lão nghe tiếng thì im chuông vòng ra sau lưng rồi vồ. Nhà: vết cháy thấm qua lớp vôi mới; trong ống kính là trại còn đỏ than, có khói | Trong nhà mới thử bằng bot, chưa đặt lão vào cảnh. Tỉ lệ 85% là mặc định |
| 31/12/2026 | D2: điện thoại với tin nhắn sếp, tin thoại của mẹ, mở đầu bản demo. `08_VOICE.md` (69 câu) và `09_CHU_VIET_ANH.csv` theo kịch bản bản 4 | Câu sếp đáp khi chọn xin lỗi và các câu cảm thán mới của Hạ An là mặc định. Chưa có giọng thu, mới có phụ đề |
| 31/12/2026 | Mở đầu làm lại: Hạ An tỉnh dậy trong phòng trọ cấp 4, đọc tin trên laptop có màn hình bấm được, lấy máy ảnh rồi đi. Lời sếp viết lại cho giống chat thật | Góc nhìn thứ nhất từ đầu. Ứng dụng chat không dùng tên hay biểu tượng Zalo vì là nhãn hiệu có thật |
| 31/12/2026 | D4, D5, mặt ngoài nhà: sân và cổng, hai tiếng chuông, lão trong ảnh flash, trốn tủ, bị bắt sắp đặt, săn thật, phòng trẻ em, tranh tự hiện, màn kết, lưu và chơi tiếp. Sửa lỗi lão bỏ mốc khi vừa đổi đích | Mới thử bằng bot, chưa có người chơi. Lời `c1_12`–`c1_21`, đường tuần tra và thời gian là mặc định. Tiếng "suỵt", sáp màu, cửa sập là âm tổng hợp |
| 01/01/2027 | Chụp ảnh dễ hơn (mũi tên, vòng tròn, máy tự lấy nét và tự phóng). Phòng trọ dựng lại bằng mô hình và texture quét, vải mô phỏng. Chụp hòm thư thì cửa tự mở, vào thì sập | Mới thử bằng bot. Lời `c1_22`–`c1_24` là mặc định. Phòng trọ khoảng 66 vạn tam giác, chưa đo trên GTX 1660 |
| 01/01/2027 | Bàn thờ bố dựng lại chi tiết: kệ chạm sen mây, bát hương vẽ rồng, ảnh thờ, lọ cúc, đèn quả nhót, mâm quả. Bấm vào giấy tờ thì phóng to đọc được, thêm báo cũ và tờ lịch. Laptop mở lại được nhiều lần, xem lại tin cũ và nghe lại tin của mẹ | Chờ người làm game duyệt. Chữ trên giấy tờ mới có tiếng Việt. Chưa đo trên GTX 1660 |
| 01/01/2027 | D6: thay âm thanh tổng hợp bằng bản thu thật CC0 (gió, lửa, cửa, chuông, xích, bước chân, hơi thở, hù, hẻm ban ngày…). Thêm tiếng chân trên sàn gỗ cho Hạ An và lão, tiếng công tắc đèn pin, chặn đỉnh cho khỏi vỡ tiếng | Mới kiểm bằng phổ và đo độ to, **chưa ai nghe duyệt**. Tiếng "suỵt" vẫn là tổng hợp, chờ thu giọng |
| 01/01/2027 | D6b số 1: phòng trẻ em bị khóa, lục nhà tìm chìa trong lúc né lão. Lão nấn ná lâu hơn lúc người chơi mới vào và ở cuối hành lang | Bot biết sẵn chỗ giấu mất khoảng 195 giây, bị bắt 2 lần; chưa có người chơi thử. Chuyện ông Lâm khóa phòng cuối và lời `c1_25`–`c1_33` là mặc định. Chữ trên giấy mới có tiếng Việt |
| 01/01/2027 | D6b số 2: trốn tìm với Bo. Giấy sáp màu trong lò, úp mặt đếm tới mười, ba chỗ trốn, gợi ý sau 40 giây hoặc 3 lần tìm hụt | Mới thử bằng bot. Tiếng gõ, chân chạy, trẻ đùa cắt từ bản thu CC0 có sẵn, **chưa ai nghe duyệt**. Bo lộ tên ngay trong demo và lời `c1_34`–`c1_42` là mặc định |
| 01/01/2027 | D6b số 3: thắp hương cho bố trước khi đi, đủ bốn bước theo kịch bản. Trốn tìm với Bo có tiếng trẻ con cười khúc khích thật (bản thu CC0) | Mới thử bằng bot, **tiếng chưa ai nghe duyệt**. Cảnh vẫn là buổi trưa, kịch bản ghi buổi chiều. Chưa làm đoạn quàng khăn của mẹ. Lời `c0_24`–`c0_27` là mặc định |
| 01/01/2027 | Thắp hương kinh dị hơn theo yêu cầu: bàn thờ rung, màn hình rung, mắt bố trong ảnh hóa đen, chảy máu, há miệng, tối đen rồi khuôn mặt lao ra; dựng khung lên thì kính soi thấy bóng mũ đỏ sau lưng | Mới thử bằng bot và ảnh chụp, **chưa ai chơi duyệt**. Đây là jumpscare đầu tiên của game. Kịch bản gốc ghi cảnh này "không hù": đã sửa `07_KICH_BAN.md` |
| 01/01/2027 | D6b số 4: sáu chuyện lạ (quả châu lăn, bước ủng trên trần, lối ủng tới tủ, bàn tay vỗ kính, cửa phòng trẻ em bị đập từ trong, cây thông tự sáng) | Mới thử bằng bot. Lời `c1_43`–`c1_46` là mặc định. Tiếng chưa ai nghe duyệt |
| 01/01/2027 | Cú hù ở bàn thờ làm lại theo góp ý "hơi chậm": bỏ đoạn tối đen báo trước, thay bằng giả vờ đã yên rồi chộp giữa câu nói; thêm hai bàn tay cháy, lôi vào miệng; tiếng gào to ngay từ đầu. Kính khung ảnh soi thật (`game/canh/kinh_soi.gd`), kẻ mũ đỏ là mô hình chỉ hiện trong kính, đứng xa rồi sát vai | Mới thử bằng bot và ảnh chụp, **chưa ai chơi duyệt**. Trong lúc thắp hương phòng bị vẽ thêm một lần cho kính: chưa đo trên GTX 1660 |
| 01/01/2027 | Hạ An trong kính khung ảnh là người thật (trước là hình khối): tóc đen dài, áo len xám, mắt thiếu ngủ **(mặc định)**; lão hiện sau vai thì cô liếc ra sau. Dựng ở `blender/chup_an.py` | Chờ người làm game duyệt mặt Hạ An: đây là lần đầu thấy mặt nhân vật chính |
| 01/01/2027 | Thắp hương bằng hai bàn tay thật của An: tay trái cầm ba nén, tay phải bật lửa, vẩy tắt ngọn, vái ba cái, cắm vào bát (`tay_thap_huong.gd`, `blender/dung_tay_an.py`). An ngó ra cửa sổ, góc bếp; bóng trong kính quay đầu theo bằng 21 ảnh chụp sẵn | Người làm game thấy cảnh châm hương cũ giả và muốn An có động tác quay đầu |
| 01/01/2027 | Nói "Chắc tại con thức khuya quá thôi" xong An dụi mắt: hai nắm tay che mắt, hé ra thấy ảnh bố vẫn yên, dụi thêm, mở mắt là bị chộp ngay (`_dui_mat` trong `phong_tro.gd`) | Người làm game muốn nhân vật không tin vào thứ mình thấy, vừa dụi xong thì ma hiện luôn |
| 01/01/2027 | An có nét mặt trong kính: lo, hoảng sợ, buồn, mấp máy miệng khi nói, chớp mắt (`BIEU_CAM` trong `blender/chup_an.py`, `net()`, `noi()`, `chop_mat()` trong `kinh_soi.gd`). Phải chụp hết ảnh trong một lượt chạy. Câu "Bố đừng làm con sợ" giờ nói lúc còn nhìn mình trong kính | Người làm game muốn An có biểu cảm khuôn mặt |
| 01/01/2027 | Title Screen, poster, icon đồng bộ: nhà ông Lâm trong đêm, một ô cửa sáng, cây thông và dây đèn xanh đỏ, mặt nạ lão trên trời, bóng bốn đứa trẻ trên tuyết mà không có ai đứng. Chữ "ĐÊM 24" cào bằng vật nhọn, mũ chữ Ê là mái nhà. Bấm Bắt đầu thì ra màn đen ghi chuyện là hư cấu | Người làm game chọn kiểu chữ 2, muốn có màu Giáng sinh, và bỏ dòng cảnh báo khỏi màn hình đầu. Ngoại lệ: màu đỏ được dùng cho số 24 và đồ Giáng sinh ở Title Screen, poster. Câu trên poster "Đêm nay, ông già Noel không tới để tặng quà" đã chốt. Chưa đo trên GTX 1660 |
| 01/01/2027 | Bản tiếng Anh đầy đủ cho demo: menu tạm dừng, lời nhắc, 10 tờ giấy, logo và poster "Night of the 24th"; tự chọn ngôn ngữ theo máy, có nút đổi ngay ở Title Screen | Người làm game định bán trên Steam cho người chơi quốc tế; đã chốt tên tiếng Anh "Night of the 24th". Bản dịch chưa có người bản ngữ đọc lại. Giọng vẫn là tiếng Việt, có phụ đề |
| 01/01/2027 | Viết `11_KICH_BAN_DEMO.md`. Bỏ tiếng chuông thứ ba lúc lão bắt đầu đi tìm, chỉ còn lục lạc. Giấy của Bo thêm câu "Lò tắt rồi, em hết sợ" | Người làm game đọc kịch bản và duyệt hai chỗ sửa này |
| 01/01/2027 | Cửa trước sập lại mỗi lần vào nhà, kể cả sau khi bị bắt. Thêm bảy kiểu hù trong nhà (`hu_vat.gd`) | Người làm game thấy từ lần bị bắt thứ hai chạy ngược ra sân được, và muốn nhà có nhiều chi tiết kinh dị hơn. Mới thử bằng bot; lời `c1_47`–`c1_50` là mặc định, tiếng mới chưa ai nghe duyệt |
| 01/01/2027 | D6c số 1–3: nhà hai tầng thêm bếp, phòng tắm, hành lang trên, phòng làm việc, phòng ngủ, cửa phòng kho đóng đinh. Lão tuần tra cả hai tầng. Tiếng trẻ khóc làm lý do ở lại; chuỗi tìm chìa phải lên xuống ba lượt; vết ủng chỉ hiện khi chụp flash; bếp lò là chỗ sai; cổng bị xích; mỗi lần bị bắt An rút điện thoại thấy tin sếp. Chuông luôn đúng một cặp | Mới thử bằng bot (né lão lục nhà 245 giây, bị bắt 2 lần). Người làm game duyệt kịch bản, **chưa chơi duyệt**. Tiếng khóc tổng hợp, chờ giọng thu. Nhà thêm khoảng 35 vạn tam giác, chưa đo trên GTX 1660 |
| 01/01/2027 | D6c số 4–6: máy ảnh Chụp thường và Phơi đêm, 12 ảnh phụ, ba tấm Chồng ảnh, lão lên lầu lúc đang chụp. Đồ đạc trong nhà cũ nát như nhà bỏ hoang; gương phòng tắm soi được và hù, ghế trùm vải xoay theo người | Mới thử bằng bot (17 bài đạt, đi trọn demo). GPU 7–8 ms ở 1080p trên RTX 3060 Laptop, chưa đo GTX 1660. Chưa người chơi nào duyệt độ sợ |
| 01/01/2027 | Rà mốc thời gian và viết lại lời thoại, giấy tờ, ghi chú bằng chứng cho tự nhiên (cả Việt lẫn Anh). Thêm màn chữ 20:00 lên đường; demo kẹt ở 23:59 từ lần bị bắt thứ tư; chuông ở cảnh thắp hương thành hai tiếng; số tiền trong sổ tay khớp với phiếu viện phí và giấy tiền phòng. Kịch bản: 0:00 đứng im khi chưa bị bắt, ra khỏi hầm là 5:00, Hải tới từ 22/12 | Mới thử bằng bot. Người làm game đọc duyệt lời mới; bản tiếng Anh chưa có người bản ngữ đọc |
| 02/01/2027 | Sửa theo 7 góp ý sau khi xem bot chơi: bị bắt thì tỉnh trong sảnh, cửa kẹt và cửa sổ có song nên không ra được; nói rõ vì sao lên lầu; ăn gian khi đếm bị hù ba mức; pin chỉ nhặt được (chữ H); 11 ảnh có ma chỉ hiện trong ảnh; chuột ba mức; thêm người cháy bò theo lên thang, lão tới gần theo đèn chớp, mặt cháy dập vào kính | Mới thử bằng bot, **chưa ai chơi duyệt**, chưa biết có quá nhiều cú hù không. Chưa đo lại trên GTX 1660. Lời `c1_67`–`c1_76` và lý do Tí khóa cửa là mặc định |
| 02/01/2027 | Chốt người cháy đen là ông Khang đêm 2006 (demo không nói ra): thêm chuông bên hông, vách bếp còn một mặt, cửa sổ đổi thành bóng trong kính sau lưng An. Easter egg ở cầu thang: người cháy hướng lên trên | Mới thử bằng bot và ảnh chụp. Các easter egg khác ở dòng dưới |
| 02/01/2027 | Thêm sáu easter egg (bảng ở `11_KICH_BAN_DEMO.md` mục 7): gương, vạch đo, ảnh của sếp, đếm tới 24, tiếng nói trong tủ, bóng thứ năm. Trốn tìm: đủ mười thì người chơi tự bấm mở mắt | Mới thử bằng bot. Lời `c1_79`–`c1_82` là mặc định, chưa có giọng thu |
| 02/01/2027 | Nâng đồ họa trong nhà: tường nứt bong lòi gạch, gỉ sắt từ ảnh chụp thật, máu có độ dày và bóng ướt, tơ nhện rối bám góc nhà, song sắt tròn gỉ, vữa vụn dưới chân tường | Mới đo trên RTX 3060 Laptop: nặng nhất 9,7 ms GPU ở 1080p. Chưa đo GTX 1660. Nguồn gốc máu đã chốt: máu lợn do người của trại dựng cảnh, lộ dần ở chặng 9, 12, 15 |
| 02/01/2027 | Tùy chọn âm thanh chỉ còn hai thanh theo yêu cầu: âm lượng tổng và âm thanh nền (kênh `Nen`: gió, tiếng ù, tiếng hẻm). Bỏ thanh tiếng hù | Nhịp tim không tính là tiếng nền vì nó báo lão ở gần. Tiếng nền mới thêm phải đặt `bus = AmThanh.KENH_NEN` |
| 02/01/2027 | Bàn thờ còn hai lần châm, từ lúc rung tới lúc bị chộp khoảng 4 giây. Gương phòng tắm soi thấy An 3D trước rồi lão mới hiện. An tự quay mặt khi lão đập cửa, khi cửa trước sập, khi nghe chuông cuối. Thêm đoạn kết 20 giây. Máy quay gương chỉ vẽ phần vừa khít mặt kính: lúc soi gương 10,2 ms GPU ở 1080p trên RTX 3060 Laptop (trước đó 14,2), giờ là chỗ nặng nhất | Người làm game thấy bàn thờ chậm nên dễ đoán, gương chưa thật vì chưa kịp thấy mình, và duyệt cả bốn giải pháp |
| 02/01/2027 | Kính bàn thờ và gương phòng tắm: lão chỉ hiện **một lần**, nháy khoảng 0,3 giây rồi An quay phắt lại ngay. Bàn thờ: lão đứng im sát vai. Phòng tắm: lão cúi sát cổ An | Người làm game xem bot chơi, thấy hiện hai lần thì hết sợ |
| 02/01/2027 | Đưa lại câu "Chắc tại con thức khuya quá thôi", dừng 1,8 giây cho đọc kịp rồi An mới dụi mắt (`GIAY_TRAN_AN` trong `phong_tro.gd`) | Người làm game thấy đoạn dụi mắt hơi nhanh, muốn khoảng 1,5–2 giây |
| 02/01/2027 | Bàn thờ: bỏ đoạn rung to dần, thay bằng ảnh bố giật qua lại với mặt mắt đen khoảng 1 giây, không rung màn hình (`GIAT` trong `phong_tro.gd`; bật giảm nhấp nháy thì chỉ đổi hai lần). Lửa tắt thì ba nén hương vẫn nguyên, sau cú chộp mới cháy rụi còn một nén. Dụi mắt một lượt | Người làm game thấy rung lâu nên dễ đoán, hương tự dưng biến mất là vô lý. Chỉ tấm ảnh nhấp nháy, đèn cả phòng giữ nguyên, để bớt chớp toàn màn hình |
