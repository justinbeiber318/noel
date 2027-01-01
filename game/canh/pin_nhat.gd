class_name PinNhat
extends Node3D
## Pin máy ảnh rơi trong nhà, dán chữ H: của người từng lên đây trước An. Bỏ vào túi rồi thì nhớ trong bản lưu.
## Chụp ảnh không được thưởng pin: pin chỉ có từ những viên này.

## Cờ, chỗ đặt, góc xoay (độ).
const CHO: Array[Array] = [
	[&"d_pin_1", Vector3(-4.1, 0.01, -3.1), 25.0],
	[&"d_pin_2", Vector3(-6.62, 4.0, -9.85), -40.0],
	[&"d_pin_3", Vector3(-2.95, 3.205, -12.45), 70.0],
	[&"d_pin_4", Vector3(-4.55, 0.01, -12.1), 10.0],
	[&"d_pin_5", Vector3(1.25, 0.01, -6.7), -15.0],
]

var vat: Array[VatTuongTac] = []
var _da_noi := false

@onready var nguoi: NguoiChoi = $"../../NguoiChoi"
@onready var gd: GiaoDien = $"../../GiaoDien"


func _ready() -> void:
	for c: Array in CHO:
		_dung(c)
	cap_nhat.call_deferred()


func _dung(c: Array) -> void:
	var v := VatTuongTac.new()
	v.ma = c[0]
	v.position = c[1]
	v.rotation_degrees.y = c[2]
	var hinh := CollisionShape3D.new()
	var hop := BoxShape3D.new()
	hop.size = Vector3(0.24, 0.2, 0.24)
	hinh.shape = hop
	v.add_child(hinh)
	var than := MeshInstance3D.new()
	var khoi := BoxMesh.new()
	khoi.size = Vector3(0.038, 0.016, 0.055)
	than.mesh = khoi
	var vl := StandardMaterial3D.new()
	vl.albedo_color = Color(0.05, 0.05, 0.055)
	vl.roughness = 0.4
	than.material_override = vl
	than.position.y = 0.009
	v.add_child(than)
	var nhan := MeshInstance3D.new()
	var the := QuadMesh.new()
	the.size = Vector2(0.03, 0.036)
	nhan.mesh = the
	var giay := StandardMaterial3D.new()
	giay.albedo_color = Color(0.72, 0.68, 0.56)
	nhan.material_override = giay
	nhan.rotation.x = -PI / 2.0
	nhan.position.y = 0.0175
	v.add_child(nhan)
	var chu := Label3D.new()
	chu.text = "H"
	chu.font = preload("res://giao_dien/font/PatrickHand-Regular.ttf")
	chu.font_size = 64
	chu.pixel_size = 0.0005
	chu.modulate = Color(0.08, 0.08, 0.2)
	chu.outline_size = 0
	chu.shaded = true
	chu.rotation.x = -PI / 2.0
	chu.position.y = 0.0185
	v.add_child(chu)
	add_child(v)
	v.da_dung.connect(_nhat)
	vat.append(v)


func cap_nhat() -> void:
	for v in vat:
		var con := not TienTrinh.roi(v.ma)
		v.loi_nhac = tr("d_nhat_pin")
		v.visible = con
		v.cho_dung(con)


func _nhat(v: VatTuongTac, _n: NguoiChoi) -> void:
	TienTrinh.dat(v.ma)
	TienTrinh.them_vao_luu(v.ma)
	nguoi.may.them_pin(1)
	TienTrinh.ghi_tep()
	AmThanh.phat(self, "nac_net", -8.0)
	cap_nhat()
	gd.khung.bao("bao_nhat_pin")
	if not _da_noi and not CHO.any(func(c: Array) -> bool: return c[0] != v.ma and TienTrinh.roi(c[0])):
		_da_noi = true
		gd.thoai("c1_72_ha")
