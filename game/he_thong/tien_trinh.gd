class_name TienTrinh
extends RefCounted
## Tiến trình cốt truyện: các cờ đã đạt và điểm lưu, ghi ra file để tắt game mở lại vẫn chơi tiếp được.

const PHIEN_BAN: int = 1
const CO_HOP_LE: Array[StringName] = [&"so", &"den", &"dau", &"chia", &"cua", &"trong_nha", &"pin", &"d_chong", &"d_bat", &"d_khoa", &"d_giay_1", &"d_giay_2", &"d_ung", &"d_giay_3", &"d_giay_4", &"d_chia", &"d_pin_1", &"d_pin_2", &"d_pin_3", &"d_pin_4", &"d_pin_5"]
const TEP_CU := "user://tien_trinh.json"
const TEP_DEMO := "user://demo.json"

## Để trống thì không ghi file. Bot đổi sang file riêng để không đụng bản lưu của người chơi.
static var tep: String = TEP_CU
static var so_lan_bi_bat: int = 0
static var _co: Dictionary[StringName, bool] = {}
static var _luu_co: Dictionary[StringName, bool] = {}
static var _luu_cho: Transform3D


## Bản demo lưu riêng, không đè bản lưu của chương cũ. Bot đã đặt file riêng thì giữ nguyên.
static func dung_ban_demo() -> void:
	if tep == TEP_CU:
		tep = TEP_DEMO


static func dat(ten: StringName) -> void:
	_co[ten] = true


static func roi(ten: StringName) -> bool:
	return _co.has(ten)


## Thứ đã nhặt thì mất luôn, kể cả khi quay về điểm lưu trước đó.
static func them_vao_luu(ten: StringName) -> void:
	_luu_co[ten] = true


static func luu(cho: Transform3D) -> void:
	_luu_co = _co.duplicate()
	_luu_cho = cho
	ghi_tep()


## Quay về điểm lưu, trả về chỗ đứng.
static func tai_lai() -> Transform3D:
	_co = _luu_co.duplicate()
	return _luu_cho


## Bắt đầu lại từ đầu. Chưa ghi đè bản lưu cũ cho tới khi qua điểm lưu đầu tiên.
static func lam_moi(cho: Transform3D) -> void:
	_co.clear()
	_luu_co.clear()
	so_lan_bi_bat = 0
	SoTay.xoa()
	_luu_cho = cho


# ---------- File ----------
static func ghi_tep() -> void:
	if tep.is_empty():
		return
	var noi_dung := {
		"phien_ban": PHIEN_BAN, "chuong": 1, "co": _luu_co.keys(), "bi_bat": so_lan_bi_bat, "so_tay": SoTay.xuat(),
		"cho": [_luu_cho.origin.x, _luu_cho.origin.y, _luu_cho.origin.z, _luu_cho.basis.get_euler().y],
	}
	# Ghi sang file tạm rồi mới đổi tên, để mất điện giữa chừng không hỏng bản lưu cũ
	var f := FileAccess.open(tep + ".tam", FileAccess.WRITE)
	if f == null:
		push_warning("Không ghi được bản lưu: %s" % error_string(FileAccess.get_open_error()))
		return
	f.store_string(JSON.stringify(noi_dung))
	f.close()
	var loi := DirAccess.rename_absolute(tep + ".tam", tep)
	if loi != OK:
		push_warning("Không đổi tên được bản lưu: %s" % error_string(loi))


## Đọc bản lưu. Trả về false nếu chưa có hoặc file hỏng, khi đó tiến trình giữ nguyên.
static func doc_tep() -> bool:
	if tep.is_empty() or not FileAccess.file_exists(tep):
		return false
	var json := JSON.new()
	if json.parse(FileAccess.get_file_as_string(tep)) != OK or not json.data is Dictionary:
		return false
	var d: Dictionary = json.data
	if d.get("phien_ban") != PHIEN_BAN or not d.get("co") is Array or not d.get("cho") is Array:
		return false
	var cho: Array = d["cho"]
	if cho.size() != 4 or cho.any(func(x: Variant) -> bool: return not (x is float or x is int) or not is_finite(x) or absf(x) > 60.0):
		return false
	var co: Dictionary[StringName, bool] = {}
	for ten: Variant in d["co"]:
		if not ten is String or not StringName(ten) in CO_HOP_LE:
			return false
		co[StringName(ten)] = true
	# Bản lưu cũ chưa có mục sổ tay thì coi như sổ trống
	if d.has("so_tay"):
		if not SoTay.nhap(d["so_tay"]):
			return false
	else:
		SoTay.xoa()
	if co.is_empty() and SoTay.bang_chung.is_empty():
		return false
	_luu_co = co
	_co = co.duplicate()
	_luu_cho = Transform3D(Basis(Vector3.UP, cho[3]), Vector3(cho[0], cho[1], cho[2]))
	var lan: Variant = d.get("bi_bat", 0)
	so_lan_bi_bat = maxi(0, int(lan)) if lan is float or lan is int else 0
	return true


static func xoa_tep() -> void:
	if not tep.is_empty() and FileAccess.file_exists(tep):
		DirAccess.remove_absolute(tep)
	if not tep.is_empty():
		SoTay.xoa_tep_anh()
