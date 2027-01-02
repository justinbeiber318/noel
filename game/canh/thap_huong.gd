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

## Ảnh bố: 0 thường, 1 mắt đen, 2 chảy máu, 3 há miệng (cong_cu/tao_anh_ma.py).
const ANH: Array[Texture2D] = [preload("res://models/tu_dung/anh/tho_bo.jpg"), preload("res://models/tu_dung/anh/tho_bo_1.jpg"), preload("res://models/tu_dung/anh/tho_bo_2.jpg"),
	preload("res://models/tu_dung/anh/tho_bo_3.jpg")]
const DAU := preload("res://models/tu_dung/anh/tho_bo_dau.png")
const TAY := preload("res://models/tu_dung/anh/tay_chay.png")  # blender/dung_tay_chay.py

var do_lua: float = 0.0
var anh_dang: int = 0
var kinh := KinhSoi.new()
var _mat_anh: int = -1  # bề mặt ảnh trên mesh khung
var _mat_kinh: int = -1
var _trong_suot := StandardMaterial3D.new()
var _vl_anh := ShaderMaterial.new()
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
var _troi: Environment
var _troi_goc: float = 0.0
var _toi: MeshInstance3D
var _dau: MeshInstance3D
var _tay: Array[MeshInstance3D] = []


func _ready() -> void:
	_khung = get_parent().find_child("khung_anh_bo", true, false)
	_goc_khung = _khung.transform
	var luoi := _khung as MeshInstance3D
	for i in luoi.mesh.get_surface_count():
		if luoi.mesh.surface_get_material(i).resource_name == "p_anh_bo":  # bàn thờ gắn vật liệu thật sau khi node này sẵn sàng
			_mat_anh = i
		elif luoi.mesh.surface_get_material(i).resource_name == "p_kinh_anh":
			_mat_kinh = i
	add_child(kinh)
	_dat_kinh.call_deferred(kinh.vat_lieu)  # sau khi bàn thờ gắn xong vật liệu
	_trong_suot.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_trong_suot.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_trong_suot.albedo_color = Color(0, 0, 0, 0)
	_vl_anh.shader = preload("res://vat_lieu/anh_ma.gdshader")
	_chan_cu = get_parent().find_child("chan_huong", true, false)
	_bong_den = load("res://vat_lieu/p_den_tho.tres") as StandardMaterial3D
	if _bong_den:
		_bong_goc = _bong_den.emission_energy_multiplier
	var hat := _vl_khoi()
	_troi = get_world_3d().environment
	if _troi:
		_troi_goc = _troi.ambient_light_energy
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


## Trả lại bóng đèn thờ và ánh sáng nền: tài nguyên dùng chung, không để nó tối mãi.
func _exit_tree() -> void:
	if _troi:
		_troi.ambient_light_energy = _troi_goc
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
func cac_nen() -> Array[Node3D]:
	return _nen


## Lửa bật lửa liếm vào đầu ba nén hương; ti_le là đã châm được bao nhiêu, tay lo chỗ đặt bật lửa.
func cham(ti_le: float, mieng := Vector3.ZERO) -> void:
	_bat_lua.visible = ti_le > 0.0
	if ti_le <= 0.0:
		_anh.light_energy = 0.0
		for i in 3:
			_ngon(i, 0.0)
			_do(i, 0.0)
		return
	_bat_lua.global_position = mieng
	_bat_lua.scale = Vector3(0.011, 0.034 + 0.003 * sin(Time.get_ticks_msec() * 0.021), 1)
	_anh.global_position = mieng + Vector3(0.02, 0.03, 0)
	_anh.light_energy = 0.05 + randf() * 0.012
	for k in 3:  # lần lượt: sém đỏ, rồi bén thành ngọn nhỏ
		var da := clampf((ti_le * 3.0 - k) * 1.1, 0.0, 1.0)
		_do(k, 2.4 * da)
		_ngon(k, clampf(da * 2.0 - 1.0, 0.0, 1.0))


## Ngọn lửa nhỏ trên đầu một nén.
func _ngon(i: int, k: float) -> void:
	_chay[i].visible = k > 0.02
	_chay[i].global_position = _nen[i].global_transform * Vector3(0, CAO - 0.003, 0)
	_chay[i].scale = Vector3(0.0065, 0.021, 1) * (0.35 + 0.65 * k)
	(_chay[i].material_override as ShaderMaterial).set_shader_parameter(&"manh", k)


