class_name DoanKet
extends Node3D
## Đoạn kết của demo, sau tiếng cửa sập: điện thoại An sáng lên không ai cầm, rồi ba hình của bản chính thức (gác mái, cửa hầm, đèn xe ngoài cổng).
## Ba hình không có chữ, không cho thấy ai. Tự dựng lấy phần nhà chưa có trong demo.

const CHO_MAY := Vector3(1.35, 0.012, -10.1)  # điện thoại nằm trên sàn phòng trẻ em
const GAC := Vector3(0, -60, 0)  # gác mái dựng riêng, dưới đất, không ai thấy
const HAM := Vector3(1.3, 0.0, -15.3)  # sân sau

@export var giay_im: float = 3.0
@export var giay_may_sang: float = 4.4
@export var giay_hinh: float = 1.75

var buoc: StringName = &""  # đang ở đoạn nào, cho bot kiểm tra
var _may := Camera3D.new()
var _dt := Node3D.new()
var _khung := SubViewport.new()
var _man := StandardMaterial3D.new()
var _sang_may := OmniLight3D.new()
var _ghe: MeshInstance3D
var _canh_ham: Array[Node3D] = []
var _sang_ham := OmniLight3D.new()
var _trang_ham := SpotLight3D.new()
var _xe := Node3D.new()
var _gac := Node3D.new()


func dung(gio: String) -> void:
	add_child(_may)
	_dung_may(gio)
	_dung_gac()
	_dung_ham()
	_dung_xe()


func _cho(giay: float) -> void:
	await get_tree().create_timer(giay, false).timeout


func _hop(cha: Node3D, cho: Vector3, co: Vector3, vl: Material, xoay := Vector3.ZERO) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	var hop := BoxMesh.new()
	hop.size = co
	m.mesh = hop
	m.material_override = vl
	m.position = cho
	m.rotation = xoay
	cha.add_child(m)
	return m


func _go(toi: float) -> StandardMaterial3D:
	var vl := StandardMaterial3D.new()
	const ANH := "res://models/tai_ve/poly_haven/textures/weathered_planks/weathered_planks_%s_2k.jpg"
	vl.albedo_texture = load(ANH % "diff")
	vl.albedo_color = Color(toi, toi * 0.92, toi * 0.84)
	vl.normal_enabled = true
	vl.normal_texture = load(ANH % "nor_gl")
	vl.roughness = 0.95
	vl.uv1_triplanar = true
	vl.uv1_scale = Vector3.ONE * 0.9
	return vl


func _lay(tep: String, ten: String) -> MeshInstance3D:
	var goc := (load("res://models/tu_dung/%s.glb" % tep) as PackedScene).instantiate()
	var m := goc.find_child(ten, true, false) as MeshInstance3D
	m.owner = null
	m.get_parent().remove_child(m)
	goc.free()
	for i in m.mesh.get_surface_count():
		m.set_surface_override_material(i, load("res://vat_lieu/%s.tres" % m.mesh.surface_get_material(i).resource_name) as Material)
	return m


# ---------- Điện thoại ----------
func _dung_may(gio: String) -> void:
	_khung.size = Vector2i(420, 880)
	_khung.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(_khung)
	var nen := ColorRect.new()
	nen.color = Color(0.035, 0.045, 0.065)
	nen.size = _khung.size
	_khung.add_child(nen)
	var gio_to := Label.new()
	gio_to.text = gio
	gio_to.add_theme_font_size_override(&"font_size", 104)
	gio_to.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	gio_to.position = Vector2(0, 110)
	gio_to.size = Vector2(420, 130)
	_khung.add_child(gio_to)
	var the := PanelContainer.new()
	var o := StyleBoxFlat.new()
	o.bg_color = Color(0.2, 0.22, 0.26)
	o.set_corner_radius_all(26)
	o.set_content_margin_all(22)
	the.add_theme_stylebox_override(&"panel", o)
	the.position = Vector2(18, 330)
	the.size = Vector2(384, 0)
	var cot := VBoxContainer.new()
	for x: Array in [["sep_ten", 26, Color(0.72, 0.78, 0.88)], ["sep_ket", 34, Color.WHITE]]:
		var l := Label.new()
		l.text = tr(x[0])
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.add_theme_font_size_override(&"font_size", x[1])
		l.add_theme_color_override(&"font_color", x[2])
		cot.add_child(l)
	the.add_child(cot)
	_khung.add_child(the)
	var vo := StandardMaterial3D.new()
	vo.albedo_color = Color(0.02, 0.02, 0.022)
	vo.roughness = 0.25
	_dt.position = CHO_MAY
	_dt.rotation.y = 0.28
	add_child(_dt)
	_hop(_dt, Vector3.ZERO, Vector3(0.074, 0.009, 0.15), vo)
	var mat := MeshInstance3D.new()
	var tam := PlaneMesh.new()
	tam.size = Vector2(0.068, 0.1425)
	mat.mesh = tam
	mat.position.y = 0.0049
	_man.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_man.albedo_texture = _khung.get_texture()
	_man.albedo_color = Color.BLACK
	mat.material_override = _man
	_dt.add_child(mat)
	_sang_may.position = Vector3(0, 0.09, 0)
	_sang_may.light_color = Color(0.62, 0.76, 1.0)
	_sang_may.omni_range = 1.6
	_sang_may.light_energy = 0.0
	_sang_may.shadow_enabled = true
	_dt.add_child(_sang_may)


