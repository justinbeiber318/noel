class_name ThapHuong
extends Node3D
## Ba nén hương trên bàn thờ bố (07_KICH_BAN mục 5, cảnh 4): châm, tắt, bùng cháy, khung ảnh đổ úp rồi dựng lại.
## Nằm dưới BanTho, gốc là giữa mặt kệ sát tường. Lời thoại và máy quay do phong_tro.gd lo.

const BAT := Vector3(0.226, 0.098, 0.0)  # mặt tro giữa bát hương
const CAO_CHAN := 0.07
const CAO := 0.148  # đầu nén hương dưới cằm bố trong ảnh, không che mặt
## Bản lề của khung ảnh và góc ngã, vừa chạm vành bát hương.
const BAN_LE := Vector3(0.106, 0.077, 0.0)
const GOC_NGA := deg_to_rad(-80.0)

var do_lua: float = 0.0
var _nen: Array[Node3D] = []
var _than: Array[MeshInstance3D] = []
var _dom: Array[StandardMaterial3D] = []
var _khoi: Array[GPUParticles3D] = []
var _bat_lua := MeshInstance3D.new()
var _chay: Array[MeshInstance3D] = []
var _anh := OmniLight3D.new()
var _khung: Node3D
var _chan_cu: MeshInstance3D
var _goc_khung: Transform3D
var _den: Dictionary[Light3D, float] = {}
var _bong_den: StandardMaterial3D
var _bong_goc: float = 1.0


func _ready() -> void:
	_khung = get_parent().find_child("khung_anh_bo", true, false)
	_goc_khung = _khung.transform
	_chan_cu = get_parent().find_child("chan_huong", true, false)
	_bong_den = load("res://vat_lieu/p_den_tho.tres") as StandardMaterial3D
	if _bong_den:
		_bong_goc = _bong_den.emission_energy_multiplier
	var hat := _vl_khoi()
	for i in 3:
		_dung_nen(i, hat)
	for m: MeshInstance3D in [_bat_lua, MeshInstance3D.new(), MeshInstance3D.new(), MeshInstance3D.new()]:
		_dung_lua(m)
		if m != _bat_lua:
			_chay.append(m)
	_anh.light_color = Color(1.0, 0.55, 0.22)
	_anh.light_energy = 0.0
	_anh.omni_range = 2.6
	_anh.shadow_enabled = true
	_anh.light_volumetric_fog_energy = 0.0
	add_child(_anh)


## Trả lại bóng đèn thờ: vật liệu dùng chung, không để nó tối mãi.
func _exit_tree() -> void:
	if _bong_den:
		_bong_den.emission_energy_multiplier = _bong_goc


func _dung_nen(i: int, hat: ParticleProcessMaterial) -> void:
	var nen := Node3D.new()
	nen.position = BAT + Vector3([0.004, -0.006, 0.005][i], 0, [-0.013, 0.0, 0.013][i])
	nen.rotation = Vector3([-0.05, 0.01, 0.06][i], 0, [0.02, -0.04, 0.03][i])
	nen.visible = false
	add_child(nen)
	_nen.append(nen)
	_ong(nen, 0.0, CAO_CHAN, 0.0011, Color(0.6, 0.05, 0.1))
	_than.append(_ong(nen, CAO_CHAN, CAO, 0.0019, Color(0.44, 0.27, 0.14)))
	var dom := _ong(nen, CAO - 0.004, CAO + 0.0015, 0.0021, Color(0.3, 0.27, 0.25))
	var vl: StandardMaterial3D = dom.material_override
	vl.emission_enabled = true
	vl.emission = Color(1.0, 0.24, 0.05)
	vl.emission_energy_multiplier = 0.0
	_dom.append(vl)
	dom.name = "Dom"
	var khoi := GPUParticles3D.new()
	khoi.amount = 150
	khoi.lifetime = 2.6
	khoi.process_material = hat
	var the := QuadMesh.new()
	the.size = Vector2(0.011, 0.011)
	the.material = _vl_the_khoi()
	khoi.draw_pass_1 = the
	khoi.position.y = CAO
	khoi.emitting = false
	khoi.visibility_aabb = AABB(Vector3(-0.3, -0.1, -0.3), Vector3(0.6, 1.0, 0.6))
	nen.add_child(khoi)
	_khoi.append(khoi)


