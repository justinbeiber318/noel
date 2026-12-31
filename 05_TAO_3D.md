# Tạo và tìm mô hình 3D

## Tự dựng hay tải về?
| Tự dựng bằng Blender | Tải về (CC0) |
|---|---|
| Áo, mũ, mặt nạ gỗ, bao tải, chuông của Lão Khang | Cây thông, tuyết, hàng rào |
| Kho cháy, lò sưởi chính | Bàn ghế, đồ bếp, hộp quà |
| Đạo cụ bằng chứng, bảng hiệu trại Ban Mai | Thân người, bộ xương, hoạt ảnh (cả Lão Khang) |
| Nhà chính (theo bản đồ) | Texture gỗ, tuyết, bầu trời |

Quy tắc: thứ người chơi **nhớ** thì tự dựng, thứ lấp đầy cảnh thì tải về.

---

## A. Mô hình trên mạng, không đòi bản quyền
Chỉ lấy **CC0**: dùng, sửa, bán đều được, không cần ghi nguồn. Các gói dưới là **low-poly, chọn trước khi đổi hướng đồ họa**: chỉ dùng tạm cho khối thô, không dùng cho bản đẹp (hoạt ảnh vẫn dùng được). Được tra ngày 31/12/2026; mở trang xem lại giấy phép trước khi tải.

| Gói | Dùng cho | Link |
|---|---|---|
| Kenney – Holiday Kit | Phần nhà gỗ, cây thông tuyết, hộp quà, vòng hoa | https://kenney.nl/assets/holiday-kit |
| Kenney – Nature Kit | Cây, đá, cây bụi | https://kenney.nl/assets/nature-kit |
| Quaternius – Universal Base Characters | Thân người cho 4 nhân vật và thân Lão Khang | https://quaternius.itch.io/universal-base-characters |
| Quaternius – Universal Animation Library | Đi, chạy, bò, đẩy, ngã | https://quaternius.itch.io/universal-animation-library |
| Quaternius – Universal Animation Library 2 | Thêm hoạt ảnh, có kiểu zombie | https://quaternius.itch.io/universal-animation-library-2 |
| KayKit – Character Animations | Hoạt ảnh dự phòng | https://kaylousberg.itch.io/kaykit-character-animations |

Nguồn để tìm thêm: **Poly Haven**, **ambientCG** (texture, bầu trời); **Freesound**, **OpenGameArt**, **Sketchfab** (có nhiều loại giấy phép, bắt buộc lọc CC0).

**Mixamo:** dùng được trong game thương mại nhưng **không phải CC0**. Theo rule thì không dùng; bộ Quaternius thay được.

### Trước khi tải
- [ ] Trang của mẫu ghi rõ CC0 hoặc Public Domain
- [ ] Không có nhãn NoAI
- [ ] Không phải nhân vật, logo, đồ của game hay phim khác
- [ ] Không phải low-poly, có đủ texture PBR, không quá giới hạn tam giác
- [ ] Đã chụp màn hình phần giấy phép, lưu vào `blender/giay_phep/`

### Làm cho các mẫu khác nguồn trông cùng một game
1. Đưa về đúng tỉ lệ mét, so với khối người 1,7 m.
2. Đổi màu theo bảng màu trong Tổng quan, giảm độ tươi. Gói Kenney khá vui mắt, phải làm tối và cũ đi.
3. Độ nhám cao, gần như không bóng, trừ băng và kính.
4. Thêm tuyết trên mặt hướng lên.
5. Đặt cạnh mẫu đã duyệt, chụp dưới ánh sáng trong game rồi mới dùng.

---

## B. Dựng bằng Blender
Claude viết script `bpy`, lưu `blender/dung_<ten>.py`, chạy lại phải ra cùng kết quả.

1. **Tham khảo:** mô tả hình bóng trong 1–2 câu.
2. **Khối thô:** đúng tỉ lệ, chưa chi tiết. Render ảnh, duyệt.
3. **Chi tiết:** bo cạnh, vết cháy, vết nứt. Render lại, duyệt.
4. **Gắn xương** (chỉ nhân vật):
   - Dùng bộ xương có sẵn của thân Quaternius, giữ nguyên tên xương để hoạt ảnh chạy được.
   - Chỉnh dáng Lão Khang (cao, gù, tay dài) xong mới gắn áo vào xương.
   - Thử đi, chạy, cúi: áo không xuyên thân, chân không trượt.
5. **Xuất GLB**, mở trong Godot, xem dưới ánh sáng thật.

Mỗi bước render 3 góc: trước, bên, chéo trên. **Phải nhìn ảnh** rồi mới sang bước sau. Người đã sửa tay file `.blend` thì không chạy script đè lên.

