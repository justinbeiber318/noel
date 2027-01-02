class_name KichBanDemo
extends Node
## Mạch truyện của bản demo, theo 10_TIEN_DO_VA_DEMO mục 2: chụp hòm thư thì cửa tự mở, vào thì sập lại, chồng ảnh, hai tiếng chuông, trốn tủ, bị bắt sắp đặt,
## săn thật, phòng trẻ em, màn kết. Mỗi lúc đúng một đoạn, đổi qua _sang().

signal sang_doan(moi: Doan)

enum Doan { CONG, CHONG_ANH, KHOC, CHUONG, TRON, BAT, SAN, TRE, HET }

const CUOI_HANH_LANG := Vector3(-1.0, 0, -12.2)
## Lão tuần tra: cuối hành lang, phòng ăn, đứng trước lò sưởi, sảnh, rồi vòng lại hành lang.
## Lão đứng canh cuối hành lang đủ lâu để người nấp ở sảnh kịp qua lò sưởi. Lúc lão ở phòng ăn và phòng khách là lúc lẻn qua hành lang được.
const TUYEN: Array[Vector3] = [Vector3(-1.0, 0, -12.2), Vector3(-1.0, 0, -8.7), Vector3(-2.9, 0, -8.6), Vector3(-3.1, 0, -11.0), Vector3(-5.8, 0, -7.0), Vector3(-4.95, 0, -5.3),
	Vector3(-6.1, 0, -3.2), Vector3(-3.0, 0, -2.9), Vector3(-0.6, 0, -3.4), Vector3(-1.0, 0, -7.0)]
const DUNG_MOC: Array[float] = [6.0, 0.0, 0.0, 1.5, 1.5, 0.0, 5.0, 0.0, 1.0, 0.0]
## Tầng hai: đầu hành lang, phòng làm việc, qua cửa thông sang phòng ngủ, rồi ra lại đầu cầu thang.
const TUYEN_TREN: Array[Vector3] = [Vector3(-6.6, 3.2, -7.0), Vector3(-4.55, 3.2, -9.0), Vector3(-4.6, 3.2, -12.05), Vector3(-2.75, 3.2, -12.0), Vector3(-1.5, 3.2, -9.0), Vector3(-1.45, 3.2, -7.0), Vector3(1.6, 3.2, -7.0)]
const DUNG_TREN: Array[float] = [3.0, 1.5, 2.0, 2.5, 0.0, 1.0, 3.0]
const TIENG_KHOC := Vector3(1.9, 0.8, -10.6)
## Tin của sếp mỗi lần An tỉnh dậy sau cửa trước, theo số lần bị bắt. Lần đầu (cảnh sắp đặt) An thử cầu cứu mà tin không đi.
const TIN_SEP: Array[Array] = [
	[["toi", "sep_q0a"], ["toi", "sep_q0b"], ["chon", "sep_q_an"], ["hong"]],
	[["toi", "sep_q1a"], ["toi", "sep_q1b"]],
	[["toi", "sep_q2a"], ["toi", "sep_q2b"]],
	[["toi", "sep_q3a"]],
	[["toi", "sep_q4a"], ["toi", "sep_q4b"]],
	[["toi", "sep_q5a"], ["toi", "sep_q5b"]],
]
const LAN_KET_GIO := 4
## Chỗ lão có thể đứng trong tấm ảnh.
const CHO_BONG: Array[Vector3] = [Vector3(-1.0, 0, -3.4), Vector3(-1.0, 0, -8.6), Vector3(-1.0, 0, -7.4), Vector3(-1.0, 0, -11.0)]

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
## Vừa tỉnh dậy: lão chưa ra cho tới khi An đi khỏi chỗ nằm, hoặc hết ngần này giây.
@export var giay_yen: float = 9.0
## Đi hết ngần này vòng thì lão đổi tầng: tầng trệt, tầng hai.
@export var so_vong: Array[int] = [3, 2]
## Bắt đầu chồng ảnh trên lầu được ngần này giây thì lão đi lên.
@export var giay_lao_len: float = 4.0
@export var giay_khoc: float = 17.0
@export var tam_khoc: float = 8.0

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
var _lao_tren := false
var _vua_co_chia := false
var _da_len := false
var _cho_khoc: float = 0.0
var _cho_ra := Vector3.ZERO
var _vet_lan := Decal.new()
var _gio_yen: float = 0.0
var _loa_khoc := AudioStreamPlayer3D.new()
var ket := DoanKet.new()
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
@onready var _vat_kho: VatTuongTac = $"../MoCuaKho"
@onready var _vat_cua_truoc: VatTuongTac = $"../MoCuaTruoc"
@onready var _chup_thu: BangChung = $"../ChupThu"
@onready var _anh_mat: OmniLight3D = $"../AnhMat"
@onready var _den_xe: SpotLight3D = $"../DenXe"


