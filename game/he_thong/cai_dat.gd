class_name CaiDat
extends RefCounted
## Tùy chọn của người chơi, nhớ giữa các lần mở game.

static var tep: String = "user://tuy_chon.cfg"
static var do_nhay_chuot: float = 0.0022
## 0..1, cho mọi tiếng trong game. 1 là to như lúc hòa âm.
static var am_luong: float = 1.0
## 0..1, cho tiếng nền: gió, tiếng ù, tiếng hẻm.
static var am_nen: float = 1.0
## Độ to của tiếng hù khi hòa âm. Không phải tùy chọn: người chơi chỉnh âm lượng tổng.
static var am_luong_hu: float = 0.8
static var giam_nhap_nhay: bool = false
## Nhân với độ rung camera.
static var muc_rung: float = 1.0
## Ngôn ngữ chữ: vi hoặc en. Lần đầu theo ngôn ngữ của máy (hoặc --language), người chơi tự chọn rồi thì nhớ lựa chọn đó.
static var ngon_ngu: String = theo_may(TranslationServer.get_locale())
static var da_chon_ngon_ngu: bool = false
## Đã chơi hết bản demo ít nhất một lần: Title Screen có thêm cái bóng thứ năm.
static var da_xong_demo: bool = false


static func doc() -> void:
	dat_ngon_ngu()
	dat_am_luong(am_luong)
	var f := ConfigFile.new()
	if tep.is_empty() or f.load(tep) != OK:
		return
	do_nhay_chuot = _so(f, "do_nhay_chuot", do_nhay_chuot, 0.0006, 0.006)
	dat_am_luong(_so(f, "am_luong", am_luong, 0.0, 1.0))
	dat_am_nen(_so(f, "am_nen", am_nen, 0.0, 1.0))
	muc_rung = _so(f, "muc_rung", muc_rung, 0.0, 1.0)
	giam_nhap_nhay = f.get_value("choi", "giam_nhap_nhay", false) == true
	da_xong_demo = f.get_value("choi", "da_xong_demo", false) == true
	var luu: Variant = f.get_value("choi", "ngon_ngu", "")
	if luu is String and luu in ["vi", "en"]:
		da_chon_ngon_ngu = true
		ngon_ngu = luu
	dat_ngon_ngu()


## Bình phương để nửa thanh kéo nghe ra chừng nửa độ to.
static func dat_am_luong(v: float) -> void:
	am_luong = v
	_dat_kenh(0, v)


static func dat_am_nen(v: float) -> void:
	am_nen = v
	_dat_kenh(AudioServer.get_bus_index(AmThanh.KENH_NEN), v)


## Kênh chưa dựng thì thôi, AmThanh.dung_kenh() sẽ đặt lại.
static func _dat_kenh(k: int, v: float) -> void:
	if k >= 0:
		AudioServer.set_bus_volume_db(k, linear_to_db(maxf(0.0001, v * v)))
		AudioServer.set_bus_mute(k, v <= 0.0)


## Máy tiếng Việt thì chữ Việt, còn lại tiếng Anh.
static func theo_may(ma: String) -> String:
	return "vi" if ma.to_lower().get_slice("_", 0).get_slice("-", 0) == "vi" else "en"


static func chon_ngon_ngu(ma: String) -> void:
	ngon_ngu = ma
	da_chon_ngon_ngu = true
	dat_ngon_ngu()
	ghi()


static func dat_ngon_ngu() -> void:
	TranslationServer.set_locale(ngon_ngu)


static func ghi() -> void:
	if tep.is_empty():
		return
	var f := ConfigFile.new()
	f.set_value("choi", "do_nhay_chuot", do_nhay_chuot)
	f.set_value("choi", "am_luong", am_luong)
	f.set_value("choi", "am_nen", am_nen)
	f.set_value("choi", "muc_rung", muc_rung)
	f.set_value("choi", "giam_nhap_nhay", giam_nhap_nhay)
	f.set_value("choi", "da_xong_demo", da_xong_demo)
	if da_chon_ngon_ngu:
		f.set_value("choi", "ngon_ngu", ngon_ngu)
	f.save(tep)


static func _so(f: ConfigFile, ten: String, mac_dinh: float, nho: float, lon: float) -> float:
	var v: Variant = f.get_value("choi", ten, mac_dinh)
	return clampf(v, nho, lon) if v is float and is_finite(v) else mac_dinh