## Cả ba nén đã bén lửa, còn cháy ngọn: gọi mỗi khung hình tới khi vẩy tắt.
func giu_ngon() -> void:
	_bat_lua.visible = false
	for i in 3:
		_ngon(i, 1.0)
	_anh.global_position = _nen[1].global_transform * Vector3(0, CAO + 0.02, 0)
	_anh.light_energy = 0.04 + randf() * 0.01


## Vẩy tắt ngọn: chỉ còn than đỏ và khói.
func chay_deu() -> void:
	_bat_lua.visible = false
	_anh.light_energy = 0.0
	for i in 3:
		_ngon(i, 0.0)
		_do(i, 2.0)
		_khoi[i].emitting = true


## Lần cuối khói thật mỏng, để thấy rõ mặt trong ảnh.
func khoi_mong() -> void:
	for k in _khoi:
		k.amount_ratio = 0.15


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


func _nho(den: Light3D) -> float:
	if not _den.has(den):
		_den[den] = den.light_energy
	return _den[den]


func _dat_kinh(vl: Material) -> void:
	(_khung as MeshInstance3D).set_surface_override_material(_mat_kinh, vl)


func soi_kinh(mat: Camera3D) -> void:
	kinh.bat(_khung, mat)


## Đổi ảnh bố sang bản khác trong ngần này giây.
func doi_anh(so: int, giay: float, tu_sang := 0.0) -> void:
	if so == anh_dang:
		return
	_vl_anh.set_shader_parameter(&"tu", ANH[anh_dang])
	_vl_anh.set_shader_parameter(&"sang", ANH[so])
	_vl_anh.set_shader_parameter(&"tu_sang", tu_sang)
	_vl_anh.set_shader_parameter(&"gon", 0.0)
	_vl_anh.set_shader_parameter(&"dam", 0.5 if so in [2, 3] else 1.0)
	anh_dang = so
	# Mặt kính bắt ánh lửa thành một màng đục, che mất mặt
	_dat_kinh(_trong_suot if so in [1, 2, 3] else kinh.vat_lieu)
	kinh.nghi(so in [1, 2, 3])
	(_khung as MeshInstance3D).set_surface_override_material(_mat_anh, _vl_anh if so > 0 or giay > 0.0 else preload("res://vat_lieu/p_anh_bo.tres"))
	if giay <= 0.0:
		_vl_anh.set_shader_parameter(&"k", 1.0)
		return
	var t := create_tween()
	t.tween_method(func(k: float) -> void:
		_vl_anh.set_shader_parameter(&"k", k)
		_vl_anh.set_shader_parameter(&"gon", sin(k * PI)), 0.0, 1.0, giay)


## Ảnh thờ giật qua giật lại với mặt khác, cắt thẳng không chuyển dần. nhip: số ảnh và số giây giữ.
func giat_anh(nhip: Array[Vector2]) -> void:
	_dat_kinh(_trong_suot)
	kinh.nghi(true)
	(_khung as MeshInstance3D).set_surface_override_material(_mat_anh, _vl_anh)
	_vl_anh.set_shader_parameter(&"gon", 0.0)
	_vl_anh.set_shader_parameter(&"k", 1.0)
	for n in nhip:
		anh_dang = int(n.x)
		_vl_anh.set_shader_parameter(&"sang", ANH[anh_dang])
		_vl_anh.set_shader_parameter(&"dam", 0.62 if anh_dang > 1 else 1.0)
		_vl_anh.set_shader_parameter(&"tu_sang", 0.2 if anh_dang == 3 else 0.0)  # mặt cháy đen, phải tự sáng mới thấy
		await _cho(n.y)