func _ready() -> void:
	add_child(_canh_bat)
	nha.add_child.call_deferred(ket)
	($"../ChongLau" as ChongAnh).doi.connect(func(lam: bool) -> void:
		if lam:
			_lao_len())
	for cap: Array in [[_nen, "nen_cang"], [_gio_loa, "gio"], [_tim, "tim"]]:
		var loa: AudioStreamPlayer = cap[0]
		loa.stream = AmThanh.lay_lap(cap[1])
		loa.volume_db = -60.0
		if loa != _tim:  # nhịp tim báo lão ở gần, không tính là tiếng nền
			loa.bus = AmThanh.KENH_NEN
		add_child(loa)
		loa.play()
	_loa_khoc.stream = AmThanh.lay("khoc")
	_loa_khoc.bus = AmThanh.KENH_TUONG
	_loa_khoc.unit_size = 5.0
	_loa_khoc.position = TIENG_KHOC
	nha.add_child.call_deferred(_loa_khoc)
	_dung_vet_lan()
	lao.san_go = true
	_dat_tang(false)
	nao.set_physics_process(false)
	nao.doi_trang_thai.connect(_lao_doi_trang_thai)
	lao.da_bat.connect(func(_n: NguoiChoi) -> void: _bi_bat())
	_vat_cua.da_dung.connect(func(_v: VatTuongTac, _n: NguoiChoi) -> void: _dung_cua())
	_vat_cua_truoc.loi_nhac = tr("d_mo_cua")
	_vat_cua_truoc.da_dung.connect(func(_v: VatTuongTac, _n: NguoiChoi) -> void: _thu_cua_truoc())
	chia.tien_them.connect(func() -> void:
		_viec_san()
		if lao.hoat_dong:  # tìm thêm được gì là lão mò tới đúng tầng đó
			_dat_tang(nguoi.global_position.y > 2.0))
	chia.co_chia.connect(func() -> void: _vua_co_chia = true)
	_vat_kho.loi_nhac = tr("pt_xem")
	_vat_kho.da_dung.connect(func(_v: VatTuongTac, _n: NguoiChoi) -> void: _xem_kho())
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
		await _tinh_day(false, false)
	elif TienTrinh.roi(&"d_chong"):
		_den_xe.visible = false
		nha.chong.dat_xong()
		await gd.man_den(0.0, 1.4)
		_tha()
		_sang(Doan.CHUONG if TienTrinh.roi(&"d_khoa") else Doan.KHOC)
	else:
		await _mo_dau()


func _sang(moi: Doan) -> void:
	doan = moi
	_gio = 0.0
	_dat_may(moi)
	sang_doan.emit(moi)
	match moi:
		Doan.KHOC: _khoc()
		Doan.CHUONG: _chuong()
		Doan.TRON: _tron()
		Doan.TRE: _phong_tre()


## Chế độ máy ảnh theo đoạn. Bóng lão chỉ có trong ảnh flash, nên lúc đó khoá ở Chụp thường.
func _dat_may(moi: Doan) -> void:
	var may := nguoi.may
	if moi == Doan.CHONG_ANH:
		may.dat_che_do(true)
	elif moi != Doan.KHOC and moi != Doan.TRE:
		may.dat_che_do(false)
	may.khoa_che_do = moi in [Doan.CONG, Doan.CHUONG, Doan.TRON, Doan.BAT]
	for c: ChongAnh in nha.cac_chong.slice(1):
		c.mo = moi in [Doan.KHOC, Doan.SAN]


