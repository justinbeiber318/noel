class_name HuVat
extends Node3D
## Đồ vật hù trong nhà (bản demo): chuột chạy ngang, châu thông rụng, nồi rơi, ghế bập bênh tự đưa, bóng chạy cuối hành lang,
## hơi thở sau gáy, và tiếng động vu vơ ở phòng khác. Chung giờ nghỉ với ChuyenLa.
## Lão không nghe các tiếng này, nên người chơi không bị phạt vì chúng.

signal xay_ra(ten: StringName)

const DO := preload("res://models/tu_dung/do_hu.glb")
const CHO_GHE := Vector3(-6.72, 0, -0.78)
const CHO_NOI := Vector3(-7.0, 0.89, -7.75)
const CUOI := Vector3(-1.0, 0.62, -12.9)
const LOP_TUONG: int = 1
## Tiếng vu vơ: [tên, chỗ phát, to (dB), nghe qua tường]. Không dùng tiếng ủng hay chuông, kẻo lẫn với lão.
const TIENG: Array[Array] = [
	["bat_vo", Vector3(-6.9, 0.9, -8.6), 2.0, true], ["go_ket", Vector3(-4.8, 3.2, -3.0), 3.0, true], ["tu", Vector3(-3.3, 1.0, -5.9), 0.0, true],
	["buoc_tre", Vector3(-4.5, 3.3, -8.0), 4.0, true], ["cuoi_1", Vector3(1.9, 1.0, -10.5), -2.0, true], ["go_tuong", Vector3(-1.9, 1.2, -11.5), 0.0, true],
]

## Chuột ra nhiều nhất ngần này lần, mỗi lần cách nhau giay_chuot giây và ở chỗ khác.
@export var so_chuot: int = 3
@export var giay_chuot: float = 55.0
@export var chuot_chay: float = 3.0
## Sau mỗi cú hù thì cả ChuyenLa lẫn HuVat nghỉ ngần này giây.
@export var giay_cach: float = 14.0
@export var giay_tieng_it: float = 22.0
@export var giay_tieng_nhieu: float = 40.0
@export var goc_ghe: float = 0.11

var da: Dictionary[StringName, int] = {}
var _cho_chuot: float = 16.0
var _noi_chuot := Vector3.INF
var _cho_tieng: float = 30.0
var _tieng_cu: int = -1
var _chuot: Node3D
var _duong_cu := Vector3.ZERO
var _noi := RigidBody3D.new()
var _ghe := Node3D.new()
var _ghe_dua := false
var _gio_ghe: float = 0.0
var _bien_ghe: float = 0.0
var _chau: Array[RigidBody3D] = []
var _bong := Decal.new()

@onready var nguoi: NguoiChoi = $"../../NguoiChoi"
@onready var gd: GiaoDien = $"../../GiaoDien"
@onready var kich: KichBanDemo = $"../../KichBan"
@onready var la: ChuyenLa = $"../ChuyenLa"


func _ready() -> void:
	var do_ := DO.instantiate()
	_chuot = _lay(do_, "chuot")
	add_child(_chuot)
	_chuot.visible = false
	_dung_mat_chuot()
	_dung_ghe(_lay(do_, "ghe_bap_benh"))
	_dung_noi(_lay(do_, "noi"))
	do_.free()
	_dung_chau()
	_bong.texture_albedo = load("res://models/tu_dung/anh/bong_chay.png")
	_bong.size = Vector3(0.95, 0.5, 1.2)
	_bong.rotation.x = PI / 2.0
	_bong.position = CUOI
	_bong.visible = false
	add_child(_bong)


# ---------- Dựng ----------
func _lay(goc: Node, ten: String) -> MeshInstance3D:
	var m := goc.find_child(ten, true, false) as MeshInstance3D
	m.get_parent().remove_child(m)
	m.owner = null
	for i in m.mesh.get_surface_count():
		var vl := "res://vat_lieu/%s.tres" % m.mesh.surface_get_material(i).resource_name
		if ResourceLoader.exists(vl):
			m.set_surface_override_material(i, GanVatLieu.lam_cu(load(vl) as Material, m.mesh.surface_get_material(i).resource_name) if ten != "chuot" else load(vl) as Material)
	return m


