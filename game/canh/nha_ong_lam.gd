class_name NhaOngLam
extends Node3D
## Tầng trệt nhà ông Lâm. Giơ máy ảnh thì nhà bây giờ đổi thành trại trẻ cháy đen (07_KICH_BAN, chương 1).
## Mới là bước D1: đi lại và ngắm nhà. Chuông, Lão Khang và mạch truyện làm ở D2–D5.

@onready var nguoi: NguoiChoi = $NguoiChoi
@onready var gd: Node = $GiaoDien
@onready var _lanh: Node3D = $NhaBayGio
@onready var _chay: Node3D = $TraiChay
@onready var _den_pin: SpotLight3D = $DenPin
@onready var _moi_truong: Environment = $MoiTruong.environment


func _ready() -> void:
	AmThanh.dung_kenh()
	nguoi.nham_vao.connect(gd.nham)
	nguoi.dang_giu.connect(gd.giu)
	nguoi.muon_mo_so.connect(gd.mo_so)
	gd.gan_may(nguoi.may)
	nguoi.may.doi_giu.connect(_nhin_qua_ong_kinh)
	_cam_den_pin()
	_nhin_qua_ong_kinh(false)
	NavigationServer3D.map_set_cell_size(get_world_3d().navigation_map, $DuongDi.navigation_mesh.cell_size)
	$DuongDi.bake_navigation_mesh(false)
	nguoi.mat.make_current()
	gd.tiep_tuc.connect(gd.dong_bang)
	gd.bat_dau_moi.connect(_lam_lai)
	gd.mo_bang("ĐÊM 24", "Bản dựng nhà, chưa có Lão Khang. Giữ chuột phải để nhìn qua máy ảnh, F bật tắt đèn pin.", "Vào nhà", false)


func _lam_lai() -> void:
	nguoi.dat_cho(Transform3D(Basis.IDENTITY, Vector3(0, 0.05, 0.5)))
	gd.dong_bang()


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