## Tấm ảnh cuối, trên lầu: đang chồng thì lão từ dưới nhà đi lên. Chỉ một lần.
func _lao_len() -> void:
	if _da_len or doan != Doan.SAN or not lao.hoat_dong or nao.trang_thai == NaoAI.TrangThai.DUOI:
		return
	_da_len = true
	await _cho(giay_lao_len)
	if doan != Doan.SAN or not lao.hoat_dong or _dang_bat or chia.bo.dang_choi or nao.trang_thai == NaoAI.TrangThai.DUOI:
		return
	_dat_tang(true)
	AmThanh.phat_tai(nha, "luc_lac_dai", Vector3(1.5, 1.6, -3.2), 3.0, 8.0)
	nao.lao_toi(Vector3(-2.6, 3.2, -7.0))
	gd.thoai("c1_64_ha")


func _tha() -> void:
	nguoi.khoa = false
	gd.hien_tam(true)


func _cho(giay: float) -> void:
	await get_tree().create_timer(giay, false).timeout


# ---------- Cổng ----------
func _mo_dau() -> void:
	if nha.co_mo_dau:
		await gd.dong_chu("dt_chieu", 3.0)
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


## Cửa sập và kẹt cứng, từ đây tới hết demo không mở lại: bị bắt cũng tỉnh dậy trong nhà.
func _dong_sap() -> void:
	_cua_truoc_mo = false
	var t := create_tween()
	t.tween_property(_cua_truoc, "rotation:y", 0.0, giay_sap_cua).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	await t.finished
	AmThanh.phat_tai(nha, "cua_sap", _vat_cua_truoc.global_position, 6.0, 8.0)
	nguoi.rung(0.35, 0.4)
	_vat_cua_truoc.cho_dung(true)
	_giat_minh(_vat_cua_truoc.global_position + Vector3.UP * 0.2, 0.38, 0.9)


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
		Doan.KHOC:
			_khoc_tiep(delta)
		Doan.CHUONG:
			if _cho_bong and _gio > giay_cho_chup and not nguoi.may._dang_chup:
				_cho_bong = false
				_sang(Doan.TRON)
		Doan.TRON:
			_lao_di_tim()
		Doan.BAT:
			_cho_ra_tu()
		Doan.SAN:
			if not TienTrinh.roi(&"d_chia"):
				_khoc_tiep(delta)
			if lao.hoat_dong and nao._moc >= nao.tuyen.size() * so_vong[1 if _lao_tren else 0]:
				_dat_tang(not _lao_tren)
			if not nguoi.khoa:
				_gio_yen -= delta
				if nguoi.global_position.distance_to(NhaOngLam.CHO_TINH) > 1.8:
					_gio_yen = 0.0
			if not _dang_bat and not nguoi.khoa and _gio_yen <= 0.0 and not lao.hoat_dong and not chia.bo.dang_choi:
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
	if doan == Doan.SAN and not nguoi.may.phoi_dem:
		chia.chup_flash()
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
		await _cho(0.8)
		await gd.thoai("c1_77_ha")  # easter egg: tiếng khóc cắt ngang, không ai trả lời
		_sang(Doan.KHOC)


# ---------- Tiếng khóc ----------
## Tiếng trẻ con khóc trong phòng cuối hành lang. Đây là lý do An không bỏ đi: nghĩ lão nhốt một đứa trẻ ở đó.
func _khoc() -> void:
	gd.viec("")
	_cho_khoc = giay_khoc
	await _cho(2.2)
	_loa_khoc.play()
	await _cho(2.6)
	await gd.thoai("c1_56_ha")
	if doan == Doan.KHOC:
		gd.viec(tr("d_khoc"), true)


