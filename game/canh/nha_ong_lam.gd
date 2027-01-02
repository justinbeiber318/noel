class_name NhaOngLam
extends Node3D
## Nhà ông Lâm và sân trước. Giơ máy ảnh thì nhà bây giờ đổi thành trại trẻ cháy đen (07_KICH_BAN, chương 1).
## Mạch truyện của bản demo nằm ở nút KichBan (kich_ban_demo.gd). Đoạn trước đó, sáng 24/12, ở phong_tro.tscn.

## Trong cổng, mặt quay vào nhà.
const CHO_BAT_DAU := Vector3(0.1, 0.05, 7.5)
## Bị bắt thì tỉnh dậy ở đây: trên sàn sảnh, mặt quay ra cửa trước đã kẹt.
const CHO_TINH := Vector3(0.05, 0.05, -1.5)
## Cửa sổ tầng trệt: [giữa, rộng, cao, cửa nằm trên tường ngang]
const CUA_SO: Array[Array] = [[Vector3(-5.8, 1.55, -0.13), 1.2, 1.3, true], [Vector3(-3.7, 1.55, -0.13), 1.2, 1.3, true], [Vector3(-7.37, 1.6, -8.3), 1.2, 1.2, false],
	[Vector3(-1.0, 1.6, -12.87), 0.8, 1.2, true], [Vector3(1.85, 1.55, -12.07), 1.2, 1.2, true], [Vector3(-5.3, 1.53, -12.87), 1.2, 1.15, true], [Vector3(3.67, 1.83, -7.15), 0.6, 0.65, false]]

const PHONG_TRO := "res://canh/phong_tro.tscn"

## Tắt khi chỉ cần xem nhà: bỏ chữ và lời mở đầu.
@export var co_mo_dau := true

## Vừa đi từ phòng trọ tới, hoặc bấm chơi tiếp ở đó: vào thẳng, không hiện bảng.
static var tu_phong_tro := false

var trong_nha := false
var bong_ma := BongMa.new()
var anh_ma := AnhMa.new()
var pin_nhat := PinNhat.new()
var bi_mat := BiMat.new()
var _da_noi: Dictionary[String, bool] = {}
var _qua_ong_kinh := false

@onready var nguoi: NguoiChoi = $NguoiChoi
@onready var gd: GiaoDien = $GiaoDien
@onready var _lanh: Node3D = $NhaBayGio
@onready var _chay: Node3D = $TraiChay
@onready var chong: ChongAnh = $ChongAnh
## Ba tấm ảnh cũ: cầu thang (bắt buộc), lò sưởi, hành lang trên lầu (lão lên lúc đang chồng).
@onready var cac_chong: Array[ChongAnh] = [$ChongAnh, $ChongLo, $ChongLau]
@onready var anh_phu: AnhPhu = $AnhPhu
@onready var kich: KichBanDemo = $KichBan
@onready var _vo_nha: Array[Node] = [$Ngoai/mai, $Ngoai/vo_nha]
@onready var _den_pin: SpotLight3D = $DenPin
@onready var _moi_truong: Environment = $MoiTruong.environment


