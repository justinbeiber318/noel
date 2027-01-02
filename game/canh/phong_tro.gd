class_name PhongTro
extends Node3D
## Mở đầu, 11:07 sáng 24/12: Hạ An nghe chuông, mở mắt trên giường, ngồi vào laptop đọc tin nhắn, lấy máy ảnh rồi đi.
## Theo 07_KICH_BAN, cảnh 1 và 2.

const NHA := "res://canh/nha_ong_lam.tscn"
const ANH_TRAI := "res://models/tu_dung/anh/trai_cu.jpg"
const CHO_DUNG := Vector3(1.8, 0.02, -2.75)
const TRUOC_BAN_THO := Vector3(1.0, 1.7, -1.62)
## Chỗ kẻ mũ đỏ đứng trong kính: cuối phòng, rồi sát sau vai.
const CHO_XA := Vector3(2.75, 0.02, -1.28)
const CHO_GAN := Vector3(1.62, 0.02, -1.38)
const MAN_RONG := Vector2(0.348, 0.2175)
const BAN_THO := "c0_08_ha"
const GIAY := "res://models/tu_dung/anh/giay/%s.jpg"
## Vật xem được: [mã thoại, tâm, cỡ, ảnh tờ giấy phóng to nếu có]. Mã không bắt đầu bằng c0 thì không có thoại.
const XEM: Array[Array] = [
	["c0_16_ha", Vector3(3.22, 1.42, 0.0), Vector3(0.18, 0.24, 0.12), "tien_phong"],
	["c0_17_ha", Vector3(2.06, 0.76, -0.52), Vector3(0.26, 0.08, 0.26), "phieu_thu"],
	["c0_18_ha", Vector3(0.58, 1.0, -3.25), Vector3(0.1, 0.3, 0.26), "lich_truyen"],
	["c0_19_ha", Vector3(3.36, 1.86, -3.1), Vector3(0.1, 0.5, 0.66), "giay_khen"],
	["c0_20_ha", Vector3(2.06, 0.55, -4.05), Vector3(0.36, 0.22, 0.34)],
	["c0_21_ha", Vector3(1.88, 0.82, -0.48), Vector3(0.12, 0.24, 0.12)],
	["bao_cu", Vector3(3.36, 1.42, -4.55), Vector3(0.1, 0.46, 0.46), "bao_cu"],
	["lich", Vector3(1.43, 1.62, 0.0), Vector3(0.22, 0.3, 0.1), "lich"],
	[BAN_THO, Vector3(0.18, 1.58, -1.62), Vector3(0.38, 0.5, 0.78)],
]
const SEP: Array = [
	["nho", "11:02"], ["nho", "11:04"], ["nho", "11:06"], ["san", "sep_01"], ["san", "sep_02"],
	["dung", 1.2], ["toi", "sep_03"], ["dung", 0.6], ["toi", "sep_04"], ["toi", "sep_05"],
	["chon", "chon_01a", "chon_01b", "chon_01c"],
	["neu", {"chon_01a": "sep_06a", "chon_01b": "sep_06", "chon_01c": "sep_06b"}],
	["toi", "sep_07"], ["toi", "sep_07a"], ["anh", ANH_TRAI, "dt_anh"], ["toi", "sep_08"], ["toi", "sep_08a"], ["toi", "sep_09"],
	["toi", "sep_10"], ["toi", "sep_11"], ["toi", "sep_12"],
	["chon", "chon_02"],
	["ngap", 1.6], ["dung", 1.3], ["toi", "sep_13"], ["toi", "sep_13a"], ["dung", 1.0],
]
const ME: Array = [["thoai", ["c0_01_me", "c0_02_me", "c0_03_me", "c0_04_me"]]]

## Giữ phím bao lâu thì châm xong ba nén hương.
@export var giay_cham: float = 1.8

## Bỏ qua bảng đầu khi vừa bấm chơi lại.
static var vao_thang := false

var dang_ngoi := false
var co_may := false
var da_thap := false
var may_tinh := MayTinh.new()
var _bam := false
var _da_doc := false  # đã đọc hết tin trên laptop
var _bat_dau := false
var _co_ban_luu := false
var _mat := Camera3D.new()
var _mi := ColorRect.new()
var _nguc: float = 0.0
var _rung: float = 0.0
var _rung_tat: float = 0.0  # mỗi giây bớt đi ngần này; 0 là giữ nguyên
var _goc_rung := Vector3.ZERO
var _tay_huong := TayThapHuong.new()
var _dang_ngon := false

