class_name HoangPhe
extends Node3D
## Lớp hoang phế và rùng rợn của nhà ông Lâm: tơ nhện, vữa rơi, nước bẩn và gỉ chảy trên vách, vết cào, máu cũ, vạch đếm ngày,
## và cái ghế trùm vải nhìn như có người ngồi bên dưới. Ảnh: cong_cu/tao_hoang_phe.py và cong_cu/tao_be_mat.py (máu, tơ nhện, gỉ).
## Máu: thật ra là máu lợn người của trại tạt vào (07_KICH_BAN, mục 4b). Demo chỉ nói "còn ướt", người chơi tự hiểu là tại lão.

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
	# Máu: trên bồn tắm, vách bếp sau bàn, vách phòng ngủ, tay quệt dọc cầu thang và hành lang
	[Vector3(2.9, 1.06, -7.3), Vector3(1, 0, 0), "mau_chay", 0.75, 0.8], [Vector3(2.75, 1.3, -7.2), Vector3(0, 0, -1), "mau_ban", 1.3, 1.3],
	[Vector3(-3.75, 1.3, -11.6), Vector3(0, 0, -1), "mau_ban", 1.4, 1.4], [Vector3(-2.4, 4.3, -11.0), Vector3(-1, 0, 0), "mau_ban", 1.5, 1.5],
	[Vector3(1.7, 3.55, -4.9), Vector3(1, 0, 0), "mau_quet", 1.3, 0.65], [Vector3(-1.0, 1.25, -9.9), Vector3(-1, 0, 0), "mau_quet", 1.2, 0.6],
	[Vector3(-5.6, 4.4, -12.0), Vector3(-1, 0, 0), "mau_quet", 1.1, 0.55],
	# Vạch đếm ngày cạnh giường ông Lâm
	[Vector3(-1.6, 4.35, -11.5), Vector3(1, 0, 0), "dem_ngay", 1.05, 0.66],
	# Vết cào thấp, ngang tầm trẻ con, trên vách ngoài phòng cuối và cạnh cửa phòng kho
	[Vector3(-1.0, 0.85, -10.9), Vector3(1, 0, 0), "vet_cao", 0.5, 0.8], [Vector3(0.25, 4.1, -7.0), Vector3(0, 0, -1), "vet_cao", 0.45, 0.9],
	[Vector3(-3.6, 1.0, -9.2), Vector3(1, 0, 0), "vet_cao", 0.5, 0.9],
]
## Trên sàn và mặt đồ: [chỗ, rộng, dài, xoay, ảnh, dày]. Máu cũ của nhà này: không có trong phòng trẻ em (01_TONG_QUAN, mục Tông).
const NEN: Array[Array] = [
	# Phòng ngủ: từ nệm bị kéo ra cửa, móng tay cào sàn
	[Vector3(-1.75, 3.84, -11.45), 0.95, 1.25, 0.5, "mau_vung", 0.25],
	[Vector3(-1.95, 3.2, -10.5), 0.55, 1.5, 0.12, "vet_cao", 0.1], [Vector3(-1.75, 3.2, -9.2), 0.5, 1.3, -0.2, "vet_cao", 0.1],
	[Vector3(-1.9, 3.2, -9.7), 0.8, 2.3, 0.08, "mau_keo", 0.1],
	# Bếp: bàn mổ
	[Vector3(-4.75, 0.76, -11.35), 1.15, 0.85, 0.3, "mau_vung_2", 0.12], [Vector3(-4.4, 0.0, -10.7), 1.3, 1.5, 1.2, "mau_vung", 0.1],
	[Vector3(-3.5, 0.0, -10.5), 0.75, 1.9, -1.15, "mau_keo", 0.1],
	# Phòng tắm: lòng bồn, rồi kéo ra cửa
	[Vector3(3.36, 0.3, -7.3), 0.8, 1.5, 0.1, "mau_vung_2", 0.55], [Vector3(2.55, 0.0, -7.1), 1.2, 1.1, 2.1, "mau_vung", 0.1],
	[Vector3(1.4, 0.0, -7.05), 0.7, 2.0, 1.5, "mau_keo", 0.1],
	# Phòng làm việc, sảnh
	[Vector3(-5.3, 3.2, -9.3), 1.4, 1.3, 0.7, "mau_vung_2", 0.1], [Vector3(-0.6, 0.0, -5.4), 1.3, 1.4, 2.6, "mau_vung", 0.1],
	[Vector3(-0.85, 0.0, -7.3), 0.75, 2.3, 0.1, "mau_keo", 0.1],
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
	for c in NhaOngLam.CUA_SO:  # gỉ từ song sắt chảy xuống dưới bệ cửa
		var trong := _vao_phong(c)
		var cham := _tia(c[0] + trong * 0.5 - Vector3(0, c[2] * 0.5 + 0.42, 0), -trong, 1.2)
		if not cham.is_empty():
			_in("gi_chay", cham["position"], Basis(Vector3.UP.cross(trong), trong, -Vector3.UP), c[1] * 1.05, 0.75, 0.12)
	_giang_mang()
	_rai_vua()


## Hướng từ cửa sổ vào trong phòng.
func _vao_phong(c: Array) -> Vector3:
	return Vector3(0, 0, -1 if c[0].z > -5.0 else 1) if c[3] else Vector3(1 if c[0].x < 0.0 else -1, 0, 0)


func _tia(tu: Vector3, huong: Vector3, dai: float) -> Dictionary:
	return get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(tu, tu + huong * dai, 1))


