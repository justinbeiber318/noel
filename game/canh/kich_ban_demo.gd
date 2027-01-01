class_name KichBanDemo
extends Node
## Mạch truyện của bản demo, theo 10_TIEN_DO_VA_DEMO mục 2: chụp hòm thư thì cửa tự mở, vào thì sập lại, chồng ảnh, hai tiếng chuông, trốn tủ, bị bắt sắp đặt,
## săn thật, phòng trẻ em, màn kết. Mỗi lúc đúng một đoạn, đổi qua _sang().

signal sang_doan(moi: Doan)

enum Doan { CONG, CHONG_ANH, CHUONG, TRON, BAT, SAN, TRE, HET }

const CUOI_HANH_LANG := Vector3(-1.0, 0, -12.2)
## Lão tuần tra: cuối hành lang, phòng ăn, đứng trước lò sưởi, sảnh, rồi vòng lại hành lang.
## Lão đứng canh cuối hành lang đủ lâu để người nấp ở sảnh kịp qua lò sưởi. Lúc lão ở phòng ăn và phòng khách là lúc lẻn qua hành lang được.
const TUYEN: Array[Vector3] = [Vector3(-1.0, 0, -12.2), Vector3(-1.0, 0, -8.7), Vector3(-2.9, 0, -8.6), Vector3(-5.8, 0, -7.0), Vector3(-4.95, 0, -5.3),
	Vector3(-6.1, 0, -3.2), Vector3(-3.0, 0, -2.9), Vector3(-0.6, 0, -3.4), Vector3(-1.0, 0, -7.0)]
const DUNG_MOC: Array[float] = [6.0, 0.0, 0.0, 1.5, 0.0, 5.0, 0.0, 1.0, 0.0]
## Chỗ lão có thể đứng trong tấm ảnh, ưu tiên cuối hành lang.
const CHO_BONG: Array[Vector3] = [Vector3(-1.0, 0, -8.6), Vector3(-1.0, 0, -7.4), Vector3(-1.0, 0, -11.0)]

@export_group("Cửa trước")
@export var goc_mo_cua: float = 1.5
@export var giay_mo_cua_truoc: float = 3.2
@export var giay_sap_cua: float = 0.17
@export_group("Chuông và tấm ảnh")
@export var giay_im: float = 2.6
## Mãi không chụp flash thì ngần này giây tự qua đoạn sau.
@export var giay_cho_chup: float = 30.0
@export_group("Trốn")
@export var giay_chay_tron: float = 5.0
@export var giay_dung_truoc_tu: float = 3.6
@export var giay_ngoi_tu: float = 14.0
@export_group("Săn thật")
@export var giay_mo_cua: float = 1.6
@export var tieng_mo_cua: float = 5.0
## Người chơi vừa vào nhà thì lão còn nấn ná trong phòng ăn ngần này giây, đủ để nhìn quanh và nấp.
@export var giay_nan_na: float = 7.0
@export var tam_nghe_tim: float = 9.0

var doan := Doan.CONG
var _cho_bong := false
var _co_bong := false
var _gio: float = 0.0
## Từ lần cuối tìm thêm được gì, để biết lúc nào nên gợi ý.
var _gio_tim: float = 0.0
var _da_goi := false
var _dang_bat := false
var _im := false
var _cua_truoc_mo := false
var _buoc_tron: int = 0
var _tu_ghe: ChoTron
var _luc_lac_luc: int = -5000
var _canh_bat := CanhBat.new()
var _nen := AudioStreamPlayer.new()
var _gio_loa := AudioStreamPlayer.new()
var _tim := AudioStreamPlayer.new()