@onready var nguoi: NguoiChoi = $NguoiChoi
@onready var huong: ThapHuong = $BanTho/ThapHuong
@onready var gd: GiaoDien = $GiaoDien
@onready var _khung: SubViewport = $Khung
@onready var _man: MeshInstance3D = $Laptop/Man
@onready var _vat_laptop: VatTuongTac = $Laptop/Dung
@onready var _vat_may: VatTuongTac = $MayAnhHan/Dung
@onready var _cua: VatTuongTac = $Cua


func _ready() -> void:
	TienTrinh.dung_ban_demo()
	SoTay.xoa()
	AmThanh.dung_kenh()
	AmThanh.trong_nha(true)
	$TiengHem.stream = AmThanh.lay_lap("hem_ngay")
	$TiengHem.bus = AmThanh.KENH_NEN
	$TiengHem.play()
	_dung_man()
	_dung_mi_mat()
	add_child(_mat)
	_mat.add_child(_tay_huong)
	for x: Array in XEM:
		_them_vat(x)
	nguoi.nham_vao.connect(gd.nham)
	nguoi.dang_giu.connect(gd.giu)
	nguoi.san_cung = true
	nguoi.co_may = false
	nguoi.may.tu_net = true
	nguoi.khoa = true
	nguoi.dat_cho(Transform3D(Basis(Vector3.UP, PI), CHO_DUNG))
	for doi: Array in [[_vat_laptop, "pt_mo_may"], [_vat_may, "pt_may_anh"], [_cua, "pt_ra_cua"]]:
		doi[0].loi_nhac = tr(doi[1])
		doi[0].cho_dung(false)
	_vat_laptop.da_dung.connect(func(_v: VatTuongTac, _n: NguoiChoi) -> void: _ngoi_may())
	_vat_may.da_dung.connect(func(_v: VatTuongTac, _n: NguoiChoi) -> void: _lay_may())
	_cua.da_dung.connect(func(_v: VatTuongTac, _n: NguoiChoi) -> void: _ra_cua())
	gd.tiep_tuc.connect(_tiep_tuc)
	gd.bat_dau_moi.connect(func() -> void:
		vao_thang = true
		gd.dong_bang()
		get_tree().reload_current_scene())
	gd.hien_tam(false)
	if vao_thang:
		vao_thang = false
		_tiep_tuc()
		return
	_co_ban_luu = TienTrinh.doc_tep()
	gd.mo_bang(tr("ui_ten_game").to_upper(), tr("ui_canh_bao"), tr("ui_choi_tiep" if _co_ban_luu else "ui_vao_nha"), _co_ban_luu)


func _tiep_tuc() -> void:
	gd.dong_bang()
	if _co_ban_luu:
		NhaOngLam.tu_phong_tro = true
		get_tree().change_scene_to_file(NHA)
	elif not _bat_dau:
		_bat_dau = true
		TienTrinh.lam_moi(Transform3D(Basis.IDENTITY, NhaOngLam.CHO_BAT_DAU))
		_thuc_day()
	elif dang_ngoi:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _process(delta: float) -> void:
	_nguc += delta
	if _mat.current and not dang_ngoi:  # hơi thở, đầu còn nặng
		_mat.h_offset = sin(_nguc * 0.7) * 0.003
		_mat.v_offset = sin(_nguc * 1.6) * 0.005
	_lac(delta)
	if _dang_ngon:
		huong.giu_ngon()