### Mô tả Lão Khang
- Cao 2,1 m, vai rộng, lưng gù, hai tay hơi dài.
- Nhìn bóng đen cũng nhận ra: mũ trùm nhọn, bao tải to một bên vai, chuông ở thắt lưng.
- Áo dài đỏ sẫm, gấu cháy đen, viền lông xám bẩn.
- Mặt nạ gỗ nụ cười hiền, nứt chéo qua một mắt. Càng hiền càng đáng sợ.
- Thân và xương lấy từ Quaternius; phần nhìn thấy (áo, mũ, mặt nạ, bao tải, chuông) tự dựng.
- Bốn vật riêng: thân (kèm áo, mũ), mặt nạ, bao tải, chuông. Mặt nạ và chuông gắn vào xương đầu, xương hông.

### Lão Khang tả thực
- Script: `blender/dung_lao_khang_ta_thuc.py`, công cụ vải ở `blender/vai_mo_phong.py`. Ra `lao_khang.glb`, dùng qua cảnh `game/nhan_vat/lao_khang.tscn`.
- Áo, mũ, bao tải là vải **mô phỏng** phủ lên người mẫu. Kết quả được nhớ ở `blender/.nho_vai/`; xoá thư mục này thì lần dựng sau chạy lại từ đầu, lâu hơn.
- Vết cháy, bẩn, tuyết nằm ở màu đỉnh và shader `vai_cu`: R = cháy, G = bẩn, A = hứng tuyết.
- Xương và trọng số ở `blender/gan_xuong.py`, tự dựng, không dùng thân Quaternius. Dáng nghỉ trùng dáng tượng.
- Cử động tính bằng code trong `game/nhan_vat/dang_lao.gd` (bảng `NHIP` theo tốc độ), không có clip hoạt ảnh. Xem thử và đo trượt chân: `kiem_tra/xem_dang.gd`.

### Khu chơi chương 1
`blender/dung_khu_choi.py` dựng trong nhà, lán củi, tủ trốn, bờ rào, đồ nhặt và **toàn bộ va chạm** (`va_cham.glb`); chạy nó là dựng lại luôn nhà và sân. Đổi vị trí tường, rào trong Blender thì sửa khối va chạm trong cùng file.

### Âm thanh
Do `cong_cu/tao_am_thanh.mjs` tạo (`node cong_cu/tao_am_thanh.mjs`). Tiếng lục lạc cắt từ bản thu CC0 ở `cong_cu/nguon/`, còn lại là tổng hợp. Muốn thay bằng bản thu thật thì tự tải: Kenney, OpenGameArt và BigSoundBank không cho công cụ tự động lấy file; tải xong thì ghi vào bảng nguồn.

### Xuất sang Godot
```python
from pathlib import Path
import bpy

GOC = Path(__file__).resolve().parents[1]  # script nằm trong blender/
dich = GOC / "game/models/tu_dung/nha_go.glb"
dich.parent.mkdir(parents=True, exist_ok=True)

# Chỉ xuất các vật trong collection "nha_go"
bpy.ops.object.select_all(action="DESELECT")
for vat in bpy.data.collections["nha_go"].all_objects:
    vat.select_set(True)

bpy.ops.export_scene.gltf(
    filepath=str(dich), use_selection=True,
    export_format="GLB", export_yup=True, export_apply=True,
    export_cameras=False, export_lights=False)
```
- Chạy: `blender --background --python blender/dung_nha_go.py`. Dán code vào Blender thì `__file__` không trỏ đúng, phải tự điền `GOC`.
- Mô hình quay mặt về **−Y** trong Blender sẽ thành **+Z** trong Godot. Dùng `look_at(dich, Vector3.UP, true)` để nó quay mặt đúng về phía đích.
- Tên vật kết thúc bằng `-col`: Godot tự tạo va chạm. `-colonly`: chỉ có va chạm, không hiện hình. Cả hai tạo va chạm theo lưới tam giác, hợp với sàn, tường. Vật dạng khối đơn giản dùng `-convcolonly` (khối lồi) cho nhẹ.
- Mô hình có xương: bỏ `export_apply=True` nếu có shape key.

---

## C. Bảng nguồn
Ghi cả mẫu CC0, để sau này chứng minh được.