@onready var nha: NhaOngLam = get_parent()
@onready var nguoi: NguoiChoi = $"../NguoiChoi"
@onready var gd: GiaoDien = $"../GiaoDien"
@onready var lao: LaoKhang = $"../Lao"
@onready var nao: NaoAI = $"../Lao/NaoAI"
@onready var tranh: TranhNa = $"../NhaBayGio/TranhNa"
@onready var chia: TimChia = $"../NhaBayGio/TimChia"
@onready var _cua: Node3D = $"../CuaTre"
@onready var _vat_cua: VatTuongTac = $"../MoCuaTre"
@onready var _cua_truoc: Node3D = $"../CuaTruoc"
@onready var _vat_cua_truoc: VatTuongTac = $"../MoCuaTruoc"
@onready var _chup_thu: BangChung = $"../ChupThu"
@onready var _anh_mat: OmniLight3D = $"../AnhMat"
@onready var _den_xe: SpotLight3D = $"../DenXe"


func _ready() -> void:
	add_child(_canh_bat)
	for cap: Array in [[_nen, "nen_cang"], [_gio_loa, "gio"], [_tim, "tim"]]:
		var loa: AudioStreamPlayer = cap[0]
		loa.stream = AmThanh.lay_lap(cap[1])
		loa.volume_db = -60.0
		add_child(loa)
		loa.play()
	lao.san_go = true
	nao.tuyen = PackedVector3Array(TUYEN)
	nao.dung_moc = PackedFloat32Array(DUNG_MOC)
	nao.set_physics_process(false)
	nao.doi_trang_thai.connect(_lao_doi_trang_thai)
	lao.da_bat.connect(func(_n: NguoiChoi) -> void: _bi_bat())
	_vat_cua.da_dung.connect(func(_v: VatTuongTac, _n: NguoiChoi) -> void: _dung_cua())
	_vat_cua_truoc.loi_nhac = tr("d_mo_cua")
	_vat_cua_truoc.da_dung.connect(func(_v: VatTuongTac, _n: NguoiChoi) -> void: _thu_cua_truoc())
	chia.tien_them.connect(_viec_san)
	chia.bat_dau_choi.connect(_cat_lao)
	_dat_cua_tre(false)


## Gọi khi bắt đầu chơi, hoặc chơi tiếp từ bản lưu.
func bat_dau() -> void:
	nguoi.may.sap_chup.connect(_sap_chup)
	nguoi.may.da_chup.connect(_da_chup)
	nguoi.dat_cho(TienTrinh.tai_lai())
	gd.hien_tam(false)
	if TienTrinh.roi(&"d_bat"):
		_den_xe.visible = false
		nha.chong.dat_xong()
		await _tinh_day(false)
	elif TienTrinh.roi(&"d_chong"):
		_den_xe.visible = false
		nha.chong.dat_xong()
		await gd.man_den(0.0, 1.4)
		_tha()
		_sang(Doan.CHUONG)
	else:
		await _mo_dau()


func _sang(moi: Doan) -> void:
	doan = moi
	_gio = 0.0
	sang_doan.emit(moi)
	match moi:
		Doan.CHUONG: _chuong()
		Doan.TRON: _tron()
		Doan.TRE: _phong_tre()


func _tha() -> void:
	nguoi.khoa = false
	gd.hien_tam(true)


func _cho(giay: float) -> void:
	await get_tree().create_timer(giay, false).timeout


# ---------- Cổng ----------
func _mo_dau() -> void:
	if nha.co_mo_dau:
		await gd.dong_chu("dt_dem", 2.4)
	await gd.man_den(0.0, 1.6)
	create_tween().tween_property(_den_xe, "light_energy", 0.0, 9.0).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	if nha.co_mo_dau:
		await gd.thoai("c0_15_ha")
		await gd.dong_chu("ui_ten_game", 2.2, 92)
	_tha()
	gd.viec(tr("d_chup_thu"), true)
	await _cho(1.0)
	if nha.co_mo_dau:
		await gd.thoai("c1_01_ha")


# ---------- Cửa trước ----------
## Đặt cửa ngay, không có tiếng.
func dat_cua_truoc(mo: bool) -> void:
	_cua_truoc_mo = mo
	_cua_truoc.rotation.y = goc_mo_cua if mo else 0.0
	_vat_cua_truoc.cho_dung(not mo)


