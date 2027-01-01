class_name HoangPhe
extends Node3D
## Lớp hoang phế và rùng rợn của nhà ông Lâm: mạng nhện giăng góc phòng, nước bẩn chảy trên vách, vết cào, vết loang khô,
## vạch đếm ngày, và cái ghế trùm vải nhìn như có người ngồi bên dưới. Ảnh: cong_cu/tao_hoang_phe.py.
## Vết loang để mập mờ (gỉ, nước bẩn hay máu), không có lời nào gọi tên.

const ANH := "res://models/tu_dung/anh/hoang/%s.png"
## Giữa phòng, bắn tia ra bốn góc để tìm chỗ giăng mạng: [điểm, rộng của mạng]
const PHONG: Array[Array] = [
	[Vector3(-4.8, 2.0, -3.0), 1.1], [Vector3(-5.4, 2.0, -7.9), 1.0], [Vector3(-4.9, 2.0, -11.6), 1.0], [Vector3(2.0, 2.0, -7.1), 0.8],
	[Vector3(-1.0, 2.0, -8.0), 0.6], [Vector3(1.8, 2.0, -10.8), 0.8], [Vector3(-5.4, 5.2, -10.4), 1.1], [Vector3(-1.9, 5.2, -10.2), 1.0], [Vector3(-5.0, 5.2, -7.0), 0.6],
]
## Vệt bẩn trên vách: [từ điểm, hướng tới vách, ảnh, rộng, cao]. Tâm vệt nằm ngang điểm xuất phát.
const VACH: Array[Array] = [
	[Vector3(-3.4, 1.9, -3.0), Vector3(0, 0, -1), "vet_chay", 1.7, 1.7], [Vector3(-4.8, 1.9, -3.0), Vector3(0, 0, 1), "vet_chay", 1.1, 1.5],
	[Vector3(-5.5, 1.9, -7.2), Vector3(0, 0, 1), "vet_chay", 1.9, 1.8], [Vector3(-4.0, 1.8, -8.0), Vector3(1, 0, 0), "vet_chay", 1.6, 1.7],
	[Vector3(-4.0, 1.9, -11.5), Vector3(-1, 0, 0), "vet_chay", 1.6, 1.8], [Vector3(-3.6, 1.7, -10.75), Vector3(1, 0, 0), "vet_chay", 0.8, 1.9],
	[Vector3(2.2, 1.8, -7.2), Vector3(0, 0, -1), "vet_chay", 1.5, 1.9], [Vector3(2.2, 1.8, -7.2), Vector3(1, 0, 0), "vet_chay", 1.1, 1.7],
	[Vector3(-1.0, 1.9, -7.6), Vector3(-1, 0, 0), "vet_chay", 1.2, 1.7], [Vector3(-1.0, 1.9, -11.0), Vector3(1, 0, 0), "vet_chay", 1.3, 1.8],
	[Vector3(0.0, 1.9, -2.5), Vector3(-1, 0, 0), "vet_chay", 1.5, 1.8], [Vector3(-5.6, 5.0, -10.3), Vector3(0, 0, -1), "vet_chay", 1.7, 1.9],
	[Vector3(-4.6, 5.0, -11.2), Vector3(1, 0, 0), "vet_chay", 1.6, 1.9], [Vector3(-2.2, 5.0, -10.6), Vector3(1, 0, 0), "vet_chay", 1.5, 1.9],
	[Vector3(-5.0, 5.0, -7.0), Vector3(0, 0, -1), "vet_chay", 1.0, 1.7], [Vector3(0.9, 5.0, -7.0), Vector3(0, 0, 1), "vet_chay", 1.6, 1.7],
	# Vạch đếm ngày cạnh giường ông Lâm
	[Vector3(-1.6, 4.35, -11.5), Vector3(1, 0, 0), "dem_ngay", 1.05, 0.66],
	# Vết cào thấp, ngang tầm trẻ con, trên vách ngoài phòng cuối và cạnh cửa phòng kho
	[Vector3(-1.0, 0.85, -10.9), Vector3(1, 0, 0), "vet_cao", 0.5, 0.8], [Vector3(0.25, 4.1, -7.0), Vector3(0, 0, -1), "vet_cao", 0.45, 0.9],
	[Vector3(-3.6, 1.0, -9.2), Vector3(1, 0, 0), "vet_cao", 0.5, 0.9],
]
## Trên sàn và mặt đồ: [chỗ, rộng, dài, xoay, ảnh, dày]
const NEN: Array[Array] = [
	# Sàn bị cào từ giường ra cửa: có người bị kéo đi
	[Vector3(-1.95, 3.2, -10.5), 0.55, 1.5, 0.12, "vet_cao", 0.1], [Vector3(-1.75, 3.2, -9.2), 0.5, 1.3, -0.2, "vet_cao", 0.1],
	[Vector3(-1.75, 3.84, -11.45), 0.62, 0.95, 0.5, "vet_loang", 0.25],  # nệm
	[Vector3(-4.75, 0.76, -11.35), 0.8, 0.62, 0.3, "vet_loang", 0.12], [Vector3(-4.4, 0.0, -10.7), 0.9, 1.1, 1.2, "vet_loang", 0.1],  # bàn bếp, sàn bếp
	[Vector3(3.36, 0.3, -7.3), 0.6, 1.3, 0.1, "vet_loang", 0.55], [Vector3(2.6, 0.0, -7.1), 0.9, 0.7, 2.1, "vet_loang", 0.1],  # lòng bồn tắm, sàn
	[Vector3(-5.3, 3.2, -9.3), 1.1, 1.1, 0.7, "vet_loang", 0.1], [Vector3(-0.6, 0.0, -5.4), 1.0, 1.2, 2.6, "vet_loang", 0.1],
]
const GHE := Vector3(-3.15, 0, -0.85)