func _khoc_tiep(delta: float) -> void:
	_cho_khoc -= delta
	if _cho_khoc > 0.0:
		return
	var gan := nguoi.global_position.y < 1.5 and nguoi.global_position.distance_to(TIENG_KHOC) < tam_khoc
	if doan == Doan.KHOC or gan and not chia.bo.dang_choi and not _dang_bat and nao.trang_thai != NaoAI.TrangThai.DUOI:
		_cho_khoc = giay_khoc * randf_range(0.8, 1.4)
		_loa_khoc.play()


# ---------- Hai tiếng chuông ----------
func _chuong() -> void:
	_im = true
	await _cho(giay_im)
	# Tiếng thứ nhất. Tiếng thứ hai để dành tới lúc lão có thật (_tron)
	AmThanh.phat_tai(nha, "chuong_1", Vector3(0, 1.4, 12), 7.0, 9.0, 0.0, AmThanh.KENH_TUONG)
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
	if not _cho_bong or nguoi.may.phoi_dem:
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
	var san := 3.2 if nguoi.global_position.y > 1.8 else 0.0
	for xa: float in [8.0, 6.5, 5.0, 3.8, 2.8]:
		var muon := nguoi.global_position * Vector3(1, 0, 1) + truoc * xa + Vector3.UP * san
		var cho := NavigationServer3D.map_get_closest_point(ban_do, muon)
		if absf(cho.y - san) > 0.4:
			continue
		cho.y = san
		if Vector2(cho.x - muon.x, cho.z - muon.z).length() < 0.4 and _thoang(cho):
			_hien_bong(cho)
			return


func _thoang(cho: Vector3) -> bool:
	var tia := PhysicsRayQueryParameters3D.create(nguoi.mat.global_position, cho + Vector3.UP * 1.6, NaoAI.LOP_TUONG)
	return nguoi.get_world_3d().direct_space_state.intersect_ray(tia).is_empty()


func _hien_bong(cho: Vector3) -> void:
	_cho_bong = false
	_co_bong = true
	var toi := nguoi.global_position - cho
	lao.dung_yen(cho, atan2(toi.x, toi.z))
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
	# Tiếng chuông thứ hai: lần này lão có thật. Chuông trong game luôn hai tiếng rồi ngừng, tiếng thứ ba là bí mật tới cuối truyện
	_cho_ra = _cho_xuat_phat()
	AmThanh.phat_tai(nha, "chuong_2", _cho_ra + Vector3.UP * 1.4, 7.0, 8.0)
	await _cho(1.1)
	AmThanh.phat_tai(nha, "luc_lac_dai", _cho_ra + Vector3.UP, 5.0, 7.0)
	await _cho(giay_chay_tron)
	if doan != Doan.TRON or _dang_bat:
		return
	lao.xuat_hien(true, _cho_ra if _cho_ra.distance_to(nguoi.global_position) > 5.0 and not _thoang(_cho_ra) else _cho_xuat_phat(), 0.0)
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
				if lao.toi_noi(0.4) or _gio > 38.0:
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
	TienTrinh.luu(NhaOngLam.cho_tinh())
	if not sap_dat and TienTrinh.so_lan_bi_bat < LAN_KET_GIO:
		await gd.dong_chu("bao_mat_gio", 1.6)
	await _tinh_day(sap_dat)


## Mất viên pin đang dùng; còn viên dự phòng thì thay luôn, hết thì phải ủ ấm.
func _mat_pin() -> void:
	SoTay.pin = 1.0 if SoTay.pin_du > 0 else 0.0
	SoTay.pin_du = maxi(0, SoTay.pin_du - 1)