func _thu_cua_truoc() -> void:
	AmThanh.phat_tai(nha, "xich", _vat_cua_truoc.global_position, -16.0)
	gd.thoai("c1_24_ha" if doan == Doan.CONG else "c1_17_ha")


## Chụp xong hòm thư thì cửa tự hé, rồi mở hẳn.
func _cua_tu_mo() -> void:
	_chup_thu.remove_from_group(BangChung.NHOM)
	gd.viec("")
	# Đợi hạ máy, để người chơi thấy cửa mở
	var het := Time.get_ticks_msec() + 7000
	while nguoi.may.dang_giu and Time.get_ticks_msec() < het:
		await get_tree().physics_frame
	await _cho(0.9)
	_vat_cua_truoc.cho_dung(false)
	AmThanh.phat_tai(nha, "cua", _vat_cua_truoc.global_position, 6.0, 9.0)
	var t := create_tween().set_trans(Tween.TRANS_SINE)
	t.tween_property(_cua_truoc, "rotation:y", goc_mo_cua * 0.16, giay_mo_cua_truoc * 0.3)
	t.tween_interval(0.5)
	t.tween_property(_cua_truoc, "rotation:y", goc_mo_cua, giay_mo_cua_truoc * 0.7)
	await _cho(1.2)
	gd.thoai("c1_22_ha")
	await t.finished
	_cua_truoc_mo = true
	gd.viec(tr("d_vao_nha"), true)


## Người chơi đã vào hẳn, ra khỏi tầm quét của cánh cửa.
func _qua_cua() -> bool:
	var toi := (nguoi.global_position - _cua_truoc.global_position) * Vector3(1, 0, 1)
	return nha.trong_nha and nguoi.global_position.z < -0.6 and toi.length() > 1.75


## Cửa sập và kẹt cứng. Lần nào vào nhà cũng vậy, không thì người chơi chạy ngược ra sân được.
func _dong_sap() -> void:
	_cua_truoc_mo = false
	var t := create_tween()
	t.tween_property(_cua_truoc, "rotation:y", 0.0, giay_sap_cua).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	await t.finished
	AmThanh.phat_tai(nha, "cua_sap", _vat_cua_truoc.global_position, 6.0, 8.0)
	nguoi.rung(0.35, 0.4)
	_vat_cua_truoc.cho_dung(true)


func _sap_cua_truoc() -> void:
	gd.viec("")
	await _dong_sap()
	_sang(Doan.CHONG_ANH)
	await _cho(0.9)
	if nha.co_mo_dau:
		await gd.thoai("c1_23_ha")
	if doan == Doan.CHONG_ANH:
		gd.viec(tr("ca_viec"), true)


func _process(delta: float) -> void:
	var trong := nha.trong_nha
	_am_luong(_gio_loa, -60.0 if _im else (-27.0 if trong else -14.0), delta)
	var gan := lao.global_position.distance_to(nguoi.global_position) if lao.hoat_dong else INF
	_am_luong(_tim, lerpf(-4.0, -40.0, gan / tam_nghe_tim) if gan < tam_nghe_tim else -60.0, delta)
	var cang := lao.hoat_dong and (nao.trang_thai == NaoAI.TrangThai.DUOI or doan == Doan.TRON)
	_am_luong(_nen, -60.0 if _im else (-10.0 if cang else (-26.0 if lao.hoat_dong else -60.0)), delta)


func _am_luong(loa: AudioStreamPlayer, db: float, delta: float) -> void:
	loa.volume_db = move_toward(loa.volume_db, db, delta * 24.0)


