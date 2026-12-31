class_name TienTrinh
extends RefCounted
## Tiến trình cốt truyện: các cờ đã đạt và điểm lưu. Mốc 1.1 chỉ giữ trong bộ nhớ, chưa ghi ra file.

static var _co: Dictionary[StringName, bool] = {}
static var _luu_co: Dictionary[StringName, bool] = {}
static var _luu_cho: Transform3D
static var so_lan_bi_bat: int = 0


static func dat(ten: StringName) -> void:
	_co[ten] = true


static func roi(ten: StringName) -> bool:
	return _co.has(ten)


static func luu(cho: Transform3D) -> void:
	_luu_co = _co.duplicate()
	_luu_cho = cho


## Quay về điểm lưu, trả về chỗ đứng.
static func tai_lai() -> Transform3D:
	_co = _luu_co.duplicate()
	return _luu_cho


static func lam_moi(cho: Transform3D) -> void:
	_co.clear()
	so_lan_bi_bat = 0
	luu(cho)