## Tỉnh dậy trên sàn, sát cửa trước đã kẹt: lão lôi An ra tới đó rồi bỏ lại. lan_dau: vừa qua cảnh sắp đặt. co_tin: rút điện thoại ra, tin của sếp; chơi tiếp từ bản lưu thì không.
func _tinh_day(lan_dau: bool, co_tin := true) -> void:
	_im = false
	_cho_bong = false
	_buoc_tron = 0
	lao.xuat_hien(false)
	_vua_co_chia = false
	_loa_khoc.stop()
	_vet_lan.visible = true
	_dat_cua_tre(false)
	dat_cua_truoc(false)
	_vat_cua.cho_dung(true)
	_vat_cua.giu_giay = giay_mo_cua
	chia.bo.dung_lai()
	chia.cap_nhat()
	tranh.dat(0.0)
	$"../TrangPhongTre/Hat".light_energy = 0.0
	nha.bong_ma.tat()
	TienTrinh.tai_lai()
	nguoi.dat_cho(NhaOngLam.cho_tinh())
	nguoi.dau.position.y = 0.35  # nằm trên sàn rồi nhổm dậy
	nguoi.dau.rotation.x = 0.5
	nguoi.co_den = true
	nguoi.dat_den(true)
	create_tween().tween_property(nguoi.dau, "rotation:x", 0.0, 2.2).set_trans(Tween.TRANS_SINE)
	_sang(Doan.SAN)
	await gd.man_den(0.0, 2.0)
	if lan_dau:
		await gd.thoai("c1_07_ha")
		await _dap_cua_truoc()
	if co_tin:
		await _xem_dien_thoai(lan_dau)
		if TienTrinh.so_lan_bi_bat == 1 and not lan_dau:
			await gd.thoai("c1_69_ha")
	_gio_yen = giay_yen
	_tha()
	_viec_san()
	if lan_dau:
		await gd.thoai("c1_16_ha")
		await gd.thoai("c1_67_ha")


## An lao vào đập cửa, giật nắm: không nhúc nhích. Người chơi phải thấy là không ra được.
func _dap_cua_truoc() -> void:
	CanhBat.quay_mat_ve(nguoi, _vat_cua_truoc.global_position + Vector3.UP * 0.2, 0.5)
	create_tween().tween_property(nguoi, "global_position:z", -0.75, 0.7).set_trans(Tween.TRANS_SINE)
	await _cho(0.75)
	for giay: float in [0.42, 0.3, 0.3, 0.55]:
		AmThanh.phat_tai(nha, "dap_cua", _vat_cua_truoc.global_position, 3.0, 5.0, 0.06)
		nguoi.rung(0.35, 0.22)
		var t := create_tween()
		t.tween_property(_cua_truoc, "rotation:y", 0.014, 0.03)
		t.tween_property(_cua_truoc, "rotation:y", 0.0, 0.1)
		await _cho(giay)
	AmThanh.phat_tai(nha, "xich", _vat_cua_truoc.global_position, -8.0)
	await gd.thoai("c1_68_ha")


## Bo bắt quả tang ăn gian lúc đang úp mặt. Màn hình đang đen. Lần ba thì bị bắt thật: trả về true.
func hu_an_gian(lan: int) -> bool:
	var goc := nguoi.rotation.y
	var ngua := nguoi.dau.rotation.x
	var manh := linear_to_db(maxf(0.001, CaiDat.am_luong_hu))
	var b := nha.bong_ma
	if lan >= 3:
		await gd.thoai("c1_70_tre")
		lao.global_position = nguoi.global_position + nguoi.global_basis.z * 1.2
		gd.man_den(0.0, 0.05)
		nguoi.khoa = false
		_bi_bat()
		return true
	nguoi.dat_den(true)
	if lan == 1:
		# Trước mặt không có gì. Rồi có hơi thở, quay lại: lão cúi sát mặt
		await gd.man_den(0.0, 0.3)
		await _cho(0.9)
		AmThanh.phat_tai(nha, "tho_lao", nguoi.mat.global_position + nguoi.global_basis.z * 0.5, 4.0, 1.5)
		await _cho(1.1)
		var sau := nguoi.global_basis.z
		var cho := nguoi.global_position + sau * 1.0
		b.hien_lao(cho - Vector3.UP * 0.16, atan2(-sau.x, -sau.z), 0.16, true, nguoi.mat.global_position)
		b.roi(nguoi.mat.global_position + sau * 0.3 - Vector3.UP * 0.3, 0.7, 1.8)
		CanhBat.quay_mat_ve(nguoi, cho + Vector3.UP * 1.66, 0.22)
		await _cho(0.16)
		AmThanh.phat(self, "hu", manh)
		nguoi.rung(1.2, 0.6)
		await _cho(0.6)
	else:
		# Mở mắt ra là nó đã ở ngay đấy
		nguoi.rotation.y = goc + PI
		nguoi.dau.rotation.x = 0.0
		var truoc := -nguoi.global_basis.z
		var mat := nguoi.mat.global_position
		b.roi(mat + Vector3.UP * 0.2, 0.45, 1.5)
		b.hien_dau(mat + truoc * 0.52, mat)
		await gd.man_den(0.0, 0.05)
		AmThanh.phat(self, "gao_bo", manh)
		nguoi.rung(1.6, 0.7)
		var t := create_tween()
		t.tween_method(func(xa: float) -> void: b.hien_dau(mat + truoc * xa - Vector3.UP * 0.02, mat, sin(xa * 60.0) * 0.12), 0.52, 0.2, 0.5).set_ease(Tween.EASE_IN)
		await t.finished
	await gd.man_den(1.0, 0.03)
	b.tat()
	nguoi.rotation.y = goc
	nguoi.dau.rotation.x = ngua
	await _cho(0.9)
	await gd.man_den(0.0, 0.4)
	return false