func _physics_process(delta: float) -> void:
	_gio += delta
	match doan:
		Doan.CONG:
			if _cua_truoc_mo and not nguoi.khoa and _qua_cua():
				_sap_cua_truoc()
		Doan.CHUONG:
			if _cho_bong and _gio > giay_cho_chup and not nguoi.may._dang_chup:
				_cho_bong = false
				_sang(Doan.TRON)
		Doan.TRON:
			_lao_di_tim()
		Doan.BAT:
			_cho_ra_tu()
		Doan.SAN:
			if _cua_truoc_mo and not nguoi.khoa and _qua_cua():
				_dong_sap()
			if not _dang_bat and not lao.hoat_dong and not chia.bo.dang_choi and nha.trong_nha and nguoi.global_position.z < -0.6:
				_tha_lao()
			if nha.trong_nha and TienTrinh.roi(&"d_khoa") and not TienTrinh.roi(&"d_chia") and not chia.bo.dang_choi:
				_gio_tim += delta
				if _gio_tim > chia.giay_goi_y and not _da_goi:
					_da_goi = true
					gd.viec(tr(chia.goi_y()), true)
			if _cua_dang_mo() and _trong_phong_tre():
				_sang(Doan.TRE)


# ---------- Chồng ảnh xong ----------
func _da_chup(kq: BangChung.KetQua, ma: StringName, tam: Image) -> void:
	if _co_bong:
		_xong_tam_bong(tam)
	elif doan == Doan.CONG and kq == BangChung.KetQua.DUOC and ma == _chup_thu.ma:
		_cua_tu_mo()
	elif doan <= Doan.CHONG_ANH and kq == BangChung.KetQua.DUOC and ma == &"bc01":
		gd.khung.chi_dan("")
		gd.viec("")
		TienTrinh.dat(&"d_chong")
		TienTrinh.luu(nguoi.global_transform)
		# Đợi hạ máy, để tiếng chuông không đè lên lúc còn đang ngắm
		var het := Time.get_ticks_msec() + 9000
		while nguoi.may.dang_giu and Time.get_ticks_msec() < het:
			await get_tree().physics_frame
		_sang(Doan.CHUONG)


# ---------- Hai tiếng chuông ----------
func _chuong() -> void:
	_im = true
	await _cho(giay_im)
	AmThanh.phat_tai(nha, "chuong_1", Vector3(-1, 1.4, -21), 2.0, 5.0, 0.0, AmThanh.KENH_TUONG)
	await _cho(2.8)
	AmThanh.phat_tai(nha, "chuong_2", CUOI_HANH_LANG + Vector3.UP * 1.4, 6.0, 7.0)
	await _cho(1.6)
	await gd.thoai("c1_04_ha")
	await _tat_den_pin()
	gd.thoai("c1_21_ha")
	gd.viec(tr("d_flash"), true)
	_gio = 0.0
	_cho_bong = true


func _tat_den_pin() -> void:
	AmThanh.phat(self, "den_chap", -8.0)
	if not CaiDat.giam_nhap_nhay:
		for giay: float in [0.09, 0.18, 0.07, 0.2]:  # dưới 3 lần sáng tối mỗi giây
			nguoi.dat_den(not nguoi.den_sang)
			await _cho(giay + 0.12)
	nguoi.dat_den(false)
	nguoi.co_den = false


## Lão chỉ có mặt trong tấm ảnh: hiện đúng lúc màn trập mở rồi mất.
func _sap_chup() -> void:
	if not _cho_bong:
		return
	var mat := nguoi.mat
	for cho: Vector3 in CHO_BONG:
		var toi := cho + Vector3.UP * 1.5 - mat.global_position
		if toi.length() > 4.0 and toi.normalized().dot(-mat.global_basis.z) > 0.9 and _thoang(cho):
			_hien_bong(cho)
			return
	# Đứng chỗ khác thì lão hiện ngay trước ống kính, chỗ nào trống
	var truoc := (-mat.global_basis.z * Vector3(1, 0, 1)).normalized()
	var ban_do := nguoi.get_world_3d().navigation_map
	for xa: float in [8.0, 6.5, 5.0, 3.8]:
		var muon := nguoi.global_position * Vector3(1, 0, 1) + truoc * xa
		var cho := NavigationServer3D.map_get_closest_point(ban_do, muon)
		if Vector2(cho.x - muon.x, cho.z - muon.z).length() < 0.4 and _thoang(cho):
			_hien_bong(cho)
			return