| File | Dùng ở đâu | Tác giả | Link | Giấy phép | Ngày tải | Đã sửa gì |
|---|---|---|---|---|---|---|
| `tai_ve/poly_haven/textures/rough_wood` | Cột, xà, khung cửa | Poly Haven | https://polyhaven.com/a/rough_wood | CC0 | 31/12/2026 | Không sửa file gốc |
| `tai_ve/poly_haven/textures/weathered_planks` | Cánh cửa, biển hiệu | Poly Haven | https://polyhaven.com/a/weathered_planks | CC0 | 31/12/2026 | Không sửa file gốc |
| `tai_ve/poly_haven/textures/snow_02` | Tuyết | Poly Haven | https://polyhaven.com/a/snow_02 | CC0 | 31/12/2026 | Không sửa file gốc |
| `tai_ve/poly_haven/textures/pine_bark` | Củi | Poly Haven | https://polyhaven.com/a/pine_bark | CC0 | 31/12/2026 | Không sửa file gốc |
| `tai_ve/poly_haven/Lantern_01` | Đèn bão | Poly Haven | https://polyhaven.com/a/Lantern_01 | CC0 | 31/12/2026 | Không sửa file gốc |
| `tai_ve/poly_haven/wooden_axe_02` | Rìu | Poly Haven | https://polyhaven.com/a/wooden_axe_02 | CC0 | 31/12/2026 | Không sửa file gốc |
| `tai_ve/poly_haven/wooden_bucket_01` | Xô gỗ | Poly Haven | https://polyhaven.com/a/wooden_bucket_01 | CC0 | 31/12/2026 | Không sửa file gốc |
| `tai_ve/poly_haven/tree_stump_01` | Gốc cây chẻ củi | Poly Haven | https://polyhaven.com/a/tree_stump_01 | CC0 | 31/12/2026 | Không sửa file gốc |
| `tai_ve/poly_haven/textures/clay_plaster` | Tường đất nện, ngói | Poly Haven | https://polyhaven.com/a/clay_plaster | CC0 | 31/12/2026 | Không sửa file gốc |
| `tai_ve/poly_haven/textures/lichen_rock` | Đá kè, bờ rào, ống khói, núi | Poly Haven | https://polyhaven.com/a/lichen_rock | CC0 | 31/12/2026 | Không sửa file gốc |
| `tai_ve/poly_haven/textures/stone_pathway` | Sàn hiên, lối đi | Poly Haven | https://polyhaven.com/a/stone_pathway | CC0 | 31/12/2026 | Không sửa file gốc |
| `tai_ve/poly_haven/textures/brown_mud_dry` | Đất sân, ruộng | Poly Haven | https://polyhaven.com/a/brown_mud_dry | CC0 | 31/12/2026 | Không sửa file gốc |
| `tai_ve/poly_haven/wicker_basket_02` | Gùi tre | Poly Haven | https://polyhaven.com/a/wicker_basket_02 | CC0 | 31/12/2026 | Không sửa file gốc |
| `tai_ve/poly_haven/wooden_stool_02` | Ghế gỗ | Poly Haven | https://polyhaven.com/a/wooden_stool_02 | CC0 | 31/12/2026 | Không sửa file gốc |
| `tai_ve/poly_haven/textures/caban` | Áo choàng, mũ Lão Khang (đổi màu trong shader) | Poly Haven | https://polyhaven.com/a/caban | CC0 | 31/12/2026 | Không sửa file gốc |
| `tai_ve/poly_haven/textures/hessian_230` | Bao tải, dây buộc | Poly Haven | https://polyhaven.com/a/hessian_230 | CC0 | 31/12/2026 | Không sửa file gốc |
| `tai_ve/poly_haven/textures/brown_leather` | Găng, ủng, thắt lưng | Poly Haven | https://polyhaven.com/a/brown_leather | CC0 | 31/12/2026 | Không sửa file gốc |
| (không lưu trong dự án) | Nguồn render `the_thong.png` | Poly Haven | https://polyhaven.com/a/fir_sapling | CC0 | 31/12/2026 | Render thành ảnh thẻ có tuyết |
| `cong_cu/nguon/sleigh_bells.wav` | Lục lạc của Lão Khang | The Midnite Wolf | https://commons.wikimedia.org/wiki/File:Sleigh_bells.wav | CC0 | 31/12/2026 | Cắt, hạ giọng, thêm vang; file gốc giữ nguyên |
| `game/giao_dien/font/PatrickHand-Regular.ttf` | Chữ viết tay trong sổ | Patrick Wagesreiter | https://github.com/google/fonts/tree/main/ofl/patrickhand | SIL OFL 1.1 (kèm `OFL_PatrickHand.txt`) | 31/12/2026 | Không sửa |

Bản lưu giấy phép Poly Haven: `blender/giay_phep/poly_haven_license.txt`. Danh mục được tra qua API của Poly Haven, API này yêu cầu ghi rõ nguồn là Poly Haven.
