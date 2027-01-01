class_name AnhMa
extends Node3D
## Thứ chỉ có trong tấm ảnh: hiện đúng lúc màn trập mở rồi mất. Nhìn bằng mắt thì không thấy gì.
## Bọn trẻ chỉ là bóng đen không mặt; cháy sém là một người lớn. Không ảnh nào gợi ý lão là người tốt.

signal hien_trong_anh(ma: StringName)

const CO: Array[StringName] = [&"bc01", &"a_lich", &"a_giay", &"a_bat", &"a_kho", &"a_ket", &"a_giuong", &"p_giuong", &"p_keo", &"p_ung"]

var dang_hien: StringName = &""
var _hinh: Dictionary[StringName, Node3D] = {}
var _da_noi := false
## Bộ hình riêng, để không giẫm lên cú hù đang chạy.
var bong := BongMa.new()

@onready var nguoi: NguoiChoi = $"../NguoiChoi"
@onready var gd: GiaoDien = $"../GiaoDien"


func _ready() -> void:
	add_child(bong)
	nguoi.may.sap_chup.connect(_sap_chup)
	nguoi.may.da_chup.connect(_da_chup)
	# Bóng một đứa trẻ đổ lên kệ giày, như nó đang đứng sau lưng người chụp
	_bong_tuong(&"a_giay", "res://models/tu_dung/anh/bong_dung.png", Vector3(0.8, 1.9, 1.6), Vector3(-1.5, 0.5, -1.0), Basis(Vector3.UP, PI / 2.0), Color(0.004, 0.004, 0.006))
	# Cả dãy trẻ con đứng cạnh giường tầng
	var day := Node3D.new()
	for i in 4:
		var m := MeshInstance3D.new()
		var the := QuadMesh.new()
		var cao: float = [1.28, 1.02, 1.16, 0.9][i]
		the.size = Vector2(cao * 0.5, cao)
		m.mesh = the
		var vl := StandardMaterial3D.new()
		vl.albedo_texture = load("res://models/tu_dung/anh/bong_dung.png")
		vl.albedo_color = Color(0.6, 0.46, 0.33)
		vl.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		vl.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		vl.billboard_mode = BaseMaterial3D.BILLBOARD_FIXED_Y
		vl.disable_fog = true
		m.material_override = vl
		m.position = Vector3([-3.2, -3.12, -2.95, -2.6][i], 3.2 + cao * 0.46, [-9.25, -9.7, -10.15, -10.5][i])
		day.add_child(m)
	_them(&"p_giuong", day)


func _them(ma: StringName, n: Node3D) -> void:
	add_child(n)
	n.visible = false
	_hinh[ma] = n


func _bong_tuong(ma: StringName, anh: String, co: Vector3, cho: Vector3, xoay: Basis, mau: Color) -> void:
	var d := Decal.new()
	d.texture_albedo = load(anh)
	d.size = co
	d.modulate = mau
	d.upper_fade = 0.01
	d.lower_fade = 0.01
	d.transform = Transform3D(xoay, cho)
	_them(ma, d)


func _sap_chup() -> void:
	var tim := nguoi.may._tim(MayAnh.khung(nguoi.mat.get_viewport().get_visible_rect().size))
	if tim[0] == BangChung.KetQua.DUOC and tim[1] in CO:
		hien(tim[1])


func hien(ma: StringName) -> void:
	dang_hien = ma
	var b := bong
	var mat := nguoi.mat.global_position
	if _hinh.has(ma):
		_hinh[ma].visible = true
	match ma:
		&"bc01":  # gục trên cầu thang, đầu hướng lên: đúng chiều bằng chứng 1 (07_KICH_BAN), đừng quay ngược lại
			b.hien_bo(Vector3(1.5, 1.3, -3.45), PI, -BongMa.DOC)
			b.roi(Vector3(1.4, 2.3, -2.5), 1.6, 3.5)
		&"a_lich":  # treo ngược từ trần xuống, ngay cạnh tờ lịch
			b.hien_dau(Vector3(-4.4, 1.72, -0.42), mat, PI - 0.1)
		&"a_bat":
			b.hien_dau(Vector3(-4.3, 1.27, -12.3), mat, -0.25)
		&"a_kho":  # mặt chen ra giữa hai tấm ván
			b.hien_dau(Vector3(1.02, 4.52, -7.8), mat, 0.18)
			b.vl.set_shader_parameter(&"cat", -0.19)
		&"a_ket":  # ngồi thu lu sau két, chỉ ló đầu
			b.hien_lao(Vector3(-6.98, 1.98, -8.98), 1.35, 0.0, false, mat)
		&"a_giuong":  # lão cúi xuống giường, ngoái ra nhìn ống kính
			b.hien_lao(Vector3(-2.62, 2.95, -11.7), PI / 2.0 - 0.2, 0.42, false, mat)  # chân khuất sau giường
		&"p_keo":
			b.hien_bo(Vector3(-1.0, 0.0, -7.75), 0.08)
			b.roi(Vector3(-0.9, 1.3, -6.9), 1.5, 3.2)
		&"p_ung":  # tấm ảnh chụp sàn: trong ảnh có đôi ủng đang đứng đúng vào vết
			b.hien_lao(Vector3(-0.85, 0, -10.0), 0.0)
			b.roi(Vector3(-0.9, 1.0, -8.9), 1.2, 2.6)


func _da_chup(_kq: BangChung.KetQua, _ma: StringName, tam: Image) -> void:
	if dang_hien == &"":
		return
	var ma := dang_hien
	dang_hien = &""
	bong.tat()
	for n: Node3D in _hinh.values():
		n.visible = false
	gd.khung.xem_tam.call_deferred(tam, 4.5, true)  # sau tấm nhỏ mà GiaoDien vừa hiện
	AmThanh.phat(self, "hu", linear_to_db(maxf(0.001, CaiDat.am_luong_hu)) - 9.0)
	nguoi.rung(0.3, 0.4)
	hien_trong_anh.emit(ma)
	if not _da_noi and ma != &"bc01":
		_da_noi = true
		await get_tree().create_timer(1.6, false).timeout
		if not gd.dang_noi():
			gd.thoai("c1_71_ha")
