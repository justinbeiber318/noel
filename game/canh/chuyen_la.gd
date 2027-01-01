class_name ChuyenLa
extends Node3D
## Chuyện lạ rải rác trong nhà (bản demo). Mỗi chuyện xảy ra một lần, không chặn đường, không xảy ra khi lão đang đuổi,
## đang chơi với Bo hoặc đang có lời thoại. Nằm dưới NhaBayGio nên qua ống kính thì không thấy.
## Chỉ làm căn nhà và lão đáng sợ hơn, không hé gì về sự thật (10_TIEN_DO_VA_DEMO, luật giữ bí mật).

signal xay_ra(ten: StringName)

const ANH := "res://models/tu_dung/anh/%s.png"
const CAY := Vector3(-3.05, 0, -4.55)
const CUA_TRE := Vector3(-0.15, 1.1, -9.9)
## Hai cửa sổ phòng khách nhìn ra sân: giữa kính.
const KINH: Array[Vector3] = [Vector3(-5.8, 1.5, -0.1), Vector3(-3.7, 1.55, -0.1)]
## Đường lăn của quả châu, từ gốc cây ra giữa sảnh.
const LAN: Array[Vector3] = [Vector3(-2.75, 0.045, -4.0), Vector3(-2.45, 0.045, -2.9), Vector3(-1.5, 0.045, -2.55), Vector3(-0.5, 0.045, -2.45)]

## Hai chuyện cách nhau ít nhất ngần này giây.
@export var giay_cach: float = 16.0
## Lão phải ở xa hơn mức này (mét).
@export var xa_lao: float = 5.0
@export var giay_den_sang: float = 3.4

var da: Dictionary[StringName, bool] = {}
var _nghi: float = 6.0
var _trong_nha: float = 0.0
var _chau: MeshInstance3D
var _bong: Array[MeshInstance3D] = []
var _vl_bong := StandardMaterial3D.new()
var _den := OmniLight3D.new()
var _tay: Array[MeshInstance3D] = []
var _ung: Array[Decal] = []
var _tu_ung: ChoTron

@onready var nguoi: NguoiChoi = $"../../NguoiChoi"
@onready var gd: GiaoDien = $"../../GiaoDien"
@onready var kich: KichBanDemo = $"../../KichBan"
@onready var lao: LaoKhang = $"../../Lao"
@onready var nao: NaoAI = $"../../Lao/NaoAI"
@onready var bo: BoTronTim = $"../BoTronTim"
@onready var _canh_cua: Node3D = $"../../CuaTre/Hinh"


func _ready() -> void:
	_dung_chau()
	_dung_den()
	for cho in KINH:
		_dung_tay(cho)
	kich.sang_doan.connect(func(moi: KichBanDemo.Doan) -> void:
		_nghi = maxf(_nghi, 5.0)
		if moi == KichBanDemo.Doan.SAN:
			_in_dau_ung())


# ---------- Dựng ----------
func _qua_cau(r: float, vl: Material) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	var cau := SphereMesh.new()
	cau.radius = r
	cau.height = r * 2.0
	cau.radial_segments = 24 if r > 0.02 else 8
	cau.rings = 12 if r > 0.02 else 4
	m.mesh = cau
	m.material_override = vl
	return m


func _dung_chau() -> void:
	var vl := StandardMaterial3D.new()
	vl.albedo_color = Color(0.42, 0.015, 0.02)
	vl.metallic = 0.75
	vl.roughness = 0.24
	_chau = _qua_cau(0.045, vl)
	var nup := MeshInstance3D.new()
	var tru := CylinderMesh.new()
	tru.top_radius = 0.008
	tru.bottom_radius = 0.01
	tru.height = 0.014
	nup.mesh = tru
	nup.position.y = 0.049
	var vang := StandardMaterial3D.new()
	vang.albedo_color = Color(0.45, 0.34, 0.16)
	vang.metallic = 0.9
	vang.roughness = 0.45
	nup.material_override = vang
	_chau.add_child(nup)
	_chau.position = CAY + Vector3(0.3, 0.95, 0.35)
	add_child(_chau)


