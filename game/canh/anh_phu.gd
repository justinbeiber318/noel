class_name AnhPhu
extends Node3D
## Mười hai thứ để chụp thêm trong nhà: sáu thứ của bây giờ (Chụp thường), sáu thứ của trại năm 2006 (Phơi đêm).
## Không phải bằng chứng, không bắt buộc, và chỉ được làm lão đáng ngờ hơn. Nhiều tấm chụp xong mới thấy thứ không có thật: xem anh_ma.gd.
## Hai thứ cuối (p_bong, p_mu) chỉ hiện khi đã chồng khớp ảnh ở nút ChongLo và ChongLau.

const ANH := "res://models/tu_dung/anh/%s.png"
const TRO := Color(0.62, 0.52, 0.42)  # dấu in lên nền cháy thì sáng màu tro, muội đen không thấy được
## Mã: [chỗ, hướng quay ra phía người xem, tầm xa]
const CHO: Dictionary[StringName, Array] = {
	&"a_lich": [Vector3(-4.76, 1.6, -0.14), Vector3(0, 0, -1), 2.6],
	&"a_giay": [Vector3(-1.78, 0.84, -0.97), Vector3(1, 0.5, 0), 2.6],
	&"a_bat": [Vector3(-4.0, 1.44, -12.6), Vector3(0, 0.1, 1), 2.8],
	&"a_kho": [Vector3(1.05, 4.3, -7.68), Vector3(0, 0, 1), 2.8],
	&"a_ket": [Vector3(-6.62, 3.62, -8.33), Vector3(1, 0.2, 0), 2.8],
	&"a_giuong": [Vector3(-1.75, 4.45, -11.0), Vector3(-0.3, 0.7, 1), 3.2],
	&"p_giuong": [Vector3(-2.5, 4.1, -9.4), Vector3(0.7, 0.3, 0.7), 3.2],
	&"p_keo": [Vector3(-1.0, 0.06, -7.6), Vector3(0, 1, 0), 3.0],
	&"p_tay": [Vector3(-2.05, 1.3, -10.75), Vector3(-1, 0, 0), 2.8],
	&"p_ung": [Vector3(-0.75, 0.06, -9.95), Vector3(0, 1, 0), 2.8],
	&"p_bong": [Vector3(-6.78, 0.85, -2.38), Vector3(1, 0.1, 0), 4.6],
	&"p_mu": [Vector3(-6.3, 4.7, -7.0), Vector3(1, 0, 0), 5.5],
}

@onready var _lanh: Node3D = $"../NhaBayGio"
@onready var _chay: Node3D = $"../TraiChay"

var _nut: Dictionary[StringName, BangChung] = {}


func _ready() -> void:
	for ma in CHO:
		var bc := BangChung.new()
		bc.ma = ma
		bc.tam_xa = CHO[ma][2]
		bc.nua_goc = 78.0
		var huong: Vector3 = CHO[ma][1]
		bc.transform = Transform3D(Basis.looking_at(-huong, Vector3.FORWARD if huong.y > 0.9 else Vector3.UP), CHO[ma][0])
		(_lanh if String(ma).begins_with("a_") else _chay).add_child.call_deferred(bc)  # ở thời nào thì chỉ thấy ở thời đó
		_nut[ma] = bc
	_hinh(&"p_keo", "vet_keo", Vector3(0.9, 0.5, 3.6), Vector3(-1.0, 0, -7.6), Vector3.ZERO, Color.WHITE)
	# Ủng to, mũi quay vào cửa phòng bọn trẻ
	for o: Array in [[-1.3, -9.78], [-0.98, -10.02], [-0.55, -9.8], [-0.5, -10.08]]:
		_hinh(&"p_ung", "ung_tro", Vector3(0.2, 0.3, 0.4), Vector3(o[0], 0, o[1]), Vector3(0, -PI / 2.0, 0), TRO)
	_hinh(&"p_bong", "bong_dung", Vector3(0.56, 0.5, 1.12), Vector3(-6.85, 0.62, -2.38), Vector3(PI / 2.0, PI / 2.0, 0), Color(1, 1, 1, 0.9))
	hien(&"p_bong", SoTay.co(&"p_bong"))
	hien(&"p_mu", SoTay.co(&"p_mu"))
	_dung_lao.call_deferred()
	_dung_mat_vach.call_deferred()


## Hình in lên sàn hoặc tường của trại cháy. xoay theo thứ tự YXZ như trong Godot.
func _hinh(ma: StringName, anh: String, co: Vector3, cho: Vector3, xoay: Vector3, mau: Color) -> void:
	var d := Decal.new()
	d.texture_albedo = load(ANH % anh)
	d.size = co
	d.modulate = mau
	d.upper_fade = 0.01
	d.lower_fade = 0.01
	_nut[ma].add_child(d)
	d.top_level = true
	d.transform = Transform3D(Basis.from_euler(xoay), cho)


## Lão của năm 2006, đứng quay lưng ở cuối hành lang trên lầu. Chỉ là hình, không có não.
func _dung_lao() -> void:
	var lao: LaoKhang = (load("res://nhan_vat/lao_khang_song.tscn") as PackedScene).instantiate()
	lao.process_mode = Node.PROCESS_MODE_DISABLED
	_nut[&"p_mu"].add_child(lao)
	lao.collision_layer = 0
	lao.top_level = true
	lao.transform = Transform3D(Basis.from_euler(Vector3(0, -PI / 2.0 - 0.15, 0)), Vector3(-6.6, 3.2, -7.0))
	lao.visible = _nut[&"p_mu"].visible
	for _i in 60:
		lao.dang.cap_nhat(1.0 / 60.0)


## Mặt người há miệng trồi ra từ vách cháy trong bếp, cùng màu với vách.
func _dung_mat_vach() -> void:
	var goc := BongMa.HINH.instantiate()
	var mau := BongMa.lay(goc, "ma_dau")
	goc.free()
	var vl := ShaderMaterial.new()
	vl.shader = preload("res://vat_lieu/da_chay_den.gdshader")
	vl.set_shader_parameter(&"mat_sang", 0.0)
	vl.set_shader_parameter(&"lot_da", 0.0)
	vl.set_shader_parameter(&"sang", 3.0)
	vl.set_shader_parameter(&"cat", -0.135)
	mau.material_override = vl
	for o: Array in [[0.0, 1.3, 0.0, 1.05], [0.44, 1.02, 0.35, 0.92], [-0.38, 1.66, -0.3, 0.98]]:
		var m: MeshInstance3D = mau.duplicate()
		_nut[&"p_tay"].add_child(m)
		m.top_level = true
		m.transform = Transform3D(Basis.from_euler(Vector3(-0.1, -PI / 2.0, o[2])).scaled_local(Vector3.ONE * o[3]), Vector3(-1.93, o[1], -10.75 + o[0]))
	mau.free()


func hien(ma: StringName, co: bool) -> void:
	_nut[ma].visible = co
	for d: Node in _nut[ma].get_children():
		(d as Node3D).visible = co
