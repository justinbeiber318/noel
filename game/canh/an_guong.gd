class_name AnGuong
extends Node3D
## Hạ An ba chiều, chỉ máy quay trong gương thấy: đứng đúng chỗ người chơi, quay đầu, ngửa mặt, cầm đèn pin như người chơi.
## Lưới: blender/dung_an_guong.py; bàn tay phải lấy trong tay_an.glb.

const MAT_CAO := 1.535  # mắt trong lưới
const MAT_TRUOC := 0.085  # mắt ở trước trục cổ
## Đầu quay quá ngần này độ so với vai thì vai quay theo.
const CO_MAX := 48.0
## Cổ tay phải, theo toạ độ lưới (mặt nhìn về +Z).
const CHO_TAY := Vector3(-0.165, 1.325, 0.185)

var goc_dau: float = 0.0  # độ, đầu lệch so với vai
var net_mat: StringName = &""
var _vl: Array[ShaderMaterial] = []
var _mat_vl: Array[ShaderMaterial] = []
var _mang_net: Array[MeshInstance3D] = []
var _muc: Dictionary[StringName, float] = {&"lo": 0.0, &"so": 0.0, &"nham": 0.0}
var _t_net: Tween
var _tay := Node3D.new()
var _len := (load("res://vat_lieu/p_len_an.tres") as StandardMaterial3D).duplicate() as StandardMaterial3D
var _kinh_den := StandardMaterial3D.new()
var _quang := MeshInstance3D.new()
var _vai: float = INF  # hướng vai, radian
var _gio: float = 0.0
var _cho_chop: float = 2.0
var _luc_chop: float = -1.0


func dung(lop: int) -> void:
	_len.albedo_color = Color(0.23, 0.25, 0.28)
	_len.uv1_scale = Vector3.ONE * 9.0
	var hinh := (load("res://models/tu_dung/an_guong.glb") as PackedScene).instantiate() as Node3D
	add_child(hinh)
	for m: MeshInstance3D in hinh.find_children("*", "MeshInstance3D", true, false):
		if m.name == &"an_ao":
			m.material_override = _len
			continue
		var vl := ShaderMaterial.new()
		vl.shader = preload("res://vat_lieu/an_guong.gdshader")
		m.material_override = vl
		_vl.append(vl)
		var ten := String(m.name)
		if ten.begins_with("an_mat_"):
			vl.set_shader_parameter(&"loai", 1)
			vl.set_shader_parameter(&"tam_mat", m.mesh.get_aabb().get_center())
			_mat_vl.append(vl)
		elif ten == "an_rang":
			vl.set_shader_parameter(&"loai", 3)
		elif ten != "an_da":
			vl.set_shader_parameter(&"loai", 2)
		if m.mesh is ArrayMesh and (m.mesh as ArrayMesh).get_blend_shape_count() > 0:
			_mang_net.append(m)
	_dung_tay(hinh.find_child("khuyu", true, false).position)
	for m: GeometryInstance3D in find_children("*", "GeometryInstance3D", true, false):
		m.layers = lop
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _dung_tay(khuyu: Vector3) -> void:
	add_child(_tay)
	var nguon := (load("res://models/tu_dung/tay_an.glb") as PackedScene).instantiate()
	var ban := nguon.find_child("tay_lua", true, false) as Node3D
	ban.owner = null
	ban.get_parent().remove_child(ban)
	nguon.free()
	_tay.add_child(ban)
	for m: MeshInstance3D in [ban] + ban.find_children("*", "MeshInstance3D", true, false):
		for i in m.mesh.get_surface_count():
			var ten := m.mesh.surface_get_material(i).resource_name
			m.set_surface_override_material(i, _len if ten == "p_len_an" else load("res://vat_lieu/%s.tres" % ten) as Material)
	# Cẳng tay (+Z của bàn tay) chỉ về khuỷu, thân đèn (+Y) chĩa ra trước
	var z := (khuyu - CHO_TAY).normalized()
	var x := Vector3.BACK.cross(z).normalized()
	_tay.transform = Transform3D(Basis(x, z.cross(x), z), CHO_TAY)
	var vo := StandardMaterial3D.new()
	vo.albedo_color = Color(0.03, 0.03, 0.033)
	vo.metallic = 0.7
	vo.roughness = 0.4
	for k: Array in [[0.012, 0.012, 0.13, 0.0], [0.012, 0.019, 0.02, 0.075], [0.019, 0.019, 0.022, 0.096]]:
		var tru := CylinderMesh.new()
		tru.bottom_radius = k[0]
		tru.top_radius = k[1]
		tru.height = k[2]
		var m := MeshInstance3D.new()
		m.mesh = tru
		m.material_override = vo
		m.position.y = k[3]
		_tay.add_child(m)
	_kinh_den.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var mat_den := MeshInstance3D.new()
	var dia := CylinderMesh.new()
	dia.bottom_radius = 0.0165
	dia.top_radius = 0.0165
	dia.height = 0.002
	mat_den.mesh = dia
	mat_den.material_override = _kinh_den
	mat_den.position.y = 0.1075
	_tay.add_child(mat_den)
	var the := QuadMesh.new()
	the.size = Vector2.ONE * 0.34
	_quang.mesh = the
	var chuyen := GradientTexture2D.new()
	chuyen.fill = GradientTexture2D.FILL_RADIAL
	chuyen.fill_from = Vector2(0.5, 0.5)
	chuyen.fill_to = Vector2(0.5, 0.0)
	chuyen.gradient = Gradient.new()
	chuyen.gradient.offsets = PackedFloat32Array([0.0, 0.1, 0.35, 1.0])
	chuyen.gradient.colors = PackedColorArray([Color(1, 0.97, 0.9), Color(0.5, 0.46, 0.4), Color(0.1, 0.09, 0.075), Color.BLACK])
	var vl := StandardMaterial3D.new()
	vl.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	vl.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	vl.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	vl.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	vl.albedo_texture = chuyen
	_quang.material_override = vl
	_quang.position.y = 0.115
	_tay.add_child(_quang)