# ---------- Thức dậy ----------
func _thuc_day() -> void:
	var mi: ShaderMaterial = _mi.material
	_dat_mat(Vector3(2.86, 0.68, -4.02), 1.42, 0.1)
	_mat.fov = 70.0
	_mat.make_current()
	_mi.visible = true
	await gd.man_den(1.0, 0.01)
	var chuong := AudioStreamPlayer3D.new()
	chuong.stream = AmThanh.lay_lap("chuong_dt")
	chuong.volume_db = -4.0
	add_child(chuong)
	chuong.global_position = Vector3(2.14, 0.47, -3.92)
	chuong.play()
	await get_tree().create_timer(2.6, false).timeout
	gd.man_den(0.0, 0.3)
	# Hé, sụp, rồi mở hẳn
	var t := create_tween().set_trans(Tween.TRANS_SINE)
	for nac: Array in [[0.22, 0.9], [0.05, 0.5], [0.5, 0.8], [0.12, 0.28], [0.12, 0.3], [1.0, 1.3]]:
		t.tween_property(mi, "shader_parameter/mo", nac[0], nac[1])
	create_tween().tween_property(mi, "shader_parameter/nhoe", 0.0, 6.0).set_trans(Tween.TRANS_SINE)
	await t.finished
	gd.nhac(tr("pt_day"))
	await _doi_bam()
	gd.nhac("")
	AmThanh.phat(self, "vai", -8.0)  # tiếng chăn
	# Chống tay ngồi dậy, liếc điện thoại, rồi nhìn sang laptop
	await _dua_mat(Vector3(2.8, 1.12, -3.72), 0.05, 0.0, PI + 0.05, 1.5)
	await _dua_mat(Vector3(2.7, 1.14, -3.7), -0.75, 0.04, PI * 2 - 0.9, 0.9)
	create_tween().tween_property(chuong, "volume_db", -50.0, 0.15)
	await get_tree().create_timer(0.5, false).timeout
	chuong.queue_free()
	AmThanh.phat_tai(self, "tin_den", $Laptop.global_position, 2.0)
	await _dua_mat(Vector3(2.7, 1.16, -3.66), -0.12, 0.0, PI + 0.14, 0.8)
	AmThanh.phat_tai(self, "tin_den", $Laptop.global_position, 2.0)
	_mi.visible = false
	await _dua_mat(Vector3(2.12, 1.25, -3.2), -0.2, 0.03, PI + 0.0, 1.0)
	await _dua_mat(CHO_DUNG + Vector3(0, nguoi.mat_dung, 0), 0.0, 0.0, PI, 1.0)
	_ve_nguoi()
	_vat_laptop.cho_dung(true)
	gd.viec(tr("pt_viec_may"))


func _dat_mat(cho: Vector3, ngang: float, nghieng: float, quay: float = PI) -> void:
	_mat.global_position = cho
	_mat.rotation = Vector3(ngang, quay, nghieng)


func _dua_mat(cho: Vector3, ngang: float, nghieng: float, quay: float, giay: float) -> void:
	_mat.rotation.y = quay + angle_difference(quay, _mat.rotation.y)
	var t := create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	t.tween_property(_mat, "global_position", cho, giay)
	t.tween_property(_mat, "rotation", Vector3(ngang, quay, nghieng), giay)
	await t.finished


func _ve_nguoi() -> void:
	_mat.h_offset = 0.0
	_mat.v_offset = 0.0
	nguoi.mat.make_current()
	nguoi.khoa = false
	gd.hien_tam(true)


# ---------- Laptop ----------
func _ngoi_may() -> void:
	_vat_laptop.cho_dung(false)
	gd.viec("")
	await _toi_man()
	if _da_doc:
		may_tinh.chat.cho_xem_lai()
	else:
		await _doc_tin()
	await _doi_bam()
	may_tinh.chat.thoi_xem()
	await _roi_man()
	_vat_laptop.cho_dung(true)
	if not _da_doc:
		_da_doc = true
		_vat_may.cho_dung(true)
		_cua.cho_dung(true)
	if not co_may:
		gd.viec(tr("pt_viec_di"))


## Rời mắt người chơi sang máy quay của cảnh, giữ nguyên chỗ đang nhìn.
func _muon_mat() -> void:
	nguoi.khoa = true
	gd.nham(null)
	gd.hien_tam(false)
	_mat.global_transform = nguoi.mat.global_transform
	_mat.fov = nguoi.mat.fov
	_mat.make_current()


func _toi_man() -> void:
	_muon_mat()
	# Màn hình chiếm khoảng 9 phần 10 chiều cao khung nhìn
	var truoc := _man.global_position + _man.global_basis.z * (MAN_RONG.y * 0.5 / tan(deg_to_rad(20.0)) / 0.9)
	var toi := Transform3D(_man.global_basis.orthonormalized(), truoc)
	var tu := _mat.global_transform
	var t := create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	t.tween_method(func(k: float) -> void: _mat.global_transform = tu.interpolate_with(toi, k), 0.0, 1.0, 1.6)
	t.tween_property(_mat, "fov", 40.0, 1.6)
	await t.finished
	dang_ngoi = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _doc_tin() -> void:
	gd.thoai("c0_06_ha")
	await may_tinh.da_mo_chat
	await may_tinh.chat.chay("sep_ten", "%s, 11:07" % tr("mt_hom_nay"), SEP)
	may_tinh.chat.tin_moi("dt_me", tr("dt_tin_thoai"))
	while await may_tinh.chat.bam_lien_he != "dt_me":
		pass
	await may_tinh.chat.chay("dt_me", "%s, 11:12" % tr("mt_hom_nay"), ME)
	await gd.thoai("c0_05_ha")
	may_tinh.chat.cho_xem_lai()