## Dây đèn quấn quanh cây: bóng đã tắt từ lâu, chỉ sáng một lần.
func _dung_den() -> void:
	_vl_bong.albedo_color = Color(0.09, 0.02, 0.018)
	_vl_bong.roughness = 0.3
	_vl_bong.emission_enabled = true
	_vl_bong.emission = Color(1.0, 0.1, 0.04)
	_vl_bong.emission_energy_multiplier = 0.0
	for i in 34:
		var k := i / 33.0
		var b := _qua_cau(0.011, _vl_bong)
		var r := lerpf(0.5, 0.07, k)
		b.position = CAY + Vector3(cos(k * 27.0) * r, lerpf(0.55, 2.1, k), sin(k * 27.0) * r)
		b.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(b)
		_bong.append(b)
	_den.light_color = Color(1.0, 0.13, 0.06)
	_den.light_energy = 0.0
	_den.omni_range = 4.5
	_den.shadow_enabled = true
	_den.position = CAY + Vector3(0.25, 1.3, 0.45)
	_den.visible = false
	add_child(_den)


## Bàn tay to in trên kính, phía ngoài.
func _dung_tay(cho: Vector3) -> void:
	var m := MeshInstance3D.new()
	var the := QuadMesh.new()
	the.size = Vector2(0.27, 0.27)
	m.mesh = the
	var vl := StandardMaterial3D.new()
	vl.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	vl.albedo_texture = load(ANH % "dau_tay_tro")
	vl.albedo_color = Color(0.5, 0.07, 0.055, 0.9)
	vl.cull_mode = BaseMaterial3D.CULL_DISABLED
	vl.emission_enabled = true  # kính hắt ánh tuyết ngoài sân, trong nhà tối vẫn nhận ra
	vl.emission_texture = load(ANH % "dau_tay_tro")
	vl.emission_operator = BaseMaterial3D.EMISSION_OP_MULTIPLY
	vl.emission = Color(0.5, 0.025, 0.02)
	m.material_override = vl
	m.position = cho
	m.rotation = Vector3(0, PI, randf_range(-0.3, 0.3))
	m.visible = false
	add_child(m)
	_tay.append(m)


## Lối ủng dính tuyết đi từ cửa trước thẳng tới cái tủ người chơi vừa nấp.
func _in_dau_ung() -> void:
	if not _ung.is_empty() or kich._tu_ghe == null:
		return
	_tu_ung = kich._tu_ghe
	var duong := NavigationServer3D.map_get_path(get_world_3d().navigation_map, Vector3(0, 0, -0.5), _tu_ung.to_global(Vector3(0, 0, 0.62)), true)
	var phe := 1.0
	var du := 0.0
	for i in duong.size() - 1:
		var a := duong[i] * Vector3(1, 0, 1)
		var b := duong[i + 1] * Vector3(1, 0, 1)
		var huong := (b - a).normalized()
		while du < a.distance_to(b):
			_in_mot_dau(a + huong * du + huong.cross(Vector3.UP) * 0.12 * phe, huong, phe)
			phe = -phe
			du += 0.48
		du -= a.distance_to(b)


func _in_mot_dau(cho: Vector3, huong: Vector3, phe: float) -> void:
	var d := Decal.new()
	d.size = Vector3(0.18, 0.12, 0.36)
	d.texture_albedo = load(ANH % "dau_ung")
	d.modulate = Color(0.62, 0.7, 0.78, 0.85)
	d.position = cho
	d.rotation.y = atan2(-huong.x, -huong.z) - 0.12 * phe
	add_child(d)
	_ung.append(d)


# ---------- Lúc nào ----------
func _physics_process(delta: float) -> void:
	_nghi -= delta
	if kich.nha.trong_nha:
		_trong_nha += delta
	if _nghi > 0.0 or not _yen():
		return
	var p := nguoi.global_position
	if p.y > 0.6:  # các chuyện này đều ở tầng trệt
		return
	var khach := p.x < -2.3 and p.z > -6.1
	match kich.doan:
		KichBanDemo.Doan.CHONG_ANH:
			if not da.has(&"chau") and (khach or _trong_nha > 14.0):
				_lam(&"chau", _lan_chau)
			elif da.has(&"chau") and not da.has(&"tran"):
				_lam(&"tran", _buoc_tren_tran)
		KichBanDemo.Doan.SAN:
			if not da.has(&"ung") and not _ung.is_empty() and p.distance_to(_tu_ung.vi_tri_ra()) < 2.2:
				_lam(&"ung", _thay_dau_ung)
			elif not da.has(&"kinh") and TienTrinh.roi(&"d_giay_1") and khach and p.z > -3.6:
				_lam(&"kinh", _vo_kinh)
			elif not da.has(&"cua") and TienTrinh.roi(&"d_khoa") and TienTrinh.roi(&"d_giay_1") and not TienTrinh.roi(&"d_chia") and p.x > -1.85 and p.x < -0.15 and p.distance_to(CUA_TRE) < 4.2:
				_lam(&"cua", _dap_cua)
			elif not da.has(&"den") and TienTrinh.roi(&"d_giay_2") and khach and p.distance_to(CAY) < 4.5:
				_lam(&"den", _den_tu_sang)