func sang_den(co: bool) -> void:
	_kinh_den.albedo_color = Color(3, 2.9, 2.6) if co else Color(0.1, 0.1, 0.1)
	_quang.visible = co


## Theo người chơi: vai trễ hơn đầu một chút.
func theo(mat: Camera3D, delta: float) -> void:
	_gio += delta
	var nhin := mat.global_rotation
	if _vai == INF:
		_vai = nhin.y
	var lech := wrapf(nhin.y - _vai, -PI, PI)
	var han := deg_to_rad(CO_MAX)
	_vai += lech - clampf(lech, -han, han)
	_vai += clampf(lech, -han, han) * (1.0 - exp(-delta * 3.5))
	lech = wrapf(nhin.y - _vai, -PI, PI)
	goc_dau = rad_to_deg(lech)
	var b := Basis(Vector3.UP, _vai + PI)  # lưới nhìn về +Z
	global_transform = Transform3D(b, mat.global_position - Vector3(0, MAT_CAO - sin(_gio * 1.6) * 0.0015, 0) - b.z * MAT_TRUOC)
	for vl in _vl:
		vl.set_shader_parameter(&"quay_dau", lech + sin(_gio * 0.7) * 0.012)
		vl.set_shader_parameter(&"ngua", -nhin.x * 0.9 + sin(_gio * 0.45) * 0.008)
	_chop(delta)


func _chop(delta: float) -> void:
	_cho_chop -= delta
	if _cho_chop <= 0.0:
		_cho_chop = randf_range(2.2, 5.0)
		if net_mat != &"so":
			_luc_chop = 0.0
	var khep := 0.0
	if _luc_chop >= 0.0:
		_luc_chop += delta
		khep = smoothstep(0.0, 0.07, _luc_chop) * (1.0 - smoothstep(0.11, 0.24, _luc_chop))
		if _luc_chop > 0.24:
			_luc_chop = -1.0
	_muc[&"nham"] = khep
	for m in _mang_net:
		for ten in _muc:
			m.set(&"blend_shapes/" + ten, _muc[ten])


## Nét mặt: lo, so, rỗng là bình thường.
func net(ten: StringName, giay: float, muc := 1.0) -> void:
	net_mat = ten
	if _t_net:
		_t_net.kill()
	_t_net = create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
	for n: StringName in [&"lo", &"so"]:
		_t_net.tween_method(func(k: float) -> void: _muc[n] = k, _muc[n], muc if n == ten else 0.0, giay)