func _ready() -> void:
	add_child(bong_ma)
	add_child(anh_ma)
	add_child(bi_mat)
	$NhaBayGio.add_child(pin_nhat)
	_dung_song_sat()
	TienTrinh.dung_ban_demo()
	if not tu_phong_tro:
		TienTrinh.lam_moi(Transform3D(Basis.IDENTITY, CHO_BAT_DAU))
	AmThanh.dung_kenh()
	AmThanh.trong_nha(false)
	nguoi.den_pin = true
	for ten: String in ["bo_rao", "san_dat"]:  # sân của cảnh nhà trình tường, ở đây có sân riêng
		$VungCao.find_child(ten).visible = false
	nguoi.nham_vao.connect(gd.nham)
	nguoi.dang_giu.connect(gd.giu)
	nguoi.muon_mo_so.connect(gd.mo_so)
	gd.gan_may(nguoi.may)
	nguoi.may.tu_net = true
	nguoi.may.hai_che_do = true
	nguoi.may.khoa_che_do = true  # mở khoá theo đoạn, xem KichBanDemo._dat_may
	nguoi.may.doi_giu.connect(_doi_ong_kinh)
	nguoi.may.doi_che_do.connect(func(_phoi: bool) -> void:
		gd.khung.chi_dan("")
		_doi_ong_kinh())
	for c in cac_chong:
		c.gan(nguoi, gd.khung)
		c.doi.connect(_doi_ong_kinh.unbind(1))
	chong.khop.connect(_chong_khop)
	$ChongLo.khop.connect(_khop_phu.bind(&"p_bong"))
	$ChongLau.khop.connect(_khop_phu.bind(&"p_mu"))
	$ChongLo.xong = SoTay.co(&"p_bong")
	$ChongLau.xong = SoTay.co(&"p_mu")
	$DauTay.visible = false
	$Trang.light_volumetric_fog_energy = 0.5
	_cam_den_pin()
	_nhin_qua_ong_kinh(false)
	kich.dat_cua_truoc(true)
	NavigationServer3D.map_set_cell_size(get_world_3d().navigation_map, $DuongDi.navigation_mesh.cell_size)
	$DuongDi.bake_navigation_mesh(false)  # cửa trước đang ở thế mở
	kich.dat_cua_truoc(false)
	nguoi.mat.make_current()
	gd.tiep_tuc.connect(_tiep_tuc)
	gd.bat_dau_moi.connect(func() -> void:
		PhongTro.vao_thang = true
		gd.dong_bang()
		get_tree().change_scene_to_file(PHONG_TRO))
	for vat: VatTuongTac in $NhaBayGio/XemDuoc.get_children():
		if vat.name == &"KhoiLo":  # miệng lò do tim_chia.gd lo
			continue
		vat.da_dung.connect(func(v: VatTuongTac, _n: NguoiChoi) -> void: gd.thoai(v.ma))
	nguoi.dat_cho(Transform3D(Basis.IDENTITY, CHO_BAT_DAU))
	nguoi.khoa = true
	if tu_phong_tro:
		tu_phong_tro = false
		_tiep_tuc()
	else:
		gd.mo_bang(tr("ui_ten_game").to_upper(), tr("ui_canh_bao"), tr("ui_vao_nha"), false)


static func cho_tinh() -> Transform3D:
	return Transform3D(Basis(Vector3.UP, PI), CHO_TINH)


## Song sắt gỉ ở mọi cửa sổ tầng trệt: không trèo ra được.
func _dung_song_sat() -> void:
	var sat := StandardMaterial3D.new()
	sat.albedo_color = Color(0.11, 0.115, 0.11)  # sơn đen xám cũ, bong lộ gỉ
	sat.metallic = 0.6
	sat.roughness = 0.6
	var vl := GanVatLieu.lam_cu(sat, "sat_song")
	for c: Array in CUA_SO:
		var goc := Node3D.new()
		goc.position = c[0]
		goc.rotation.y = 0.0 if c[3] else PI / 2.0
		$NhaBayGio.add_child(goc)
		var so := roundi(c[1] / 0.13)
		for i in range(1, so):
			_thanh(goc, vl, Vector3(-c[1] * 0.5 + c[1] * i / so, 0, 0), Vector3(0.014, c[2], 0.014))
		for k: float in [-0.3, 0.3]:
			_thanh(goc, vl, Vector3(0, c[2] * k, 0), Vector3(c[1], 0.03, 0.008))


func _thanh(goc: Node3D, vl: Material, cho: Vector3, co: Vector3) -> void:
	var m := MeshInstance3D.new()
	if co.y > co.x:  # song đứng là sắt tròn, thanh giằng là sắt dẹt
		var tru := CylinderMesh.new()
		tru.top_radius = co.x * 0.62
		tru.bottom_radius = co.x * 0.62
		tru.height = co.y
		tru.radial_segments = 10
		tru.rings = 1
		m.mesh = tru
	else:
		var hop := BoxMesh.new()
		hop.size = co
		m.mesh = hop
	m.material_override = vl
	m.position = cho
	goc.add_child(m)


## Nút đầu bảng: lần đầu là bắt đầu chơi, các lần sau là chơi tiếp.
func _tiep_tuc() -> void:
	gd.dong_bang()
	if _noi_mot_lan("bat_dau"):
		kich.bat_dau()
	elif gd.dien_thoai.dang_chon():
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