## Decal chiếu theo -Y của b. rong theo x, dai theo z.
func _in(anh: String, cho: Vector3, b: Basis, rong: float, dai: float, day: float) -> void:
	var d := Decal.new()
	d.texture_albedo = load(ANH % anh)
	if anh.begins_with("mau_"):
		d.texture_normal = load(ANH % (anh + "_nor"))
		d.texture_orm = load(ANH % (anh + "_orm"))
	d.size = Vector3(rong, day * 2.0, dai)
	d.upper_fade = 0.02
	d.lower_fade = 0.02
	d.normal_fade = 0.3
	d.distance_fade_enabled = true
	d.distance_fade_begin = 9.0
	d.distance_fade_length = 3.0
	d.transform = Transform3D(b, cho)
	add_child(d)


# ---------- Tơ nhện ----------
## Mỗi góc phòng hai, ba tấm tơ rối lồng nhau, neo vào hai vách và trần; thêm mạng ở góc cửa sổ, lan can, và dây bụi treo trần.
func _giang_mang() -> void:
	var xe := RandomNumberGenerator.new()
	xe.seed = 24
	var st: Dictionary[String, SurfaceTool] = {}
	for ten: String in ["to_nhen_1", "to_nhen_2", "to_nhen_3", "to_nhen_tron", "to_nhen_day"]:
		st[ten] = SurfaceTool.new()
		st[ten].begin(Mesh.PRIMITIVE_TRIANGLES)
	var roi := func() -> SurfaceTool: return st["to_nhen_%d" % xe.randi_range(1, 3)]
	for p in PHONG:
		var tam: Vector3 = p[0]
		var tren := _tia(tam, Vector3.UP, 3.0)
		var cao: float = (tren["position"].y if not tren.is_empty() else tam.y + 0.85) - 0.03
		for gx: float in [-1.0, 1.0]:
			for gz: float in [-1.0, 1.0]:
				var a := _tia(tam, Vector3(gx, 0, 0), 7.0)
				var b := _tia(tam, Vector3(0, 0, gz), 7.0)
				if a.is_empty() or b.is_empty() or xe.randf() < 0.1:
					continue
				var goc := Vector3(a["position"].x - gx * 0.01, cao, b["position"].z - gz * 0.01)
				var r: float = p[1] * xe.randf_range(0.75, 1.2)
				for lop: float in [0.3, 0.55, 0.85]:
					var k := lop * r
					var d: Array[Vector3] = [Vector3(-gx * k * xe.randf_range(0.7, 1.3), 0, 0), Vector3(0, 0, -gz * k * xe.randf_range(0.7, 1.3)), Vector3(0, -k * xe.randf_range(0.6, 1.1), 0)]
					var i := xe.randi_range(0, 2)
					_tam(roi.call(), goc + d[i], goc + d[(i + 1) % 3], goc + d[(i + 2) % 3], goc - Vector3(gx, 0, gz) * 0.05 * k, 0.3)
				if xe.randf() < 0.4:
					_tam(st["to_nhen_tron"], goc + Vector3(0, -0.95 * r, 0), goc + Vector3(-gx * 0.8 * r, -0.02, 0), goc + Vector3(0, -0.02, -gz * 0.8 * r), goc, 0.05)
		for _i in 7:  # dây bụi rủ
			var q := _tia(tam, Vector3(xe.randf_range(-1, 1), 0, xe.randf_range(-1, 1)).normalized(), 7.0)
			var cho: Vector3 = tam.lerp(q["position"], xe.randf_range(0.2, 0.95)) if not q.is_empty() else tam
			var mai := _tia(cho, Vector3.UP, 3.0)
			if not mai.is_empty():
				_day(st["to_nhen_day"], mai["position"], xe.randf_range(0.18, 0.55), xe.randi_range(0, 3), xe.randf() * PI)
	for c in NhaOngLam.CUA_SO:
		var trong := _vao_phong(c)
		var ngang := Vector3.UP.cross(trong)
		for s: float in [-1.0, 1.0]:
			if xe.randf() < 0.25:
				continue
			var goc: Vector3 = c[0] + trong * 0.05 + ngang * s * c[1] * 0.5 + Vector3.UP * c[2] * 0.5
			var r := xe.randf_range(0.3, 0.55)
			_tam(roi.call(), goc, goc - ngang * s * r, goc - Vector3.UP * r * xe.randf_range(0.7, 1.3), goc - trong * 0.02, 0.06)
	for i: int in [0, 4, 8, 12]:  # giữa các song lan can (BAC trong dung_nha_ong_lam.py)
		var chan := Vector3(1.07, 0.2 * (i + 1), -(1.7 + 0.28 * (i + 0.5)))
		_tam(roi.call(), chan + Vector3(0, 0.84, 0), chan + Vector3(0, 0.45, 0), chan + Vector3(0, 1.04, -0.28), chan, 0.05)
	for ten in st:
		var vl := ShaderMaterial.new()
		vl.shader = preload("res://vat_lieu/to_nhen.gdshader")
		vl.set_shader_parameter(&"anh", load(ANH % ten))
		st[ten].generate_normals()
		var m := MeshInstance3D.new()
		m.mesh = st[ten].commit()
		m.material_override = vl
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(m)