func _yen() -> bool:
	if nguoi.khoa or nguoi.dang_tron() or nguoi.may.dang_giu or bo.dang_choi or not kich.nha.trong_nha or gd.dang_noi():
		return false
	return not lao.hoat_dong or (nao.trang_thai in [NaoAI.TrangThai.TUAN_TRA, NaoAI.TrangThai.NGHI] and lao.global_position.distance_to(nguoi.global_position) > xa_lao)


## HuVat (chuột, nồi rơi...) hỏi chung ở đây để hai bên không hù chồng lên nhau.
func den_luot() -> bool:
	return _nghi <= 0.0 and _yen()


func nghi_it_nhat(giay: float) -> void:
	_nghi = maxf(_nghi, giay)


func _lam(ten: StringName, viec: Callable) -> void:
	da[ten] = true
	_nghi = giay_cach
	xay_ra.emit(ten)
	viec.call()


func _cho(giay: float) -> void:
	await get_tree().create_timer(giay, false).timeout


# ---------- Các chuyện ----------
## Quả châu đỏ rụng khỏi cây thông, nảy rồi lăn qua cửa ra giữa sảnh, như có ai đẩy.
func _lan_chau() -> void:
	var t := create_tween()
	t.tween_property(_chau, "position:y", 0.045, 0.42).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	t.tween_callback(func() -> void: AmThanh.phat_tai(_chau, "chau_lan", _chau.global_position, 4.0, 5.0))
	for cao: float in [0.2, 0.07]:
		t.tween_property(_chau, "position:y", 0.045 + cao, 0.16).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
		t.tween_property(_chau, "position:y", 0.045, 0.16).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	await t.finished
	var lan := Curve3D.new()
	lan.add_point(_chau.position)
	for cho in LAN:
		lan.add_point(cho)
	var dai := lan.get_baked_length()
	var di := create_tween()
	di.tween_method(func(k: float) -> void:
		var cu := _chau.position
		_chau.position = lan.sample_baked(k * dai)
		var buoc := _chau.position - cu
		if buoc.length() > 0.0005:
			_chau.rotate(Vector3.UP.cross(buoc).normalized(), buoc.length() / 0.045), 0.0, 1.0, 4.6).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)


## Năm bước ủng nặng trên trần, đi từ phòng khách ra ngay trên đầu rồi dừng.
func _buoc_tren_tran() -> void:
	var toi := nguoi.global_position
	for i in 5:
		var k := i / 4.0
		AmThanh.phat_tai(self, "buoc_lao_go_%d" % (1 + i % 4), Vector3(lerpf(toi.x - 4.5, toi.x, k), 3.5, toi.z), 7.0, 5.0, 0.04, AmThanh.KENH_TUONG)
		await _cho(0.78)
	await _cho(0.9)
	AmThanh.phat_tai(self, "go_ket", Vector3(toi.x, 3.3, toi.z), 2.0, 4.0)


func _thay_dau_ung() -> void:
	AmThanh.phat(self, "tim", -4.0)
	gd.thoai("c1_43_ha")