## Mắt chuột hắt lại ánh đèn pin, thêm quầng sáng rất nhẹ để lông không chìm vào sàn tối.
func _dung_mat_chuot() -> void:
	var vl := StandardMaterial3D.new()
	vl.albedo_color = Color(0.2, 0.02, 0.01)
	vl.emission_enabled = true
	vl.emission = Color(1.0, 0.3, 0.12)
	vl.emission_energy_multiplier = 3.0
	for phe: float in [-1.0, 1.0]:
		var mat := la._qua_cau(0.0045, vl)
		mat.position = Vector3(0.021 * phe, 0.061, -0.206)
		_chuot.add_child(mat)
	var quang := OmniLight3D.new()
	quang.light_color = Color(0.8, 0.86, 1.0)
	quang.light_energy = 0.3
	quang.omni_range = 0.9
	quang.position = Vector3(0, 0.45, 0)
	_chuot.add_child(quang)


func _dung_ghe(hinh: MeshInstance3D) -> void:
	_ghe.position = CHO_GHE
	_ghe.rotation.y = -2.3  # lưng vào góc, mặt ra giữa phòng
	add_child(_ghe)
	_ghe.add_child(hinh)
	var than := StaticBody3D.new()
	than.add_to_group(&"nguon_duong_di")
	var hop := BoxShape3D.new()
	hop.size = Vector3(0.62, 0.95, 0.72)
	var vo := CollisionShape3D.new()
	vo.shape = hop
	vo.position.y = 0.475
	than.add_child(vo)
	than.position = CHO_GHE
	than.rotation.y = _ghe.rotation.y
	add_child(than)


## Vật rơi: va vào nhà nhưng không cản người hay lão.
func _vat_roi(b: RigidBody3D, khoi: Shape3D, nang: float, cho: Vector3) -> void:
	var vo := CollisionShape3D.new()
	vo.shape = khoi
	b.add_child(vo)
	b.collision_layer = 0
	b.collision_mask = LOP_TUONG
	b.mass = nang
	b.freeze = true
	b.continuous_cd = true
	b.position = cho
	add_child(b)


func _dung_noi(hinh: MeshInstance3D) -> void:
	hinh.position.y = -0.09
	_noi.add_child(hinh)
	var tru := CylinderShape3D.new()
	tru.radius = 0.095
	tru.height = 0.18
	_vat_roi(_noi, tru, 0.9, CHO_NOI + Vector3.UP * 0.09)


func _dung_chau() -> void:
	for i in 7:
		var vl := StandardMaterial3D.new()
		vl.albedo_color = [Color(0.42, 0.3, 0.12), Color(0.35, 0.02, 0.02), Color(0.3, 0.34, 0.36)][i % 3]
		vl.metallic = 0.75
		vl.roughness = 0.3
		var b := RigidBody3D.new()
		var r := 0.03 + 0.004 * (i % 3)
		b.add_child(la._qua_cau(r, vl))
		var cau := SphereShape3D.new()
		cau.radius = r
		b.physics_material_override = PhysicsMaterial.new()
		b.physics_material_override.bounce = 0.45
		b.angular_damp = 1.2
		b.linear_damp = 0.25
		var g := 0.5 + i * 0.75
		_vat_roi(b, cau, 0.05, ChuyenLa.CAY + Vector3(cos(g) * 0.5, 0.55 + 0.08 * i, sin(g) * 0.5))
		_chau.append(b)


