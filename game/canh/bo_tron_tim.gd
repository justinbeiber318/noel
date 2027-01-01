class_name BoTronTim
extends Node3D
## Trốn tìm với Bo (07_KICH_BAN mục 6, trò số 6), bản demo: úp mặt vào lò đếm tới mười, rồi lần theo tiếng gõ, càng gần càng dồn.
## Lão không bao giờ bắt ai đang chơi với bọn trẻ, nhưng người chơi không được báo điều đó: vẫn nghe tiếng ủng quanh nhà.

signal tim_thay_het

enum Buoc { NGHI, DEM, TIM, XONG }

## mã, chỗ tiếng gõ phát ra, cỡ vùng bấm (trùm ra ngoài khối va chạm và vùng bấm cũ ở đó), chỗ in dấu tay tro.
const CHO: Dictionary[StringName, Array] = {
	&"ban_an": [Vector3(-4.6, 0.4, -8.35), Vector3(1.76, 0.8, 1.02), Vector3(-3.92, 0.76, -8.3)],
	&"giuong": [Vector3(-1.75, 3.55, -11.8), Vector3(1.6, 2.0, 2.3), Vector3(-2.45, 3.22, -11.35)],
	&"cay_thong": [Vector3(-3.05, 0.9, -4.55), Vector3(1.0, 1.7, 1.0), Vector3(-2.28, 0.85, -4.0)],
	&"giay": [Vector3(-1.95, 0.66, -0.97), Vector3(0.38, 0.72, 0.7), Vector3(-1.95, 0.64, -1.33)],
	&"tu_bep": [Vector3(-7.08, 0.47, -8.3), Vector3(0.68, 0.94, 2.24), Vector3.ZERO],
	&"ke_sach": [Vector3(-3.25, 0.95, -5.93), Vector3(1.48, 1.9, 0.42), Vector3.ZERO],
	&"truong_ky": [Vector3(-5.0, 0.45, -1.0), Vector3(1.8, 0.9, 0.8), Vector3.ZERO],
}
## Bo trốn lần lượt ở đây. Các chỗ còn lại là tìm hụt.
const TRON: Array[StringName] = [&"ban_an", &"giuong", &"giay"]
const SO_DEM := 10
## Easter egg: đủ mười mà cứ úp mặt tới số này thì Bo lên tiếng.
const SO_LO := 24

@export var giay_moi_so: float = 1.25
@export_group("Tiếng gõ")
@export var go_gan: float = 0.38
@export var go_xa: float = 2.9
## Gần hơn mức này thì gõ dồn hết cỡ, xa hơn mức kia thì thưa hết cỡ (mét đường đi).
@export var tam_gan: float = 1.3
@export var tam_xa: float = 18.0
## Cứ ngần này giây lại nghe cười khúc khích ở chỗ trốn.
@export var giay_cuoi: float = 7.5
@export_group("Gợi ý")
@export var giay_goi_y: float = 40.0
@export var so_lan_hut: int = 3
@export_group("Tiếng lão quanh nhà")
@export var giay_lao_qua: float = 15.0
## Mỗi lần Bo đổi chỗ thì tiếng ủng dừng gần hơn (mét đường đi).
@export var ung_gan: Array[float] = [6.5, 4.2, 2.4]

var buoc := Buoc.NGHI
## Đang chơi thì kịch bản không thả lão.
var dang_choi := false
var luot: int = 0
var nhip_go: float = 0.0
var _vung: Dictionary[StringName, VatTuongTac] = {}
var _dau: Dictionary[StringName, Decal] = {}
var _gio_go: float = 0.0
var _gio_tim: float = 0.0
var _gio_cuoi: float = 0.0
var _gio_lao: float = 0.0
var _hut: int = 0
var _dem: int = 0
## Mỗi lần đổi bước thì tăng, để các chuỗi tiếng đang chạy dở tự ngừng.
var _luot_chay: int = 0
var _ban_chay := false
## Mở mắt sớm mấy lần rồi.
var _so_gian: int = 0
var _tho := AudioStreamPlayer3D.new()

@onready var nguoi: NguoiChoi = $"../../NguoiChoi"
@onready var gd: GiaoDien = $"../../GiaoDien"
@onready var kich: KichBanDemo = $"../../KichBan"