func _man_sang(k: float) -> void:
	_man.albedo_color = Color.WHITE * (1.15 * k)
	_sang_may.light_energy = 0.34 * k


func _rung_may(giay: float) -> void:
	AmThanh.phat_tai(self, "rung_may", CHO_MAY, 0.0, 3.0)
	create_tween().tween_method(func(_k: float) -> void:
		_dt.position = CHO_MAY + Vector3(randf_range(-1, 1), 0, randf_range(-1, 1)) * 0.0006, 0.0, 1.0, giay)


# ---------- Gác mái ----------
func _dung_gac() -> void:
	_gac.position = GAC
	add_child(_gac)
	var san := _go(0.5)
	var kin := _go(0.3)
	_hop(_gac, Vector3(0, -0.05, -3), Vector3(6, 0.1, 9), san)
	for phe: float in [-1.0, 1.0]:  # mái dốc và rui
		_hop(_gac, Vector3(1.45 * phe, 1.55, -3), Vector3(3.9, 0.06, 9), kin, Vector3(0, 0, -0.72 * phe))
		for i in 9:
			_hop(_gac, Vector3(1.4 * phe, 1.48, 0.9 - i * 0.95), Vector3(3.7, 0.13, 0.08), san, Vector3(0, 0, -0.72 * phe))
	for i in 4:
		_hop(_gac, Vector3(0, 1.95, -0.2 - i * 1.9), Vector3(2.4, 0.12, 0.09), san)
	# Vách đầu hồi, ô cửa nhỏ có song
	for x: Array in [[Vector3(-1.7, 1.3, -7), Vector3(2.6, 3, 0.1)], [Vector3(1.7, 1.3, -7), Vector3(2.6, 3, 0.1)], [Vector3(0, 0.35, -7), Vector3(0.9, 0.9, 0.1)], [Vector3(0, 2.4, -7), Vector3(0.9, 1.3, 0.1)],
			[Vector3(0, 1.28, -7), Vector3(0.035, 1.0, 0.05)], [Vector3(0, 1.28, -7), Vector3(0.9, 0.035, 0.05)]]:
		_hop(_gac, x[0], x[1], kin)
	var trang := SpotLight3D.new()
	trang.light_color = Color(0.66, 0.8, 1.0)
	trang.light_energy = 30.0
	trang.light_volumetric_fog_energy = 5.0
	trang.spot_range = 14.0
	trang.spot_angle = 16.0
	trang.shadow_enabled = true
	_gac.add_child(trang)
	trang.look_at_from_position(GAC + Vector3(0.5, 3.1, -10.4), GAC + Vector3(-0.15, 0.3, -4.1))
	_ghe = _lay("do_hu", "ghe_bap_benh")
	_ghe.position = Vector3(-0.1, 0, -4.3)
	_ghe.rotation.y = 0.7
	_gac.add_child(_ghe)
	var trum := _lay("trum_vai", "nguoi_trum")
	trum.position = Vector3(-1.5, 0, -5.4)
	trum.rotation.y = 0.9
	_gac.add_child(trum)
	for x: Array in [[Vector3(1.35, 0.22, -4.9), Vector3(0.7, 0.44, 0.5), 0.3], [Vector3(1.45, 0.58, -4.95), Vector3(0.5, 0.28, 0.4), -0.15], [Vector3(-1.7, 0.18, -3.2), Vector3(0.6, 0.36, 0.45), -0.5]]:
		_hop(_gac, x[0], x[1], san, Vector3(0, x[2], 0))