@export var quay_toi_da: float = 2.6
## Người chơi lại gần ngần này mét sau khi đã đọc nhật ký thì lần sau quay lại vải đã tuột.
@export var gan_ghe: float = 3.2

var da_tuot := false
var _nguoi_trum: MeshInstance3D
var _vai_tuot: MeshInstance3D
var _ghe := Node3D.new()
var _da_gan := false
var _khuat: float = 0.0

@onready var nguoi: NguoiChoi = $"../../NguoiChoi"
@onready var gd: GiaoDien = $"../../GiaoDien"


func _ready() -> void:
	_dung_ghe()
	for n in NEN:
		_in(n[4], n[0], Basis(Vector3.UP, n[3]), n[1], n[2], n[5])
	await get_tree().physics_frame  # đợi khối va chạm để bắn tia
	await get_tree().physics_frame
	for v in VACH:
		var cham := _tia(v[0], v[1], 6.0)
		if not cham.is_empty():
			var n: Vector3 = cham["normal"]
			_in(v[2], cham["position"], Basis(Vector3.UP.cross(n), n, -Vector3.UP), v[3], v[4], 0.16)
	_giang_mang()


func _tia(tu: Vector3, huong: Vector3, dai: float) -> Dictionary:
	return get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(tu, tu + huong * dai, 1))


## Decal chiếu theo -Y của b. rong theo x, dai theo z.
func _in(anh: String, cho: Vector3, b: Basis, rong: float, dai: float, day: float) -> void:
	var d := Decal.new()
	d.texture_albedo = load(ANH % anh)
	d.size = Vector3(rong, day * 2.0, dai)
	d.upper_fade = 0.02
	d.lower_fade = 0.02
	d.normal_fade = 0.3
	d.distance_fade_enabled = true
	d.distance_fade_begin = 9.0
	d.distance_fade_length = 3.0
	d.transform = Transform3D(b, cho)
	add_child(d)


# ---------- Mạng nhện ----------
func _giang_mang() -> void:
	var xe := RandomNumberGenerator.new()
	xe.seed = 24
	var vl := StandardMaterial3D.new()
	vl.albedo_texture = load(ANH % "mang_nhen")
	vl.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	vl.cull_mode = BaseMaterial3D.CULL_DISABLED
	vl.roughness = 0.9
	vl.backlight_enabled = true
	vl.backlight = Color(0.3, 0.29, 0.26)
	vl.emission_enabled = true  # tơ bắt sáng cả khi đèn rọi chéo
	vl.emission_texture = vl.albedo_texture
	vl.emission = Color(0.012, 0.012, 0.013)
	vl.albedo_color = Color(0.5, 0.48, 0.44, 0.55)
	vl.texture_repeat = false
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for p in PHONG:
		var tam: Vector3 = p[0]
		var tren := _tia(tam, Vector3.UP, 3.0)
		var cao: float = (tren["position"].y if not tren.is_empty() else tam.y + 0.85) - 0.03
		for gx: float in [-1.0, 1.0]:
			for gz: float in [-1.0, 1.0]:
				if xe.randf() < 0.12:
					continue
				var a := _tia(tam, Vector3(gx, 0, 0), 7.0)
				var b := _tia(tam, Vector3(0, 0, gz), 7.0)
				if a.is_empty() or b.is_empty():
					continue
				var goc := Vector3(a["position"].x - gx * 0.02, cao, b["position"].z - gz * 0.02)
				var r: float = p[1] * xe.randf_range(0.7, 1.25)
				# Tấm chếch: một mép dọc theo vách này, mép kia chúi xuống vách kia
				_tam(st, goc, Vector3(-gx * r, -0.1 * r, 0), Vector3(-gx * 0.12 * r, -r * 0.95, -gz * 0.5 * r))
				if xe.randf() < 0.6:
					_tam(st, goc + Vector3(0, -0.02, 0), Vector3(0, -0.15 * r, -gz * r * 0.9), Vector3(-gx * 0.75 * r, -0.35 * r, -gz * 0.1 * r))
	st.generate_normals()
	var m := MeshInstance3D.new()
	m.mesh = st.commit()
	m.material_override = vl
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(m)