func _ong(cha: Node3D, tu: float, den: float, r: float, mau: Color) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	var tru := CylinderMesh.new()
	tru.top_radius = r
	tru.bottom_radius = r
	tru.height = den - tu
	tru.radial_segments = 10
	tru.rings = 1
	m.mesh = tru
	m.position.y = (tu + den) * 0.5
	var vl := StandardMaterial3D.new()
	vl.albedo_color = mau
	vl.roughness = 0.95
	m.material_override = vl
	cha.add_child(m)
	return m


func _dung_lua(m: MeshInstance3D) -> void:
	var the := QuadMesh.new()
	the.size = Vector2(1, 1)
	the.center_offset = Vector3(0, 0.5, 0)
	m.mesh = the
	var vl := ShaderMaterial.new()
	vl.shader = preload("res://vat_lieu/ngon_lua.gdshader")
	m.material_override = vl
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m.extra_cull_margin = 0.5
	vl.set_shader_parameter(&"lay", 0.3 if m == _bat_lua else 1.0)
	vl.set_shader_parameter(&"lech", randf() * 20.0)
	m.visible = false
	add_child(m)


func _vl_khoi() -> ParticleProcessMaterial:
	var hat := ParticleProcessMaterial.new()
	hat.direction = Vector3.UP
	hat.spread = 3.0
	hat.initial_velocity_min = 0.11
	hat.initial_velocity_max = 0.14
	hat.gravity = Vector3(0.006, 0.02, 0.0)
	hat.turbulence_enabled = true
	hat.turbulence_noise_strength = 0.12
	hat.turbulence_noise_scale = 3.2
	hat.turbulence_influence_min = 0.02
	hat.turbulence_influence_max = 0.06
	var to := Curve.new()
	to.add_point(Vector2(0, 0.18))
	to.add_point(Vector2(1, 1.0))
	var to_anh := CurveTexture.new()
	to_anh.curve = to
	hat.scale_min = 1.2
	hat.scale_max = 2.2
	hat.scale_curve = to_anh
	var mau := Gradient.new()
	mau.set_color(0, Color(0.85, 0.88, 0.95, 0.0))
	mau.set_color(1, Color(0.8, 0.82, 0.9, 0.0))
	mau.add_point(0.12, Color(0.86, 0.85, 0.82, 0.05))
	mau.add_point(0.5, Color(0.82, 0.81, 0.78, 0.02))
	var mau_anh := GradientTexture1D.new()
	mau_anh.gradient = mau
	hat.color_ramp = mau_anh
	return hat


func _vl_the_khoi() -> StandardMaterial3D:
	var vl := StandardMaterial3D.new()
	vl.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	vl.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	vl.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	vl.vertex_color_use_as_albedo = true
	var g := Gradient.new()
	g.set_color(0, Color.WHITE)
	g.set_color(1, Color(1, 1, 1, 0))
	var anh := GradientTexture2D.new()
	anh.gradient = g
	anh.fill = GradientTexture2D.FILL_RADIAL
	anh.fill_from = Vector2(0.5, 0.5)
	anh.fill_to = Vector2(0.5, 0.0)
	anh.width = 64
	anh.height = 64
	vl.albedo_texture = anh
	return vl


func _dinh(i: int) -> Vector3:
	return _nen[i].transform * Vector3(0, CAO, 0)


# ---------- Gọi từ cảnh ----------
func cam_huong() -> void:
	for nen in _nen:
		nen.visible = true


## Ngọn bật lửa kề đầu ba nén hương; ti_le là đã châm được bao nhiêu.
func cham(ti_le: float) -> void:
	_bat_lua.visible = ti_le > 0.0
	if ti_le <= 0.0:
		_anh.light_energy = 0.0
		return
	var i := mini(2, int(ti_le * 3.0))
	_bat_lua.position = _dinh(i) + Vector3(0.006, -0.012, 0)
	_bat_lua.scale = Vector3(0.016, 0.042, 1)
	_anh.position = _bat_lua.position + Vector3(0.03, 0.03, 0)
	_anh.light_energy = 0.16 + randf() * 0.03
	for k in 3:
		if ti_le > (k + 0.7) / 3.0:
			_do(k, 2.4)


func chay_deu() -> void:
	cham(0.0)
	for i in 3:
		_do(i, 2.0)
		_khoi[i].emitting = true


func _do(i: int, manh: float) -> void:
	_dom[i].emission_energy_multiplier = manh


## Tắt lần lượt từng nén, như có ai bấm.
func tat(cach := 0.28) -> void:
	for i in 3:
		create_tween().tween_property(_dom[i], "emission_energy_multiplier", 0.0, 0.35)
		_khoi[i].emitting = false
		await _cho(cach)