# ---------- Lúc nào ----------
func _physics_process(delta: float) -> void:
	_cho_chuot -= delta
	_cho_tieng -= delta
	_dua_ghe(delta)
	if not kich.doan in [KichBanDemo.Doan.CHONG_ANH, KichBanDemo.Doan.SAN] or not la.den_luot():
		return
	var p := nguoi.global_position
	var san := kich.doan == KichBanDemo.Doan.SAN
	var tret := p.y < 0.6
	var khach := tret and p.x < -2.3 and p.z > -6.1
	var hanh_lang := tret and p.x > -1.77 and p.x < -0.23 and p.z < -8.0 and p.z > -10.5
	if not da.has(&"bong") and hanh_lang and nguoi.den_sang and _dang_nhin(CUOI, 0.9):
		_lam(&"bong", _bong_chay)
	elif not da.has(&"ghe") and khach and p.distance_to(CHO_GHE) > 2.2 and not _dang_nhin(CHO_GHE + Vector3.UP * 0.5, 0.35):
		_lam(&"ghe", _ghe_tu_dua)
	elif san and not da.has(&"noi") and tret and p.x < -2.5 and p.z < -6.5 and p.distance_to(CHO_NOI) > 1.8:
		_lam(&"noi", _noi_roi)
	elif san and not da.has(&"rung") and TienTrinh.roi(&"d_giay_1") and khach and p.distance_to(ChuyenLa.CAY) < 2.6:
		_lam(&"rung", _chau_rung)
	elif san and not da.has(&"gay") and TienTrinh.roi(&"d_khoa") and nguoi.den_sang:
		_lam(&"gay", _tho_sau_gay)
	elif _cho_chuot <= 0.0 and (tret or p.y > 3.0) and da.get(&"chuot", 0) < so_chuot and p.distance_to(_noi_chuot) > 3.0:
		var duong := _duong_chuot()
		if not duong.is_empty():
			_cho_chuot = giay_chuot
			_noi_chuot = p
			_lam(&"chuot", _chuot_chay.bind(duong))
		else:
			_cho_chuot = 0.3
	elif _cho_tieng <= 0.0:
		_tieng_vu_vo()


func _lam(ten: StringName, viec: Callable) -> void:
	da[ten] = da.get(ten, 0) + 1
	la.nghi_it_nhat(giay_cach)
	_cho_tieng = maxf(_cho_tieng, 10.0)
	xay_ra.emit(ten)
	viec.call()


func _cho(giay: float) -> void:
	await get_tree().create_timer(giay, false).timeout


func _dang_nhin(diem: Vector3, cos_goc: float) -> bool:
	return (diem - nguoi.mat.global_position).normalized().dot(-nguoi.mat.global_basis.z) > cos_goc


func _noi_nho(ma: String) -> void:
	if not gd.dang_noi() and not nguoi.khoa:
		gd.thoai(ma)


# ---------- Chuột ----------
## Đường chạy cắt ngang trước mặt, từ chân vách này sang chân vách kia: [đầu, giữa tầm mắt, cuối]. Rỗng nếu chỗ này không có đường đẹp.
## Lần cuối thì từ trong tối lao thẳng vào chân người chơi.
func _duong_chuot() -> Array[Vector3]:
	var san := Vector3.UP * (3.2 if nguoi.global_position.y > 2.0 else 0.0)
	var p := nguoi.global_position * Vector3(1, 0, 1) + san
	var truoc := (-nguoi.global_basis.z * Vector3(1, 0, 1)).normalized()
	if da.get(&"chuot", 0) == so_chuot - 1:
		var den := _tia(p + Vector3.UP * 0.07, p + Vector3.UP * 0.07 + truoc * 6.0)
		var dai: float = (den.position as Vector3).distance_to(p) if not den.is_empty() else 6.0
		if dai > 2.8:
			var lech := truoc.cross(Vector3.UP) * 0.12
			return [p + truoc * (dai + 0.2), p + truoc * 0.5 + lech, p - truoc * 2.2 + lech]
	# Nhìn ngang thì chạy ở xa, nhìn xuống thì chạy gần, để luôn lọt vào nửa dưới màn hình
	var cui := deg_to_rad(21.0) - nguoi.dau.rotation.x
	for xa: float in [clampf(1.6 / tan(clampf(cui, 0.35, 1.2)), 1.7, 3.2), 2.4, 1.8]:
		var giua := p + truoc * xa + Vector3.UP * 0.07
		if not _tia(p + Vector3.UP * 0.07, giua).is_empty():
			continue
		var ngang := truoc.cross(Vector3.UP)
		var a := _tia(giua, giua - ngang * 4.5)
		var b := _tia(giua, giua + ngang * 4.5)
		if a.is_empty() or b.is_empty() or (a.position as Vector3).distance_to(b.position) < 1.1:
			continue
		var ra: Array[Vector3] = [(a.position - ngang * 0.3) * Vector3(1, 0, 1) + san, (b.position + ngang * 0.3) * Vector3(1, 0, 1) + san]
		if randf() < 0.5:
			ra.reverse()
		ra.insert(1, giua * Vector3(1, 0, 1) + san)
		return ra
	return []