func _roi_man() -> void:
	dang_ngoi = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	nguoi.dat_cho(Transform3D(Basis(Vector3.UP, PI), Vector3(2.0, 0.02, -1.6)))
	var ve := nguoi.global_position + Vector3(0, nguoi.mat_dung, 0)
	create_tween().tween_property(_mat, "fov", 70.0, 1.2)
	await _dua_mat(ve, 0.0, 0.0, PI, 1.2)
	_ve_nguoi()


## Chuột trỏ vào màn hình laptop trong cảnh 3D thì đổi ra toạ độ trên màn hình đó.
func diem_tren_man(vi_tri: Vector2) -> Vector2:
	var goc := _mat.project_ray_origin(vi_tri)
	var huong := _mat.project_ray_normal(vi_tri)
	var trung: Variant = Plane(_man.global_basis.z, _man.global_position).intersects_ray(goc, huong)
	if trung == null:
		return Vector2(-1, -1)
	var p := _man.to_local(trung)
	return Vector2(p.x / MAN_RONG.x + 0.5, 0.5 - p.y / MAN_RONG.y) * Vector2(_khung.size)


func _input(su_kien: InputEvent) -> void:
	if not dang_ngoi or su_kien.is_action(&"ui_cancel"):
		return
	if su_kien is InputEventMouse:
		var chuyen := su_kien.duplicate() as InputEventMouse
		chuyen.position = diem_tren_man(su_kien.position)
		chuyen.global_position = chuyen.position
		_khung.push_input(chuyen, true)
	elif su_kien is InputEventKey:
		_khung.push_input(su_kien.duplicate(), true)


func _unhandled_input(su_kien: InputEvent) -> void:
	if su_kien.is_action_pressed(&"dung"):
		_bam = true


func _doi_bam() -> void:
	_bam = false
	while not _bam:
		await get_tree().process_frame


# ---------- Trong phòng ----------
func _them_vat(x: Array) -> void:
	var vat := VatTuongTac.new()
	vat.name = x[0]
	vat.ma = x[0]
	vat.loi_nhac = tr("pt_doc" if x.size() > 3 else "pt_xem")
	var hinh := CollisionShape3D.new()
	var hop := BoxShape3D.new()
	hop.size = x[2]
	hinh.shape = hop
	vat.add_child(hinh)
	vat.position = x[1]
	$XemDuoc.add_child(vat)
	vat.da_dung.connect(func(_v: VatTuongTac, _n: NguoiChoi) -> void: _xem(x))


func _xem(x: Array) -> void:
	if x[0] == BAN_THO:
		_ban_tho()
		return
	if String(x[0]).begins_with("c0"):
		gd.thoai(x[0])
	if x.size() > 3:  # giấy tờ: cầm lên xem to
		nguoi.khoa = true
		gd.nham(null)
		gd.xem_to(load(GIAY % x[3]))
		await gd.dong_giay
		await get_tree().physics_frame  # phím vừa bấm để cất không được tính là bấm xem lại
		await get_tree().physics_frame
		nguoi.khoa = false


## Ghé sát bàn thờ. Lấy máy ảnh rồi thì thắp hương cho bố trước khi đi (kịch bản mục 5, cảnh 4).
func _ban_tho() -> void:
	_muon_mat()
	var cho := _mat.global_position
	var goc := _mat.rotation
	var fov := _mat.fov
	create_tween().set_trans(Tween.TRANS_SINE).tween_property(_mat, "fov", 46.0, 1.6)
	await _dua_mat(TRUOC_BAN_THO, -0.12, 0.0, PI * 0.5, 1.6)
	if co_may and not da_thap:
		await _thap_huong()
	else:
		gd.thoai("c0_26_ha" if da_thap else "c0_24_ha")
		await _cho(2.6)
	create_tween().set_trans(Tween.TRANS_SINE).tween_property(_mat, "fov", fov, 1.0)
	await _dua_mat(cho, goc.x, goc.z, goc.y, 1.0)
	_ve_nguoi()


func _cho(giay: float) -> void:
	await get_tree().create_timer(giay, false).timeout


