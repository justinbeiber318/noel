# Check bug

`godot` là đường dẫn tới file chạy Godot trên máy. Trên Windows dùng bản có đuôi `_console.exe` để đọc được chữ in ra. Đường dẫn của từng máy ghi trong `CLAUDE.local.md` (không đưa lên Git). Chạy lệnh từ thư mục `dem-24/`.

## 1. Kiểm tra nhanh (mỗi lần sửa code)
```bash
# Nạp lại tài nguyên, bắt lỗi file hỏng hoặc thiếu
godot --headless --path game --import

# Soát cú pháp một script
godot --headless --path game --check-only --script res://nhan_vat/lao_khang.gd

# Chạy game 600 khung hình rồi tự thoát, xem có lỗi khi chạy không
godot --headless --path game --quit-after 600
```
Đọc **toàn bộ chữ in ra** và tìm `ERROR`, `SCRIPT ERROR`, `WARNING`. Đừng chỉ dựa vào việc lệnh chạy xong. Chế độ `--headless` không kiểm tra được hình ảnh.

Cho bot chơi chương 1 bằng ý định, đi lại và va chạm như người thật (kịch bản: `thang`, `bi_bat`, `thu_tu`, `tuan_tra`, `trong_nha`, `phim`, `tieng_chan`, `thay_duoi`, `thoat`, `canh_bat`, `goc_bat`, `luu`, `may_anh`, `ve_cua`; `ve_cua "" theo_doi hat=<số>` để thử nhiều lượt ngẫu nhiên; chạy song song được). Dòng `HONG` là lỗi:
```bash
godot --headless --fixed-fps 60 --path game -s res://kiem_tra/bot_choi.gd -- thang
```
Bỏ `--headless` và thêm đường dẫn thư mục ở cuối thì bot chụp ảnh từng đoạn. Bot không thay được người: nó không biết sợ, cũng không biết bí.

Chụp ảnh mọi camera trong nhóm `goc_chup` (thư mục phải có sẵn):
```bash
godot --path game res://canh/goc_hien.tscn -- --chup="<đường dẫn đầy đủ tới thư mục>"
```

Xem va chạm và đường đi:
```bash
godot --path game --debug-collisions --debug-navigation
```

## 2. Cách sửa một lỗi
1. **Tái hiện:** ghi các bước tới khi lặp lại được. Chưa tái hiện được thì chưa sửa.
2. **Khoanh vùng:** tắt bớt từng phần, hoặc dùng `git bisect` nếu trước đây chạy đúng.
3. **Tìm nguyên nhân:** nói được "lỗi vì…" trước khi sửa.
4. **Sửa nhỏ nhất**, đúng nguyên nhân. Không thêm `if` để che lỗi.
5. **Thử lại** các bước tái hiện, rồi thử phần liên quan.
6. **Ghi sổ** bên dưới. Sửa 2 lần không được thì dừng, ghi điều đã biết rồi hỏi.

## 3. Lỗi hay gặp
| Hiện tượng | Kiểm tra trước |
|---|---|
| Lão đứng im | Bản đồ đường đi đã bake chưa; đích có nằm trên vùng đi được không |
| Lão đi xuyên tường | Lớp va chạm (layer, mask); đường đi bake trước khi đặt tường |
| Lão đi lùi hoặc quay lưng | Hướng mặt mô hình; tham số thứ ba của `look_at` |
| Lão kẹt ở cửa | Bán kính agent so với bề rộng cửa |
| Rơi xuyên sàn | Sàn thiếu va chạm; vật di chuyển quá nhanh |
| `null instance` | Đường dẫn node đổi; node đã bị xóa; gọi trước `_ready` |
| Mô hình quá to hoặc nhỏ | Chưa apply scale trong Blender |
| Mô hình màu xám hoặc hồng | Texture chưa kèm trong GLB |
| Không thấy sương | Renderer không phải Forward+ |
| Âm thanh to như nhau ở mọi nơi | Dùng nhầm `AudioStreamPlayer` thay vì `AudioStreamPlayer3D` |
| Giật khi lão xuất hiện | Nạp mô hình, shader, âm thanh ngay lúc đó |

## 4. Chơi thử trước mỗi mốc
**Người chơi**
- [ ] Đi sát mọi tường, góc, cầu thang: không kẹt, không lọt ra ngoài
- [ ] Trốn, nhặt, mở cửa khi đang bị đuổi
- [ ] Tạm dừng rồi chơi tiếp ở mọi lúc

**Lão Khang**
- [ ] Đi hết bản đồ trong 10 phút không kẹt
- [ ] Mất dấu thì chuyển sang tìm, rồi về tuần tra
- [ ] Đóng cửa trước mặt lão
- [ ] Không xuất hiện trong tầm nhìn của người chơi

