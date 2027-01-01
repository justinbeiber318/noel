class_name TimChia
extends Node3D
## Lục nhà tìm chìa phòng cuối hành lang (bản demo, đoạn săn thật): nhật ký ở phòng khách, mẩu giấy trong túi áo, tờ giấy tự hiện
## trên bàn ăn, rồi miệng lò sưởi. Giấy nằm dưới NhaBayGio nên qua ống kính thì không thấy. Ảnh giấy: cong_cu/tao_anh_lam.py.

signal co_chia
signal tien_them

const GIAY := "res://models/tu_dung/anh/giay/%s.jpg"
## cờ, ảnh, lời trước khi đọc, lời sau khi đọc, chỗ, góc xoay (độ), cỡ tờ giấy, lời nhắc.
const TO: Array[Array] = [
	[&"d_giay_1", "lam_nhat_ky", "", "c1_26_ha", Vector3(-5.4, 0.458, -1.95), Vector3(-90, 14, 0), Vector2(0.2, 0.269), "pt_doc"],
	[&"d_giay_2", "lam_tui_ao", "", "c1_27_ha", Vector3(-1.955, 1.02, -0.88), Vector3(-6, 90, 8), Vector2(0.12, 0.108), "d_luc_ao"],
	[&"d_giay_3", "lam_ban_an", "c1_28_ha", "c1_29_ha", Vector3(-4.6, 0.757, -8.22), Vector3(-90, -12, 0), Vector2(0.19, 0.215), "pt_doc"],
]
## Xem thêm cho biết: mã lời, chỗ, cỡ vùng bấm.
const XEM: Array[Array] = [
	["c1_31_ha", Vector3(-1.95, 0.7, -0.97), Vector3(0.34, 0.24, 0.6)],
	["c1_32_ha", Vector3(-3.05, 1.1, -4.55), Vector3(0.9, 1.5, 0.9)],
	["c1_33_ha", Vector3(-5.1, 0.3, -3.4), Vector3(0.8, 0.5, 0.8)],
]

## Mãi chưa tìm ra bước kế thì ngần này giây sau hiện gợi ý.
@export var giay_goi_y: float = 55.0
@export var giay_tho_tay: float = 2.4
## Muội rơi khi thò tay vào lò: tiếng vang xa bao nhiêu mét.
@export var tieng_lo: float = 8.0

var _giay: Array[Node3D] = []
var _vung: Array[VatTuongTac] = []
var _them: Array[VatTuongTac] = []
var _dang_xem := false

@onready var nguoi: NguoiChoi = $"../../NguoiChoi"
@onready var gd: GiaoDien = $"../../GiaoDien"
@onready var _lo: VatTuongTac = $"../XemDuoc/KhoiLo"


func _ready() -> void:
	for t: Array in TO:
		_dung_to(t)
	for x: Array in XEM:
		var vat := _vung_bam(x[1], x[2])
		vat.ma = x[0]
		_them.append(vat)
		vat.da_dung.connect(func(v: VatTuongTac, _n: NguoiChoi) -> void: gd.thoai(v.ma))
	_lo.da_dung.connect(func(_v: VatTuongTac, _n: NguoiChoi) -> void: _dung_lo())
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


## Đặt giấy và miệng lò theo những gì đã tìm được. Tờ trên bàn ăn chỉ có sau khi đọc mẩu giấy trong túi áo.
func cap_nhat() -> void:
	for i in TO.size():
		_vung[i].loi_nhac = tr(TO[i][7])
	for vat in _them:
		vat.loi_nhac = tr("pt_xem")
	var co_to_3 := TienTrinh.roi(&"d_giay_2")
	_giay[2].visible = co_to_3
	_vung[2].cho_dung(co_to_3)
	var tho := _tho_duoc()
	_lo.loi_nhac = tr("d_tho_tay" if tho else "pt_xem")
	_lo.giu_giay = giay_tho_tay if tho else 0.0


func _tho_duoc() -> bool:
	return TienTrinh.roi(&"d_giay_3") and not TienTrinh.roi(&"d_chia")


## Mã gợi ý cho bước còn thiếu.
func goi_y() -> String:
	if TienTrinh.roi(&"d_giay_3"):
		return "d_goi_4"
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
	if not _tho_duoc():
		gd.thoai(_lo.ma)
		return
	_dat(&"d_chia")
	AmThanh.phat(self, "kim_loai", -8.0)
	AmThanh.phat_tai(self, "bo_hong", _lo.global_position, 0.0, 4.0)
	nguoi.bao_tieng(tieng_lo)
	gd.thoai("c1_30_ha")
	co_chia.emit()