## Giữ phím để châm; buông ra giữa chừng thì châm lại từ đầu. Xong thì vẩy hoặc thổi cho tắt ngọn.
func _cham_huong(dau := false) -> void:
	if dau:
		await _tay_huong.lay_huong(huong.cac_nen())
	else:
		await _tay_huong.cham_lai()
	gd.nhac(tr("pt_cham"))
	var da := 0.0
	while da < giay_cham:
		await get_tree().process_frame
		var dang := Input.is_action_pressed(&"dung")
		if dang and da == 0.0:
			AmThanh.phat_tai(self, "bat_lua", _mat.global_position + Vector3(-0.3, -0.1, 0), -6.0)
		da = da + get_process_delta_time() if dang else 0.0
		gd.giu(da / giay_cham)
		var mieng := _tay_huong.giu_lua(da / giay_cham)
		huong.cham(da / giay_cham, mieng)
	gd.giu(0.0)
	gd.nhac("")
	_tay_huong.cat_bat_lua()
	_dang_ngon = true
	if dau:
		await _cho(0.25)
		AmThanh.phat_tai(self, "vai", _mat.global_position + Vector3(-0.3, -0.1, 0), -2.0)
		await _tay_huong.vay(_tat_ngon)
	else:
		await _cho(0.7)
		_tat_ngon()


func _tat_ngon() -> void:
	_dang_ngon = false
	huong.chay_deu()


## Một cái vái: cúi đầu rồi ngẩng lên, đi cùng nhịp tay.
func _vai(giay: float) -> void:
	var t := create_tween().set_trans(Tween.TRANS_SINE)
	t.tween_property(_mat, "rotation:x", -0.30, giay * 0.5)
	t.parallel().tween_property(_mat, "position:y", TRUOC_BAN_THO.y - 0.045, giay * 0.5)
	t.tween_property(_mat, "rotation:x", -0.13, giay * 0.5)
	t.parallel().tween_property(_mat, "position:y", TRUOC_BAN_THO.y, giay * 0.5)


## Quay đầu nhìn một phía rồi quay lại bàn thờ. lech: radian, dương là sang trái. Bóng trong kính quay theo.
func _ngo(lech: float, ngang: float, giay_nhin: float) -> void:
	var t := create_tween().set_trans(Tween.TRANS_SINE)
	t.tween_property(_mat, "fov", 58.0, 0.7)
	await _dua_mat(TRUOC_BAN_THO + Vector3(0.05, 0, 0), ngang, 0.02 * signf(lech), PI * 0.5 + lech, 0.85)
	await _cho(giay_nhin)
	create_tween().set_trans(Tween.TRANS_SINE).tween_property(_mat, "fov", 46.0, 0.9)
	await _dua_mat(TRUOC_BAN_THO, -0.12, 0.0, PI * 0.5, 0.95)