func _thoang(cho: Vector3) -> bool:
	var tia := PhysicsRayQueryParameters3D.create(nguoi.mat.global_position, cho * Vector3(1, 0, 1) + Vector3.UP * 1.6, NaoAI.LOP_TUONG)
	return nguoi.get_world_3d().direct_space_state.intersect_ray(tia).is_empty()


func _hien_bong(cho: Vector3) -> void:
	_cho_bong = false
	_co_bong = true
	var toi := nguoi.global_position - cho
	lao.dung_yen(cho * Vector3(1, 0, 1), atan2(toi.x, toi.z))
	lao.nhin_vao = nguoi.mat.global_position
	_roi_lao(3.2, 5.0)  # đèn flash không với tới cuối hành lang


## Rọi lão từ phía người chơi, để nhận ra trong bóng tối.
func _roi_lao(manh: float, tam: float) -> void:
	var toi := (nguoi.global_position - lao.global_position) * Vector3(1, 0, 1)
	_anh_mat.global_position = lao.global_position + toi.normalized() * minf(1.5, toi.length() * 0.6) + Vector3.UP * 1.5
	_anh_mat.light_color = Color(0.86, 0.92, 1.0)
	_anh_mat.omni_range = tam
	_anh_mat.light_energy = manh


func _tat_roi() -> void:
	_anh_mat.light_energy = 0.0
	_anh_mat.light_color = Color(1, 0.62, 0.35)
	_anh_mat.omni_range = 1.7


func _xong_tam_bong(tam: Image) -> void:
	_co_bong = false
	_tat_roi()
	lao.xuat_hien(false)
	gd.khung.xem_tam(tam, 4.0)
	await _cho(1.4)
	AmThanh.phat(self, "luc_lac_1", -18.0)
	await gd.thoai("c1_05_ha")
	_sang(Doan.TRON)


# ---------- Trốn tủ ----------
func _tron() -> void:
	nguoi.co_den = true
	nguoi.dat_den(true)
	_im = false
	_buoc_tron = 0
	_tu_ghe = null
	gd.viec(tr("d_tron"))
	# Chỉ lục lạc, không có chuông: chuông trong game luôn hai tiếng rồi ngừng, tiếng thứ ba là bí mật tới cuối truyện
	AmThanh.phat_tai(nha, "luc_lac_dai", CUOI_HANH_LANG + Vector3.UP, 5.0, 7.0)
	await _cho(giay_chay_tron)
	if doan != Doan.TRON or _dang_bat:
		return
	lao.xuat_hien(true, _cho_xuat_phat(), 0.0)
	_gio = 0.0
	_buoc_tron = 1


## Chỗ trên đường tuần tra xa và khuất người nhất.
func _cho_xuat_phat() -> Vector3:
	var tot := TUYEN[0]
	var diem := -INF
	for cho in TUYEN:
		var xa := cho.distance_to(nguoi.global_position)
		var gia := minf(xa, 12.0) + (0.0 if xa < 14.0 and _thoang(cho) else 8.0)
		if gia > diem:
			diem = gia
			tot = cho
	return tot


## Đoạn này lão đi theo đường viết sẵn, não tắt. Trốn thì lão ghé trước tủ rồi đi; bị thấy thì đuổi thật.
func _lao_di_tim() -> void:
	if _buoc_tron == 0 or _dang_bat:
		return
	var xa := lao.global_position.distance_to(nguoi.global_position)
	lao.huong_nhin = Vector3.ZERO
	if nao._nhin_thay(nguoi, xa):
		lao.dich = nguoi.global_position
		lao.nhip = LaoKhang.Nhip.DUOI
		lao.thu_bat(nguoi)
		return
	match _buoc_tron:
		1:
			lao.nhip = LaoKhang.Nhip.DI
			if nguoi.dang_tron():
				_tu_ghe = nguoi.tu
				lao.dich = _tu_ghe.to_global(Vector3(0.1, 0, 1.25))
				if lao.toi_noi(0.4) or _gio > 25.0:
					_gio = 0.0
					_buoc_tron = 2
					_dung_truoc_tu()
			else:  # chưa trốn: đi về phía có người, nghe tiếng chân mà tới
				lao.dich = nguoi.global_position
		2:
			lao.nhip = LaoKhang.Nhip.DUNG
			lao.huong_nhin = (_tu_ghe.global_position - lao.global_position) * Vector3(1, 0, 1)
			if _gio > giay_dung_truoc_tu:
				_gio = 0.0
				_buoc_tron = 3
				_tat_roi()
		3:
			lao.dich = _xa_tu_nhat()
			lao.nhip = LaoKhang.Nhip.DI
			if _gio > 7.0:
				lao.xuat_hien(false)
				_buoc_tron = 0
				_im = true
				_sang(Doan.BAT)


