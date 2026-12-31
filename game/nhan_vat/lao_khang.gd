class_name LaoKhang
extends CharacterBody3D
## Thân Lão Khang: nhận ý định (đi đâu, nhanh hay chậm, rung chuông hay im) rồi thực hiện.
## Chưa có xương nên dáng đi là lắc và nhún cả người.

signal da_bat(nguoi: NguoiChoi)

## Vị trí mặt nạ so với gốc (mét): x là cao, y là nhô ra trước.
const MAT_NA := Vector2(1.84, 0.35)

@export var toc_di: float = 1.45
@export var toc_rinh: float = 0.8
@export var toc_duoi: float = 3.55
@export var tam_bat: float = 1.15
@export var buoc_dai: float = 0.72
@export var cao_mat: float = 1.8

enum Nhip { DUNG, RINH, DI, DUOI }

## Ý định, do nao_ai (sau này là người chơi) đặt.
var dich := Vector3.ZERO
var nhip := Nhip.DUNG
var huong_nhin := Vector3.ZERO
var im_lang := false
## Tắt hẳn: ẩn, không va chạm, không suy nghĩ.
var hoat_dong := false

var _pha: float = 0.0
var _so_buoc: int = 0

@onready var _hinh: Node3D = $Hinh
@onready var _duong: NavigationAgent3D = $Duong
@onready var _keo: AudioStreamPlayer3D = $KeoBao


func _ready() -> void:
	_keo.stream = AmThanh.lay_lap("keo_bao")
	xuat_hien(false)


func xuat_hien(co: bool, cho := Vector3.INF, goc: float = 0.0) -> void:
	hoat_dong = co
	visible = co
	$VaCham.set_deferred(&"disabled", not co)
	velocity = Vector3.ZERO
	nhip = Nhip.DUNG
	if cho != Vector3.INF:
		global_position = cho
		rotation.y = goc
		reset_physics_interpolation()
	if not co:
		_keo.stop()


## Đặt lão sao cho mặt nạ ở đúng khoảng cách trước mắt người bị bắt.
func cho_di_mat(mat_nguoi: Vector3, huong_toi_nguoi: Vector3, xa: float) -> Vector3:
	return mat_nguoi - huong_toi_nguoi * (xa + MAT_NA.y) - Vector3.UP * MAT_NA.x


## Đứng làm bóng trang trí, không có não điều khiển.
func dung_yen(cho: Vector3, goc: float) -> void:
	xuat_hien(true, cho, goc)
	hoat_dong = false
	_keo.stop()
	_hinh.position = Vector3.ZERO
	_hinh.rotation = Vector3.ZERO


func diem_mat() -> Vector3:
	return global_position + Vector3.UP * cao_mat


func mat_truoc() -> Vector3:
	return global_basis.z


func toi_noi(sai: float = 0.7) -> bool:
	return Vector2(dich.x - global_position.x, dich.z - global_position.z).length() < sai or _duong.is_navigation_finished()


func thu_bat(nguoi: NguoiChoi) -> bool:
	if global_position.distance_to(nguoi.global_position) > tam_bat + (0.6 if nguoi.dang_tron() else 0.0):
		return false
	da_bat.emit(nguoi)
	return true


func _physics_process(delta: float) -> void:
	if not hoat_dong:
		return
	var toc: float = [0.0, toc_rinh, toc_di, toc_duoi][nhip]
	var huong := Vector3.ZERO
	if nhip != Nhip.DUNG:
		if _duong.target_position.distance_to(dich) > 0.35:
			_duong.target_position = dich
		if not _duong.is_navigation_finished():
			huong = _duong.get_next_path_position() - global_position
			huong.y = 0
			huong = huong.normalized()
	var ngang := Vector3(velocity.x, 0, velocity.z).lerp(huong * toc, 1.0 - exp(-6.0 * delta))
	velocity = Vector3(ngang.x, velocity.y + get_gravity().y * delta, ngang.z)
	move_and_slide()
	var nhin := huong_nhin if huong_nhin != Vector3.ZERO else huong
	if nhin.length_squared() > 0.01:
		rotation.y = lerp_angle(rotation.y, atan2(nhin.x, nhin.z), 1.0 - exp(-4.5 * delta))
	_dang_di(delta, Vector2(velocity.x, velocity.z).length())


func _dang_di(delta: float, toc: float) -> void:
	_pha += toc * delta * PI / buoc_dai
	var k := minf(1.0, toc / toc_di)
	_hinh.position.y = absf(sin(_pha)) * 0.045 * k
	_hinh.rotation = Vector3(0.03 * k + 0.05 * maxf(0.0, toc - toc_di), sin(_pha) * 0.05 * k, sin(_pha) * 0.055 * k)
	if toc > 0.2 and int(_pha / PI) != _so_buoc:
		_so_buoc = int(_pha / PI)
		AmThanh.phat_tai(get_parent(), "buoc_lao", global_position, -10.0 if im_lang else -2.0, 3.0)
		if im_lang:
			if _so_buoc % 3 == 0:
				AmThanh.phat_tai(get_parent(), "go_ket", global_position, -7.0, 3.0)
		else:
			AmThanh.phat_tai(get_parent(), "chuong_%d" % (1 + _so_buoc % 3), global_position + Vector3.UP, 2.0, 5.0)
	if toc > 0.2 and not _keo.playing:
		_keo.play()
	elif toc <= 0.2 and _keo.playing:
		_keo.stop()