func _thap_huong() -> void:
	var den_tho: Array[Light3D] = [$BanTho/DenTrai, $BanTho/DenPhai]
	var ca_phong: Array[Light3D] = [$MatTroi, $TroiCuaSo, $HatLai, $BanTho/HatVao, $BanTho/DenTrai, $BanTho/DenPhai]
	var hem: float = $TiengHem.volume_db
	gd.viec("")
	huong.soi_kinh(_mat)
	$Bui.visible = false  # hạt bụi sát ống kính, phóng to thì thành đốm vuông
	# Lần một: khấn xong thì tắt
	await _cham_huong(true)
	gd.thoai("c0_08_ha")
	huong.kinh.net(&"buon", 1.0)
	huong.kinh.noi(GiaoDien.giay_thoai("c0_08_ha") - 0.5)
	await _tay_huong.vai(_vai)
	create_tween().set_trans(Tween.TRANS_SINE).tween_property(_mat, "position:x", TRUOC_BAN_THO.x - 0.12, 1.2)  # rướn tới cắm hương
	create_tween().set_trans(Tween.TRANS_SINE).tween_property(_mat, "rotation:x", -0.24, 1.2)
	await _tay_huong.cam()
	await _dua_mat(TRUOC_BAN_THO, -0.12, 0.0, PI * 0.5, 0.8)
	await _cho(0.6)
	await huong.tat()
	huong.kinh.net(&"lo", 0.5, 0.7)
	await _cho(0.7)
	await gd.thoai("c0_25_ha")
	await _ngo(1.85, -0.02, 0.9)  # cửa sổ vẫn đóng, không có gió
	# Lần hai: lại tắt, đèn thờ chập chờn
	await _cham_huong()
	await _cho(1.5)
	create_tween().tween_property($TiengHem, "volume_db", hem - 14.0, 2.5)
	AmThanh.phat_tai(self, "den_chap", $BanTho.global_position, -10.0)
	huong.tat(0.16)
	await huong.chap_cho(den_tho)
	gd.thoai("c0_09_ha")
	await _ngo(-1.25, -0.05, 1.1)  # góc bếp tối, không có ai
	# Lần ba: im hẳn. Bàn thờ bắt đầu rung, mắt bố trong ảnh đen lại
	await _cham_huong()
	huong.khoi_mong()
	create_tween().tween_property($TiengHem, "volume_db", -60.0, 1.0)
	await _cho(1.4)
	AmThanh.phat_tai(self, "rung_ban", $BanTho.global_position + Vector3(0.2, 0.1, 0), 2.0)
	_rung_mat(0.01, 0.0)
	create_tween().tween_property(self, "_rung", 0.42 * CaiDat.muc_rung, 3.0).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	create_tween().tween_property(_mat, "fov", 27.0, 3.1).set_trans(Tween.TRANS_SINE)  # dí dần vào mặt bố
	create_tween().tween_property(self, "_goc_rung", Vector3(0.05, PI * 0.5, 0), 3.1).set_trans(Tween.TRANS_SINE)
	await _cho(1.0)
	huong.doi_anh(1, 1.3)
	await _cho(2.1)
	# Chân hương bùng cháy, phòng sầm tối, ảnh chảy máu rồi há miệng
	_rung_mat(1.1, 1.0)
	huong.sam(ca_phong, 0.06, 0.12)
	huong.doi_anh(2, 0.35, 0.12)
	AmThanh.phat_tai(self, "bung_lua", $BanTho.global_position + Vector3(0.2, 0.2, 0), 2.0)
	get_tree().create_timer(0.85, false).timeout.connect(func() -> void:
		huong.doi_anh(3, 0.45, 0.16)
		_rung_mat(0.7, 1.2))
	await huong.bung_chay(1.75)
	# Giả vờ đã xong: lửa tắt, đèn sáng lại, bố trong ảnh vẫn như mọi ngày, ngoài hẻm lại có tiếng
	huong.doi_anh(0, 0.0)
	huong.sam(ca_phong, 1.0, 0.5)
	_rung = 0.0
	create_tween().tween_property($TiengHem, "volume_db", hem - 6.0, 0.8)
	create_tween().set_trans(Tween.TRANS_SINE).tween_property(_mat, "fov", 46.0, 1.2)
	AmThanh.phat(self, "tim", -8.0)
	await _dua_mat(TRUOC_BAN_THO + Vector3(0, -0.03, 0), -0.24, 0.0, PI * 0.5, 1.5)  # cúi nhìn bát hương
	gd.thoai("c0_28_ha")
	await _cho(0.7)
	_dua_mat(TRUOC_BAN_THO, -0.1, 0.0, PI * 0.5, 0.7)
	await _dui_mat()
	# Đang nói dở, vừa bỏ tay khỏi mắt thì bị chộp
	gd.cat_thoai()
	$TiengHem.volume_db = -60.0
	var am := linear_to_db(maxf(0.001, CaiDat.am_luong_hu))
	AmThanh.phat(self, "gao_bo", am)
	await huong.lao_ra(_mat, func(manh: float) -> void:
		if manh > 1.9:
			AmThanh.phat(self, "keo_vao", am)
		_rung_mat(manh, 0.9))
	huong.sam(ca_phong, 0.1, 0.0)
	await _cho(1.1)  # tối đen, không một tiếng động
	huong.don_lao()
	huong.doi_anh(0, 0.0)
	_mat.fov = 46.0
	_goc_rung = Vector3(-0.12, PI * 0.5, 0)
	_mat.rotation = _goc_rung
	AmThanh.phat(self, "tim", -2.0)
	huong.do_khung()
	await _cho(0.27)
	AmThanh.phat_tai(self, "khung_do", $BanTho.global_position + Vector3(0.2, 0.1, 0), 3.0)
	_rung_mat(0.45, 0.4)
	await _cho(0.8)
	huong.sam(ca_phong, 0.42, 2.2)  # chưa sáng hẳn lại
	await _cho(0.9)
	await _dua_mat(TRUOC_BAN_THO + Vector3(-0.2, 0.2, 0), -0.5, 0.0, PI * 0.5, 1.6)  # rướn lại nhìn khung ảnh úp
	await _cho(0.8)
	# Rất xa, hai tiếng chuông: cả game chuông luôn một cặp
	for _i in 2:
		AmThanh.phat_tai(self, "chuong_1", Vector3(6, 3, 30), 0.0, 9.0, 0.0, AmThanh.KENH_TUONG)
		await _cho(2.2)
	gd.nhac(tr("pt_dung_anh"))
	await _doi_bam()
	gd.nhac("")
	huong.kinh.dat_ro(huong.kinh.ro_bong, 1.6)
	huong.kinh.net(&"lo", 0.1)  # vừa bị một cú, mặt còn chưa hoàn hồn
	AmThanh.phat_tai(self, "vai", $BanTho.global_position, -8.0)
	_dua_mat(TRUOC_BAN_THO, -0.12, 0.0, PI * 0.5, 1.9)
	await huong.dung_khung()
	AmThanh.phat_tai(self, "go_ket", $BanTho.global_position, -18.0)
	await _co_nguoi_sau(ca_phong)
	# Còn nhìn mình trong kính mà nói, rồi phòng mới sáng lại
	huong.kinh.net(&"buon", 1.2)
	huong.kinh.noi(GiaoDien.giay_thoai("c0_10_ha") - 0.6)
	await gd.thoai("c0_10_ha")
	huong.sam(ca_phong, 1.0, 2.5)
	huong.kinh.dat_ro(huong.kinh.ro, 3.0)
	create_tween().set_trans(Tween.TRANS_SINE).tween_property(_mat, "fov", 46.0, 2.0)
	huong.kinh.noi(GiaoDien.giay_thoai("c0_11_ha") - 0.6)
	await gd.thoai("c0_11_ha")
	huong.con_mot_nen()  # không ai nhắc, ai quay lại nhìn thì thấy
	huong.kinh.tat()
	$Bui.visible = true
	da_thap = true
	create_tween().tween_property($TiengHem, "volume_db", hem, 6.0)
	gd.viec(tr("pt_viec_cua"))


