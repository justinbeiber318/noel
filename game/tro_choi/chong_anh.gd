class_name ChongAnh
extends Node3D
## Mini game 1, Chồng ảnh: trong ống kính, tấm ảnh cũ mờ mờ đè lên cảnh thật. Đứng đúng chỗ, xoay và phóng cho khớp.
## Gốc nút là chỗ chân người chụp ảnh cũ đã đứng, -Z là hướng ngang của máy. Ảnh cũ chụp bằng kiem_tra/chup_chong_anh.gd.

## Bắt đầu hoặc thôi chồng ảnh.
signal doi(dang_lam: bool)
signal khop

@export var anh: Texture2D = preload("res://models/tu_dung/anh/chong_cau_thang.jpg")
@export var goc_nguoc: float = -7.0
@export var goc_phong: float = 37.0
@export_group("Vùng chơi")
@export var tam: float = 2.3
@export var nua_goc_nhin: float = 75.0
@export_group("Độ lệch cho phép")
@export var sai_cho: float = 0.3
@export var sai_goc: float = 3.6
## Tỉ lệ góc phóng, 0.1 là lệch 10%.
@export var sai_phong: float = 0.1
@export var giay_giu: float = 0.7
@export_group("Gợi ý")
@export var giay_goi_y: float = 12.0
@export var giay_de: float = 40.0

var dang_lam := false
var xong := false
var _nguoi: NguoiChoi
var _khung: KhungNgam
var _lop := TextureRect.new()
var _gio: float = 0.0
var _giu: float = 0.0
var _so_sai: int = 0
var _doi_y: float = 0.0
var _goi_y := "ca_luat"
var _u := AudioStreamPlayer.new()


func gan(nguoi: NguoiChoi, khung: KhungNgam) -> void:
	_nguoi = nguoi
	_khung = khung
	var vl := ShaderMaterial.new()
	vl.shader = preload("res://tro_choi/anh_cu.gdshader")
	_lop.material = vl
	_lop.texture = anh
	_lop.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_lop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_lop.show_behind_parent = true
	_lop.visible = false
	khung.add_child(_lop)
	nguoi.may.bam_khi_khoa.connect(_bam_som)
	nguoi.may.doi_giu.connect(func(co: bool) -> void:
		if not co:
			nguoi.may.goc_ngam = 44.0
			_khung.chi_dan(""))
	_u.stream = AmThanh.lay_lap("nen_cang")
	_u.volume_db = -60.0
	add_child(_u)


## Độ lệch hiện tại so với chỗ chụp cũ: x sang phải, y về sau (mét); xoay, ngước (độ); phóng (log).
func lech() -> Dictionary[StringName, float]:
	var cho := to_local(_nguoi.global_position)
	var goc := _nguoi.mat.global_basis.get_euler()
	return {
		&"phai": cho.x, &"sau": cho.z,
		&"xoay": rad_to_deg(angle_difference(global_rotation.y, goc.y)), &"nguoc": rad_to_deg(goc.x) - goc_nguoc,
		&"phong": log(_nguoi.may.goc_ngam / goc_phong),
	}