# ---------- Cửa hầm ----------
func _dung_ham() -> void:
	var goc := Node3D.new()
	goc.position = HAM
	goc.rotation = Vector3(-0.2, 0.25, 0)
	goc.position.y = -0.06
	add_child(goc)
	var vl := _go(1.0)
	var khung := _go(0.7)
	for x: Array in [[Vector3(-0.83, 0.16, 0), Vector3(0.16, 0.34, 1.6)], [Vector3(0.83, 0.16, 0), Vector3(0.16, 0.34, 1.6)], [Vector3(0, 0.16, -0.76), Vector3(1.8, 0.34, 0.14)], [Vector3(0, 0.16, 0.76), Vector3(1.8, 0.34, 0.14)]]:
		_hop(goc, x[0], x[1], khung)
	for phe: float in [-1.0, 1.0]:
		var canh := Node3D.new()  # bản lề ở mép ngoài
		canh.position = Vector3(0.74 * phe, 0.34, 0)
		goc.add_child(canh)
		for i in 4:
			_hop(canh, Vector3(-phe * (0.09 + i * 0.184), 0, 0), Vector3(0.172, 0.04, 1.44), vl, Vector3(0, 0, [0.01, -0.012, 0.006, -0.008][i]))
		for z: float in [-0.5, 0.5]:
			_hop(canh, Vector3(-phe * 0.36, 0.035, z), Vector3(0.68, 0.03, 0.11), khung)
		_canh_ham.append(canh)
	var xich := _lay("xich_khoa", "xich_khoa")
	xich.scale = Vector3.ONE * 1.25
	xich.position = Vector3(0, 0.395, 0.06)
	xich.rotation.x = -PI / 2
	goc.add_child(xich)
	_canh_ham.append(xich)
	_sang_ham.position = Vector3(0, 0.12, 0)
	_sang_ham.light_color = Color(1.0, 0.55, 0.22)
	_sang_ham.light_energy = 3.5
	_sang_ham.omni_range = 2.0
	_sang_ham.shadow_enabled = true
	_sang_ham.light_volumetric_fog_energy = 3.0
	goc.add_child(_sang_ham)
	_trang_ham.light_color = Color(0.7, 0.82, 1.0)  # trăng rọi xiên, thấy thớ gỗ và xích
	_trang_ham.light_energy = 9.0
	_trang_ham.light_volumetric_fog_energy = 0.0
	_trang_ham.spot_range = 9.0
	_trang_ham.spot_angle = 34.0
	_trang_ham.spot_angle_attenuation = 2.0
	_trang_ham.shadow_enabled = true
	add_child(_trang_ham)
	_trang_ham.look_at_from_position(HAM + Vector3(-3.6, 3.2, 0.9), HAM + Vector3(0, 0.3, 0))


## Có gì đó đẩy cửa từ dưới lên.
func _huc(manh: float) -> void:
	AmThanh.phat_tai(self, "dap_cua", HAM, 2.0, 5.0, 0.05)
	AmThanh.phat_tai(self, "xich", HAM, -2.0, 5.0)
	var t := create_tween()
	t.tween_method(_nhac_canh, 0.0, manh, 0.05)
	t.tween_method(_nhac_canh, manh, 0.0, 0.16).set_ease(Tween.EASE_IN)


func _nhac_canh(k: float) -> void:
	_canh_ham[0].rotation.z = k
	_canh_ham[1].rotation.z = -k
	_canh_ham[2].position.y = 0.395 + k * 0.6