func _cho(giay: float) -> void:
	await get_tree().create_timer(giay, false).timeout


## Đèn quả nhót chập chờn, dưới ba lần sáng tối mỗi giây.
func chap_cho(cac_den: Array[Light3D]) -> void:
	for nac: float in ([0.35, 1.0] if CaiDat.giam_nhap_nhay else [0.12, 1.0, 0.3, 0.9, 0.05, 1.0]):
		for den in cac_den:
			den.light_energy = _nho(den) * nac
		if _bong_den:
			_bong_den.emission_energy_multiplier = _bong_goc * nac
		await _cho(randf_range(0.19, 0.3))


func _nho(den: Light3D) -> float:
	if not _den.has(den):
		_den[den] = den.light_energy
	return _den[den]


## Cả phòng sầm xuống hoặc sáng lại.
func sam(cac_den: Array[Light3D], muc: float, giay: float) -> void:
	var t := create_tween().set_parallel()
	for den in cac_den:
		t.tween_property(den, "light_energy", _nho(den) * muc, giay)
	if _bong_den:
		t.tween_property(_bong_den, "emission_energy_multiplier", _bong_goc * muc, giay)


## Chân hương bùng cháy một lúc rồi tắt ngấm, chỉ còn chân đỏ cháy dở.
func bung_chay(giay: float) -> void:
	var t := create_tween()
	t.tween_method(_lua_bung, 0.0, 1.0, 0.16)
	t.tween_method(_lua_bung, 1.0, 0.85, giay)
	t.tween_method(_lua_bung, 0.85, 0.0, 0.07)
	await t.finished
	for i in 3:
		_khoi[i].emitting = false
		_than[i].visible = false
		_do(i, 0.0)
		_nen[i].visible = i == 1
	# Còn sót một nén, gục xuống; bó chân hương cũ cháy rụi tới sát tro
	_nen[1].get_node(^"Dom").position.y = CAO_CHAN * 0.95
	_khoi[1].position.y = CAO_CHAN * 0.95
	_nen[1].rotation = Vector3(0.0, 0.5, deg_to_rad(-68.0))
	_chan_cu.transform = Transform3D(Basis.from_scale(Vector3(1, 0.13, 1)), Vector3(0, BAT.y * 0.87, 0))
	var chay_sem := StandardMaterial3D.new()
	chay_sem.albedo_color = Color(0.07, 0.06, 0.055)
	chay_sem.roughness = 1.0
	_chan_cu.material_override = chay_sem


func _lua_bung(k: float) -> void:
	do_lua = k
	for i in 3:
		_chay[i].visible = k > 0.0
		_chay[i].position = _nen[i].position + Vector3(0.004 * i, 0.01, 0.026 * (i - 1))
		_chay[i].scale = Vector3(0.1 + 0.02 * (i % 2), (0.2 + 0.05 * (i % 2)) * (0.4 + 0.6 * k), 1)
		(_chay[i].material_override as ShaderMaterial).set_shader_parameter(&"manh", 1.0 * k)
	_anh.position = BAT + Vector3(0.1, 0.2, 0)
	_anh.light_energy = k * randf_range(0.34, 0.5)


func _xoay_khung(goc: float) -> void:
	_khung.transform = Transform3D(Basis.IDENTITY, BAN_LE) * Transform3D(Basis(Vector3.BACK, goc), Vector3.ZERO) * Transform3D(Basis.IDENTITY, -BAN_LE) * _goc_khung


func khung_dang_nga() -> bool:
	return not _khung.transform.is_equal_approx(_goc_khung)


func do_khung() -> void:
	create_tween().tween_method(_xoay_khung, 0.0, GOC_NGA, 0.3).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)


func dung_khung() -> void:
	var t := create_tween().set_trans(Tween.TRANS_SINE)
	t.tween_method(_xoay_khung, GOC_NGA, 0.0, 1.5)
	var bat := create_tween()  # khung nhấc khỏi thì nén hương bị đè bật thẳng lại
	bat.tween_interval(0.5)
	bat.tween_property(_nen[1], "rotation:z", deg_to_rad(-9.0), 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	await t.finished
	_khung.transform = _goc_khung


## Quay lại nhìn thì chỉ một nén còn đỏ.
func con_mot_nen() -> void:
	_do(1, 3.0)
	_khoi[1].emitting = true
