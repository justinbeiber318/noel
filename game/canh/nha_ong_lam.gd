class_name NhaOngLam
extends Node3D
## Tầng trệt nhà ông Lâm. Giơ máy ảnh thì nhà bây giờ đổi thành trại trẻ cháy đen (07_KICH_BAN, chương 1).
## Đoạn trước đó, sáng 24/12, ở phong_tro.tscn.

const CHO_BAT_DAU := Vector3(0.2, 0.05, 0.2)

const PHONG_TRO := "res://canh/phong_tro.tscn"

## Tắt khi chỉ cần xem nhà.
@export var co_mo_dau := true

## Vừa đi từ phòng trọ tới: vào thẳng, không hiện bảng mở đầu.
static var tu_phong_tro := false

var _da_noi: Dictionary[String, bool] = {}

@onready var nguoi: NguoiChoi = $NguoiChoi
@onready var gd: Node = $GiaoDien
@onready var _lanh: Node3D = $NhaBayGio
@onready var _chay: Node3D = $TraiChay
@onready var chong: ChongAnh = $ChongAnh
@onready var _den_pin: SpotLight3D = $DenPin
@onready var _moi_truong: Environment = $MoiTruong.environment


func _ready() -> void:
	# Chưa có điểm lưu cho bản mới (làm ở D5); file riêng để không đè bản lưu của chương cũ
	TienTrinh.tep = ""
	SoTay.xoa()
	AmThanh.dung_kenh()
	AmThanh.trong_nha(true)
	nguoi.nham_vao.connect(gd.nham)
	nguoi.dang_giu.connect(gd.giu)
	nguoi.muon_mo_so.connect(gd.mo_so)
	gd.gan_may(nguoi.may)
	nguoi.may.doi_giu.connect(_doi_ong_kinh)
	chong.gan(nguoi, gd.khung)
	chong.doi.connect(_doi_ong_kinh.unbind(1))
	chong.khop.connect(_chong_khop)
	$DauTay.visible = false
	_cam_den_pin()
	_nhin_qua_ong_kinh(false)
	NavigationServer3D.map_set_cell_size(get_world_3d().navigation_map, $DuongDi.navigation_mesh.cell_size)
	$DuongDi.bake_navigation_mesh(false)
	nguoi.mat.make_current()
	gd.tiep_tuc.connect(_tiep_tuc)
	gd.bat_dau_moi.connect(func() -> void:
		gd.dong_bang()
		get_tree().change_scene_to_file(PHONG_TRO))
	for vat: VatTuongTac in $NhaBayGio/XemDuoc.get_children():
		vat.da_dung.connect(func(v: VatTuongTac, _n: NguoiChoi) -> void: gd.thoai(v.ma))
	nguoi.dat_cho(Transform3D(Basis.IDENTITY, CHO_BAT_DAU))
	nguoi.khoa = true
	if tu_phong_tro:
		tu_phong_tro = false
		_tiep_tuc()
	else:
		gd.mo_bang(tr("ui_ten_game").to_upper(), tr("ui_canh_bao"), tr("ui_vao_nha"), false)


## Nút đầu bảng: lần đầu là bắt đầu chơi, các lần sau là chơi tiếp.
func _tiep_tuc() -> void:
	gd.dong_bang()
	if _noi_mot_lan("bat_dau"):
		_mo_dau()
	elif gd.dien_thoai.dang_chon():
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _mo_dau() -> void:
	gd.hien_tam(false)
	if co_mo_dau:
		await gd.dong_chu("dt_dem", 2.4)
	await gd.man_den(0.0, 1.6)
	if co_mo_dau:
		await gd.thoai("c0_15_ha")
		await gd.dong_chu("ui_ten_game", 2.2, 92)
	nguoi.khoa = false
	gd.hien_tam(true)
	gd.viec(tr("hd_may_anh"))
	await get_tree().create_timer(1.0, false).timeout
	await gd.thoai("c1_01_ha")


func _noi_mot_lan(ten: String) -> bool:
	if _da_noi.has(ten):
		return false
	_da_noi[ten] = true
	return true


## Đèn pin thay đèn bão; vẫn dùng phím và trạng thái đèn có sẵn của người chơi.
func _cam_den_pin() -> void:
	for con: Node3D in nguoi.get_node(^"Dau/Mat/DenCam").get_children():
		con.scale = Vector3.ONE * 0.001  # người chơi tự bật tắt visible của đèn cũ
		if con is Light3D:
			con.light_cull_mask = 0
			con.light_volumetric_fog_energy = 0.0
			con.shadow_enabled = false
	_den_pin.reparent(nguoi.mat, false)
	nguoi.doi_den.connect(func(sang: bool) -> void: _den_pin.visible = sang)
	nguoi.san_cung = true
	nguoi.co_den = true
	nguoi.dat_den(true)


## Đang chồng ảnh thì ống kính vẫn thấy nhà bây giờ, ảnh cũ là lớp mờ đè lên.
func _doi_ong_kinh(_co := false) -> void:
	var giu: bool = nguoi.may.dang_giu
	_nhin_qua_ong_kinh(giu and not chong.dang_lam)
	if chong.dang_lam and _noi_mot_lan("chong_anh"):
		gd.thoai("c1_12_ha")
	elif giu and not chong.dang_lam and _noi_mot_lan("ong_kinh"):
		await gd.thoai("c1_10_ha")
		if not chong.xong:
			gd.viec(tr("ca_viec"))


func _chong_khop() -> void:
	$DauTay.visible = true
	nguoi.may.net_vao(nguoi.mat.global_position.distance_to($DauTay.global_position))
	gd.khung.chop()
	AmThanh.phat(self, "bo_hong", -10.0)
	nguoi.rung(0.35, 0.5)
	await get_tree().create_timer(0.8, false).timeout
	gd.thoai("c1_13_ha")


func _nhin_qua_ong_kinh(co: bool) -> void:
	_lanh.visible = not co
	_chay.visible = co
	# Đêm cháy: trời ám khói cam sẫm, không phải đêm sương xanh
	_moi_truong.volumetric_fog_density = 0.045 if co else 0.012
	_moi_truong.volumetric_fog_emission = Color(0.075, 0.034, 0.016) if co else Color(0.05, 0.085, 0.13)
	_moi_truong.background_color = Color(0.06, 0.032, 0.02) if co else Color(0.043, 0.078, 0.125)
	_moi_truong.ambient_light_color = Color(0.6, 0.44, 0.34) if co else Color(0.361, 0.478, 0.6)
	_moi_truong.ambient_light_energy = 0.4 if co else 0.36
	$Trang.light_color = Color(0.95, 0.6, 0.4) if co else Color(0.62, 0.74, 0.92)
	$Trang.light_energy = 0.3 if co else 0.9
	$TrangCuoiHanhLang.visible = not co