## Không tin vào mắt mình: dụi mắt, hé ra nhìn thì ảnh bố vẫn thế, dụi thêm cái nữa rồi mở mắt.
func _dui_mat() -> void:
	var mi: ShaderMaterial = _mi.material
	mi.set_shader_parameter(&"mo", 1.0)
	mi.set_shader_parameter(&"nhoe", 0.0)
	_mi.visible = true
	_tay_huong.dua_len_mat(0.7)
	AmThanh.phat(self, "vai", -12.0)
	await _cho(0.5)
	_nhay_mi(0.0, 2.5, 0.28)  # tay tới sát mắt mới nhắm
	await _cho(0.22)
	_tay_huong.dui(2.0, 0.95)
	await _cho(0.55)
	await _nhay_mi(0.3, 3.0, 0.2)
	await _nhay_mi(0.0, 3.5, 0.2)
	AmThanh.phat(self, "vai", -14.0)
	await _tay_huong.dui(1.0, 0.5)
	_tay_huong.bo_tay(0.3)
	await _nhay_mi(0.85, 1.2, 0.3)
	_nhay_mi(1.0, 0.0, 0.12).connect(func() -> void: _mi.visible = false)


func _nhay_mi(mo: float, nhoe: float, giay: float) -> Signal:
	var t := create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
	t.tween_property(_mi.material, "shader_parameter/mo", mo, giay)
	t.tween_property(_mi.material, "shader_parameter/nhoe", nhoe, giay)
	return t.finished