## Vào trong hay ra ngoài: đổi tiếng vang, tiếng chân và sương.
func _process(delta: float) -> void:
	gd.suc(nguoi.suc / nguoi.suc_toi_da)
	for c in cac_chong:
		c.get_node(^"DauChan").visible = c.mo and not c.xong
		c.get_node(^"DenChan").visible = c.mo and not c.xong
	if nguoi.may.dang_giu and not nguoi.may.phoi_dem and kich.doan == KichBanDemo.Doan.CHONG_ANH:
		gd.khung.chi_dan("hd_doi_phoi")
	gd.trong_tu(nguoi.dang_tron())
	var trong := nguoi.global_position.z < 0.0
	if trong != trong_nha:
		trong_nha = trong
		nguoi.san_cung = trong
		nguoi.san_go = trong
		AmThanh.trong_nha(trong)
		$Trang.light_volumetric_fog_energy = 2.0 if trong else 0.5  # ngoài sân nhìn về phía trăng dễ trắng bệch
	var suong := (0.045 if _qua_ong_kinh else 0.012) if trong else 0.034
	_moi_truong.volumetric_fog_density = lerpf(_moi_truong.volumetric_fog_density, suong, 1.0 - exp(-3.0 * delta))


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
	nguoi.co_den = true
	nguoi.dat_den(true)


## Đang chồng ảnh thì ống kính vẫn thấy nhà bây giờ, ảnh cũ là lớp mờ đè lên.
func _doi_ong_kinh(_co := false) -> void:
	var giu: bool = nguoi.may.thay_cu()
	var lam := cac_chong.any(func(c: ChongAnh) -> bool: return c.dang_lam)
	_nhin_qua_ong_kinh(giu and not lam)
	if chong.dang_lam and _noi_mot_lan("chong_anh"):
		gd.thoai("c1_12_ha")
	elif giu and not lam and _noi_mot_lan("ong_kinh"):
		gd.thoai("c1_10_ha")


func _chong_khop() -> void:
	$DauTay.visible = true
	gd.viec(tr("ca_viec_chup"), true)
	gd.khung.chop()
	AmThanh.phat(self, "bo_hong", -10.0)
	nguoi.rung(0.35, 0.5)
	await get_tree().create_timer(0.8, false).timeout
	gd.thoai("c1_13_ha")


## Hai tấm sau không bắt buộc: khớp thì trên tường cháy hiện ra hình người.
func _khop_phu(ma: StringName) -> void:
	anh_phu.hien(ma, true)
	gd.khung.chop()
	AmThanh.phat(self, "bo_hong", -10.0)
	nguoi.rung(0.35, 0.5)
	await get_tree().create_timer(0.6, false).timeout
	gd.thoai("c1_62_ha" if ma == &"p_bong" else "c1_63_ha")


func _nhin_qua_ong_kinh(co: bool) -> void:
	_qua_ong_kinh = co
	_lanh.visible = not co
	$CuaTre/Hinh.visible = not co
	$CuaTruoc/Hinh.visible = not co
	for v: Node3D in _vo_nha:
		v.visible = not co
	_chay.visible = co
	# Đêm cháy: trời ám khói cam sẫm, không phải đêm sương xanh
	_moi_truong.volumetric_fog_density = 0.045 if co else (0.012 if trong_nha else 0.034)
	_moi_truong.volumetric_fog_emission = Color(0.075, 0.034, 0.016) if co else Color(0.05, 0.085, 0.13)
	_moi_truong.background_color = Color(0.06, 0.032, 0.02) if co else Color(0.043, 0.078, 0.125)
	_moi_truong.ambient_light_color = Color(0.6, 0.44, 0.34) if co else Color(0.361, 0.478, 0.6)
	_moi_truong.ambient_light_energy = 0.4 if co else 0.36
	$Trang.light_color = Color(0.95, 0.6, 0.4) if co else Color(0.62, 0.74, 0.92)
	$Trang.light_energy = 0.3 if co else 0.9
	$TrangCuoiHanhLang.visible = not co
	$TrangPhongTre.visible = not co
	$TrangSau.visible = not co
	$TrangTrai.visible = not co