# ---------- Đèn xe ----------
func _dung_xe() -> void:
	add_child(_xe)
	_xe.position = Vector3(-2.9, 0.85, 17.5)
	var chuyen := GradientTexture2D.new()
	chuyen.fill = GradientTexture2D.FILL_RADIAL
	chuyen.fill_from = Vector2(0.5, 0.5)
	chuyen.fill_to = Vector2(0.5, 0.0)
	chuyen.gradient = Gradient.new()
	chuyen.gradient.offsets = PackedFloat32Array([0.0, 0.07, 0.3, 1.0])
	chuyen.gradient.colors = PackedColorArray([Color(4, 4, 4), Color(1.5, 1.55, 1.6), Color(0.2, 0.22, 0.25), Color.BLACK])
	var vl := StandardMaterial3D.new()
	vl.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	vl.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	vl.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	vl.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	vl.disable_fog = true
	vl.albedo_texture = chuyen
	for phe: float in [-0.6, 0.6]:
		var the := QuadMesh.new()
		the.size = Vector2.ONE * 2.2
		var m := MeshInstance3D.new()
		m.mesh = the
		m.material_override = vl
		m.position.x = phe
		_xe.add_child(m)
		var d := SpotLight3D.new()
		d.position = Vector3(phe, 0, 0)
		d.rotation = Vector3(0.0, -0.2, 0)
		d.light_color = Color(0.9, 0.95, 1.0)
		d.light_energy = 16.0
		d.light_volumetric_fog_energy = 0.9
		d.spot_range = 34.0
		d.spot_angle = 24.0
		d.shadow_enabled = true
		_xe.add_child(d)
	_xe.visible = false


# ---------- Chạy ----------
func _ngam(ten: StringName) -> void:
	_may.fov = 50.0
	match ten:
		&"may":
			_may.look_at_from_position(CHO_MAY + Vector3(0.05, 0.25, 0.22), CHO_MAY + Vector3(0.005, 0, 0.005))
			_may.fov = 44.0
		&"gac": _may.look_at_from_position(GAC + Vector3(0.35, 1.05, 0.2), GAC + Vector3(-0.05, 0.85, -5.0))
		&"ham": _may.look_at_from_position(HAM + Vector3(0.9, 1.15, -2.3), HAM + Vector3(0, 0.25, 0.1))
		&"xe":
			_may.look_at_from_position(Vector3(0.9, 1.25, 3.2), Vector3(-0.5, 1.25, 12.0))


## Màn đang đen. Xong thì màn vẫn đen.
func chay(gd: GiaoDien) -> void:
	var luc := Time.get_ticks_msec()
	_may.make_current()
	buoc = &"im"
	_xe.visible = true
	for ten: StringName in [&"xe", &"gac", &"ham", &"may"]:  # vẽ thử sau màn đen để lúc hiện không khựng
		_ngam(ten)
		for _i in 3:
			await get_tree().process_frame
	_xe.visible = false
	await _cho(maxf(0.1, giay_im - (Time.get_ticks_msec() - luc) / 1000.0))
	# Điện thoại rung trên sàn, sáng lên. Không ai cầm
	buoc = &"may"
	gd.man_den(0.0, 0.05)
	await _cho(0.3)
	_rung_may(0.5)
	create_tween().tween_method(_man_sang, 0.0, 1.0, 0.18)
	create_tween().set_trans(Tween.TRANS_SINE).tween_property(_may, "fov", 38.0, giay_may_sang)
	await _cho(1.3)
	_rung_may(0.5)
	await _cho(giay_may_sang - 1.3)
	var t := create_tween()
	t.tween_method(_man_sang, 1.0, 0.3, 0.4)
	t.tween_interval(0.5)
	t.tween_method(_man_sang, 0.3, 0.0, 0.08)
	await t.finished
	await _cho(0.5)
	await gd.man_den(1.0, 0.04)
	await _cho(0.3)
	for ten: StringName in [&"gac", &"ham", &"xe"]:
		buoc = ten
		_ngam(ten)
		await get_tree().process_frame
		gd.man_den(0.0, 0.03)
		await _hinh(ten)
		await gd.man_den(1.0, 0.03)
		await _cho(0.22)
	buoc = &"xong"


func _hinh(ten: StringName) -> void:
	create_tween().tween_property(_may, "position", _may.position - _may.basis.z * 0.12, giay_hinh)
	match ten:
		&"gac":  # ghế tự đung đưa
			AmThanh.phat(self, "ghe_bap", -4.0)
			create_tween().tween_method(func(k: float) -> void: _ghe.rotation.x = sin(k * 4.4) * 0.17, 0.0, giay_hinh, giay_hinh)
			await _cho(giay_hinh)
		&"ham":
			await _cho(0.45)
			_huc(0.07)
			await _cho(0.5)
			_huc(0.11)
			await _cho(giay_hinh - 0.95)
		&"xe":
			await _cho(0.55)
			AmThanh.phat(self, "cong_tac", -4.0)
			_xe.visible = true
			await _cho(giay_hinh - 0.25)