## Khung dựng lên, mặt kính soi thấy An và căn phòng. Đèn chớp: cuối phòng có kẻ đội mũ đỏ. Chớp nữa: hắn đã ở sát vai.
## Quay phắt lại: không có ai. Nhìn lại kính: chỉ còn An.
func _co_nguoi_sau(ca_phong: Array[Light3D]) -> void:
	var kinh := huong.kinh
	create_tween().set_trans(Tween.TRANS_SINE).tween_property(_mat, "fov", 24.0, 1.6)
	create_tween().set_trans(Tween.TRANS_SINE).tween_property(_mat, "rotation:x", -0.1, 1.6)
	huong.sam(ca_phong, 0.2, 1.8)  # phòng tối dần thì kính càng soi rõ
	await _cho(2.1)
	for cho: Array in [[CHO_XA, 0.9, 1.5], [CHO_GAN, 0.45, 0.8]]:
		AmThanh.phat_tai(self, "den_chap", $BanTho.global_position, -12.0)
		huong.sam(ca_phong, 0.03, 0.04)
		await _cho(0.2)
		kinh.dat_lao(cho[0], cho[1])
		kinh.quay_dau(9.0 if cho[0] == CHO_GAN else 0.0)  # mới chỉ liếc mắt
		if cho[0] == CHO_GAN:
			kinh.net(&"so", 0.35, 0.5)  # nhận ra, mắt mở to dần
		huong.sam(ca_phong, 0.13, 0.06)
		if cho[0] == CHO_GAN:
			AmThanh.phat_tai(self, "luc_lac_1", _mat.global_position + Vector3(0.6, -0.2, -0.3), 0.0, 2.0)
			_rung_mat(0.35, 0.4)
		await _cho(cho[2])
	# Đầu từ từ xoay về phía hắn, trong kính cũng thấy; rồi quay phắt hẳn ra sau
	kinh.quay_dau(32.0)
	kinh.net(&"so", 0.45)
	create_tween().set_trans(Tween.TRANS_SINE).tween_property(_mat, "rotation:y", PI * 0.5 + 0.09, 0.75)
	await _cho(0.75)
	create_tween().tween_property(_mat, "fov", 62.0, 0.3)
	await _dua_mat(TRUOC_BAN_THO, -0.05, 0.0, PI * 1.5, 0.38)
	_rung_mat(0.25, 0.5)
	kinh.dat_lao(Vector3.INF)
	kinh.quay_dau(0.0)
	await _cho(1.7)
	create_tween().set_trans(Tween.TRANS_SINE).tween_property(_mat, "fov", 30.0, 1.2)
	await _dua_mat(TRUOC_BAN_THO, -0.1, 0.0, PI * 0.5, 1.2)
	# Chỉ còn mình trong kính: mặt vẫn hoảng, chớp mắt mấy cái rồi mới dịu
	await _cho(0.5)
	kinh.net(&"lo", 0.9)
	kinh.chop_mat()
	await _cho(0.38)
	kinh.chop_mat()
	await _cho(0.9)


## Rung máy quay đang mượn, quanh góc nhìn lúc gọi. giay 0: rung mãi tới lần gọi sau.
func _rung_mat(manh: float, giay: float) -> void:
	if _rung <= 0.0:
		_goc_rung = _mat.rotation
	_rung = maxf(_rung, manh * CaiDat.muc_rung)
	_rung_tat = _rung / giay if giay > 0.0 else 0.0


func _lac(delta: float) -> void:
	if _rung <= 0.0:
		return
	_rung = maxf(0.0, _rung - _rung_tat * delta)
	_mat.rotation = _goc_rung + Vector3(randf_range(-1, 1) * 0.022, randf_range(-1, 1) * 0.022, randf_range(-1, 1) * 0.06) * _rung


func _lay_may() -> void:
	co_may = true
	$MayAnhHan.visible = false
	_vat_may.cho_dung(false)
	nguoi.co_may = true
	AmThanh.phat(self, "nac_net", -10.0)
	$XemDuoc.get_node(BAN_THO).loi_nhac = tr("hd_cham_huong")
	gd.viec(tr("pt_viec_huong"), true)
	gd.noi(tr("hd_may_anh"), 7.0)


func _ra_cua() -> void:
	if not co_may:
		gd.thoai("c0_22_ha")
		return
	if not da_thap:
		gd.thoai("c0_27_ha")
		return
	_cua.cho_dung(false)
	nguoi.khoa = true
	AmThanh.phat_tai(self, "cua", _cua.global_position, -4.0)
	await gd.man_den(1.0, 1.4)
	NhaOngLam.tu_phong_tro = true
	get_tree().change_scene_to_file(NHA)


# ---------- Dựng ----------
func _dung_man() -> void:
	_khung.add_child(may_tinh)
	may_tinh.chat.phat_thoai.connect(gd.thoai)
	var vl := StandardMaterial3D.new()
	vl.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	vl.albedo_texture = _khung.get_texture()
	vl.albedo_color = Color(0.8, 0.8, 0.8)
	_man.material_override = vl


func _dung_mi_mat() -> void:
	var lop := CanvasLayer.new()
	lop.layer = 0
	add_child(lop)
	var vl := ShaderMaterial.new()
	vl.shader = preload("res://giao_dien/mi_mat.gdshader")
	vl.set_shader_parameter(&"mo", 0.0)
	vl.set_shader_parameter(&"nhoe", 3.5)
	_mi.material = vl
	_mi.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_mi.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_mi.visible = false
	lop.add_child(_mi)
