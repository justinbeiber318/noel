class_name SoTay
extends RefCounted
## Sổ bằng chứng và máy ảnh: đã chụp được gì, dòng ghi chú nào đã đổi nghĩa, còn bao nhiêu pin.
## Không mất khi bị bắt. TienTrinh ghi chung vào file lưu.

const MA_HOP_LE: Array[StringName] = [&"bc01", &"bc02", &"bc03", &"bc04", &"bc05", &"bc06", &"bc07", &"bc08", &"bc09", &"bc10"]
## Bản 4: cả mười đều phải có mới mở được hầm và viết bài.
const BAT_BUOC := MA_HOP_LE
## Ảnh phụ trong nhà ông Lâm (canh/anh_phu.gd). Không tính vào mười bằng chứng. a_: chụp thường, p_: phơi đêm.
const MA_PHU: Array[StringName] = [&"a_lich", &"a_giay", &"a_bat", &"a_kho", &"a_ket", &"a_giuong",
	&"p_giuong", &"p_keo", &"p_tay", &"p_ung", &"p_bong", &"p_mu"]
## Cứ ngần này ảnh phụ thì được một viên pin.
const PHU_MOI_PIN: int = 3
const PIN_DU_TOI_DA: int = 9
const ANH_TAM_TOI_DA: int = 6

## Theo thứ tự chụp được. true: ghi chú đã đổi sang nghĩa sau.
static var bang_chung: Dictionary[StringName, bool] = {}
static var anh_phu: Array[StringName] = []
static var anh: Dictionary[StringName, Texture2D] = {}
## Vài tấm chụp gần nhất, chỉ nhớ trong lần chơi này.
static var anh_tam: Array[Texture2D] = []
## Những dòng chưa mở sổ ra xem.
static var chua_xem: Array[StringName] = []
static var pin: float = 1.0
static var pin_du: int = 0


static func xoa() -> void:
	bang_chung.clear()
	anh_phu.clear()
	anh.clear()
	anh_tam.clear()
	chua_xem.clear()
	pin = 1.0
	pin_du = 0


static func co(ma: StringName) -> bool:
	return bang_chung.has(ma) or ma in anh_phu


## Trả về false nếu đã có rồi.
static func them(ma: StringName, tam: Image) -> bool:
	if co(ma) or not (ma in MA_HOP_LE or ma in MA_PHU):
		return false
	if ma in MA_PHU:
		anh_phu.append(ma)
		if anh_phu.size() % PHU_MOI_PIN == 0:
			pin_du = mini(PIN_DU_TOI_DA, pin_du + 1)
	else:
		bang_chung[ma] = not co_chu(ma, false)
	chua_xem.append(ma)
	if tam != null:
		anh[ma] = ImageTexture.create_from_image(tam)
		if not TienTrinh.tep.is_empty():
			tam.save_jpg(_tep_anh(ma), 0.88)
	TienTrinh.ghi_tep()
	return true


static func giu_anh_tam(tam: Image) -> void:
	if tam == null:
		return
	anh_tam.push_front(ImageTexture.create_from_image(tam))
	if anh_tam.size() > ANH_TAM_TOI_DA:
		anh_tam.resize(ANH_TAM_TOI_DA)


## Hiểu ra nghĩa thật của một bằng chứng: gạch dòng cũ, viết dòng mới.
static func doi_nghia(ma: StringName) -> bool:
	if not bang_chung.has(ma) or bang_chung[ma]:
		return false
	bang_chung[ma] = true
	if not ma in chua_xem:
		chua_xem.append(ma)
	TienTrinh.ghi_tep()
	return true


static func du_bat_buoc() -> bool:
	return BAT_BUOC.all(co)


static func khoa_chu(ma: StringName, sau: bool) -> String:
	return "%s_%s" % [ma, "sau" if sau else "dau"]


static func co_chu(ma: StringName, sau: bool) -> bool:
	var k := khoa_chu(ma, sau)
	return String(TranslationServer.translate(k)) != k


# ---------- File ----------
static func xuat() -> Dictionary:
	var ds: Array = []
	for ma in bang_chung:
		ds.append([ma, bang_chung[ma]])
	return {"bang_chung": ds, "anh_phu": anh_phu.duplicate(), "pin": pin, "pin_du": pin_du}


## Kiểm hết rồi mới nhận; hỏng thì trả về false và không đổi gì.
static func nhap(d: Variant) -> bool:
	if not d is Dictionary or not d.get("bang_chung") is Array:
		return false
	var moi: Dictionary[StringName, bool] = {}
	for dong: Variant in d["bang_chung"]:
		if not dong is Array or dong.size() != 2 or not dong[0] is String or not dong[1] is bool or not StringName(dong[0]) in MA_HOP_LE:
			return false
		moi[StringName(dong[0])] = dong[1]
	var phu: Array[StringName] = []
	if not d.get("anh_phu", []) is Array:
		return false
	for ma: Variant in d.get("anh_phu", []):
		if not (ma is String or ma is StringName) or not StringName(ma) in MA_PHU or StringName(ma) in phu:
			return false
		phu.append(StringName(ma))
	var p: Variant = d.get("pin", 1.0)
	var du: Variant = d.get("pin_du", 0)
	if not (p is float or p is int) or not (du is float or du is int) or not is_finite(p) or not is_finite(du):
		return false
	xoa()
	bang_chung = moi
	anh_phu = phu
	pin = clampf(p, 0.0, 1.0)
	pin_du = clampi(int(du), 0, PIN_DU_TOI_DA)
	for ma: StringName in bang_chung.keys() + anh_phu:
		if FileAccess.file_exists(_tep_anh(ma)):
			var tam := Image.new()
			if tam.load(_tep_anh(ma)) == OK:
				anh[ma] = ImageTexture.create_from_image(tam)
	return true


static func xoa_tep_anh() -> void:
	for ma: StringName in MA_HOP_LE + MA_PHU:
		if FileAccess.file_exists(_tep_anh(ma)):
			DirAccess.remove_absolute(_tep_anh(ma))


static func _tep_anh(ma: StringName) -> String:
	return "%s_%s.jpg" % [TienTrinh.tep.get_basename(), ma]