func _tia(a: Vector3, b: Vector3) -> Dictionary:
	return get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(a, b, LOP_TUONG, [nguoi.get_rid()]))


## Lần thứ hai nó khựng lại giữa đường, quay mặt nhìn người chơi rồi mới vụt đi.
func _chuot_chay(duong: Array[Vector3]) -> void:
	var lan: int = da[&"chuot"]
	_duong_cu = duong[1]
	var dai_dau := duong[0].distance_to(duong[1])
	var dai := dai_dau + duong[1].distance_to(duong[2])
	var giua := dai_dau / dai
	var chay := func(k: float) -> void:
		var i := 0 if k < giua else 1
		var huong := duong[i + 1] - duong[i]
		var goc := atan2(-huong.x, -huong.z)
		_chuot.position = duong[i].lerp(duong[i + 1], k / giua if i == 0 else (k - giua) / (1.0 - giua)) + Vector3.UP * absf(sin(k * dai * 22.0)) * 0.012
		_chuot.rotation = Vector3(sin(k * dai * 22.0) * 0.07, goc + sin(k * dai * 11.0) * 0.1, 0)
	chay.call(0.0)
	_chuot.visible = true
	AmThanh.phat_tai(_chuot, "chuot", duong[0], 7.0, 4.0, 0.06)
	nguoi.rung(0.16, 0.25)
	var t := create_tween()
	if lan == 2:
		t.tween_method(chay, 0.0, giua, dai_dau / chuot_chay)
		t.tween_callback(func() -> void:
			var toi := nguoi.global_position - _chuot.position
			_chuot.rotation = Vector3(0, atan2(-toi.x, -toi.z), 0))
		t.tween_interval(0.9)
		t.tween_callback(func() -> void: AmThanh.phat_tai(_chuot, "chuot", _chuot.global_position, 5.0, 4.0, 0.1))
		t.tween_method(chay, giua, 1.0, (dai - dai_dau) / (chuot_chay * 1.3))
	else:
		t.tween_method(chay, 0.0, 1.0, dai / chuot_chay)
		if lan == so_chuot:
			t.parallel().tween_callback(nguoi.rung.bind(0.35, 0.35)).set_delay(dai_dau * 0.85 / chuot_chay)
	await t.finished
	_chuot.visible = false
	if lan == 1:
		await _cho(0.7)
		_noi_nho("c1_47_ha")


# ---------- Rơi, rụng ----------
func _noi_roi() -> void:
	_noi.freeze = false
	_noi.apply_impulse(Vector3(1.35, 0.25, 0.1), Vector3(0, 0.05, 0))
	await _cho(0.42)
	AmThanh.phat_tai(self, "noi_roi", _noi.global_position, 6.0, 5.0)
	nguoi.rung(0.22, 0.3)


## Cây thông rùng mình, cả loạt châu rụng xuống lăn ra sàn.
func _chau_rung() -> void:
	AmThanh.phat_tai(self, "go_ket", ChuyenLa.CAY + Vector3.UP, 2.0)
	await _cho(0.35)
	for i in _chau.size():
		var b := _chau[i]
		var ra := (b.position - ChuyenLa.CAY) * Vector3(1, 0, 1)
		b.freeze = false
		b.apply_central_impulse(ra.normalized() * randf_range(0.02, 0.05))
		if i % 2 == 0:
			get_tree().create_timer(0.35, false).timeout.connect(AmThanh.phat_tai.bind(b, "chau_lan", b.global_position, 0.0, 4.0, 0.12))
		await _cho(randf_range(0.06, 0.24))
	await _cho(1.4)
	_noi_nho("c1_48_ha")