## Tấm tơ ba góc a, b, c (a là đỉnh trên của ảnh), ở giữa võng xuống và lõm về phía ve.
func _tam(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, ve: Vector3, vong: float) -> void:
	const N := 8
	var dai := a.distance_to(b)
	var q := func(i: int, j: int) -> void:
		var u := float(i) / N
		var v := float(j) / N
		var w := 1.0 - u - v
		var giua := minf(1.0, 27.0 * u * v * w)
		var p := a * w + b * u + c * v
		st.set_uv(Vector2(0.5, 0.01) * w + Vector2(0.01, 0.99) * u + Vector2(0.99, 0.99) * v)
		st.set_color(Color(giua, 0, 0))
		st.add_vertex(p + (Vector3.DOWN * 0.1 * dai + (ve - p) * vong) * giua)
	for i in N:
		for j in N - i:
			for k: Vector2i in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, 1)]:
				q.call(i + k.x, j + k.y)
			if i + j < N - 1:
				for k: Vector2i in [Vector2i(1, 0), Vector2i(1, 1), Vector2i(0, 1)]:
					q.call(i + k.x, j + k.y)


func _day(st: SurfaceTool, tren: Vector3, dai: float, cot: int, xoay: float) -> void:
	for g in 2:
		var h := Vector3(0.035, 0, 0).rotated(Vector3.UP, xoay + g * PI / 2.0)
		for j in 5:
			for k: Vector2i in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(1, 1), Vector2i(0, 0), Vector2i(1, 1), Vector2i(0, 1)]:
				var t := (j + k.y) / 5.0
				st.set_uv(Vector2((cot + k.x) * 0.25, t))
				st.set_color(Color(t * 1.6, 0, 0))
				st.add_vertex(tren + h * (k.x * 2 - 1) + Vector3.DOWN * dai * t)