func _ready() -> void:
	for ma: StringName in CHO:
		var vat := VatTuongTac.new()
		var hinh := CollisionShape3D.new()
		var hop := BoxShape3D.new()
		hop.size = CHO[ma][1]
		hinh.shape = hop
		vat.add_child(hinh)
		vat.position = CHO[ma][0]
		vat.ma = ma
		add_child(vat)
		vat.cho_dung(false)
		vat.da_dung.connect(func(v: VatTuongTac, _n: NguoiChoi) -> void: _tim(v.ma))
		_vung[ma] = vat
	for ma in TRON:
		var dau := Decal.new()
		dau.size = Vector3(0.17, 0.2, 0.17)
		dau.texture_albedo = load("res://models/tu_dung/anh/dau_tay_tro.png")
		dau.modulate = Color(0.62, 0.59, 0.54)  # tro, sáng hơn gỗ
		dau.position = CHO[ma][2]
		dau.rotation.y = 0.6
		if ma == &"cay_thong":  # in trên tường cạnh cây, ngang tay trẻ con
			dau.basis = Basis(Vector3.BACK, Vector3.LEFT, Vector3.DOWN)
		dau.visible = false
		add_child(dau)
		_dau[ma] = dau
	_tho.stream = AmThanh.lay_lap("tho_lao")
	_tho.bus = AmThanh.KENH
	_tho.unit_size = 1.2
	add_child(_tho)


func _cho(giay: float) -> void:
	await get_tree().create_timer(giay, false).timeout


func _doi_buoc(moi: Buoc) -> void:
	buoc = moi
	_luot_chay += 1
	_gio_go = 1.2
	_gio_tim = 0.0
	_gio_cuoi = giay_cuoi * 0.6
	_gio_lao = giay_lao_qua * 0.6
	for vat: VatTuongTac in _vung.values():
		vat.loi_nhac = tr("d_tim_o_day")
		vat.cho_dung(moi == Buoc.TIM)


## Bỏ dở: về lại lúc chưa chơi.
func dung_lai() -> void:
	if buoc == Buoc.DEM:
		_mo_mat()
	dang_choi = false
	_ban_chay = false
	luot = 0
	_doi_buoc(Buoc.NGHI)
	for dau: Decal in _dau.values():
		dau.visible = false


# ---------- Úp mặt đếm ----------
func bat_dau() -> void:
	if dang_choi:
		return
	dang_choi = true
	luot = 0
	_hut = 0
	_dem = 0
	_doi_buoc(Buoc.DEM)
	var lan := _luot_chay
	nguoi.khoa = true
	nguoi.may.ha_ngay()
	gd.nham(null)
	gd.hien_tam(false)
	gd.viec("")
	AmThanh.phat(self, "vai", -12.0)
	await gd.man_den(1.0, 0.45)
	if lan != _luot_chay:
		return
	gd.nhac("[E]  " + tr("d_mo_mat"))
	gd.thoai("c1_35_ha")  # có giọng thu thì phát cả câu, chữ thì hiện dần
	var so := tr("c1_35_ha").split(" ")
	for i in SO_DEM:
		_dem = i + 1
		gd.noi(" ".join(so.slice(0, _dem)), giay_moi_so + 0.6)
		_tieng_luc_dem(_dem)
		await _cho(giay_moi_so)
		if lan != _luot_chay:
			return
	# Đủ mười: bấm là mở mắt. Không bấm thì vẫn tối, gỗ kẹt theo nhịp đếm, tới 24 thì tự mở
	gd.nhac("[E]  " + tr("d_mo_mat_du"))
	for lo in range(SO_DEM + 1, SO_LO + 1):
		_dem = lo
		AmThanh.phat_tai(self, "go_tuong", _sau_lung(7.0 - lo * 0.25) + Vector3.UP, -6.0, 3.0, 0.03)
		await _cho(giay_moi_so)
		if lan != _luot_chay:
			return
	_tho.stop()
	gd.nhac("")
	await gd.thoai("c1_82_tre")
	if lan == _luot_chay:
		_xong_dem()


func _xong_dem() -> void:
	_mo_mat()
	_bat_dau_tim()


## Chân trẻ con chạy đi trốn, rồi ủng của lão tiến lại từ sau lưng, dừng sát gáy.
func _tieng_luc_dem(so: int) -> void:
	if so == 1:
		_chan_chay(nguoi.global_position, CHO[TRON[0]][0])
		_cuoi(_sau_lung(1.6) + Vector3.UP * 0.9, 1)
	elif so == 3:
		_cuoi(CHO[TRON[0]][0], 2)
	elif so == 4:
		AmThanh.phat_tai(self, "luc_lac_1", _sau_lung(6.0), 0.0, 5.0)
	elif so >= 5 and so <= 8:
		for k in 2:
			AmThanh.phat_tai(self, "buoc_lao_go_%d" % (1 + (so + k) % 4), _sau_lung(5.4 - (so - 5) * 1.2 - k * 0.55), 4.0, 4.0, 0.05)
			await _cho(0.62)
	elif so == 9:
		_tho.global_position = _sau_lung(0.45) + Vector3.UP * 1.6
		_tho.volume_db = 4.0
		_tho.play()