func _dung_truoc_tu() -> void:
	_roi_lao(0.35, 3.0)
	await _cho(1.3)
	AmThanh.phat_tai(nha, "suyt", nguoi.mat.to_global(Vector3(-0.35, 0, 0.1)), 2.0, 1.0)
	gd.thoai("c1_08_tre")


func _xa_tu_nhat() -> Vector3:
	var tot := TUYEN[0]
	for cho in TUYEN:
		if cho.distance_to(_tu_ghe.global_position) > tot.distance_to(_tu_ghe.global_position):
			tot = cho
	return tot


# ---------- Bị bắt sắp đặt ----------
func _cho_ra_tu() -> void:
	if _dang_bat:
		return
	if nguoi.dang_tron():
		if _gio > giay_ngoi_tu:
			lao.global_position = _tu_ghe.to_global(Vector3(0, 0, 1.2)) if _tu_ghe else nguoi.global_position
			AmThanh.phat_tai(nha, "tu", nguoi.global_position, 4.0)
			_bi_bat()
		else:
			_buoc_tron = 0
	elif _buoc_tron == 0:
		_buoc_tron = 1
		_gio = 0.0
	elif _gio > 1.7:  # vừa thở ra thì bị vồ từ sau lưng
		lao.global_position = nguoi.global_position + nguoi.global_basis.z * 1.2
		_bi_bat()


func _bi_bat() -> void:
	if _dang_bat or nguoi.khoa:
		return
	_dang_bat = true
	var sap_dat := doan in [Doan.TRON, Doan.BAT]
	nguoi.khoa = true
	_tat_roi()
	nao.set_physics_process(false)
	if not sap_dat:
		TienTrinh.so_lan_bi_bat += 1
		_mat_pin()
	await _canh_bat.vo(nguoi, lao, gd, _anh_mat, "")
	_dang_bat = false
	if sap_dat:
		TienTrinh.dat(&"d_bat")
	TienTrinh.luu(Transform3D(Basis.IDENTITY, NhaOngLam.CHO_BAT_DAU))
	if not sap_dat:
		await gd.dong_chu("bao_mat_gio", 1.6)
	await _tinh_day(sap_dat)


## Mất viên pin đang dùng; còn viên dự phòng thì thay luôn, hết thì phải ủ ấm.
func _mat_pin() -> void:
	SoTay.pin = 1.0 if SoTay.pin_du > 0 else 0.0
	SoTay.pin_du = maxi(0, SoTay.pin_du - 1)


## Tỉnh dậy bên cổng. lan_dau: vừa qua cảnh sắp đặt.
func _tinh_day(lan_dau: bool) -> void:
	_im = false
	_cho_bong = false
	_buoc_tron = 0
	lao.xuat_hien(false)
	_dat_cua_tre(false)
	dat_cua_truoc(true)
	_vat_cua.cho_dung(true)
	_vat_cua.giu_giay = giay_mo_cua
	chia.bo.dung_lai()
	chia.cap_nhat()
	tranh.dat(0.0)
	$"../TrangPhongTre/Hat".light_energy = 0.0
	nguoi.dat_cho(TienTrinh.tai_lai())
	nguoi.dau.position.y = 0.35  # nằm dưới tuyết rồi nhổm dậy
	nguoi.dau.rotation.x = 0.5
	nguoi.co_den = true
	nguoi.dat_den(true)
	create_tween().tween_property(nguoi.dau, "rotation:x", 0.0, 2.2).set_trans(Tween.TRANS_SINE)
	_sang(Doan.SAN)
	await gd.man_den(0.0, 2.0)
	_tha()
	if lan_dau:
		await gd.thoai("c1_07_ha")
		await gd.thoai("c1_16_ha")
	_viec_san()