## Giờ trên điện thoại sau ngần này lần bị bắt. Demo không qua nửa đêm: từ lần thứ tư kẹt ở 23:59, bản chính thức mới sang 0:00.
static func gio(lan: int) -> String:
	var phut := 22 * 60 + 40 + 20 * lan if lan < LAN_KET_GIO else 23 * 60 + 59
	return "%02d:%02d" % [phut / 60, phut % 60]


## An rút điện thoại: cúi đầu, tay run, tin của sếp tới. Tin đến được mà tin gửi thì không đi.
func _xem_dien_thoai(lan_dau: bool) -> void:
	var lan := 0 if lan_dau else TienTrinh.so_lan_bi_bat
	AmThanh.phat(self, "vai", -12.0)
	gd.nhac("")
	gd.hien_tam(false)
	create_tween().tween_property(nguoi.dau, "rotation:x", -0.45, 0.5).set_trans(Tween.TRANS_SINE)
	await _cho(0.35)
	await gd.dien_thoai.chay("sep_ten", gio(lan), TIN_SEP[mini(lan, TIN_SEP.size() - 1)])
	create_tween().tween_property(nguoi.dau, "rotation:x", 0.0, 0.5).set_trans(Tween.TRANS_SINE)
	if lan_dau:
		await gd.thoai("c1_55_ha")
	elif lan == LAN_KET_GIO + 1:
		await gd.thoai("c1_66_ha")


## Vệt máu kéo lê từ hành lang ra tới chỗ An nằm.
func _dung_vet_lan() -> void:
	_vet_lan.texture_albedo = load("res://models/tu_dung/anh/vet_keo.png")
	_vet_lan.size = Vector3(0.95, 0.3, 4.9)
	_vet_lan.modulate = Color(0.34, 0.03, 0.022)
	_vet_lan.position = Vector3(-0.45, 0, -3.75)
	_vet_lan.rotation.y = -0.2
	_vet_lan.visible = false
	$"../NhaBayGio".add_child.call_deferred(_vet_lan)


## Việc đang phải làm: tới phòng cuối, tìm chìa, hay mang chìa về. Tìm thêm được gì thì tính lại giờ gợi ý.
func _viec_san() -> void:
	_gio_tim = 0.0
	_da_goi = false
	if TienTrinh.roi(&"d_chia"):
		gd.viec(tr("d_co_chia"), true)
	elif TienTrinh.roi(&"d_giay_4"):
		gd.viec(tr("d_viec_dem"), true)
	elif TienTrinh.roi(&"d_khoa"):
		gd.viec(tr("d_viec_chia" if TienTrinh.roi(&"d_giay_1") else "d_viec_lau"), true)
		if TienTrinh.so_lan_bi_bat == 0 and not TienTrinh.roi(&"d_giay_1"):
			_gio_tim = chia.giay_goi_y * 0.5  # chưa biết bắt đầu từ đâu thì gợi ý sớm hơn
	else:
		gd.viec(tr("d_san"))


