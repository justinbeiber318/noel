class_name NguoiChoi
extends CharacterBody3D
## Thân người chơi góc nhìn thứ nhất: nhận ý định rồi đi, cúi, cầm đèn, dùng đồ, trốn.

signal nham_vao(vat: VatTuongTac)
signal dang_giu(ti_le: float)
signal doi_den(sang: bool)
signal muon_mo_so

const NHOM := &"nguoi_choi"
const SO_TIENG_BUOC := 5

@export_group("Di chuyển")
@export var toc_di: float = 2.1
@export var toc_chay: float = 4.7
@export var toc_ron_ren: float = 1.15
@export var toc_cui: float = 0.95
## Nhân với tốc độ khi đang giơ máy ảnh. Lúc đó cũng không chạy được.
@export var cham_khi_ngam: float = 0.6
@export var gia_toc: float = 9.0
@export var suc_toi_da: float = 7.0
@export var toc_hoi_suc: float = 0.9
@export_group("Tiếng động (mét nghe được)")
## Rón rén và đi khi cúi thì không có tiếng.
@export var tieng_di: float = 6.5
@export var tieng_chay: float = 11.0
@export_group("Dáng")
@export var mat_dung: float = 1.6
@export var mat_cui: float = 0.95
@export var buoc_dai: float = 0.78

var y_dinh := YDinh.new()
## Nơi cấp ý định, có hàm cap_nhat(YDinh). Mặc định là bàn phím.
var dieu_khien: Node
## Khoá khi đọc giấy, bị bắt, hoặc cảnh dàn sẵn.
var khoa := false
## Trong nhà: tiếng chân cứng ở mọi độ cao.
var san_cung := false
## Sàn ván: tiếng chân gỗ thay cho tiếng đá.
var san_go := false
## Đèn đang cầm là đèn pin: bật tắt nghe tiếng công tắc chứ không quẹt diêm.
var den_pin := false
var co_den := false
## Chưa cầm máy ảnh thì không giơ lên được.
var co_may := true
var den_sang := false
var tu: ChoTron
var suc: float
var _het_hoi := false
var _buoc_truoc := 0
var _dang_nham: VatTuongTac
var _giu: float = 0.0
var _quang_duong: float = 0.0
var _nhip: float = 0.0
var _goc_tu: float = 0.0
var _rung: float = 0.0
var _rung_tat: float = 1.0

@onready var dau: Node3D = $Dau
@onready var mat: Camera3D = $Dau/Mat
@onready var may: MayAnh = $Dau/Mat/MayAnh
@onready var _tia: RayCast3D = $Dau/Mat/Tia
@onready var _den: Node3D = $Dau/Mat/DenCam
@onready var _anh: OmniLight3D = $Dau/Mat/DenCam/Anh
@onready var _hinh: CollisionShape3D = $Hinh


func _ready() -> void:
	add_to_group(NHOM)
	suc = suc_toi_da
	dieu_khien = $BanPhim
	_den.visible = false


func dang_tron() -> bool:
	return tu != null


func dang_cui() -> bool:
	return y_dinh.cui and tu == null


func dat_cho(cho: Transform3D) -> void:
	ra_khoi_tu()
	may.ha_ngay()
	_rung = 0.0
	_lac_mat(0.0)
	global_position = cho.origin
	rotation = Vector3(0, cho.basis.get_euler().y, 0)
	dau.rotation = Vector3.ZERO
	velocity = Vector3.ZERO
	suc = suc_toi_da
	_het_hoi = false
	reset_physics_interpolation()


func dat_den(sang: bool) -> void:
	den_sang = sang and co_den
	_den.visible = den_sang
	doi_den.emit(den_sang)


func chui_vao(cho: ChoTron) -> void:
	tu = cho
	_hinh.disabled = true
	velocity = Vector3.ZERO
	global_position = cho.vi_tri_trong()
	_goc_tu = cho.global_rotation.y + PI  # mặt người nhìn về -Z, tủ mở về +Z
	rotation = Vector3(0, _goc_tu, 0)
	dau.rotation = Vector3.ZERO
	if den_sang:
		dat_den(false)
	AmThanh.phat_tai(get_parent(), "tu", global_position, -4.0)
	bao_tieng(3.0)


func bao_tieng(tam: float) -> void:
	get_tree().call_group(&"nghe_tieng", &"nghe", global_position, tam, -global_basis.z)


## Rung camera, độ mạnh giảm về 0 trong số giây cho trước.
func rung(manh: float, giay: float) -> void:
	_rung = maxf(_rung, manh * CaiDat.muc_rung)
	_rung_tat = _rung / maxf(0.05, giay)


func _process(delta: float) -> void:
	if _rung > 0.0:
		_rung = maxf(0.0, _rung - _rung_tat * delta)
		_lac_mat(_rung)


func _lac_mat(manh: float) -> void:
	# Lắc góc nhìn chứ không xê dịch camera: mặt nạ ở sát mắt, xê vài cm là văng khỏi giữa màn hình
	mat.rotation = Vector3(randf_range(-1.0, 1.0) * 0.028, randf_range(-1.0, 1.0) * 0.028, randf_range(-1.0, 1.0) * 0.09) * manh


## Đứng khựng tại chỗ: hết đà chạy, không nhổm lên khi đang cúi. Thả ra bằng dung_khung(false).
func dung_khung(co: bool) -> void:
	velocity = Vector3.ZERO
	may.ha_ngay()
	_hien_den_cam()
	set_physics_process(not co)
	reset_physics_interpolation()