func _sau_lung(xa: float) -> Vector3:
	return nguoi.global_position + nguoi.global_basis.z * xa


func _mo_mat() -> void:
	_tho.stop()
	gd.nhac("")
	gd.man_den(0.0, 0.35)
	gd.hien_tam(true)
	nguoi.khoa = false


func _unhandled_input(su_kien: InputEvent) -> void:
	if buoc == Buoc.DEM and _dem > 0 and su_kien.is_action_pressed(&"dung") and not su_kien.is_echo():
		ti_hi()


## Mở mắt sớm là ăn gian, mỗi lần một nặng: lão sau lưng, mặt cháy trước mặt, lần ba thì bị bắt thật. Xong phải đếm lại từ đầu.
func ti_hi() -> void:
	if buoc != Buoc.DEM:
		return
	if _dem >= SO_DEM:
		if _dem < SO_LO:
			_xong_dem()
		return
	_doi_buoc(Buoc.NGHI)
	_so_gian += 1
	_tho.stop()
	gd.nhac("")
	gd.noi("")
	if await kich.hu_an_gian(_so_gian):
		_so_gian = 0
		dang_choi = false
		return
	gd.hien_tam(true)
	nguoi.khoa = false
	_cuoi(CHO[TRON[0]][0], 3, 4.0)
	gd.noi("")
	gd.thoai("c1_36_tre")
	gd.viec(tr("d_viec_dem"), true)
	await _cho(0.6)  # phím vừa bấm để mở mắt không được tính là bấm đếm lại
	if buoc == Buoc.NGHI:
		dang_choi = false


# ---------- Lần theo tiếng gõ ----------
func _bat_dau_tim() -> void:
	_doi_buoc(Buoc.TIM)
	gd.viec(tr("d_viec_bo"), true)
	gd.thoai("c1_37_ha")


func _physics_process(delta: float) -> void:
	if buoc != Buoc.TIM or _ban_chay:
		return
	_gio_go -= delta
	_gio_tim += delta
	_gio_lao -= delta
	_gio_cuoi -= delta
	if _gio_cuoi <= 0.0:
		_gio_cuoi = giay_cuoi * randf_range(0.75, 1.35)
		var cho: Vector3 = CHO[cho_tron()][0]
		_cuoi(cho, 0 if _duong_toi(cho) < 2.4 else randi_range(1, 4))
	if _gio_go <= 0.0:
		_go()
	if _gio_lao <= 0.0:
		_gio_lao = giay_lao_qua * randf_range(0.8, 1.3)
		_lao_di_qua()
	if _gio_tim > giay_goi_y:
		_goi_y()


func cho_tron() -> StringName:
	return TRON[mini(luot, TRON.size() - 1)]


## so 0: nín cười, khe khẽ ngay cạnh.
func _cuoi(cho: Vector3, so: int, db := 1.0) -> void:
	AmThanh.phat_tai(self, "cuoi_gan" if so == 0 else "cuoi_%d" % so, cho, db, 5.0, 0.03, AmThanh.KENH if _thoang(cho) else AmThanh.KENH_TUONG)


func _go() -> void:
	var cho: Vector3 = CHO[cho_tron()][0]
	nhip_go = lerpf(go_gan, go_xa, clampf((_duong_toi(cho) - tam_gan) / (tam_xa - tam_gan), 0.0, 1.0))
	_gio_go = nhip_go
	AmThanh.phat_tai(self, "go_tuong", cho, 3.0, 5.0, 0.05, AmThanh.KENH if _thoang(cho) else AmThanh.KENH_TUONG)


## Tính theo đường đi chứ không xuyên tường: đứng bên kia vách thì chưa phải là gần.
func _duong_toi(cho: Vector3) -> float:
	var thang := cho.distance_to(nguoi.global_position)
	if thang < 2.6 and _thoang(cho):  # ngay trước mặt, khỏi vòng quanh bàn hay giường
		return thang
	var duong := NavigationServer3D.map_get_path(get_world_3d().navigation_map, nguoi.global_position, cho, true)
	var dai := 0.0
	for i in range(1, duong.size()):
		dai += duong[i - 1].distance_to(duong[i])
	return maxf(dai, thang)


func _thoang(cho: Vector3) -> bool:
	var tia := PhysicsRayQueryParameters3D.create(nguoi.mat.global_position, cho + Vector3.UP * 0.6, NaoAI.LOP_TUONG)
	return get_world_3d().direct_space_state.intersect_ray(tia).is_empty()


