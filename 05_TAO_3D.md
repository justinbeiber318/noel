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
- **Bản thu thật** (hầu hết tiếng trong game): `cong_cu/cat_am_thanh.py` cắt, lọc, ghép từ các đoạn CC0 ở `cong_cu/nguon/thu/`. Chạy bằng Python có numpy (Blender mang sẵn một bản). Muốn to nhỏ hơn thì sửa số dB ở cuối dòng `ghi(...)`, chạy lại rồi `--import`.
- **Vẫn tổng hợp:** chuông điện thoại, tin đến, rung máy, báo hết pin (vốn là tiếng điện tử) và tiếng "suỵt" (chờ thu giọng trẻ con). Do `cong_cu/tao_am_thanh.mjs` tạo; lục lạc cũng cắt ở đó.
- Tiếng chân theo mặt sàn: `buoc_tuyet_*`, `buoc_da_*`, `buoc_go_*`; của lão là `buoc_lao_go_*`, `buoc_lao_tuyet_*`.
- Tìm thêm: bộ `usc-sound-effect-archive` trên Internet Archive, xem giấy phép từng mục. Kenney, OpenGameArt và BigSoundBank không cho công cụ tự động lấy file, phải tự tải.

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
| `tai_ve/poly_haven/Camera_01` | Đồ trong phòng trọ, hẻm | Poly Haven | https://polyhaven.com/a/Camera_01 | CC0 | 31/12/2026 | Lưới ở `blender/nguon/Camera_01`, có giảm bớt tam giác khi xuất |
| `tai_ve/poly_haven/alarm_clock_01` | Đồ trong phòng trọ, hẻm | Poly Haven | https://polyhaven.com/a/alarm_clock_01 | CC0 | 31/12/2026 | Lưới ở `blender/nguon/alarm_clock_01`, có giảm bớt tam giác khi xuất |
| `tai_ve/poly_haven/all_purpose_cleaner` | Đồ trong phòng trọ, hẻm | Poly Haven | https://polyhaven.com/a/all_purpose_cleaner | CC0 | 31/12/2026 | Lưới ở `blender/nguon/all_purpose_cleaner`, có giảm bớt tam giác khi xuất |
| `tai_ve/poly_haven/binder_notebook` | Đồ trong phòng trọ, hẻm | Poly Haven | https://polyhaven.com/a/binder_notebook | CC0 | 31/12/2026 | Lưới ở `blender/nguon/binder_notebook`, có giảm bớt tam giác khi xuất |
| `tai_ve/poly_haven/bleach_bottle` | Đồ trong phòng trọ, hẻm | Poly Haven | https://polyhaven.com/a/bleach_bottle | CC0 | 31/12/2026 | Lưới ở `blender/nguon/bleach_bottle`, có giảm bớt tam giác khi xuất |
| `tai_ve/poly_haven/brass_pan_01` | Đồ trong phòng trọ, hẻm | Poly Haven | https://polyhaven.com/a/brass_pan_01 | CC0 | 31/12/2026 | Lưới ở `blender/nguon/brass_pan_01`, có giảm bớt tam giác khi xuất |
| `tai_ve/poly_haven/cardboard_box_01` | Đồ trong phòng trọ, hẻm | Poly Haven | https://polyhaven.com/a/cardboard_box_01 | CC0 | 31/12/2026 | Lưới ở `blender/nguon/cardboard_box_01`, có giảm bớt tam giác khi xuất |
| `tai_ve/poly_haven/ceramic_vase_01` | Đồ trong phòng trọ, hẻm | Poly Haven | https://polyhaven.com/a/ceramic_vase_01 | CC0 | 31/12/2026 | Lưới ở `blender/nguon/ceramic_vase_01`, có giảm bớt tam giác khi xuất |
| `tai_ve/poly_haven/desk_lamp_arm_01` | Đồ trong phòng trọ, hẻm | Poly Haven | https://polyhaven.com/a/desk_lamp_arm_01 | CC0 | 31/12/2026 | Lưới ở `blender/nguon/desk_lamp_arm_01`, có giảm bớt tam giác khi xuất |
| `tai_ve/poly_haven/digital_wrist_watch` | Đồ trong phòng trọ, hẻm | Poly Haven | https://polyhaven.com/a/digital_wrist_watch | CC0 | 31/12/2026 | Lưới ở `blender/nguon/digital_wrist_watch`, có giảm bớt tam giác khi xuất |
| `tai_ve/poly_haven/drawer_cabinet` | Đồ trong phòng trọ, hẻm | Poly Haven | https://polyhaven.com/a/drawer_cabinet | CC0 | 31/12/2026 | Lưới ở `blender/nguon/drawer_cabinet`, có giảm bớt tam giác khi xuất |
| `tai_ve/poly_haven/dustpan` | Đồ trong phòng trọ, hẻm | Poly Haven | https://polyhaven.com/a/dustpan | CC0 | 31/12/2026 | Lưới ở `blender/nguon/dustpan`, có giảm bớt tam giác khi xuất |
| `tai_ve/poly_haven/exterior_aircon_unit` | Đồ trong phòng trọ, hẻm | Poly Haven | https://polyhaven.com/a/exterior_aircon_unit | CC0 | 31/12/2026 | Lưới ở `blender/nguon/exterior_aircon_unit`, có giảm bớt tam giác khi xuất |
| `tai_ve/poly_haven/fish_knife` | Đồ trong phòng trọ, hẻm | Poly Haven | https://polyhaven.com/a/fish_knife | CC0 | 31/12/2026 | Lưới ở `blender/nguon/fish_knife`, có giảm bớt tam giác khi xuất |
| `tai_ve/poly_haven/lemon` | Đồ trong phòng trọ, hẻm | Poly Haven | https://polyhaven.com/a/lemon | CC0 | 31/12/2026 | Lưới ở `blender/nguon/lemon`, có giảm bớt tam giác khi xuất |
| `tai_ve/poly_haven/lightbulb_01` | Đồ trong phòng trọ, hẻm | Poly Haven | https://polyhaven.com/a/lightbulb_01 | CC0 | 31/12/2026 | Lưới ở `blender/nguon/lightbulb_01`, có giảm bớt tam giác khi xuất |
| `tai_ve/poly_haven/metal_trash_can` | Đồ trong phòng trọ, hẻm | Poly Haven | https://polyhaven.com/a/metal_trash_can | CC0 | 31/12/2026 | Lưới ở `blender/nguon/metal_trash_can`, có giảm bớt tam giác khi xuất |
| `tai_ve/poly_haven/modified_thermos` | Đồ trong phòng trọ, hẻm | Poly Haven | https://polyhaven.com/a/modified_thermos | CC0 | 31/12/2026 | Lưới ở `blender/nguon/modified_thermos`, có giảm bớt tam giác khi xuất |
| `tai_ve/poly_haven/modular_electric_cables` | Đồ trong phòng trọ, hẻm | Poly Haven | https://polyhaven.com/a/modular_electric_cables | CC0 | 31/12/2026 | Lưới ở `blender/nguon/modular_electric_cables`, có giảm bớt tam giác khi xuất |
| `tai_ve/poly_haven/mounted_fluorescent_lights` | Đồ trong phòng trọ, hẻm | Poly Haven | https://polyhaven.com/a/mounted_fluorescent_lights | CC0 | 31/12/2026 | Lưới ở `blender/nguon/mounted_fluorescent_lights`, có giảm bớt tam giác khi xuất |
| `tai_ve/poly_haven/office_notepads` | Đồ trong phòng trọ, hẻm | Poly Haven | https://polyhaven.com/a/office_notepads | CC0 | 31/12/2026 | Lưới ở `blender/nguon/office_notepads`, có giảm bớt tam giác khi xuất |
| `tai_ve/poly_haven/old_bed_frame` | Đồ trong phòng trọ, hẻm | Poly Haven | https://polyhaven.com/a/old_bed_frame | CC0 | 31/12/2026 | Lưới ở `blender/nguon/old_bed_frame`, có giảm bớt tam giác khi xuất |
| `tai_ve/poly_haven/painted_wooden_stool` | Đồ trong phòng trọ, hẻm | Poly Haven | https://polyhaven.com/a/painted_wooden_stool | CC0 | 31/12/2026 | Lưới ở `blender/nguon/painted_wooden_stool`, có giảm bớt tam giác khi xuất |
| `tai_ve/poly_haven/plastic_bottle_gallon` | Đồ trong phòng trọ, hẻm | Poly Haven | https://polyhaven.com/a/plastic_bottle_gallon | CC0 | 31/12/2026 | Lưới ở `blender/nguon/plastic_bottle_gallon`, có giảm bớt tam giác khi xuất |
| `tai_ve/poly_haven/plastic_broom` | Đồ trong phòng trọ, hẻm | Poly Haven | https://polyhaven.com/a/plastic_broom | CC0 | 31/12/2026 | Lưới ở `blender/nguon/plastic_broom`, có giảm bớt tam giác khi xuất |
| `tai_ve/poly_haven/plastic_container` | Đồ trong phòng trọ, hẻm | Poly Haven | https://polyhaven.com/a/plastic_container | CC0 | 31/12/2026 | Lưới ở `blender/nguon/plastic_container`, có giảm bớt tam giác khi xuất |
| `tai_ve/poly_haven/plastic_crate_02` | Đồ trong phòng trọ, hẻm | Poly Haven | https://polyhaven.com/a/plastic_crate_02 | CC0 | 31/12/2026 | Lưới ở `blender/nguon/plastic_crate_02`, có giảm bớt tam giác khi xuất |
| `tai_ve/poly_haven/plastic_crate_03` | Đồ trong phòng trọ, hẻm | Poly Haven | https://polyhaven.com/a/plastic_crate_03 | CC0 | 31/12/2026 | Lưới ở `blender/nguon/plastic_crate_03`, có giảm bớt tam giác khi xuất |
| `tai_ve/poly_haven/plastic_monobloc_chair_01` | Đồ trong phòng trọ, hẻm | Poly Haven | https://polyhaven.com/a/plastic_monobloc_chair_01 | CC0 | 31/12/2026 | Lưới ở `blender/nguon/plastic_monobloc_chair_01`, có giảm bớt tam giác khi xuất |
| `tai_ve/poly_haven/pot_enamel_01` | Đồ trong phòng trọ, hẻm | Poly Haven | https://polyhaven.com/a/pot_enamel_01 | CC0 | 31/12/2026 | Lưới ở `blender/nguon/pot_enamel_01`, có giảm bớt tam giác khi xuất |
| `tai_ve/poly_haven/potted_plant_02` | Đồ trong phòng trọ, hẻm | Poly Haven | https://polyhaven.com/a/potted_plant_02 | CC0 | 31/12/2026 | Lưới ở `blender/nguon/potted_plant_02`, có giảm bớt tam giác khi xuất |
| `tai_ve/poly_haven/potted_plant_04` | Đồ trong phòng trọ, hẻm | Poly Haven | https://polyhaven.com/a/potted_plant_04 | CC0 | 31/12/2026 | Lưới ở `blender/nguon/potted_plant_04`, có giảm bớt tam giác khi xuất |
| `tai_ve/poly_haven/power_box_01` | Đồ trong phòng trọ, hẻm | Poly Haven | https://polyhaven.com/a/power_box_01 | CC0 | 31/12/2026 | Lưới ở `blender/nguon/power_box_01`, có giảm bớt tam giác khi xuất |
| `tai_ve/poly_haven/propane_tank` | Đồ trong phòng trọ, hẻm | Poly Haven | https://polyhaven.com/a/propane_tank | CC0 | 31/12/2026 | Lưới ở `blender/nguon/propane_tank`, có giảm bớt tam giác khi xuất |
| `tai_ve/poly_haven/rollershutter_door` | Đồ trong phòng trọ, hẻm | Poly Haven | https://polyhaven.com/a/rollershutter_door | CC0 | 31/12/2026 | Lưới ở `blender/nguon/rollershutter_door`, có giảm bớt tam giác khi xuất |
| `tai_ve/poly_haven/rubber_boots` | Đồ trong phòng trọ, hẻm | Poly Haven | https://polyhaven.com/a/rubber_boots | CC0 | 31/12/2026 | Lưới ở `blender/nguon/rubber_boots`, có giảm bớt tam giác khi xuất |
| `tai_ve/poly_haven/stationery_supplies` | Đồ trong phòng trọ, hẻm | Poly Haven | https://polyhaven.com/a/stationery_supplies | CC0 | 31/12/2026 | Lưới ở `blender/nguon/stationery_supplies`, có giảm bớt tam giác khi xuất |
| `tai_ve/poly_haven/trashbag` | Đồ trong phòng trọ, hẻm | Poly Haven | https://polyhaven.com/a/trashbag | CC0 | 31/12/2026 | Lưới ở `blender/nguon/trashbag`, có giảm bớt tam giác khi xuất |
| `tai_ve/poly_haven/vintage_electric_kettle` | Đồ trong phòng trọ, hẻm | Poly Haven | https://polyhaven.com/a/vintage_electric_kettle | CC0 | 31/12/2026 | Lưới ở `blender/nguon/vintage_electric_kettle`, có giảm bớt tam giác khi xuất |
| `tai_ve/poly_haven/vintage_suitcase` | Đồ trong phòng trọ, hẻm | Poly Haven | https://polyhaven.com/a/vintage_suitcase | CC0 | 31/12/2026 | Lưới ở `blender/nguon/vintage_suitcase`, có giảm bớt tam giác khi xuất |
| `tai_ve/poly_haven/wall_clock` | Đồ trong phòng trọ, hẻm | Poly Haven | https://polyhaven.com/a/wall_clock | CC0 | 31/12/2026 | Lưới ở `blender/nguon/wall_clock`, có giảm bớt tam giác khi xuất |
| `tai_ve/poly_haven/wooden_cutting_board` | Đồ trong phòng trọ, hẻm | Poly Haven | https://polyhaven.com/a/wooden_cutting_board | CC0 | 31/12/2026 | Lưới ở `blender/nguon/wooden_cutting_board`, có giảm bớt tam giác khi xuất |
| `tai_ve/poly_haven/wooden_spoon` | Đồ trong phòng trọ, hẻm | Poly Haven | https://polyhaven.com/a/wooden_spoon | CC0 | 31/12/2026 | Lưới ở `blender/nguon/wooden_spoon`, có giảm bớt tam giác khi xuất |
| `tai_ve/poly_haven/wooden_table_02` | Đồ trong phòng trọ, hẻm | Poly Haven | https://polyhaven.com/a/wooden_table_02 | CC0 | 31/12/2026 | Lưới ở `blender/nguon/wooden_table_02`, có giảm bớt tam giác khi xuất |
| `tai_ve/poly_haven/yellow_onion` | Đồ trong phòng trọ, hẻm | Poly Haven | https://polyhaven.com/a/yellow_onion | CC0 | 31/12/2026 | Lưới ở `blender/nguon/yellow_onion`, có giảm bớt tam giác khi xuất |
| `tai_ve/poly_haven/street_rat` | Đồ hù trong nhà ông Lâm | Poly Haven | https://polyhaven.com/a/street_rat | CC0 | 01/01/2027 | Lưới ở `blender/nguon/street_rat`, giảm tam giác và xuất bằng `blender/dung_do_hu.py` |
| `tai_ve/poly_haven/Rockingchair_01` | Đồ hù trong nhà ông Lâm | Poly Haven | https://polyhaven.com/a/Rockingchair_01 | CC0 | 01/01/2027 | Lưới ở `blender/nguon/Rockingchair_01`, giảm tam giác và xuất bằng `blender/dung_do_hu.py` |
| `tai_ve/poly_haven/textures/blue_plaster_weathered` | Bề mặt trong phòng trọ | Poly Haven | https://polyhaven.com/a/blue_plaster_weathered | CC0 | 31/12/2026 | Không sửa file gốc |
| `tai_ve/poly_haven/textures/concrete_floor_worn_001` | Bề mặt trong phòng trọ | Poly Haven | https://polyhaven.com/a/concrete_floor_worn_001 | CC0 | 31/12/2026 | Không sửa file gốc |
| `tai_ve/poly_haven/textures/cotton_jersey` | Bề mặt trong phòng trọ | Poly Haven | https://polyhaven.com/a/cotton_jersey | CC0 | 31/12/2026 | Không sửa file gốc |
| `tai_ve/poly_haven/textures/denim_fabric` | Bề mặt trong phòng trọ | Poly Haven | https://polyhaven.com/a/denim_fabric | CC0 | 31/12/2026 | Không sửa file gốc |
| `tai_ve/poly_haven/textures/fabric_pattern_05` | Bề mặt trong phòng trọ | Poly Haven | https://polyhaven.com/a/fabric_pattern_05 | CC0 | 31/12/2026 | Không sửa file gốc |
| `tai_ve/poly_haven/textures/fabric_pattern_07` | Bề mặt trong phòng trọ | Poly Haven | https://polyhaven.com/a/fabric_pattern_07 | CC0 | 31/12/2026 | Không sửa file gốc |
| `tai_ve/poly_haven/textures/green_metal_rust` | Bề mặt trong phòng trọ | Poly Haven | https://polyhaven.com/a/green_metal_rust | CC0 | 31/12/2026 | Không sửa file gốc |
| `tai_ve/poly_haven/textures/knitted_fleece` | Bề mặt trong phòng trọ | Poly Haven | https://polyhaven.com/a/knitted_fleece | CC0 | 31/12/2026 | Không sửa file gốc |
| `tai_ve/poly_haven/textures/lacquered_cherry_wood` | Bề mặt trong phòng trọ | Poly Haven | https://polyhaven.com/a/lacquered_cherry_wood | CC0 | 31/12/2026 | Không sửa file gốc |
| `tai_ve/poly_haven/textures/long_white_tiles` | Bề mặt trong phòng trọ | Poly Haven | https://polyhaven.com/a/long_white_tiles | CC0 | 31/12/2026 | Không sửa file gốc |
| `tai_ve/poly_haven/textures/painted_plaster_wall` | Bề mặt trong phòng trọ | Poly Haven | https://polyhaven.com/a/painted_plaster_wall | CC0 | 31/12/2026 | Không sửa file gốc |
| `tai_ve/poly_haven/textures/plywood` | Bề mặt trong phòng trọ | Poly Haven | https://polyhaven.com/a/plywood | CC0 | 31/12/2026 | Không sửa file gốc |
| `tai_ve/poly_haven/textures/rough_linen` | Bề mặt trong phòng trọ | Poly Haven | https://polyhaven.com/a/rough_linen | CC0 | 31/12/2026 | Không sửa file gốc |
| `tai_ve/poly_haven/textures/terry_cloth` | Bề mặt trong phòng trọ | Poly Haven | https://polyhaven.com/a/terry_cloth | CC0 | 31/12/2026 | Không sửa file gốc |
| `tai_ve/poly_haven/textures/wood_table_worn` | Bề mặt trong phòng trọ | Poly Haven | https://polyhaven.com/a/wood_table_worn | CC0 | 31/12/2026 | Không sửa file gốc |
| `tai_ve/poly_haven/textures/worn_corrugated_iron` | Bề mặt trong phòng trọ | Poly Haven | https://polyhaven.com/a/worn_corrugated_iron | CC0 | 31/12/2026 | Không sửa file gốc |
| `tai_ve/poly_haven/textures/worn_mossy_plasterwall` | Bề mặt trong phòng trọ | Poly Haven | https://polyhaven.com/a/worn_mossy_plasterwall | CC0 | 31/12/2026 | Không sửa file gốc |
| `tai_ve/poly_haven/textures/peeling_painted_wall` | Tường nhà ông Lâm | Poly Haven | https://polyhaven.com/a/peeling_painted_wall | CC0 | 02/01/2027 | Đổi sơn về xám để nhân màu, ra `hoang/tuong_son.jpg` |
| `tai_ve/poly_haven/textures/damaged_plaster` | Chỗ vữa lở lòi gạch | Poly Haven | https://polyhaven.com/a/damaged_plaster | CC0 | 02/01/2027 | Không sửa file gốc |
| `tai_ve/poly_haven/textures/rust_coarse_01` | Gỉ trên đồ sắt | Poly Haven | https://polyhaven.com/a/rust_coarse_01 | CC0 | 02/01/2027 | Không sửa file gốc |
| `tai_ve/poly_haven/textures/rusty_metal_04` | Mặt nạ sơn tróc trên sắt | Poly Haven | https://polyhaven.com/a/rusty_metal_04 | CC0 | 02/01/2027 | Chỉ làm nguồn cho `hoang/mat_na.png`, game không dùng thẳng |
| `tai_ve/poly_haven/textures/wet_mossy_concrete_wall` | Chi tiết bẩn | Poly Haven | https://polyhaven.com/a/wet_mossy_concrete_wall | CC0 | 02/01/2027 | Chỉ làm nguồn cho `hoang/mat_na.png`, game không dùng thẳng |
| `tai_ve/poly_haven/WoodenChair_01` | Đồ đạc nhà ông Lâm | Poly Haven | https://polyhaven.com/a/WoodenChair_01 | CC0 | 01/01/2027 | Lưới ở `blender/nguon`, giảm tam giác khi dựng |
| `tai_ve/poly_haven/barrel_stove` | Đồ đạc nhà ông Lâm | Poly Haven | https://polyhaven.com/a/barrel_stove | CC0 | 01/01/2027 | Lưới ở `blender/nguon`, giảm tam giác khi dựng |
| `tai_ve/poly_haven/book_encyclopedia_set_01` | Đồ đạc nhà ông Lâm | Poly Haven | https://polyhaven.com/a/book_encyclopedia_set_01 | CC0 | 01/01/2027 | Lưới ở `blender/nguon`, giảm tam giác khi dựng |
| `tai_ve/poly_haven/brass_pot_01` | Đồ đạc nhà ông Lâm | Poly Haven | https://polyhaven.com/a/brass_pot_01 | CC0 | 01/01/2027 | Lưới ở `blender/nguon`, giảm tam giác khi dựng |
| `tai_ve/poly_haven/hanging_picture_frame_01` | Đồ đạc nhà ông Lâm | Poly Haven | https://polyhaven.com/a/hanging_picture_frame_01 | CC0 | 01/01/2027 | Lưới ở `blender/nguon`, giảm tam giác khi dựng |
| `tai_ve/poly_haven/hanging_picture_frame_02` | Đồ đạc nhà ông Lâm | Poly Haven | https://polyhaven.com/a/hanging_picture_frame_02 | CC0 | 01/01/2027 | Lưới ở `blender/nguon`, giảm tam giác khi dựng |
| `tai_ve/poly_haven/hanging_picture_frame_03` | Đồ đạc nhà ông Lâm | Poly Haven | https://polyhaven.com/a/hanging_picture_frame_03 | CC0 | 01/01/2027 | Lưới ở `blender/nguon`, giảm tam giác khi dựng |
| `tai_ve/poly_haven/jug_01` | Đồ đạc nhà ông Lâm | Poly Haven | https://polyhaven.com/a/jug_01 | CC0 | 01/01/2027 | Lưới ở `blender/nguon`, giảm tam giác khi dựng |
| `tai_ve/poly_haven/mantel_clock_01` | Đồ đạc nhà ông Lâm | Poly Haven | https://polyhaven.com/a/mantel_clock_01 | CC0 | 01/01/2027 | Lưới ở `blender/nguon`, giảm tam giác khi dựng |
| `tai_ve/poly_haven/metal_jug` | Đồ đạc nhà ông Lâm | Poly Haven | https://polyhaven.com/a/metal_jug | CC0 | 01/01/2027 | Lưới ở `blender/nguon`, giảm tam giác khi dựng |
| `tai_ve/poly_haven/metal_office_desk` | Đồ đạc nhà ông Lâm | Poly Haven | https://polyhaven.com/a/metal_office_desk | CC0 | 01/01/2027 | Lưới ở `blender/nguon`, giảm tam giác khi dựng |
| `tai_ve/poly_haven/ornate_mirror_01` | Đồ đạc nhà ông Lâm | Poly Haven | https://polyhaven.com/a/ornate_mirror_01 | CC0 | 01/01/2027 | Lưới ở `blender/nguon`, giảm tam giác khi dựng |
| `tai_ve/poly_haven/painted_wooden_cabinet` | Đồ đạc nhà ông Lâm | Poly Haven | https://polyhaven.com/a/painted_wooden_cabinet | CC0 | 01/01/2027 | Lưới ở `blender/nguon`, giảm tam giác khi dựng |
| `tai_ve/poly_haven/painted_wooden_nightstand` | Đồ đạc nhà ông Lâm | Poly Haven | https://polyhaven.com/a/painted_wooden_nightstand | CC0 | 01/01/2027 | Lưới ở `blender/nguon`, giảm tam giác khi dựng |
| `tai_ve/poly_haven/painted_wooden_shelves` | Đồ đạc nhà ông Lâm | Poly Haven | https://polyhaven.com/a/painted_wooden_shelves | CC0 | 01/01/2027 | Lưới ở `blender/nguon`, giảm tam giác khi dựng |
| `tai_ve/poly_haven/plunger` | Đồ đạc nhà ông Lâm | Poly Haven | https://polyhaven.com/a/plunger | CC0 | 01/01/2027 | Lưới ở `blender/nguon`, giảm tam giác khi dựng |
| `tai_ve/poly_haven/small_wooden_table_01` | Đồ đạc nhà ông Lâm | Poly Haven | https://polyhaven.com/a/small_wooden_table_01 | CC0 | 01/01/2027 | Lưới ở `blender/nguon`, giảm tam giác khi dựng |
| `tai_ve/poly_haven/standing_picture_frame_01` | Đồ đạc nhà ông Lâm | Poly Haven | https://polyhaven.com/a/standing_picture_frame_01 | CC0 | 01/01/2027 | Lưới ở `blender/nguon`, giảm tam giác khi dựng |
| `tai_ve/poly_haven/vintage_grandfather_clock_01` | Đồ đạc nhà ông Lâm | Poly Haven | https://polyhaven.com/a/vintage_grandfather_clock_01 | CC0 | 01/01/2027 | Lưới ở `blender/nguon`, giảm tam giác khi dựng |
| `tai_ve/poly_haven/vintage_oil_lamp` | Đồ đạc nhà ông Lâm | Poly Haven | https://polyhaven.com/a/vintage_oil_lamp | CC0 | 01/01/2027 | Lưới ở `blender/nguon`, giảm tam giác khi dựng |
| `tai_ve/poly_haven/vintage_radio_transceiver` | Đồ đạc nhà ông Lâm | Poly Haven | https://polyhaven.com/a/vintage_radio_transceiver | CC0 | 01/01/2027 | Lưới ở `blender/nguon`, giảm tam giác khi dựng |
| `tai_ve/poly_haven/wicker_basket_01` | Đồ đạc nhà ông Lâm | Poly Haven | https://polyhaven.com/a/wicker_basket_01 | CC0 | 01/01/2027 | Lưới ở `blender/nguon`, giảm tam giác khi dựng |
| `tai_ve/poly_haven/wooden_bookshelf_worn` | Đồ đạc nhà ông Lâm | Poly Haven | https://polyhaven.com/a/wooden_bookshelf_worn | CC0 | 01/01/2027 | Lưới ở `blender/nguon`, giảm tam giác khi dựng |
| `tai_ve/poly_haven/wooden_bowl_01` | Đồ đạc nhà ông Lâm | Poly Haven | https://polyhaven.com/a/wooden_bowl_01 | CC0 | 01/01/2027 | Lưới ở `blender/nguon`, giảm tam giác khi dựng |
| `tai_ve/poly_haven/wooden_bucket_02` | Đồ đạc nhà ông Lâm | Poly Haven | https://polyhaven.com/a/wooden_bucket_02 | CC0 | 01/01/2027 | Lưới ở `blender/nguon`, giảm tam giác khi dựng |
| `tai_ve/poly_haven/wooden_crate_01` | Đồ đạc nhà ông Lâm | Poly Haven | https://polyhaven.com/a/wooden_crate_01 | CC0 | 01/01/2027 | Lưới ở `blender/nguon`, giảm tam giác khi dựng |
| `tai_ve/poly_haven/worn_metal_rack` | Đồ đạc nhà ông Lâm | Poly Haven | https://polyhaven.com/a/worn_metal_rack | CC0 | 01/01/2027 | Lưới ở `blender/nguon`, giảm tam giác khi dựng |
| `blender/nguon/dau_nguoi/dau_nam.blend` | Mẫu để chụp ảnh thờ bố Hạ An | Blender Studio, Dan Ulrich (Human Base Meshes 1.4.1) | https://download.blender.org/demo/asset-bundles/human-base-meshes/ | CC0, ghi trong từng mẫu | 01/01/2027 | Chỉ giữ đầu và vai; nắn mặt, thêm tóc, áo trong `blender/chup_anh_bo.py` |
| `blender/nguon/dau_nguoi/dau_nu.blend` | Mẫu để chụp Hạ An trong kính khung ảnh | Blender Studio, Dan Ulrich (Human Base Meshes 1.4.1, "Body Female - Realistic") | https://download.blender.org/demo/asset-bundles/human-base-meshes/ | CC0, ghi trong từng mẫu | 01/01/2027 | Chỉ giữ đầu và vai; nắn mặt, thêm tóc, áo len trong `blender/chup_an.py` |
| `blender/nguon/dau_nguoi/than_nu.blend` | Thân và tay Hạ An trong gương phòng tắm | Blender Studio, Dan Ulrich (Human Base Meshes 1.4.1, "Body Female - Realistic") | https://download.blender.org/demo/asset-bundles/human-base-meshes/ | CC0, ghi trong từng mẫu | 02/01/2027 | Cắt bằng `blender/tach_than_nu.py`; `blender/dung_an_guong.py` ghép với đầu của `chup_an.py`, may áo len, xuất `an_guong.glb` |
| `blender/nguon/dau_nguoi/tay_nu.blend` | Mẫu hai bàn tay Hạ An lúc thắp hương | Blender Studio, Dan Ulrich (Human Base Meshes 1.4.1, "Body Female - Realistic") | https://download.blender.org/demo/asset-bundles/human-base-meshes/ | CC0, ghi trong từng mẫu | 01/01/2027 | Chỉ giữ tay; uốn ngón cầm hương, bật lửa, chắp tay và thêm tay áo trong `blender/dung_tay_an.py` |
| (không lưu trong dự án) | Nguồn render `the_thong.png` | Poly Haven | https://polyhaven.com/a/fir_sapling | CC0 | 31/12/2026 | Render thành ảnh thẻ có tuyết |
| `cong_cu/nguon/sleigh_bells.wav` | Lục lạc của Lão Khang | The Midnite Wolf | https://commons.wikimedia.org/wiki/File:Sleigh_bells.wav | CC0 | 31/12/2026 | Cắt, hạ giọng, thêm vang; file gốc giữ nguyên |
| `game/giao_dien/font/Lora.ttf` | Chữ menu, poster | The Lora Project Authors (Cyreal) | https://github.com/google/fonts/tree/main/ofl/lora | SIL OFL 1.1 (kèm `OFL_Lora.txt`) | 01/01/2027 | Không sửa |
| `game/giao_dien/font/PatrickHand-Regular.ttf` | Chữ viết tay trong sổ | Patrick Wagesreiter | https://github.com/google/fonts/tree/main/ofl/patrickhand | SIL OFL 1.1 (kèm `OFL_PatrickHand.txt`) | 31/12/2026 | Không sửa |
| `nguon/thu/gio` | R27-28-Big Cold Winter Wind | USC Sound Effect Archive (Internet Archive) | https://archive.org/details/Red_Library_Nature_Wind | CC0 1.0 | 01/01/2027 | Cắt đoạn, xử lý ở `cong_cu/cat_am_thanh.py` |
| `nguon/thu/gio_rit`, `nguon/thu/ngan`, `nguon/thu/u` | WIND_Cold Arctic wind_CS_USC; WINDDsgn_Eerie wind; mainly oscillating tones; magic_CS_USC; WINDDsgn_Eerie wind with mysterious machine_CS_USC | USC Sound Effect Archive (Internet Archive) | https://archive.org/details/SSE_Library_WIND | CC0 1.0 | 01/01/2027 | Cắt đoạn, xử lý ở `cong_cu/cat_am_thanh.py` |
| `nguon/thu/lua` | R09-67-Small Crackling Fire | USC Sound Effect Archive (Internet Archive) | https://archive.org/details/Red_Library_Fire | CC0 1.0 | 01/01/2027 | Cắt đoạn, xử lý ở `cong_cu/cat_am_thanh.py` |
| `nguon/thu/chuong_a`, `nguon/thu/chuong_b`, `nguon/thu/chuong_c`, `nguon/thu/chuong_loan` | R25-19-Foley Cow Bell | USC Sound Effect Archive (Internet Archive) | https://archive.org/details/Red_Library_Bells_Horns_Whistles | CC0 1.0 | 01/01/2027 | Cắt đoạn, xử lý ở `cong_cu/cat_am_thanh.py` |
| `nguon/thu/tuyet_a`, `nguon/thu/tuyet_b`, `nguon/thu/tuyet_c`, `nguon/thu/tuyet_d`, `nguon/thu/tuyet_e`, `nguon/thu/da_a`, `nguon/thu/da_b`, `nguon/thu/da_c`, `nguon/thu/da_d`, `nguon/thu/da_e` | R10-35-Footsteps in Deep Snow; R10-50-Footsteps On Hard Stone | USC Sound Effect Archive (Internet Archive) | https://archive.org/details/Red_Library_Footsteps_2 | CC0 1.0 | 01/01/2027 | Cắt đoạn, xử lý ở `cong_cu/cat_am_thanh.py` |
| `nguon/thu/ung_a`, `nguon/thu/ung_b`, `nguon/thu/ung_c`, `nguon/thu/ung_d`, `nguon/thu/van_a`, `nguon/thu/van_b`, `nguon/thu/van_c`, `nguon/thu/van_d`, `nguon/thu/van_e` | R10-09-Heavy Boots on Wooden Floor | USC Sound Effect Archive (Internet Archive) | https://archive.org/details/Red_Library_Footsteps_1 | CC0 1.0 | 01/01/2027 | Cắt đoạn, xử lý ở `cong_cu/cat_am_thanh.py` |
| `nguon/thu/keo_dat`, `nguon/thu/diem`, `nguon/thu/but` | R10-52-Large Object Dragged on Ground; R16-13-Match Being Struck and Lit; R09-64-Pen or Tape Scratches | USC Sound Effect Archive (Internet Archive) | https://archive.org/details/Red_Library_Foley_Props_1 | CC0 1.0 | 01/01/2027 | Cắt đoạn, xử lý ở `cong_cu/cat_am_thanh.py` |
| `nguon/thu/keo_nguoi`, `nguon/thu/giay`, `nguon/thu/vai_d` | R18-34-Drag Body Across Floor; R17-54-Turning Magazine Pages; R18-14-Heavy Clothing Movement in Room | USC Sound Effect Archive (Internet Archive) | https://archive.org/details/Red_Library_Foley_Props_2 | CC0 1.0 | 01/01/2027 | Cắt đoạn, xử lý ở `cong_cu/cat_am_thanh.py` |
| `nguon/thu/ket_a`, `nguon/thu/ket_b`, `nguon/thu/vai_a`, `nguon/thu/vai_b`, `nguon/thu/vai_c` | R22-45-Big Wood Creaks; R26-10-Shaking Heavy Cloth | USC Sound Effect Archive (Internet Archive) | https://archive.org/details/Red_Library_Foley_Props_3 | CC0 1.0 | 01/01/2027 | Cắt đoạn, xử lý ở `cong_cu/cat_am_thanh.py` |
| `nguon/thu/cua_ket`, `nguon/thu/tu` | DOORWood_Large wooden door opens slowly with extreme_CHS_USC | USC Sound Effect Archive (Internet Archive) | https://archive.org/details/SSE_Library_DOORS | CC0 1.0 | 01/01/2027 | Cắt đoạn, xử lý ở `cong_cu/cat_am_thanh.py` |
| `nguon/thu/sap_a`, `nguon/thu/sap_b`, `nguon/thu/khoa_xich`, `nguon/thu/leng_keng` | R17-10-Door Slam and Rustle; R09-45-Chain Lock on Door | USC Sound Effect Archive (Internet Archive) | https://archive.org/details/Red_Library_Doors | CC0 1.0 | 01/01/2027 | Cắt đoạn, xử lý ở `cong_cu/cat_am_thanh.py` |
| `nguon/thu/tim` | HMNHart_Human heartbeat_CS_USC | USC Sound Effect Archive (Internet Archive) | https://archive.org/details/SSE_Library_HUMAN | CC0 1.0 | 01/01/2027 | Cắt đoạn, xử lý ở `cong_cu/cat_am_thanh.py` |
| `nguon/thu/keo_xich` | R16-33-Chains Dragging | USC Sound Effect Archive (Internet Archive) | https://archive.org/details/Red_Library_Metal | CC0 1.0 | 01/01/2027 | Cắt đoạn, xử lý ở `cong_cu/cat_am_thanh.py` |
| `nguon/thu/vun` | FEETMisc_Mountain climbing; much dirt debris & clothing_CS_USC | USC Sound Effect Archive (Internet Archive) | https://archive.org/details/SSE_Library_FOOTSTEPS | CC0 1.0 | 01/01/2027 | Cắt đoạn, xử lý ở `cong_cu/cat_am_thanh.py` |
| `nguon/thu/sap_nha`, `nguon/thu/gay_a`, `nguon/thu/gay_b` | R16-01-Structure Falling; R27-15-String Twang - Wood Crash | USC Sound Effect Archive (Internet Archive) | https://archive.org/details/Red_Library_Crashes | CC0 1.0 | 01/01/2027 | Cắt đoạn, xử lý ở `cong_cu/cat_am_thanh.py` |
| `nguon/thu/rit` | R28-48-Scream Sweeteners | USC Sound Effect Archive (Internet Archive) | https://archive.org/details/Red_Library_Voices_Men_2 | CC0 1.0 | 01/01/2027 | Cắt đoạn, xử lý ở `cong_cu/cat_am_thanh.py` |
| `nguon/thu/rong`, `nguon/thu/gam`, `nguon/thu/gu` | CREADrgn_Two dragons scream_CS_USC; CREAHmn-WEREWOLF_Werewolf growls; grunts_CS_USC; CREAMnstr_Deep throated growls of a big cat slowed_CS_USC | USC Sound Effect Archive (Internet Archive) | https://archive.org/details/SSE_Library_CREATURES | CC0 1.0 | 01/01/2027 | Cắt đoạn, xử lý ở `cong_cu/cat_am_thanh.py` |
| `nguon/thu/nga` | R15-19-Muffled Body Fall | USC Sound Effect Archive (Internet Archive) | https://archive.org/details/Red_Library_Fights | CC0 1.0 | 01/01/2027 | Cắt đoạn, xử lý ở `cong_cu/cat_am_thanh.py` |
| `nguon/thu/ren` | METLMvmt-GIRDERS_Steel girders wrench and tear; creaking metal_CS_USC | USC Sound Effect Archive (Internet Archive) | https://archive.org/details/SSE_Library_METAL | CC0 1.0 | 01/01/2027 | Cắt đoạn, xử lý ở `cong_cu/cat_am_thanh.py` |
| `nguon/thu/tho` | R15-30-Man Breathing Heavily | USC Sound Effect Archive (Internet Archive) | https://archive.org/details/Red_Library_Voices_Men_1 | CC0 1.0 | 01/01/2027 | Cắt đoạn, xử lý ở `cong_cu/cat_am_thanh.py` |
| `nguon/thu/xe_xa` | AMBTraf_Distant traffic rumble_CS_USC | USC Sound Effect Archive (Internet Archive) | https://archive.org/details/SSE_Library_AMBIENCE | CC0 1.0 | 01/01/2027 | Cắt đoạn, xử lý ở `cong_cu/cat_am_thanh.py` |
| `nguon/thu/chim`, `nguon/thu/ga` | R01-24-Birds Chirping Outside; R01-73-Rooster Crowing | USC Sound Effect Archive (Internet Archive) | https://archive.org/details/Red_Library_Animals_Birds | CC0 1.0 | 01/01/2027 | Cắt đoạn, xử lý ở `cong_cu/cat_am_thanh.py` |
| `nguon/thu/tre` | R29-44-Group of Children Play | USC Sound Effect Archive (Internet Archive) | https://archive.org/details/Red_Library_Voices_Children | CC0 1.0 | 01/01/2027 | Cắt đoạn, xử lý ở `cong_cu/cat_am_thanh.py` |
| `nguon/thu/cuoi_a`, `nguon/thu/cuoi_b`, `nguon/thu/cuoi_c`, `nguon/thu/cuoi_d`, `nguon/thu/cuoi_e`, `nguon/thu/cuoi_f`, `nguon/thu/cuoi_g` | VOXChld_Young child being tickled; silly laughter_CS_USC | USC Sound Effect Archive (Internet Archive) | https://archive.org/details/SSE_Library_VOICES | CC0 1.0 | 01/01/2027 | Cắt đoạn, xử lý ở `cong_cu/cat_am_thanh.py` |
| `nguon/thu/cuoi_h` | R16-05-Children Laughing (bỏ 2 giây đầu, có người đọc tên băng) | USC Sound Effect Archive (Internet Archive) | https://archive.org/details/Red_Library_Voices_Children | CC0 1.0 | 01/01/2027 | Cắt đoạn, xử lý ở `cong_cu/cat_am_thanh.py` |
| `nguon/thu/cho` | R29-56-Large Dog Barks Outdoors | USC Sound Effect Archive (Internet Archive) | https://archive.org/details/Red_Library_Animals_Dogs | CC0 1.0 | 01/01/2027 | Cắt đoạn, xử lý ở `cong_cu/cat_am_thanh.py` |
| `nguon/thu/tac_a`, `nguon/thu/tac_b`, `nguon/thu/tac_c`, `nguon/thu/tac_d`, `nguon/thu/tac_e`, `nguon/thu/bat_a`, `nguon/thu/bat_b`, `nguon/thu/bat_c` | MECHClik_Metal clicks; several takes_CS_USC; MECHSwtch_Footsteps; turning off several light switches_CS_USC | USC Sound Effect Archive (Internet Archive) | https://archive.org/details/SSE_Library_MECHANICAL | CC0 1.0 | 01/01/2027 | Cắt đoạn, xử lý ở `cong_cu/cat_am_thanh.py` |