func ra_khoi_tu() -> void:
	if tu == null:
		return
	global_position = tu.vi_tri_ra()
	tu = null
	_hinh.disabled = false


func _physics_process(delta: float) -> void:
	dieu_khien.cap_nhat(y_dinh)
	if khoa:
		y_dinh.xoa()
	if tu or not co_may:
		y_dinh.giu_may = false
	may.cap_nhat(y_dinh, delta)
	_hien_den_cam()
	if y_dinh.mo_so:
		muon_mo_so.emit()
	_nhin()
	if tu:
		if y_dinh.dung:
			AmThanh.phat_tai(get_parent(), "tu", global_position, -4.0)
			bao_tieng(3.0)
			ra_khoi_tu()
		_dat_nham(null)
		_dung_mat(delta, 1.42)
		return
	if y_dinh.bat_den and co_den:
		dat_den(not den_sang)
		AmThanh.phat(self, "cong_tac" if den_pin else ("quet_diem" if den_sang else "giay"), -14.0)
	_di(delta)
	_dung_do(delta)


func _nhin() -> void:
	var nhin := y_dinh.nhin * (may.goc_ngam / 70.0 if may.dang_giu else 1.0)
	rotate_y(-nhin.x)
	dau.rotation.x = clampf(dau.rotation.x + nhin.y, -1.45, 1.4)
	if tu:
		rotation.y = _goc_tu + clampf(angle_difference(_goc_tu, rotation.y), -0.6, 0.6)
		dau.rotation.x = clampf(dau.rotation.x, -0.3, 0.3)


func _di(delta: float) -> void:
	var dang_di := y_dinh.huong.length() > 0.1
	var chay := y_dinh.chay and dang_di and y_dinh.huong.y > 0.0 and not _nhe_chan() and not _het_hoi and not may.dang_giu
	if chay:
		suc -= delta
		_het_hoi = suc <= 0.0
	else:
		suc = minf(suc_toi_da, suc + delta * toc_hoi_suc)
		if suc > suc_toi_da * 0.35:
			_het_hoi = false
	var toc := toc_chay if chay else (toc_cui if y_dinh.cui else (toc_ron_ren if y_dinh.ron_ren else toc_di))
	if may.dang_giu:
		toc *= cham_khi_ngam
	var muon := (basis * Vector3(y_dinh.huong.x, 0, -y_dinh.huong.y)).limit_length(1.0) * toc
	var ngang := Vector3(velocity.x, 0, velocity.z).lerp(muon, 1.0 - exp(-gia_toc * delta))
	velocity = Vector3(ngang.x, velocity.y + get_gravity().y * delta, ngang.z)
	move_and_slide()
	var that := Vector2(velocity.x, velocity.z).length()
	_quang_duong += that * delta
	_nhip += that * delta * PI / buoc_dai
	if _quang_duong >= buoc_dai and is_on_floor():
		_quang_duong = 0.0
		_buoc(chay)
	_dung_mat(delta, mat_cui if y_dinh.cui else mat_dung, 0.022 * minf(1.0, that / toc_di))
	mat.fov = lerpf(mat.fov, may.goc_ngam if may.dang_giu else (74.0 if chay else 70.0), minf(1.0, delta * (11.0 if may.dang_giu else 5.0)))


func _buoc(chay: bool) -> void:
	var tren_da := san_cung or global_position.y > 0.25
	var loai := "go" if san_go else ("da" if tren_da else "tuyet")
	_buoc_truoc = (_buoc_truoc + randi_range(1, SO_TIENG_BUOC - 1)) % SO_TIENG_BUOC  # không lặp hai tiếng y hệt liền nhau
	var ten := "buoc_%s_%d" % [loai, _buoc_truoc + 1]
	AmThanh.phat(self, ten, -30.0 if _nhe_chan() else (-10.0 if chay else -15.0), 0.08)
	if not _nhe_chan():
		bao_tieng(tieng_chay if chay else tieng_di)


## Đang ngắm thì cất hình cái đèn khỏi khung, ánh sáng vẫn còn.
func _hien_den_cam() -> void:
	$Dau/Mat/DenCam/Den.visible = not may.dang_giu
	$Dau/Mat/DenCam/Ngon.visible = not may.dang_giu


func _nhe_chan() -> bool:
	return y_dinh.cui or y_dinh.ron_ren


func _dung_mat(delta: float, cao: float, nhun: float = 0.0) -> void:
	dau.position.y = lerpf(dau.position.y, cao, 1.0 - exp(-9.0 * delta))
	mat.position = Vector3(cos(_nhip * 0.5) * nhun * 0.6, absf(sin(_nhip * 0.5)) * nhun * 1.4, 0)
	_den.rotation.z = sin(_nhip * 0.5) * nhun * 3.0


func _dung_do(delta: float) -> void:
	var vat := _tia.get_collider() as VatTuongTac if _tia.is_colliding() and not may.dang_giu else null
	_dat_nham(vat)
	if vat == null:
		return
	if vat.giu_giay <= 0.0:
		if y_dinh.dung:
			vat.dung(self)
		return
	if y_dinh.giu_dung:
		var truoc := _giu
		_giu += delta
		dang_giu.emit(minf(1.0, _giu / vat.giu_giay))
		if truoc < vat.giu_giay and _giu >= vat.giu_giay:
			vat.dung(self)
	elif _giu > 0.0:
		_giu = 0.0
		dang_giu.emit(0.0)


func _dat_nham(vat: VatTuongTac) -> void:
	if vat == _dang_nham:
		return
	_dang_nham = vat
	_giu = 0.0
	dang_giu.emit(0.0)
	nham_vao.emit(vat)
