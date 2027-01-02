class_name ChongAnh
extends Node3D
## Mini game 1, Chồng ảnh: trong ống kính, tấm ảnh cũ mờ mờ đè lên cảnh thật. Hai bước, mỗi lúc một chỉ dẫn:
## đứng vào dấu chân (mũi tên), rồi đưa tâm máy vào vòng tròn. Gần đúng thì máy tự hút vào, độ phóng tự chỉnh.
## Gốc nút là chỗ chân người chụp ảnh cũ đã đứng, -Z là hướng ngang của máy. Ảnh cũ chụp bằng kiem_tra/chup_chong_anh.gd.

## Bắt đầu hoặc thôi chồng ảnh.
signal doi(dang_lam: bool)
signal khop

const TEP := "res://models/tu_dung/anh/%s.jpg"

## Tên ảnh cũ trong models/tu_dung/anh.
@export var ten_anh := "chong_cau_thang"
@export var goc_nguoc: float = -7.0
@export var goc_phong: float = 37.0
@export_group("Vùng chơi")
@export var tam: float = 2.6
@export var nua_goc_nhin: float = 75.0
@export_group("Độ lệch cho phép")
@export var sai_cho: float = 0.35
@export var sai_goc: float = 4.0
@export var giay_giu: float = 0.6
@export_group("Hút vào")
## Buông phím trong tầm này (mét) thì tự trượt vào đúng chỗ.
@export var hut_cho: float = 0.6
@export var toc_hut_cho: float = 0.7
## Ngừng rê chuột trong tầm này (độ) thì máy tự xoay nốt.
@export var hut_goc: float = 9.0
@export var toc_hut_goc: float = 14.0
@export_group("Gợi ý")
## Lâu quá hoặc bấm sai 5 lần thì cho lệch gấp đôi.
@export var giay_de: float = 30.0

## Tắt thì chưa chơi được: chưa tới lúc.
@export var mo := true

var dang_lam := false
var xong := false
var _nguoi: NguoiChoi
var _khung: KhungNgam
var _lop := TextureRect.new()
var _gio: float = 0.0
var _giu: float = 0.0
var _so_sai: int = 0
## Đã đứng đúng chỗ, đang ngắm.
var _dung_cho := false
var _u := AudioStreamPlayer.new()


func gan(nguoi: NguoiChoi, khung: KhungNgam) -> void:
	_nguoi = nguoi
	_khung = khung
	var vl := ShaderMaterial.new()
	vl.shader = preload("res://tro_choi/anh_cu.gdshader")
	_lop.material = vl
	_lop.texture = load(TEP % ten_anh)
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
	_u.bus = AmThanh.KENH_NEN
	add_child(_u)


## Độ lệch hiện tại so với chỗ chụp cũ: x sang phải, y về sau (mét); xoay, ngước (độ).
func lech() -> Dictionary[StringName, float]:
	var cho := to_local(_nguoi.global_position)
	var goc := _nguoi.mat.global_basis.get_euler()
	return {
		&"phai": cho.x, &"sau": cho.z,
		&"xoay": rad_to_deg(angle_difference(global_rotation.y, goc.y)), &"nguoc": rad_to_deg(goc.x) - goc_nguoc,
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
	_nguoi.may.goc_ngam = lerpf(_nguoi.may.goc_ngam, goc_phong, 1.0 - exp(-4.0 * delta))
	var l := lech()
	var rong := 2.0 if _so_sai >= 5 or _gio > giay_de else 1.0
	var cho := Vector2(l[&"phai"], l[&"sau"]).length() / (sai_cho * rong)
	var goc := Vector2(l[&"xoay"], l[&"nguoc"]).length() / (sai_goc * rong)
	_dung_cho = cho < (1.5 if _dung_cho else 1.0)  # bước lệch một chút chưa quay lại bước đầu
	var khop_roi := _dung_cho and goc < 1.0
	_giu = minf(giay_giu, _giu + delta) if khop_roi else maxf(0.0, _giu - delta * 2.0)
	var ro := clampf(1.0 - (goc - 1.0) / 6.0, 0.0, 1.0) if _dung_cho else 0.0
	var vl: ShaderMaterial = _lop.material
	vl.set_shader_parameter(&"ro", ro)
	vl.set_shader_parameter(&"khop", _giu / giay_giu)
	_u.volume_db = lerpf(-34.0, -10.0, ro)
	_u.pitch_scale = lerpf(0.8, 1.25, ro)
	_dat_khung()
	_chi_duong()
	if _giu >= giay_giu:
		_xong()


func _physics_process(delta: float) -> void:
	if not dang_lam:
		return
	var y := _nguoi.y_dinh
	var toi := (global_position - _nguoi.global_position) * Vector3(1, 0, 1)
	if y.huong.length() < 0.1 and toi.length() < hut_cho:
		_nguoi.move_and_collide(toi.limit_length(toc_hut_cho * delta))
	var l := lech()
	var goc := Vector2(l[&"xoay"], l[&"nguoc"])
	if _dung_cho and y.nhin.length() < 0.0005 and goc.length() < hut_goc:
		var bu := goc.limit_length(toc_hut_goc * delta)
		_nguoi.rotation.y -= deg_to_rad(bu.x)
		_nguoi.dau.rotation.x -= deg_to_rad(bu.y)


## Mỗi lúc đúng một chỉ dẫn: mũi tên, hoặc vòng tròn.
func _chi_duong() -> void:
	_khung.phan_giu = _giu / giay_giu
	if not _dung_cho:
		var di := _nguoi.to_local(global_position)
		_khung.mui_ten = Vector2(di.x, di.z)
		_khung.vong = Vector2.INF
		_khung.chi_dan("ca_di")
		return
	_khung.mui_ten = Vector2.ZERO
	_khung.vong = _cho_vong()
	_khung.chi_dan("ca_giu" if _giu > 0.0 else "ca_ngam")


## Hướng ngắm của ảnh cũ trên màn hình, kẹp trong khung khi còn ở ngoài.
func _cho_vong() -> Vector2:
	var mat := _nguoi.mat
	var huong := Basis.from_euler(Vector3(deg_to_rad(goc_nguoc), global_rotation.y, 0.0)) * Vector3.FORWARD
	var o := mat.global_basis.inverse() * huong
	var nua := _khung.size * 0.5
	var ti_le := nua.y / tan(deg_to_rad(mat.fov) * 0.5)
	var lech_man := Vector2(o.x, -o.y) * ti_le / maxf(0.05, -o.z)
	var k := MayAnh.khung(_khung.size).size * _khung.size * 0.5 - Vector2(60, 60)
	return nua + lech_man * minf(1.0, minf(k.x / maxf(1.0, absf(lech_man.x)), k.y / maxf(1.0, absf(lech_man.y))))


func _tat_chi_duong() -> void:
	_khung.mui_ten = Vector2.ZERO
	_khung.vong = Vector2.INF
	_khung.chi_dan("")


func _trong_vung() -> bool:
	if not mo or not _nguoi.may.thay_cu():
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
	_dung_cho = false
	_lop.visible = co
	_nguoi.may.khoa_chup = co
	_tat_chi_duong()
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
	if not dang_lam:
		return
	_so_sai += 1
	AmThanh.phat(self, "het_pin", -22.0)
	_lop.modulate = Color(1.0, 0.5, 0.4)
	_lop.create_tween().tween_property(_lop, "modulate", Color.WHITE, 0.4)


func _dat_khung() -> void:
	var k := MayAnh.khung(_khung.size)
	_lop.position = k.position * _khung.size
	_lop.size = k.size * _khung.size