## Tiếng ủng lần theo đúng đường người chơi vừa đi, mỗi lượt dừng một gần hơn. Chỉ để nghe: lão không có mặt.
func _lao_di_qua() -> void:
	var lan := _luot_chay
	var tu := Vector3(-1.0, 0, -12.2)
	for cho: Vector3 in [Vector3(-5.8, 0, -7.0), Vector3(-0.6, 0, -2.5), Vector3(1.6, 3.2, -7.0), Vector3(-6.0, 3.2, -7.0)]:
		if absf(_duong_toi(cho) - 12.0) < absf(_duong_toi(tu) - 12.0):
			tu = cho
	var duong := NavigationServer3D.map_get_path(get_world_3d().navigation_map, nguoi.global_position, tu, true)
	if duong.size() < 2:
		return
	var gan: float = ung_gan[mini(luot, ung_gan.size() - 1)]
	var cho_dung := duong[0]
	for i in 6:
		cho_dung = _tren_duong(duong, gan + (5 - i) * 0.72)
		AmThanh.phat_tai(self, "buoc_lao_go_%d" % (1 + i % 4), cho_dung + Vector3.UP * 0.1, 1.0, 4.0, 0.05, AmThanh.KENH if _thoang(cho_dung) else AmThanh.KENH_TUONG)
		await _cho(0.68)
		if lan != _luot_chay:
			return
	AmThanh.phat_tai(self, "luc_lac_2", cho_dung + Vector3.UP, -3.0, 4.0, 0.05, AmThanh.KENH if _thoang(cho_dung) else AmThanh.KENH_TUONG)


## Điểm trên đường, cách đầu đường ngần ấy mét.
func _tren_duong(duong: PackedVector3Array, met: float) -> Vector3:
	for i in range(1, duong.size()):
		var dai := duong[i - 1].distance_to(duong[i])
		if met <= dai:
			return duong[i - 1].lerp(duong[i], met / maxf(dai, 0.001))
		met -= dai
	return duong[-1]


func _goi_y() -> void:
	_gio_tim = 0.0
	_hut = 0
	gd.viec(tr("d_bo_" + cho_tron()), true)


func _tim(ma: StringName) -> void:
	if buoc != Buoc.TIM or _ban_chay:
		return
	if ma != cho_tron():
		_hut += 1
		AmThanh.phat_tai(self, "go_ket", CHO[ma][0], -6.0)
		_cuoi(CHO[cho_tron()][0], 4, 3.0)
		gd.thoai("c1_38_ha")
		if _hut >= so_lan_hut:
			_goi_y()
		return
	_dau[ma].visible = true
	_hut = 0
	_gio_tim = 0.0
	if luot == TRON.size() - 1:
		_het()
		return
	_ban_chay = true
	luot += 1
	gd.viec(tr("d_viec_bo"), true)
	_cuoi(CHO[ma][0], 1 if luot == 1 else 3, 5.0)
	nguoi.rung(0.12, 0.25)
	gd.thoai("c1_39_ha" if luot == 1 else "c1_40_ha")
	await _chan_chay(CHO[ma][0], CHO[cho_tron()][0])
	_cuoi(CHO[cho_tron()][0], 2)
	_ban_chay = false
	_gio_go = 1.0
	_gio_cuoi = giay_cuoi


func _het() -> void:
	_doi_buoc(Buoc.XONG)
	var lan := _luot_chay
	gd.viec("")
	tim_thay_het.emit()
	# Cười một tiếng ngay sau gáy, rồi kịch bản thả lão lao tới liền
	await _cho(0.9)
	if lan == _luot_chay:
		AmThanh.phat_tai(self, "cuoi_gan", nguoi.mat.to_global(Vector3(0.25, -0.25, 0.5)), 6.0, 1.5)
	await _cho(1.1)
	if lan == _luot_chay:
		dang_choi = false


## Chân trần nhỏ chạy từ chỗ này sang chỗ kia, theo đường đi thật.
func _chan_chay(tu: Vector3, den: Vector3) -> void:
	var duong := NavigationServer3D.map_get_path(get_world_3d().navigation_map, tu, den, true)
	var lan := _luot_chay
	var i := 0
	for k in range(1, duong.size()):
		var n := maxi(1, int(duong[k - 1].distance_to(duong[k]) / 0.62))
		for j in n:
			var cho := duong[k - 1].lerp(duong[k], float(j) / n)
			i += 1
			AmThanh.phat_tai(self, "buoc_tre_%d" % (1 + i % 3), cho + Vector3.UP * 0.1, 0.0, 4.0, 0.06, AmThanh.KENH if _thoang(cho) else AmThanh.KENH_TUONG)
			await _cho(0.17)
			if lan != _luot_chay:
				return
