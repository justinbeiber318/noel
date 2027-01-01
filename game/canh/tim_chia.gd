class_name TimChia
extends Node3D
## Lục nhà tìm chìa phòng cuối hành lang (bản demo, đoạn săn thật): nhật ký ở phòng làm việc trên lầu, túi áo ngoài sảnh, gầm giường ông Lâm
## (phải chụp flash mới thấy vết ủng và tờ giấy), rồi miệng lò sưởi, ở đó chỉ có tờ giấy của Bo: chơi trốn tìm xong (bo_tron_tim.gd) mới có chìa. Giấy nằm dưới NhaBayGio nên qua ống kính thì không thấy. Ảnh giấy: cong_cu/tao_anh_lam.py.

signal co_chia
signal tien_them
## Úp mặt đếm: kịch bản cất lão đi.
signal bat_dau_choi

const GIAY := "res://models/tu_dung/anh/giay/%s.jpg"
## cờ, ảnh, lời trước khi đọc, lời sau khi đọc, chỗ, góc xoay (độ), cỡ tờ giấy, lời nhắc.
const TO: Array[Array] = [
	[&"d_giay_1", "lam_nhat_ky", "", "c1_26_ha", Vector3(-6.72, 3.998, -10.3), Vector3(-90, 84, 0), Vector2(0.2, 0.269), "pt_doc"],
	[&"d_giay_2", "lam_tui_ao", "", "c1_27_ha", Vector3(-1.955, 1.02, -0.88), Vector3(-6, 90, 8), Vector2(0.12, 0.108), "d_luc_ao"],
	[&"d_giay_3", "lam_gam_giuong", "", "c1_29_ha", Vector3(-2.4, 3.208, -11.75), Vector3(-90, 68, 0), Vector2(0.19, 0.215), "pt_doc"],
]
## Tờ giấy trong lò: cờ, ảnh, lời trước, lời sau.
const TO_BO: Array = [&"d_giay_4", "bo_thach", "", "c1_34_ha"]
## Vết ủng đi từ cửa phòng ngủ tới sát giường: chỗ đặt, hướng (độ).
const UNG: Array[Array] = [
	[Vector3(-1.38, 3.2, -8.3), 20.0], [Vector3(-1.72, 3.2, -8.75), 24.0], [Vector3(-1.72, 3.2, -9.25), 26.0], [Vector3(-2.1, 3.2, -9.65), 26.0], [Vector3(-2.16, 3.2, -10.15), 18.0],
	[Vector3(-2.52, 3.2, -10.5), 6.0], [Vector3(-2.42, 3.2, -11.0), 0.0], [Vector3(-2.72, 3.2, -11.5), -84.0], [Vector3(-2.7, 3.2, -11.82), -90.0],
]
const GOI := Vector3(-1.75, 3.84, -12.6)
const BEP_LO := Vector3(-7.0, 0.65, -10.75)
## Xem thêm cho biết: mã lời, chỗ, cỡ vùng bấm.
const XEM: Array[Array] = [
	["c1_31_ha", Vector3(-1.95, 0.7, -0.97), Vector3(0.34, 0.24, 0.6)],
	["c1_32_ha", Vector3(-3.05, 1.1, -4.55), Vector3(0.9, 1.5, 0.9)],
	["c1_33_ha", Vector3(-5.1, 0.3, -3.4), Vector3(0.8, 0.5, 0.8)],
]

## Mãi chưa tìm ra bước kế thì ngần này giây sau hiện gợi ý.
@export var giay_goi_y: float = 55.0
@export var giay_tho_tay: float = 2.4

var _giay: Array[Node3D] = []
var _vung: Array[VatTuongTac] = []
var _them: Array[VatTuongTac] = []
var _dang_xem := false
var _ung: Array[Decal] = []
var _goi: VatTuongTac
var _bep: VatTuongTac
var _bep_xong := false

@onready var nguoi: NguoiChoi = $"../../NguoiChoi"
@onready var gd: GiaoDien = $"../../GiaoDien"
@onready var bo: BoTronTim = $"../BoTronTim"
@onready var _nao: NaoAI = $"../../Lao/NaoAI"
@onready var _lo: VatTuongTac = $"../XemDuoc/KhoiLo"