**Ván chơi**
- [ ] Đồ cần thiết luôn xuất hiện ở chỗ tới được
- [ ] Đi được tới từng kết thúc
- [ ] Bị bắt đúng lúc vừa thoát: chỉ ra một kết quả
- [ ] Chơi lại từ đầu 3 lần liền, không còn sót trạng thái cũ
- [ ] Lưu rồi tải lại ở giữa câu đố: đồ, cửa, câu đố, jumpscare đã xảy ra đều đúng
- [ ] Bị bắt thì về đúng điểm lưu, không mất đồ cần để giải đố
- [ ] Đi thường, chạy thì lão tới; rón rén, cúi thì không (bot `tieng_chan`)
- [ ] Tắt mở lại vẫn đúng chỗ, file lưu hỏng không làm sập game (bot `luu`)
- [ ] Bị vồ ở bất kỳ góc nào, tư thế nào thì mặt nạ cũng ở giữa màn hình (bot `goc_bat`)

**Hình và tiếng**
- [ ] Chỗ tối nhất vẫn thấy lối đi trên màn hình thường
- [ ] Nghe được chuông từ hướng nào
- [ ] Đo khung hình ở chỗ nặng nhất

**Thêm từ giai đoạn 2**
- [ ] Hai người cùng nhặt một món, cùng mở một cửa: chỉ một kết quả, mọi máy giống nhau
- [ ] Một người rớt mạng, hoặc chủ phòng thoát giữa ván
- [ ] Thử với mạng chậm và mất gói, không chỉ trên cùng một máy
- [ ] Người bị bắt vẫn có thứ để xem hoặc làm

**Thêm từ giai đoạn 3**
- [ ] Lão do người điều khiển không vượt tốc độ và thời gian hồi của máy
- [ ] Không đứng canh mãi ở lối thoát hoặc kho cháy để thắng
- [ ] Người làm Noel thoát thì máy thay hoặc ván kết thúc rõ ràng

## 5. Sổ lỗi
Mức: **Chặn** / **Nặng** / **Nhẹ** (nghĩa ở `04_REVIEW_CODE.md`). Trạng thái: Mới / Đang sửa / Chờ thử lại / Xong.

| Mã | Ngày | Mức | Hiện tượng | Cách tái hiện | Nguyên nhân | Trạng thái |
|---|---|---|---|---|---|---|

**Nhà ông Lâm:** `godot --headless --fixed-fps 60 --path game -s res://kiem_tra/bot_nha.gd` kiểm đường đi, ống kính đổi cảnh và lão vòng ra sau lưng trong nhà. Thêm `-- <thư mục>` và bỏ `--headless` thì chụp ảnh các góc.

**Title Screen:** `godot --headless --fixed-fps 60 --path game -s res://kiem_tra/bot_tieu_de.gd` kiểm menu, đổi ngôn ngữ, lưu tùy chọn, màn đen hư cấu, bắt đầu và chơi tiếp vào đúng cảnh, và mọi tờ giấy đều có bản dịch vừa màn hình. Các bot chạy theo ngôn ngữ của máy; thêm `--language vi` hoặc `--language en` ngay sau `--path game` để kiểm từng thứ tiếng.

**Phòng trọ, mở đầu:** `godot --headless --fixed-fps 60 --path game -s res://kiem_tra/bot_phong.gd` chơi từ lúc mở mắt tới lúc vào nhà ông Lâm bằng phím và chuột thật. Thêm `-- <thư mục>` và bỏ `--headless` thì chụp ảnh từng đoạn; thêm `canh` thì chỉ chụp các góc phòng.

**Bản demo, từ cổng tới màn kết:** `godot --headless --fixed-fps 60 --path game -s res://kiem_tra/bot_demo.gd -- <kịch bản>`, với kịch bản `dau`, `tron`, `khong_tron`, `ngoi_li`, `san`, `menu`, `chia`, `la`, `hu`, `luc_nha`, `cung_duong`, `phu`, `kinh_di`, `gian`, `hu_ma`, `bi_mat` (ý nghĩa ghi đầu file). Chạy cùng lúc được. Bỏ `--headless` để chụp ảnh thì thêm `--audio-driver Dummy` cho khỏi phát tiếng ra loa. Thêm thư mục phía sau và bỏ `--headless` thì chụp ảnh từng đoạn. Dựng lại nhà bằng Blender thì phải chụp lại ảnh cũ của trò Chồng ảnh: `godot --path game --resolution 1920x1080 -s res://kiem_tra/chup_chong_anh.gd`, rồi `--import`.