## Không báo trước: hai bàn tay cháy thò khỏi khung ảnh chộp lấy, mặt bố đập vào mắt, rồi lôi người chơi vào trong miệng.
## Gắn vào camera nên luôn ở giữa màn hình. giat: gọi ở mỗi cú giật, để cảnh rung máy quay. Xong thì màn vẫn đen, gọi don_lao().
func lao_ra(mat: Camera3D, giat: Callable) -> void:
	var tu := mat.to_local(_khung.global_transform * (_khung as MeshInstance3D).get_aabb().get_center())
	_toi = _tam_the(Vector2(6, 6), 100)
	_toi.position.z = -1.6
	(_toi.material_override as StandardMaterial3D).albedo_color = Color(0.05, 0.0, 0.0, 0.0)
	mat.add_child(_toi)
	_dau = _tam_the(Vector2(0.225, 0.3), 102)
	var vl := _dau.material_override as StandardMaterial3D
	vl.albedo_texture = DAU
	vl.albedo_color = Color(1.6, 1.4, 1.35)
	_dau.position = tu
	mat.add_child(_dau)
	_tay.clear()
	for phe: float in [-1.0, 1.0]:
		var tay := _tam_the(Vector2(0.21, 0.21), 103)
		var da := tay.material_override as StandardMaterial3D
		da.albedo_texture = TAY
		da.albedo_color = Color(0.95, 0.8, 0.74)
		da.uv1_scale.x = phe  # âm: lật ảnh thành tay kia
		tay.position = tu + Vector3(0.05 * phe, -0.08, 0.02)
		tay.rotation.z = -0.5 * phe
		mat.add_child(tay)
		_tay.append(tay)
	giat.call(1.6)
	# Ba khung hình là đã tới nơi
	var t := create_tween().set_parallel()
	t.tween_property(_toi.material_override, "albedo_color:a", 1.0, 0.05)
	t.tween_property(_dau, "position", Vector3(0, 0.0, -0.25), 0.055)
	for i in 2:
		var phe := -1.0 if i == 0 else 1.0
		t.tween_property(_tay[i], "position", Vector3(0.125 * phe, -0.02, -0.215), 0.05)
		t.tween_property(_tay[i], "rotation:z", 0.16 * phe, 0.05)
	await t.finished
	# Giật loạn từng khung hình, há thêm
	var luc := 0.0
	while luc < 0.5:
		await get_tree().process_frame
		var d := get_process_delta_time()
		luc += d
		_dau.position = Vector3(randf_range(-1, 1) * 0.008, randf_range(-1, 1) * 0.006, -0.25 + luc * 0.06)
		_dau.rotation.z = randf_range(-1, 1) * 0.07
		_dau.scale.y = 1.05 + luc * 0.5
		for i in 2:
			_tay[i].position.z = -0.215 + randf_range(-1, 1) * 0.008
	# Lôi tuột vào miệng
	giat.call(2.0)
	t = create_tween().set_parallel().set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	t.tween_property(_dau, "position", Vector3(0, 0.055, -0.065), 0.3)
	t.tween_property(_dau, "rotation:z", 0.0, 0.1)
	t.tween_property(_dau, "scale", Vector3(1.5, 1.6, 1), 0.3)
	for i in 2:
		t.tween_property(_tay[i], "position", Vector3(0.17 if i else -0.17, -0.04, -0.15), 0.3)
	await t.finished
	(_toi.material_override as StandardMaterial3D).albedo_color = Color.BLACK
	_dau.queue_free()
	for tay in _tay:
		tay.queue_free()
	_tay.clear()


func don_lao() -> void:
	_toi.queue_free()


func _tam_the(to: Vector2, uu_tien: int) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	var the := QuadMesh.new()
	the.size = to
	m.mesh = the
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var vl := StandardMaterial3D.new()
	vl.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	vl.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	vl.no_depth_test = true
	vl.disable_fog = true
	vl.render_priority = uu_tien
	m.material_override = vl
	return m


## Cả phòng sầm xuống hoặc sáng lại.
func sam(cac_den: Array[Light3D], muc: float, giay: float) -> void:
	var t := create_tween().set_parallel()
	for den in cac_den:
		t.tween_property(den, "light_energy", _nho(den) * muc, giay)
	if _bong_den:
		t.tween_property(_bong_den, "emission_energy_multiplier", _bong_goc * muc, giay)
	if _troi:
		t.tween_property(_troi, "ambient_light_energy", _troi_goc * muc, giay)


## Chân hương bùng cháy một lúc rồi tắt phụt, ba nén vẫn cháy đều như chưa có gì.
func bung_chay(giay: float) -> void:
	for i in 3:
		_khoi[i].emitting = false
		_khoi[i].visible = false  # khói đục che mất mặt trong ảnh
	var t := create_tween()
	t.tween_method(_lua_bung, 0.0, 1.0, 0.16)
	t.tween_method(_lua_bung, 1.0, 0.85, giay)
	t.tween_method(_lua_bung, 0.85, 0.0, 0.07)
	await t.finished
	for i in 3:
		_khoi[i].visible = true
		_khoi[i].emitting = true


## Hương cháy rụi thật, gọi lúc màn đang đen: còn sót một nén, chân đỏ cháy dở.
func chay_rui() -> void:
	for i in 3:
		_khoi[i].emitting = false
		_khoi[i].restart()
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
		_chay[i].scale = Vector3(0.1 + 0.02 * (i % 2), (0.125 + 0.03 * (i % 2)) * (0.4 + 0.6 * k), 1)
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