# ---------- Vữa rơi ----------
## Mảng vữa, vôi vụn rơi dưới chân tường. Chỉ để nhìn, không có va chạm.
func _rai_vua() -> void:
	var xe := RandomNumberGenerator.new()
	xe.seed = 2006
	var cho: Array[Transform3D] = []
	for p in PHONG:
		var thap: Vector3 = p[0] + Vector3.DOWN * 1.72
		for _i in 40:
			var a := _tia(thap, Vector3.FORWARD.rotated(Vector3.UP, xe.randf() * TAU), 7.0)
			if a.is_empty():
				continue
			for _k in xe.randi_range(2, 9):  # rơi thành đám: một mảng to kèm vụn
				var lech := Vector3(xe.randfn(0, 0.14), 0, xe.randfn(0, 0.14))
				var san := _tia(a["position"] + a["normal"] * (0.05 + absf(xe.randfn(0, 0.11))) + lech, Vector3.DOWN, 0.7)
				if san.is_empty() or san["normal"].y < 0.9:
					continue
				var co := minf(0.9, 0.07 + 0.09 * pow(xe.randf(), -0.6))
				var b := Basis(Vector3.UP, xe.randf() * TAU) * Basis(Vector3.RIGHT, xe.randfn(0, 0.12))
				cho.append(Transform3D(b.scaled(Vector3.ONE * co), san["position"] + Vector3.UP * 0.004 * co))
	var vl := StandardMaterial3D.new()
	vl.normal_enabled = true
	vl.normal_texture = preload("res://models/tai_ve/poly_haven/textures/clay_plaster/clay_plaster_nor_gl_2k.jpg")
	vl.vertex_color_use_as_albedo = true
	vl.roughness = 0.95
	const KIEU := 5
	for k in KIEU:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.mesh = _manh(xe)
		mm.instance_count = (cho.size() - k + KIEU - 1) / KIEU
		for i in mm.instance_count:
			mm.set_instance_transform(i, cho[i * KIEU + k])
			var s := xe.randf_range(0.6, 1.15)
			mm.set_instance_color(i, ([Color(0.20, 0.175, 0.135), Color(0.115, 0.145, 0.12), Color(0.15, 0.125, 0.10)][xe.randi_range(0, 2)] as Color) * Color(s, s, s))
		var m := MultiMeshInstance3D.new()
		m.multimesh = mm
		m.material_override = vl
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(m)


## Một mảnh vữa méo rộng chừng 12 cm, dày 1,2 cm.
func _manh(xe: RandomNumberGenerator) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	var n := xe.randi_range(6, 9)
	var v: Array[Vector3] = []
	for i in n:
		var g := TAU * (i + xe.randf_range(-0.3, 0.3)) / n
		v.append(Vector3(cos(g) * xe.randf_range(0.035, 0.075), 0, sin(g) * xe.randf_range(0.03, 0.06)))
	var day := Vector3.UP * 0.012
	for i in n:
		var a := v[i]
		var b := v[(i + 1) % n]
		for p: Vector3 in [day, a * 0.92 + day, b * 0.92 + day, a, b, b * 0.92 + day, a, b * 0.92 + day, a * 0.92 + day]:
			st.set_uv(Vector2(p.x, p.z + p.y) * 2.5)
			st.add_vertex(p)
	st.generate_normals()
	st.generate_tangents()
	return st.commit()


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