## Việc đang phải làm: tới phòng cuối, tìm chìa, hay mang chìa về. Tìm thêm được gì thì tính lại giờ gợi ý.
func _viec_san() -> void:
	_gio_tim = 0.0
	_da_goi = false
	if TienTrinh.roi(&"d_chia"):
		gd.viec(tr("d_co_chia"), true)
	elif TienTrinh.roi(&"d_giay_4"):
		gd.viec(tr("d_viec_dem"), true)
	elif TienTrinh.roi(&"d_khoa"):
		gd.viec(tr("d_viec_chia"), true)
	else:
		gd.viec(tr("d_san"))


# ---------- Săn thật ----------
## Đang chơi với Bo thì lão không bắt ai. Chơi xong lão ra lại qua _tha_lao().
func _cat_lao() -> void:
	nao.set_physics_process(false)
	await _cho(0.4)  # màn hình đã tối, người chơi không thấy lão biến mất
	lao.xuat_hien(false)


func _tha_lao() -> void:
	# Bắt đầu trong phòng ăn, khuất hẳn cửa trước: người vừa vào có thời gian nhìn quanh và nấp
	var moc := 2 + TienTrinh.so_lan_bi_bat % 2
	var cho := TUYEN[moc]
	lao.xuat_hien(true, cho, PI)
	nao.set_physics_process(true)
	nao.bat_dau(moc, giay_nan_na)
	AmThanh.phat_tai(nha, "chuong_1", cho + Vector3.UP * 1.4, 2.0, 6.0)
	if TienTrinh.so_lan_bi_bat == 0 and not TienTrinh.roi(&"d_khoa"):
		await _cho(2.5)
		if doan == Doan.SAN and lao.hoat_dong:
			gd.viec(tr("d_ron_ren"))


## Lục lạc rung dồn đúng lúc lão bắt đầu lao tới, để người chơi biết mà chạy.
func _lao_doi_trang_thai(moi: NaoAI.TrangThai) -> void:
	var gio := Time.get_ticks_msec()
	if moi in [NaoAI.TrangThai.DUOI, NaoAI.TrangThai.KIEM_TRA] and gio - _luc_lac_luc > 5000:
		_luc_lac_luc = gio
		AmThanh.phat_tai(nha, "luc_lac_dai", lao.global_position + Vector3.UP, 4.0, 7.0, 0.04)


# ---------- Cửa phòng trẻ em ----------
func _dat_cua_tre(mo: bool) -> void:
	_cua.rotation.y = -1.45 if mo else 0.0
	($"../CuaTre/Than/Hinh" as CollisionShape3D).set_deferred(&"disabled", mo)
	_vat_cua.loi_nhac = tr("d_mo_cua")


func _cua_dang_mo() -> bool:
	return _cua.rotation.y < -0.6


func _trong_phong_tre() -> bool:
	var p := nguoi.global_position
	return p.x > 0.45 and p.z < -8.3


func _dung_cua() -> void:
	if doan != Doan.SAN:
		AmThanh.phat_tai(nha, "xich", _vat_cua.global_position, -16.0)
		gd.thoai("c1_17_ha")
		return
	if not TienTrinh.roi(&"d_chia"):
		AmThanh.phat_tai(nha, "xich", _vat_cua.global_position, -14.0)
		nguoi.bao_tieng(tieng_mo_cua)
		gd.thoai("c1_25_ha")
		if not TienTrinh.roi(&"d_khoa"):
			TienTrinh.dat(&"d_khoa")
			TienTrinh.luu(Transform3D(Basis.IDENTITY, NhaOngLam.CHO_BAT_DAU))
			_viec_san()
		return
	AmThanh.phat(self, "kim_loai", -14.0)
	_vat_cua.cho_dung(false)
	AmThanh.phat_tai(nha, "cua", _vat_cua.global_position, -4.0)
	nguoi.bao_tieng(tieng_mo_cua)
	($"../CuaTre/Than/Hinh" as CollisionShape3D).set_deferred(&"disabled", true)
	create_tween().tween_property(_cua, "rotation:y", -1.45, 0.8).set_trans(Tween.TRANS_SINE)