## Hai bàn tay vỗ vào kính từ ngoài sân, để lại dấu đỏ. Im một lúc, đèn pin tắt: trong kính có bóng người cháy
## ngay sau lưng An, mỗi lần chớp một gần. An quay phắt lại thì không có ai. Nó ở trong nhà, không phải ngoài sân.
func _vo_kinh() -> void:
	var gan := 0 if nguoi.global_position.distance_to(KINH[0]) < nguoi.global_position.distance_to(KINH[1]) else 1
	var manh := linear_to_db(maxf(0.001, CaiDat.am_luong_hu))
	for i: int in [1 - gan, gan]:
		AmThanh.phat_tai(self, "vo_kinh", KINH[i], manh + (2.0 if i == gan else -3.0), 6.0, 0.05)
		_tay[i].visible = true
		nguoi.rung(0.4 if i == gan else 0.15, 0.3)
		await _cho(1.3)
	gd.thoai("c1_44_ha")
	await _cho(1.5)
	# Trong lúc đó đã chơi với Bo, đọc giấy, chui tủ, bị bắt hay đi khỏi phòng thì thôi, không giằng người chơi
	if nguoi.khoa or nguoi.dang_tron() or nguoi.may.dang_giu or bo.dang_choi or gd.dang_doc or nguoi.global_position.distance_to(KINH[gan]) > 5.0:
		return
	var b := kich.nha.bong_ma
	var giua := KINH[gan] + Vector3(0.26, 0.02, 0.0)  # lệch khỏi dấu tay
	var den_cu := nguoi.den_sang
	nguoi.khoa = true
	CanhBat.quay_mat_ve(nguoi, giua, 0.35)
	AmThanh.phat(self, "den_chap", -8.0)
	nguoi.dat_den(false)
	await _cho(0.9)
	# Bóng trong kính là hình đặt phía ngoài, đúng hướng mắt nhìn qua ô cửa
	var mat := nguoi.mat.global_position
	var huong := (giua - mat).normalized()
	for xa: float in [1.5, 0.8, 0.3]:
		b.vl.set_shader_parameter(&"sang", 9.0)
		b.vl.set_shader_parameter(&"mat_sang", 0.7)
		b.hien_dau(giua + huong * xa + Vector3.DOWN * 0.04, mat, 0.12)
		b.dau.scale = Vector3.ONE * (1.9 if xa < 0.5 else 1.4)
		b.roi(giua + huong * (xa - 0.22) + Vector3(0.12, 0.3, 0.02), 1.3, 0.75)  # tầm ngắn, không hắt vào rèm
		AmThanh.phat_tai(self, "tho_lao", nguoi.mat.to_global(Vector3(0.1, 0, 0.4)), -2.0, 1.2)
		await _cho(0.75 if xa > 0.5 else 0.55)
		if xa > 0.5:
			b.tat()
			await _cho(0.3)
	AmThanh.phat(self, "gao_bo", manh - 4.0)
	nguoi.rung(1.0, 0.5)
	await _cho(0.3)
	CanhBat.quay_mat_ve(nguoi, mat - huong * 2.0 + Vector3.DOWN * 0.15, 0.24)
	await _cho(0.12)
	b.tat()
	await _cho(0.5)
	nguoi.dat_den(den_cu)
	await _cho(0.9)
	nguoi.khoa = false
	gd.thoai("c1_78_ha")


## Cửa phòng trẻ em bị đập từ bên trong, rồi im, rồi có tiếng nín cười sau cánh cửa.
func _dap_cua() -> void:
	var goc := _canh_cua.position
	for giay: float in [0.5, 0.34, 0.2, 0.2, 0.2, 0.0]:
		AmThanh.phat_tai(self, "dap_cua", CUA_TRE, 3.0, 5.0, 0.06)
		nguoi.rung(0.14, 0.2)
		var t := create_tween()
		t.tween_property(_canh_cua, "position", goc + Vector3(-0.012, 0, 0), 0.03)
		t.tween_property(_canh_cua, "position", goc, 0.09)
		await _cho(maxf(giay, 0.13))
	await _cho(1.5)
	AmThanh.phat_tai(self, "cuoi_gan", CUA_TRE + Vector3(0.3, -0.3, 0), 2.0, 2.5)
	await _cho(1.4)
	gd.thoai("c1_45_ha")


## Cây thông khô tự sáng đèn trong căn nhà không có điện, rồi tắt ngấm.
func _den_tu_sang() -> void:
	AmThanh.phat_tai(self, "den_chap", CAY + Vector3.UP, 8.0, 5.0)
	_den.visible = true
	var t := create_tween()
	t.tween_method(_sang_den, 0.0, 1.0, 0.5)
	t.tween_interval(giay_den_sang)
	t.tween_method(_sang_den, 1.0, 0.0, 1.1)
	await _cho(1.6)
	gd.thoai("c1_46_ha")
	await t.finished
	_den.visible = false
	AmThanh.phat_tai(self, "cong_tac", CAY + Vector3.UP, 6.0)


func _sang_den(k: float) -> void:
	_vl_bong.emission_energy_multiplier = 5.0 * k
	_den.light_energy = 0.9 * k