func _process(delta: float) -> void:
	if _nguoi == null or xong:
		return
	var muon := _trong_vung()
	if muon != dang_lam:
		_dat_lam(muon)
	if not dang_lam:
		return
	_gio += delta
	var l := lech()
	var rong := 2.0 if _so_sai >= 5 or _gio > giay_de else 1.0
	var cho := Vector2(l[&"phai"], l[&"sau"]).length() / (sai_cho * rong)
	var goc := Vector2(l[&"xoay"], l[&"nguoc"]).length() / (sai_goc * rong)
	var phong := absf(l[&"phong"]) / (sai_phong * rong)
	var te := maxf(cho, maxf(goc, phong))  # dưới 1 là khớp
	_giu = minf(giay_giu, _giu + delta) if te < 1.0 else maxf(0.0, _giu - delta * 2.0)
	var ro := clampf(1.0 - (te - 1.0) / 6.0, 0.0, 1.0)
	var vl: ShaderMaterial = _lop.material
	vl.set_shader_parameter(&"ro", ro)
	vl.set_shader_parameter(&"khop", _giu / giay_giu)
	_u.volume_db = lerpf(-34.0, -10.0, ro)
	_u.pitch_scale = lerpf(0.8, 1.25, ro)
	_dat_khung()
	_doi_y -= delta
	if _giu > 0.0:
		_khung.chi_dan("ca_giu")
		_doi_y = 0.0
	elif _doi_y <= 0.0:
		_doi_y = 1.6
		_goi_y = _tim_goi_y(l, cho, goc, phong) if _so_sai >= 3 or _gio > giay_goi_y else "ca_luat"
		_khung.chi_dan(_goi_y)
	if _giu >= giay_giu:
		_xong()


func _trong_vung() -> bool:
	if not _nguoi.may.dang_giu:
		return false
	var toi := (_nguoi.global_position - global_position) * Vector3(1, 0, 1)
	var h := -_nguoi.global_basis.z
	var nhin := rad_to_deg(h.angle_to(-global_basis.z))
	var noi := 0.6 if dang_lam else 0.0  # ra khỏi mép một chút chưa tắt, đỡ chớp
	if toi.length() > tam + noi or nhin > nua_goc_nhin + noi * 25.0:
		return false
	var mat := _nguoi.mat.global_position
	var tia := PhysicsRayQueryParameters3D.create(mat, Vector3(global_position.x, mat.y, global_position.z), 1)
	return get_world_3d().direct_space_state.intersect_ray(tia).is_empty()


func _dat_lam(co: bool) -> void:
	dang_lam = co
	_giu = 0.0
	_doi_y = 0.0
	_lop.visible = co
	_nguoi.may.khoa_chup = co
	_nguoi.may.cuon_de_phong = co
	_khung.chi_dan("ca_luat" if co else "")
	if co:
		_u.play()
	else:
		_u.stop()
	doi.emit(co)


## Chơi tiếp từ bản lưu sau trò này: coi như đã khớp.
func dat_xong() -> void:
	xong = true
	_dat_lam(false)


func _xong() -> void:
	xong = true
	_dat_lam(false)
	_khung.chi_dan("ca_khop")
	khop.emit()


## Chụp khi chưa khớp: nhấp nháy lớp ảnh, tính là một lần sai.
func _bam_som() -> void:
	_so_sai += 1
	_doi_y = 0.0
	AmThanh.phat(self, "het_pin", -22.0)
	_lop.modulate = Color(1.0, 0.5, 0.4)
	_lop.create_tween().tween_property(_lop, "modulate", Color.WHITE, 0.4)


## Chỉ nói thứ đang lệch nhiều nhất. Chỗ đứng đúng trước, rồi tới xoay, rồi phóng.
func _tim_goi_y(l: Dictionary[StringName, float], cho: float, goc: float, phong: float) -> String:
	if cho > 1.0:
		# Nói theo hướng người đang nhìn, không theo hướng ảnh cũ
		var di := _nguoi.to_local(global_position)
		if absf(di.x) > absf(di.z):
			return "ca_phai" if di.x > 0.0 else "ca_trai"
		return "ca_tien" if di.z < 0.0 else "ca_lui"
	if goc > 1.0:
		if absf(l[&"xoay"]) > absf(l[&"nguoc"]):
			return "ca_xoay_phai" if l[&"xoay"] > 0.0 else "ca_xoay_trai"
		return "ca_cui" if l[&"nguoc"] > 0.0 else "ca_nguoc"
	return ("ca_phong" if l[&"phong"] > 0.0 else "ca_thu") if phong > 1.0 else "ca_giu"


func _dat_khung() -> void:
	var k := MayAnh.khung(_khung.size)
	_lop.position = k.position * _khung.size
	_lop.size = k.size * _khung.size
