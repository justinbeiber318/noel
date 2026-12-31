class_name NaoAI
extends Node
## Não Lão Khang: nhìn, nghe, đổi trạng thái theo bảng trong Tổng quan, rồi đặt ý định cho thân.
## Chỉ biết những gì đã thấy hoặc nghe.

signal doi_trang_thai(moi: TrangThai)

enum TrangThai { TUAN_TRA, KIEM_TRA, DUOI, TIM, BAT, NGHI }

const LOP_TUONG: int = 1

@export_group("Giác quan")
@export var tam_nhin_co_den: float = 15.0
@export var tam_nhin_toi: float = 9.0
@export var tam_nhin_cui_toi: float = 4.5
@export var nua_goc_nhin: float = 58.0
@export var tam_cam_thay: float = 1.4
## Giây nhìn liên tục để nhận ra người ở tầm xa nhất; càng gần càng nhanh.
@export var giay_nhan_ra: float = 0.35
@export_group("Nhịp độ")
@export var giay_kiem_tra: float = 3.5
## Nghe tiếng thì khựng lại, ngoảnh về phía đó ngần này giây rồi mới lao tới.
@export var giay_khung: float = 0.3
@export var giay_mat_dau: float = 1.2
## Chui vào tủ mà lão ở trong tầm này và vừa thấy thì bị lôi ra. Xa hơn thì lão chỉ sục sạo quanh đó.
@export var tam_thay_chui_tu: float = 4.0
@export var giay_nho_tu: float = 0.3
@export var giay_tim: float = 14.0
@export var giay_nghi: float = 5.0
## Mới xuất hiện thì ngần này giây đầu chưa để ý gì, cho người chơi kịp định thần.
@export var giay_an_toan: float = 2.5
@export var giay_ket: float = 2.0

## Các điểm tuần tra nối vòng quanh nhà, cảnh đặt vào.
var tuyen: PackedVector3Array = []
var trang_thai := TrangThai.NGHI

var _gio: float = 0.0
var _nghi_ngo: float = 0.0
var _lan_cuoi := Vector3.ZERO
var _tu_mat_dau: float = 99.0
var _moc: int = 0
var _nguoi: NguoiChoi
var _cho_kiem := Vector3.ZERO
var _khung: float = 0.0
var _da_toi := false
var _tu_nghi: ChoTron
var _dung_gio: float = 0.0
var _vi_tri_cu := Vector3.ZERO

@onready var _than: LaoKhang = get_parent()


func _ready() -> void:
	add_to_group(&"nghe_tieng")


func bat_dau(moc: int) -> void:
	_moc = moc
	_nghi_ngo = 0.0
	_tu_mat_dau = 99.0
	_tu_nghi = null
	_nguoi = null
	_doi(TrangThai.NGHI)


## Gọi khi có tiếng động; tam là khoảng cách còn nghe được.
func nghe(cho: Vector3, tam: float) -> void:
	if not _than.hoat_dong or _than.global_position.distance_to(cho) > tam:
		return
	match trang_thai:
		TrangThai.TUAN_TRA, TrangThai.TIM, TrangThai.NGHI:
			if trang_thai == TrangThai.NGHI and _gio < giay_an_toan:
				return
			_cho_kiem = cho
			_khung = giay_khung
			_doi(TrangThai.KIEM_TRA)
		TrangThai.KIEM_TRA:  # đang lao tới mà nghe thêm thì đổi hướng theo tiếng mới
			_cho_kiem = cho
			_gio = 0.0
		TrangThai.DUOI:  # mất dấu mà còn nghe tiếng chân thì bám theo tiếng
			if _tu_mat_dau > 0.3 and _tu_nghi == null:
				_lan_cuoi = cho


func _physics_process(delta: float) -> void:
	if not _than.hoat_dong:
		return
	_gio += delta
	_cam_nhan(delta)
	_than.huong_nhin = Vector3.ZERO
	match trang_thai:
		TrangThai.TUAN_TRA: _tuan_tra()
		TrangThai.KIEM_TRA: _kiem_tra()
		TrangThai.DUOI: _duoi()
		TrangThai.TIM: _tim()
		TrangThai.NGHI: _nghi()
		TrangThai.BAT: _than.nhip = LaoKhang.Nhip.DUNG
	_chong_ket(delta)


func _doi(moi: TrangThai) -> void:
	trang_thai = moi
	_gio = 0.0
	_dung_gio = 0.0
	_da_toi = false
	doi_trang_thai.emit(moi)


func _dat(cho: Vector3, nhip: LaoKhang.Nhip) -> void:
	_than.dich = cho
	_than.nhip = nhip


# ---------- Giác quan ----------
func _cam_nhan(delta: float) -> void:
	var thay: NguoiChoi = null
	var gan := INF
	for nguoi: NguoiChoi in get_tree().get_nodes_in_group(NguoiChoi.NHOM):
		var xa := _than.global_position.distance_to(nguoi.global_position)
		if xa < gan and _nhin_thay(nguoi, xa):
			thay = nguoi
			gan = xa
	if thay == null:
		_tu_mat_dau += delta
		_nghi_ngo = maxf(0.0, _nghi_ngo - delta * 0.5)
		# Vừa thấy chui vào tủ thì nhớ cái tủ đó
		if trang_thai == TrangThai.DUOI and _nguoi and _nguoi.dang_tron() and _tu_mat_dau < giay_nho_tu \
				and _than.global_position.distance_to(_nguoi.global_position) < tam_thay_chui_tu:
			_tu_nghi = _nguoi.tu
		return
	_nghi_ngo = minf(1.0, _nghi_ngo + delta / (giay_nhan_ra * clampf(gan / tam_nhin_co_den, 0.15, 1.0)))
	if _nghi_ngo < 1.0 and trang_thai != TrangThai.DUOI:
		return
	_nguoi = thay
	_lan_cuoi = thay.global_position
	_tu_mat_dau = 0.0
	# Thấy là đuổi ngay, dù còn ở xa
	if trang_thai in [TrangThai.TUAN_TRA, TrangThai.KIEM_TRA, TrangThai.TIM] or trang_thai == TrangThai.NGHI and _gio > giay_an_toan:
		_doi(TrangThai.DUOI)