# ---------- Ghế ----------
## Bắt đầu đưa lúc người chơi không nhìn: nghe kẽo kẹt, quay lại thì thấy. Lại gần thì nó dừng phắt.
func _ghe_tu_dua() -> void:
	_ghe_dua = true
	_gio_ghe = 0.0


func _dua_ghe(delta: float) -> void:
	if not _ghe_dua:
		_bien_ghe = move_toward(_bien_ghe, 0.0, delta * 0.5)
	else:
		_bien_ghe = move_toward(_bien_ghe, goc_ghe, delta * 0.07)
		var truoc := floori(_gio_ghe / 1.9)
		_gio_ghe += delta
		if floori(_gio_ghe / 1.9) != truoc:
			AmThanh.phat_tai(self, "ghe_bap", CHO_GHE + Vector3.UP * 0.2, 9.0, 4.0, 0.05)
		var gan := nguoi.global_position.distance_to(CHO_GHE) < 1.7
		if gan or _gio_ghe > 40.0:
			_ghe_dua = false
			if gan:
				_noi_nho("c1_50_ha")
	_ghe.rotation.x = sin(_gio_ghe * TAU / 1.9) * _bien_ghe


# ---------- Bóng, hơi thở, tiếng vu vơ ----------
## Chỉ là bóng đổ trên vách cuối hành lang, không thấy ai.
func _bong_chay() -> void:
	_bong.visible = true
	for i in 6:
		get_tree().create_timer(i * 0.16, false).timeout.connect(AmThanh.phat_tai.bind(self, "buoc_tre_%d" % (1 + i % 3), Vector3(-1.7 + i * 0.28, 0.1, -12.6), 6.0, 5.0, 0.05))
	var t := create_tween()
	t.tween_method(func(k: float) -> void:
		_bong.position.x = lerpf(-1.95, 0.0, k)
		_bong.position.y = CUOI.y + absf(sin(k * 12.0)) * 0.03
		_bong.modulate.a = smoothstep(0.0, 0.12, k) * smoothstep(1.0, 0.88, k), 0.0, 1.0, 0.95)
	await t.finished
	_bong.visible = false


func _tho_sau_gay() -> void:
	AmThanh.phat(self, "den_chap", -8.0)
	nguoi.co_den = false
	if not CaiDat.giam_nhap_nhay:
		for giay: float in [0.2, 0.3]:
			nguoi.dat_den(not nguoi.den_sang)
			await _cho(giay)
	nguoi.dat_den(false)
	await _cho(0.55)
	AmThanh.phat_tai(self, "tho_lao", nguoi.mat.to_global(Vector3(0.16, -0.02, 0.28)), 1.0, 1.0)
	await _cho(1.5)
	nguoi.co_den = true
	if not nguoi.dang_tron():
		nguoi.dat_den(true)
	await _cho(0.5)
	_noi_nho("c1_49_ha")


## Một tiếng động ở phòng khác, đủ xa để không biết là gì.
func _tieng_vu_vo() -> void:
	_cho_tieng = randf_range(giay_tieng_it, giay_tieng_nhieu)
	var chon: Array[int] = []
	for i in TIENG.size():
		if i != _tieng_cu and (TIENG[i][1] as Vector3).distance_to(nguoi.global_position) > 4.0:
			chon.append(i)
	if chon.is_empty():
		return
	_tieng_cu = chon.pick_random()
	var x := TIENG[_tieng_cu]
	la.nghi_it_nhat(4.0)
	xay_ra.emit(&"tieng")
	da[&"tieng"] = da.get(&"tieng", 0) + 1
	var kenh := AmThanh.KENH_TUONG if x[3] else AmThanh.KENH
	if x[0] != "buoc_tre":
		AmThanh.phat_tai(self, x[0], x[1], x[2], 5.0, 0.08, kenh)
		return
	for i in 8:  # chân trẻ con chạy một mạch trên trần
		AmThanh.phat_tai(self, "buoc_tre_%d" % (1 + i % 3), (x[1] as Vector3) + Vector3(i * 0.35, 0, 0), x[2], 5.0, 0.06, kenh)
		await _cho(0.15)