Bản lưu giấy phép Poly Haven: `blender/giay_phep/poly_haven_license.txt`. Danh mục được tra qua API của Poly Haven, API này yêu cầu ghi rõ nguồn là Poly Haven.

## Làm cũ đồ trong nhà ông Lâm

- Đồ mới thêm vào nhà **không cần tự làm cũ texture**: nút có `gan_vat_lieu.gd` bật `hoang` thì vật liệu tự đổi sang `game/vat_lieu/hoang.gdshader` (bạc màu, bụi, mốc, gỉ, vệt nước). Chỉ muốn cũ vài vật liệu thì ghi tên vào `hoang_ten`. Tên vật liệu có trong `GI` thì có gỉ sét.
- Tường mốc: `am_moc` trong `chay.gdshader`. Gỗ ngoài trời: `cu` trong `phu_tuyet.gdshader`.
- **Bề mặt tả thực:** `cong_cu/tao_be_mat.py` tạo lớp sơn bong, mặt nạ gỉ, máu, tơ nhện. Máu mỗi vết ba ảnh (màu, `_nor`, `_orm`); chỗ đặt ở `NEN` và `VACH` trong `hoang_phe.gd`. Giữ ảnh decal nhỏ: chúng nằm chung một tấm không nén trong bộ nhớ hình.
- Độ lan của gỉ là `gi` trong `hoang.gdshader` (1 với sắt, 0,3 với men sứ), đặt trong `gan_vat_lieu.gd`. Chỗ vữa lở là `lo_vua()` trong `chay.gdshader`; phòng trẻ em không lở để tranh còn đọc được.
- Chụp cận cảnh bề mặt: `bot_nha.gd` với các góc tên `x_*`.
- Đóng gói (D7): loại `rusty_metal_04`, `wet_mossy_concrete_wall`, `mang_nhen.png`, `vet_loang.png` khỏi bản xuất.
- Vết cào, vệt nước, gương nứt, ảnh gia đình mất mặt: vẽ bằng `cong_cu/tao_hoang_phe.py`, đặt ở `game/canh/hoang_phe.gd`.
- Ghế trùm vải: `blender/dung_trum_vai.py` (mô phỏng vải rơi).
- Người cháy (nửa thân và dáng bò): `blender/dung_ma_chay.py`, nặn từ mẫu đầu CC0 đã có ở `blender/nguon/dau_nguoi/`; da cháy là `game/vat_lieu/da_chay_den.gdshader`.
- Dựng lại nhà hay đổi vật liệu thì chụp lại ảnh Chồng ảnh, lệnh ở `06_CHECK_BUG.md`.