func _nhin_thay(nguoi: NguoiChoi, xa: float) -> bool:
	if nguoi.dang_tron():
		return false
	var tam := tam_nhin_co_den if nguoi.den_sang else (tam_nhin_cui_toi if nguoi.dang_cui() else tam_nhin_toi)
	if xa > tam:
		return false
	var toi := nguoi.mat.global_position - _than.diem_mat()
	if xa > tam_cam_thay and rad_to_deg(_than.mat_truoc().angle_to(Vector3(toi.x, 0, toi.z))) > nua_goc_nhin:
		return false
	var tia := PhysicsRayQueryParameters3D.create(_than.diem_mat(), nguoi.mat.global_position, LOP_TUONG)
	return _than.get_world_3d().direct_space_state.intersect_ray(tia).is_empty()


# ---------- Trạng thái ----------
func _tuan_tra() -> void:
	if tuyen.is_empty():
		_than.nhip = LaoKhang.Nhip.DUNG
		return
	_dat(tuyen[_moc % tuyen.size()], LaoKhang.Nhip.DI)
	if _than.toi_noi():
		_moc += 1


## Nghe thấy là chạy thẳng tới chỗ có tiếng, tới nơi không thấy ai mới đứng ngó quanh.
func _kiem_tra() -> void:
	if _khung > 0.0:
		_khung -= get_physics_process_delta_time()
		_than.nhip = LaoKhang.Nhip.DUNG
		_than.huong_nhin = _than.global_position.direction_to(_cho_kiem) * Vector3(1, 0, 1)
		return
	if _gio > 20.0:
		_doi(TrangThai.TUAN_TRA)
	elif not _than.toi_noi(1.2) or _than.dich != _cho_kiem:
		_dat(_cho_kiem, LaoKhang.Nhip.DUOI)
		_gio = minf(_gio, 16.0)
	else:
		_ngo_quanh()
		if _gio < 16.5:
			_gio = 20.0 - giay_kiem_tra


func _duoi() -> void:
	if _tu_nghi:
		_dat(_tu_nghi.vi_tri_ra(), LaoKhang.Nhip.DUOI)
		if _than.toi_noi(0.9) and _nguoi.tu == _tu_nghi and _than.thu_bat(_nguoi):
			_doi(TrangThai.BAT)
		elif _nguoi.tu != _tu_nghi:
			_tu_nghi = null
		return
	_dat(_lan_cuoi, LaoKhang.Nhip.DUOI)
	if _tu_mat_dau < 0.3 and _than.thu_bat(_nguoi):
		_doi(TrangThai.BAT)
	elif _tu_mat_dau > giay_mat_dau and _than.toi_noi(1.0) or _tu_mat_dau > 6.0:
		_cho_kiem = _lan_cuoi
		_doi(TrangThai.TIM)


func _tim() -> void:
	if _gio > giay_tim:
		_moc = _moc_gan_nhat()
		_doi(TrangThai.TUAN_TRA)
		return
	# Chạy tới chỗ thấy lần cuối, tới rồi mới chậm lại sục quanh đó
	_dat(_cho_kiem, LaoKhang.Nhip.DI if _da_toi else LaoKhang.Nhip.DUOI)
	if _than.toi_noi(0.9):
		_da_toi = true
		var g := randf() * TAU
		_cho_kiem = _than.global_position + Vector3(cos(g), 0, sin(g)) * randf_range(2.0, 4.5)
		_cho_kiem = NavigationServer3D.map_get_closest_point(_than.get_world_3d().navigation_map, _cho_kiem)


func _nghi() -> void:
	if not tuyen.is_empty():
		_dat(tuyen[_moc % tuyen.size()], LaoKhang.Nhip.DI)
		if _than.toi_noi():
			_than.nhip = LaoKhang.Nhip.DUNG
	if _gio > giay_nghi:
		_doi(TrangThai.TUAN_TRA)


func _ngo_quanh() -> void:
	_than.nhip = LaoKhang.Nhip.DUNG
	_than.huong_nhin = _than.mat_truoc().rotated(Vector3.UP, sin(_gio * 1.8) * 0.6)


func _moc_gan_nhat() -> int:
	var tot := 0
	for i in tuyen.size():
		if tuyen[i].distance_to(_than.global_position) < tuyen[tot].distance_to(_than.global_position):
			tot = i
	return tot


## Muốn đi mà đứng một chỗ quá lâu thì bỏ đích hiện tại.
func _chong_ket(delta: float) -> void:
	if _than.nhip == LaoKhang.Nhip.DUNG or _than.global_position.distance_to(_vi_tri_cu) > 0.25:
		_vi_tri_cu = _than.global_position
		_dung_gio = 0.0
		return
	_dung_gio += delta
	if _dung_gio < giay_ket:
		return
	_dung_gio = 0.0
	if trang_thai in [TrangThai.TUAN_TRA, TrangThai.NGHI]:
		_moc += 1
	elif trang_thai != TrangThai.BAT:
		_moc = _moc_gan_nhat()
		_doi(TrangThai.TUAN_TRA)