# ---------- Phòng trẻ em và màn kết ----------
func _phong_tre() -> void:
	gd.viec("")
	nao.set_physics_process(false)
	var co_duoi := lao.hoat_dong and lao.global_position.distance_to(nguoi.global_position) < 9.0
	lao.xuat_hien(false)
	_vat_cua.cho_dung(false)
	($"../CuaTre/Than/Hinh" as CollisionShape3D).set_deferred(&"disabled", false)
	create_tween().tween_property(_cua, "rotation:y", 0.0, 0.16).set_ease(Tween.EASE_IN)
	AmThanh.phat_tai(nha, "cua_sap", _vat_cua.global_position, 4.0)
	nguoi.rung(0.3, 0.3)
	create_tween().tween_property($"../TrangPhongTre/Hat", "light_energy", 0.9, 4.0)
	await _cho(1.4)
	# Lão tới tận cửa rồi đứng lại
	for i in 4:
		AmThanh.phat_tai(nha, "buoc_lao_go_%d" % (1 + i % 4), Vector3(-1.0, 0.1, -7.4 - i * 0.75), 2.0, 4.0, 0.05, AmThanh.KENH_TUONG)
		await _cho(0.45 if co_duoi else 0.75)
	AmThanh.phat_tai(nha, "chuong_2", Vector3(-0.8, 1.3, -9.95), 2.0, 4.0, 0.0, AmThanh.KENH_TUONG)
	await _cho(2.6)
	_im = true
	await gd.thoai("c1_18_ha")
	await _cho(1.2)
	for i in TranhNa.BUC.size() - 1:
		if i == 1:
			gd.thoai("c1_19_ha")
		await tranh.ve(i)
		await _cho(0.35)
	await _cho(0.8)
	await tranh.ve(TranhNa.BUC.size() - 1)
	await _cho_nhin(tranh.cho_buc_cuoi(), 10.0)
	await _cho(0.6)
	await gd.thoai("c1_20_ha")
	await _cho(1.8)
	# Hai tiếng chuông, ngay sau lưng
	for ten: String in ["chuong_1", "chuong_2"]:
		AmThanh.phat_tai(nha, ten, nguoi.mat.to_global(Vector3(0.1, 0, 1.1)), 9.0, 3.0)
		await _cho(1.3)
	_sang(Doan.HET)
	nguoi.khoa = true
	nguoi.dat_den(false)
	gd.an_chu(true)
	await gd.man_den(1.0, 0.04)
	AmThanh.phat(self, "cua_sap", linear_to_db(maxf(0.001, CaiDat.am_luong_hu)))
	await _cho(2.2)
	gd.an_chu(false)
	gd.noi("", 0.0)
	await gd.dong_chu("ui_ten_game", 3.0, 92)
	TienTrinh.xoa_tep()
	gd.tiep_tuc.connect(func() -> void: gd.bat_dau_moi.emit())
	gd.mo_bang(tr("d_het"), tr("d_het_chu"), tr("ui_choi_moi"), false)


## Đợi người chơi quay ra nhìn. Lâu quá thì thôi, đi tiếp.
func _cho_nhin(diem: Vector3, giay: float) -> void:
	var cho := 0.0
	while cho < giay:
		if (diem - nguoi.mat.global_position).normalized().dot(-nguoi.mat.global_basis.z) > 0.86:
			return
		await get_tree().physics_frame
		cho += get_physics_process_delta_time()
