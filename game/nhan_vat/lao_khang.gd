class_name LaoKhang
extends CharacterBody3D
## Thân Lão Khang: nhận ý định (đi đâu, nhanh hay chậm, rung chuông hay im) rồi thực hiện.
## Cử động xương nằm ở dang_lao.

signal da_bat(nguoi: NguoiChoi)

## Vị trí mặt nạ so với gốc (mét): x là cao, y là nhô ra trước.
const MAT_NA := Vector2(1.84, 0.35)

@export var toc_di: float = 1.45
@export var toc_rinh: float = 0.8
@export var toc_duoi: float = 4.0
@export var tam_bat: float = 1.15
@export var cao_mat: float = 1.8
## Đi trên sàn ván (nhà ông Lâm) hay trên tuyết.
@export var san_go := false

enum Nhip { DUNG, RINH, DI, DUOI }

## Ý định, do nao_ai (sau này là người chơi) đặt.
var dich := Vector3.ZERO
var nhip := Nhip.DUNG
var huong_nhin := Vector3.ZERO
var im_lang := false
## Tắt hẳn: ẩn, không va chạm, không suy nghĩ.
var hoat_dong := false
## Chỗ mắt đang hướng tới, INF là nhìn thẳng. Chỉ ảnh hưởng tới cái đầu.
var nhin_vao := Vector3.INF

var _so_buoc: int = 0

@onready var _hinh: Node3D = $Hinh
@onready var _duong: NavigationAgent3D = $Duong
@onready var _keo: AudioStreamPlayer3D = $KeoBao
@onready var _tho: AudioStreamPlayer3D = $Tho
@onready var dang: DangLao = $Dang


func _ready() -> void:
	dang.gan(_hinh)
	_keo.stream = AmThanh.lay_lap("keo_bao")
	_tho.stream = AmThanh.lay_lap("tho_lao")
	xuat_hien(false)


func xuat_hien(co: bool, cho := Vector3.INF, goc: float = 0.0) -> void:
	hoat_dong = co
	visible = co
	$VaCham.set_deferred(&"disabled", not co)
	velocity = Vector3.ZERO
	nhip = Nhip.DUNG
	nhin_vao = Vector3.INF
	dang.kieu = DangLao.Kieu.SONG
	if cho != Vector3.INF:
		global_position = cho
		rotation.y = goc
		reset_physics_interpolation()
		dang.dat_lai()
	if co:
		_tho.play()
	else:
		_keo.stop()
		_tho.stop()


## Đặt lão sao cho mặt nạ ở đúng khoảng cách trước mắt người bị bắt.
func cho_di_mat(mat_nguoi: Vector3, huong_toi_nguoi: Vector3, xa: float) -> Vector3:
	return mat_nguoi - huong_toi_nguoi * (xa + MAT_NA.y) - Vector3.UP * MAT_NA.x


## Đứng làm bóng trang trí, không có não điều khiển.
func dung_yen(cho: Vector3, goc: float) -> void:
	xuat_hien(true, cho, goc)
	hoat_dong = false
	_keo.stop()
	_tho.stop()


func diem_mat() -> Vector3:
	return global_position + Vector3.UP * cao_mat


func mat_truoc() -> Vector3:
	return global_basis.z


func toi_noi(sai: float = 0.7) -> bool:
	if Vector2(dich.x - global_position.x, dich.z - global_position.z).length() < sai:
		return true
	# Hết đường chỉ có nghĩa khi đường đó tính cho đích hiện tại
	return _duong.target_position.distance_to(dich) <= 0.35 and _duong.is_navigation_finished()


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


func _process(_delta: float) -> void:
	dang.nhin = nhin_vao


func _dang_di(delta: float, toc: float) -> void:
	dang.toc = lerpf(dang.toc, toc, 1.0 - exp(-8.0 * delta))
	dang.pha += toc * delta * PI / DangLao.buoc_dai(dang.toc)
	if nhip in [Nhip.DUOI, Nhip.RINH]:
		nhin_vao = dich + Vector3.UP * 1.5
	elif huong_nhin != Vector3.ZERO:
		nhin_vao = diem_mat() + huong_nhin * 4.0
	else:
		nhin_vao = Vector3.INF
	if toc > 0.2 and int(dang.pha / PI) != _so_buoc:
		_so_buoc = int(dang.pha / PI)
		_tieng_buoc()
	if toc > 0.2 and not _keo.playing:
		_keo.play()
	elif toc <= 0.2 and _keo.playing:
		_keo.stop()


func _tieng_buoc() -> void:
	var kenh := AmThanh.KENH_TUONG if _bi_tuong_chan() else AmThanh.KENH
	_keo.bus = kenh
	_tho.bus = kenh
	AmThanh.phat_tai(get_parent(), ("buoc_lao_go_%d" if san_go else "buoc_lao_tuyet_%d") % (1 + _so_buoc % 4), global_position, -10.0 if im_lang else -2.0, 3.0, 0.07, kenh)
	if im_lang:
		if _so_buoc % 3 == 0:
			AmThanh.phat_tai(get_parent(), "go_ket", global_position, -7.0, 3.0, 0.1, kenh)
		return
	AmThanh.phat_tai(get_parent(), "chuong_%d" % (1 + _so_buoc % 3), global_position + Vector3.UP, 0.0, 5.0, 0.03, kenh)
	AmThanh.phat_tai(get_parent(), "luc_lac_%d" % randi_range(1, 4), global_position + Vector3.UP, 0.0 if nhip == Nhip.DUOI else -5.0, 4.5, 0.05, kenh)


## Có tường giữa lão và tai người nghe thì tiếng đục đi.
func _bi_tuong_chan() -> bool:
	var tai := get_viewport().get_camera_3d()
	if tai == null:
		return false
	var tia := PhysicsRayQueryParameters3D.create(diem_mat(), tai.global_position, NaoAI.LOP_TUONG)
	return not get_world_3d().direct_space_state.intersect_ray(tia).is_empty()