## Lưới 5x5 hơi võng, gốc mạng ở goc.
func _tam(st: SurfaceTool, goc: Vector3, u: Vector3, v: Vector3) -> void:
	var n := u.cross(v).normalized()
	var q := func(i: int, j: int) -> void:
		var s := i / 5.0
		var t := j / 5.0
		st.set_uv(Vector2(s, t))
		st.add_vertex(goc + u * s + v * t + (n * 0.5 + Vector3.DOWN) * 0.16 * u.length() * sin(s * PI * 0.8) * sin(t * PI * 0.8))
	for i in 5:
		for j in 5:
			for c: Array in [[0, 0], [1, 0], [1, 1], [0, 0], [1, 1], [0, 1]]:
				q.call(i + c[0], j + c[1])


# ---------- Ghế trùm vải ----------
func _dung_ghe() -> void:
	var goc := (load("res://models/tu_dung/trum_vai.glb") as PackedScene).instantiate()
	for ten: String in ["nguoi_trum", "vai_tuot", "ghe"]:
		var m := goc.find_child(ten, true, false) as MeshInstance3D
		m.get_parent().remove_child(m)
		m.owner = null
		for i in m.mesh.get_surface_count():
			var vl := m.mesh.surface_get_material(i).resource_name
			m.set_surface_override_material(i, GanVatLieu.lam_cu(load(GanVatLieu.THU_MUC % vl) as Material, vl))
		_ghe.add_child(m)
		if ten == "nguoi_trum":
			_nguoi_trum = m
		elif ten == "vai_tuot":
			_vai_tuot = m
	goc.free()
	_vai_tuot.visible = false
	_ghe.position = GHE
	_ghe.rotation.y = PI - 0.5
	add_child(_ghe)
	var than := StaticBody3D.new()
	than.add_to_group(&"nguon_duong_di")
	var vo := CollisionShape3D.new()
	var tru := CylinderShape3D.new()
	tru.radius = 0.36
	tru.height = 1.3
	vo.shape = tru
	vo.position.y = 0.65
	than.add_child(vo)
	than.position = GHE
	add_child(than)


func _thay_ghe() -> bool:
	var mat := nguoi.mat
	var p := GHE + Vector3.UP * 0.9
	if nguoi.may.thay_cu() or not mat.is_position_in_frustum(p) and not mat.is_position_in_frustum(p + Vector3.UP * 0.5):
		return false
	var toi := p + Vector3.UP * 0.3
	var tia := PhysicsRayQueryParameters3D.create(mat.global_position, toi + (mat.global_position - toi).normalized() * 0.5, 1)
	return get_world_3d().direct_space_state.intersect_ray(tia).is_empty()


## Không nhìn thì nó xoay dần về phía mình, nhìn vào thì đứng im. Đã lại gần rồi đi khỏi thì lúc quay lại chỉ còn ghế trống.
func _physics_process(delta: float) -> void:
	if da_tuot or nguoi.khoa:
		return
	var toi := (nguoi.global_position - GHE) * Vector3(1, 0, 1)
	var thay := _thay_ghe()
	if thay:
		_khuat = 0.0
		if toi.length() < gan_ghe:
			_da_gan = true
		return
	_khuat += delta
	if _khuat < 1.5 or toi.length() < 0.8:
		return
	if _da_gan and TienTrinh.roi(&"d_giay_1") and _khuat > 12.0 and toi.length() > 5.0:
		tuot()
		return
	var muon := atan2(toi.x, toi.z)
	_ghe.rotation.y += clampf(angle_difference(_ghe.rotation.y, muon), -quay_toi_da * delta, quay_toi_da * delta)


## Người dưới tấm vải đã đứng dậy đi mất.
func tuot() -> void:
	da_tuot = true
	_nguoi_trum.visible = false
	_vai_tuot.visible = true
	AmThanh.phat_tai(self, "go_ket", GHE + Vector3.UP * 0.5, 0.0, 6.0, 0.0, AmThanh.KENH_TUONG)