# ---------- Săn thật ----------
## Đang chơi với Bo thì lão không bắt ai. Chơi xong lão ra lại qua _tha_lao().
func _cat_lao() -> void:
	nao.set_physics_process(false)
	await _cho(0.4)  # màn hình đã tối, người chơi không thấy lão biến mất
	lao.xuat_hien(false)


func _tha_lao() -> void:
	_dat_tang(false)
	if _vua_co_chia:  # vừa chơi xong với Bo: lão lao tới ngay
		_vua_co_chia = false
		lao.xuat_hien(true, _cho_xuat_phat(), 0.0)
		nao.set_physics_process(true)
		nao.bat_dau(0)
		nao.lao_toi(nguoi.global_position)
		return
	# Bắt đầu trong phòng ăn, khuất hẳn cửa trước: người vừa vào có thời gian nhìn quanh và nấp
	var moc: int = [2, 4][TienTrinh.so_lan_bi_bat % 2]
	var cho := TUYEN[moc]
	lao.xuat_hien(true, cho, PI)
	nao.set_physics_process(true)
	nao.bat_dau(moc, giay_nan_na)
	AmThanh.phat_tai(nha, "chuong_1", cho + Vector3.UP * 1.4, 2.0, 6.0)
	await _cho(1.5)
	AmThanh.phat_tai(nha, "chuong_2", cho + Vector3.UP * 1.4, 2.0, 6.0)
	if TienTrinh.so_lan_bi_bat == 0 and not TienTrinh.roi(&"d_giay_1"):
		await _cho(2.5)
		if doan == Doan.SAN and lao.hoat_dong:
			gd.viec(tr("d_ron_ren"))


func _dat_tang(tren: bool) -> void:
	_lao_tren = tren
	nao.doi_tuyen(PackedVector3Array(TUYEN_TREN if tren else TUYEN), PackedFloat32Array(DUNG_TREN if tren else DUNG_MOC))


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
	return p.x > 0.45 and p.z < -8.3 and p.y < 2.0


## Phòng kho tầng hai: đóng đinh, demo không mở.
func _xem_kho() -> void:
	AmThanh.phat_tai(nha, "cao_go", Vector3(1.2, 3.9, -8.3), 5.0, 3.5, 0.04, AmThanh.KENH_TUONG)
	gd.thoai("c1_54_ha")