func _ready() -> void:
	for t: Array in TO:
		_dung_to(t)
	for x: Array in XEM:
		var vat := _vung_bam(x[1], x[2])
		vat.ma = x[0]
		_them.append(vat)
		vat.da_dung.connect(func(v: VatTuongTac, _n: NguoiChoi) -> void: gd.thoai(v.ma))
	_goi = _vung_bam(GOI, Vector3(1.3, 1.9, 0.75))  # trùm ra ngoài khối va chạm của giường
	_goi.da_dung.connect(func(_v: VatTuongTac, _n: NguoiChoi) -> void: gd.thoai("c1_52_ha" if _can_flash() else "c1_59_ha"))
	_bep = _vung_bam(BEP_LO, Vector3(0.9, 1.3, 0.9))
	_bep.da_dung.connect(func(_v: VatTuongTac, _n: NguoiChoi) -> void: _dung_bep())
	_them.append(_goi)
	_dung_ung()
	_lo.da_dung.connect(func(_v: VatTuongTac, _n: NguoiChoi) -> void: _dung_lo())
	bo.tim_thay_het.connect(_thay_bo)
	cap_nhat.call_deferred()  # đợi GiaoDien chọn xong ngôn ngữ


func _vung_bam(cho: Vector3, co: Vector3) -> VatTuongTac:
	var vat := VatTuongTac.new()
	var hinh := CollisionShape3D.new()
	var hop := BoxShape3D.new()
	hop.size = co
	hinh.shape = hop
	vat.add_child(hinh)
	vat.position = cho
	add_child(vat)
	return vat


func _dung_to(t: Array) -> void:
	var to := MeshInstance3D.new()
	var mat := QuadMesh.new()
	mat.size = t[6]
	to.mesh = mat
	var vl := StandardMaterial3D.new()
	vl.albedo_texture = load(GIAY % t[1])
	vl.albedo_color = Color(0.72, 0.7, 0.66)  # đèn pin rọi gần không bị cháy trắng
	vl.roughness = 0.95
	vl.cull_mode = BaseMaterial3D.CULL_DISABLED
	to.material_override = vl
	to.position = t[4]
	to.rotation_degrees = t[5]
	add_child(to)
	_giay.append(to)
	var vat := _vung_bam(t[4], Vector3(0.3, 0.16, 0.34) if t[5].x < -45.0 else Vector3(0.24, 0.7, 0.46))
	vat.da_dung.connect(func(_v: VatTuongTac, _n: NguoiChoi) -> void: _doc(t))
	_vung.append(vat)


## Dấu ủng ở phòng ngủ: tối thì không thấy, loé đèn flash mới nổi lên.
func _dung_ung() -> void:
	for i in UNG.size():
		var d := Decal.new()
		d.size = Vector3(0.18, 0.12, 0.36)
		d.texture_albedo = load("res://models/tu_dung/anh/dau_ung.png")
		d.modulate = Color(0.66, 0.68, 0.7, 0.9)
		d.position = UNG[i][0]
		d.rotation_degrees.y = UNG[i][1]
		add_child(d)
		_ung.append(d)


func _can_flash() -> bool:
	return TienTrinh.roi(&"d_giay_2") and not TienTrinh.roi(&"d_ung")


## Kịch bản gọi sau mỗi tấm ảnh. Đang ở phòng ngủ và chĩa máy về phía giường thì vết ủng hiện ra.
func chup_flash() -> void:
	var p := nguoi.global_position
	if not _can_flash() or p.y < 2.5 or p.x < -3.4 or p.x > -0.15 or p.z > -7.9:
		return
	var toi := (Vector3(-2.3, p.y, -11.5) - p) * Vector3(1, 0, 1)
	if toi.length() > 0.8 and (-nguoi.global_basis.z).dot(toi.normalized()) < 0.5:
		return
	_dat(&"d_ung")
	AmThanh.phat(self, "tim", -4.0)
	while nguoi.may.dang_giu:  # hạ máy xuống rồi mới nói, lúc đó mới thấy sàn
		await get_tree().physics_frame
	gd.thoai("c1_28_ha")


## Chỗ sai: bếp lò trong bếp cũng là lửa. Cửa gang đổ ầm, lão nghe thấy.
func _dung_bep() -> void:
	if not _tho_duoc() or _bep_xong:
		gd.thoai("c1_61_ha")
		return
	_bep_xong = true
	cap_nhat()
	AmThanh.phat_tai(self, "noi_roi", BEP_LO, 8.0, 7.0)
	nguoi.rung(0.3, 0.4)
	nguoi.bao_tieng(14.0)
	gd.thoai("c1_60_ha")


## Đặt giấy và miệng lò theo những gì đã tìm được. Tờ dưới gầm giường chỉ thấy sau khi chụp flash.
func cap_nhat() -> void:
	for i in TO.size():
		_vung[i].loi_nhac = tr(TO[i][7])
	for vat in _them:
		vat.loi_nhac = tr("pt_xem")
	var co_to_3 := TienTrinh.roi(&"d_ung")
	for d in _ung:
		d.visible = co_to_3
	_giay[2].visible = co_to_3
	_vung[2].cho_dung(co_to_3)
	var tho := _tho_duoc()
	_lo.loi_nhac = tr("d_tho_tay" if tho else ("d_up_mat" if _dem_duoc() else "pt_xem"))
	_lo.giu_giay = giay_tho_tay if tho else 0.0
	_bep.loi_nhac = tr("d_tho_tay" if tho and not _bep_xong else "pt_xem")
	_bep.giu_giay = giay_tho_tay if tho and not _bep_xong else 0.0


func _tho_duoc() -> bool:
	return TienTrinh.roi(&"d_giay_3") and not TienTrinh.roi(&"d_giay_4") and not TienTrinh.roi(&"d_chia")


func _dem_duoc() -> bool:
	return TienTrinh.roi(&"d_giay_4") and not TienTrinh.roi(&"d_chia")


## Mã gợi ý cho bước còn thiếu.
func goi_y() -> String:
	if TienTrinh.roi(&"d_giay_4"):
		return "d_goi_5"
	if TienTrinh.roi(&"d_giay_3"):
		return "d_goi_4"
	if TienTrinh.roi(&"d_ung"):
		return "d_goi_3b"
	if TienTrinh.roi(&"d_giay_2"):
		return "d_goi_3"
	return "d_goi_2" if TienTrinh.roi(&"d_giay_1") else "d_goi_1"


## Đang đọc thì cả nhà đứng yên: đọc chậm không bị phạt.
func _doc(t: Array) -> void:
	if _dang_xem or nguoi.khoa:
		return
	_dang_xem = true
	gd.nham(null)
	gd.xem_to(load(GIAY % t[1]))
	get_tree().paused = true
	await gd.dong_giay
	for _i in 2:  # phím vừa bấm để cất không được tính là bấm xem lại
		await get_tree().physics_frame
	_dang_xem = false
	var moi := not TienTrinh.roi(t[0])
	_dat(t[0])
	if moi:
		if t[2] != "":
			await gd.thoai(t[2])
		gd.thoai(t[3])


func _dat(co: StringName) -> void:
	if TienTrinh.roi(co):
		return
	TienTrinh.dat(co)
	TienTrinh.luu(Transform3D(Basis.IDENTITY, NhaOngLam.CHO_BAT_DAU))
	cap_nhat()
	tien_them.emit()


func _dung_lo() -> void:
	if _tho_duoc():
		AmThanh.phat_tai(self, "bo_hong", _lo.global_position, 0.0, 4.0)
		_doc(TO_BO)
	elif _dem_duoc() and not bo.dang_choi:
		# Lão đang đuổi tới nơi thì không nhắm mắt được
		if _nao.is_physics_processing() and _nao.trang_thai in [NaoAI.TrangThai.DUOI, NaoAI.TrangThai.VONG, NaoAI.TrangThai.BAT]:
			gd.thoai("c1_41_ha")
			return
		bat_dau_choi.emit()
		bo.bat_dau()
	elif not bo.dang_choi:
		gd.thoai(_lo.ma)


## Chìa nằm trong chiếc giày thứ ba ngoài sảnh.
func _thay_bo() -> void:
	AmThanh.phat(self, "kim_loai", -8.0)
	_dat(&"d_chia")
	co_chia.emit()
	await gd.thoai("c1_42_ha")
	gd.thoai("c1_30_ha")