func _dung_cua() -> void:
	if doan == Doan.KHOC:
		if TienTrinh.roi(&"d_khoa"):
			return
		_loa_khoc.stop()  # đang nức nở thì im bặt
		AmThanh.phat_tai(nha, "xich", _vat_cua.global_position, -14.0)
		TienTrinh.dat(&"d_khoa")
		TienTrinh.luu(nguoi.global_transform)
		gd.viec("")
		await gd.thoai("c1_25_ha")
		await _cho(0.8)
		_sang(Doan.CHUONG)
		return
	if doan != Doan.SAN:
		AmThanh.phat_tai(nha, "xich", _vat_cua.global_position, -16.0)
		gd.thoai("c1_17_ha")
		return
	if not TienTrinh.roi(&"d_chia"):
		AmThanh.phat_tai(nha, "xich", _vat_cua.global_position, -14.0)
		nguoi.bao_tieng(tieng_mo_cua)
		gd.thoai("c1_57_ha")
		if not TienTrinh.roi(&"d_khoa"):
			TienTrinh.dat(&"d_khoa")
			TienTrinh.luu(NhaOngLam.cho_tinh())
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
	await _cho(0.9)
	_giat_minh(_vat_cua.global_position + Vector3.UP * 0.3, 0.3, 1.5, 0.3)
	for giay: float in [0.55, 0.4, 0.28, 0.28, 0.9]:  # đập cửa, rồi im
		AmThanh.phat_tai(nha, "dap_cua", _vat_cua.global_position, 7.0, 6.0, 0.05)
		nguoi.rung(0.3, 0.25)
		var t := create_tween()
		t.tween_property(_cua, "rotation:y", -0.018, 0.03)
		t.tween_property(_cua, "rotation:y", 0.0, 0.1)
		await _cho(giay)
	await _cho(2.2)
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
	await _cho(1.2)
	# Sau lưng, cánh cửa từ từ mở. Lão đã vào
	AmThanh.phat_tai(nha, "cua", _vat_cua.global_position, 3.0, 5.0)
	var mo := create_tween()
	mo.tween_property(_cua, "rotation:y", -1.2, 3.4).set_trans(Tween.TRANS_SINE)
	await mo.finished
	await _cho(0.9)
	# Hai tiếng chuông, ngay sau lưng. An từ từ quay lại, màn hình tắt trước khi kịp thấy gì
	nguoi.khoa = true
	var sau := nguoi.mat.to_global(Vector3(0.1, 0, 1.1))
	AmThanh.phat_tai(nha, "chuong_1", sau, 9.0, 3.0)
	await _cho(1.3)
	AmThanh.phat_tai(nha, "chuong_2", sau, 9.0, 3.0)
	CanhBat.quay_mat_ve(nguoi, nguoi.mat.global_position + nguoi.global_basis.x * 0.9 + nguoi.global_basis.z * 0.5, 1.3)
	await _cho(1.15)
	_sang(Doan.HET)
	nguoi.dat_den(false)
	gd.an_chu(true)
	await gd.man_den(1.0, 0.04)
	AmThanh.phat(self, "cua_sap", linear_to_db(maxf(0.001, CaiDat.am_luong_hu)))
	TienTrinh.xoa_tep()
	CaiDat.da_xong_demo = true
	CaiDat.ghi()
	$"../TrangPhongTre/Hat".light_energy = 0.12
	($"../TrangPhongTre" as Light3D).light_energy *= 0.25
	ket.dung(gio(TienTrinh.so_lan_bi_bat))
	await ket.chay(gd)
	gd.an_chu(false)
	gd.noi("", 0.0)
	await gd.dong_chu("ui_ten_game", 1.8, 92)
	await gd.dong_chu("d_moi_steam", 2.4)
	gd.tiep_tuc.connect(func() -> void: gd.bat_dau_moi.emit())
	gd.mo_bang(tr("d_het"), tr("d_het_chu"), tr("ui_choi_moi"), false)


## An giật mình quay phắt về phía tiếng động, giữ một lúc rồi trả chuột. Đang nhìn sẵn, đang bị đuổi, đang trốn thì thôi. lui: lùi lại mấy mét.
func _giat_minh(diem: Vector3, giay: float, giu: float, lui := 0.0) -> void:
	if nguoi.khoa or nguoi.dang_tron() or nguoi.may.dang_giu or lao.hoat_dong and nao.trang_thai == NaoAI.TrangThai.DUOI:
		return
	var toi := diem - nguoi.mat.global_position
	if lui <= 0.0 and toi.normalized().dot(-nguoi.mat.global_basis.z) > 0.9:
		return
	nguoi.khoa = true
	CanhBat.quay_mat_ve(nguoi, diem, giay)
	if lui > 0.0:
		var ra := -(toi * Vector3(1, 0, 1)).normalized() * lui
		if not nguoi.test_move(nguoi.global_transform, ra):
			create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT).tween_property(nguoi, "global_position", nguoi.global_position + ra, giay + 0.15)
	await _cho(giay + giu)
	nguoi.khoa = false


## Đợi người chơi quay ra nhìn. Lâu quá thì thôi, đi tiếp.
func _cho_nhin(diem: Vector3, giay: float) -> void:
	var cho := 0.0
	while cho < giay:
		if (diem - nguoi.mat.global_position).normalized().dot(-nguoi.mat.global_basis.z) > 0.86:
			return
		await get_tree().physics_frame
		cho += get_physics_process_delta_time()
