class_name Chuong1
extends Node3D
## Chương 1 bản khối thô (mốc 1.1): đèn và dầu -> chìa trong lán tối -> trốn lão -> vào nhà -> mảnh Danh Sách.

signal da_xong

const SO_TRUC := """Đêm 23. Mất điện từ chiều.

Chìa nhà chính tôi treo trong lán củi sau nhà. Trong lán tối như hũ nút, có đèn hẵng ra.

Đèn bão để ngoài hiên, cạn dầu. Chai dầu tôi giấu cạnh gốc cây chẻ củi ngoài sân, không dám để gần bếp. Ở đây ai cũng còn nhớ vụ cháy.

Nghe chuông thì đừng chạy. Tắt đèn, chui vào tủ, đợi nó nhỏ dần.
Chuông đang rõ mà tắt hẳn thì đừng thở.

– Long"""
const THE_QUA := "Hộp quà gói giấy nâu, buộc dây gai.\n\nThẻ ghi đúng một chữ:\n\n        VY\n\nMực còn ướt."
const DANH_SACH := """…chúng tôi ký tên dưới đây, cam kết không nói với ai về chuyện ở kho đêm 24.

1.  Đinh Văn Thọ        (bị gạch bằng mực đỏ)
2.  (cháy mất)
3.  (cháy mất)

Mép giấy còn ấm."""

const BAT_DAU := Vector3(0.6, 0.1, 13.4)
const TUYEN: Array[Vector3] = [Vector3(4.6, 0, 9.5), Vector3(0.4, 0, 11.0), Vector3(-4.0, 0, 9.6), Vector3(-4.2, 0, 6.4), Vector3(-7.0, 0, 3.0),
	Vector3(-7.0, 0, -4.0), Vector3(-2.4, 0, -6.6), Vector3(3.0, 0, -6.2), Vector3(7.0, 0, -4.0), Vector3(7.0, 0, 3.0)]
const BONG_CHO := Vector3(7.2, 0, 1.4)
const CUA_SO := Vector3(-2.45, -0.06, 2.98)
const LO_SUOI := Vector3(2.3, 0.78, -0.25)

@export var giay_goi_y: float = 45.0
@export var tam_nghe_tim: float = 10.0
@export var goc_cua_mo: float = 88.0
## Mét nghe được.
@export var tieng_mo_xich: float = 9.0

var _kho_goi_y: float = 0.0
var _cho_dien := false
var _dang_trong_nha := false
var _luc_lac_luc: int = -5000
var _moc_cu: int = -1
var _da_nhac_chia := false
var _so_tam: int = 0
var _bong_trong_anh := false
var _da_co_bong := false
var _bep_goc: Vector3
var _anh_goc: Vector3
var _ngo: Array[Array] = []
var _trong_suot := StandardMaterial3D.new()
var _canh_bat := CanhBat.new()
var _nen := AudioStreamPlayer.new()
var _gio_loa := AudioStreamPlayer.new()
var _tim := AudioStreamPlayer.new()
var _lua := AudioStreamPlayer3D.new()

@onready var nguoi: NguoiChoi = $NguoiChoi
@onready var lao: LaoKhang = $LaoKhangSong
@onready var nao: NaoAI = $LaoKhangSong/NaoAI
@onready var gd: GiaoDien = $GiaoDien
@onready var _duong: NavigationRegion3D = $DuongDi
@onready var _cua_trai: Node3D = $GocHien/Nha.find_child("canh_cua_trai")
@onready var _cua_phai: Node3D = $GocHien/Nha.find_child("canh_cua_phai")
@onready var _chan_cua: CollisionShape3D = $ChanCua/Hinh
@onready var _bep: DenChapChon = $GocHien/AnhBep
@onready var _anh_mat: OmniLight3D = $AnhMat
@onready var _vat: Dictionary[StringName, VatTuongTac] = {}


func _ready() -> void:
	$GocHien/LaoKhang.visible = false
	add_child(_canh_bat)
	_bep_goc = _bep.position
	_anh_goc = _anh_mat.position
	_trong_suot.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_trong_suot.albedo_color.a = 0.0
	for vat: VatTuongTac in $DoVat.get_children():
		_vat[vat.ma] = vat
		vat.da_dung.connect(_dung_vat)
	nguoi.nham_vao.connect(gd.nham)
	nguoi.dang_giu.connect(gd.giu)
	lao.da_bat.connect(_bi_bat)
	gd.gan_may(nguoi.may)
	nguoi.muon_mo_so.connect(gd.mo_so)
	nguoi.may.sap_chup.connect(_dan_bong_trong_anh)
	nguoi.may.da_chup.connect(_xong_tam_anh)
	nao.tuyen = PackedVector3Array(TUYEN)
	gd.tiep_tuc.connect(gd.dong_bang)
	gd.bat_dau_moi.connect(choi_moi)
	nao.doi_trang_thai.connect(_lao_doi_trang_thai)
	$VaoNha.body_entered.connect(_vao_nha)
	AmThanh.dung_kenh()
	_dung_loa()
	_duong.bake_navigation_mesh(false)
	nguoi.mat.make_current()
	const CANH_BAO := "Trò chơi có cảnh rùng rợn, máu, âm thanh lớn bất ngờ và ánh lửa chập chờn. Nên đeo tai nghe."
	if TienTrinh.doc_tep():
		_khoi_phuc()
		gd.mo_bang("ĐÊM 24", CANH_BAO + "\nCó bản lưu chương 1. Chơi tiếp hoặc bắt đầu lại.", "Chơi tiếp", true)
	else:
		choi_moi()
		gd.mo_bang("ĐÊM 24", CANH_BAO + "\nChương 1, chơi khoảng 5–10 phút.", "Bắt đầu", false)


func _dung_loa() -> void:
	for cap: Array in [[_nen, "nen_cang"], [_gio_loa, "gio"], [_tim, "tim"]]:
		var loa: AudioStreamPlayer = cap[0]
		loa.stream = AmThanh.lay_lap(cap[1])
		loa.volume_db = -60.0
		if loa != _tim:  # nhịp tim báo lão ở gần, không tính là tiếng nền
			loa.bus = AmThanh.KENH_NEN
		add_child(loa)
		loa.play()
	_lua.stream = AmThanh.lay_lap("lua")
	_lua.unit_size = 1.6
	_lua.max_distance = 12.0
	_lua.bus = AmThanh.KENH
	add_child(_lua)
	_lua.position = LO_SUOI
	_lua.play()


func choi_moi() -> void:
	TienTrinh.lam_moi(Transform3D(Basis.IDENTITY, BAT_DAU))
	_da_nhac_chia = false
	_da_co_bong = false
	_so_tam = 0
	_khoi_phuc()
	gd.dong_bang()
	gd.noi("Khu nghỉ Thông Già. Quản lý gọi mình lên gấp, mà chẳng thấy ai.", 6.0)
	await get_tree().create_timer(7.0, false).timeout
	if not TienTrinh.roi(&"so") and _so_tam == 0:
		gd.noi(tr("hd_may_anh"), 7.0)


## Đưa cả cảnh về đúng trạng thái của điểm lưu.
func _khoi_phuc() -> void:
	nguoi.dat_cho(TienTrinh.tai_lai())
	nguoi.khoa = false
	_cho_dien = false
	var co_den := TienTrinh.roi(&"den") and TienTrinh.roi(&"dau")
	nguoi.co_den = co_den
	nguoi.dat_den(co_den)
	_vat[&"den"].hien(not TienTrinh.roi(&"den"))
	_vat[&"dau"].hien(not TienTrinh.roi(&"dau"))
	_vat[&"chia"].hien(not TienTrinh.roi(&"chia"))
	_vat[&"xich"].hien(not TienTrinh.roi(&"cua"))
	_vat[&"pin"].hien(not TienTrinh.roi(&"pin"))
	_vat[&"danh_sach"].cho_dung(TienTrinh.roi(&"cua"))
	_chan_cua.set_deferred(&"disabled", false)
	_cua_trai.rotation.y = 0.0
	_cua_phai.rotation.y = deg_to_rad(-24)
	_bep.position = _bep_goc
	_bep.muc = 1.0
	_anh_mat.light_energy = 0.0
	_anh_mat.position = _anh_goc
	gd.lau_mau()
	gd.an_chu(false)
	_an_ngo(false)
	if TienTrinh.roi(&"trong_nha"):
		lao.xuat_hien(false)
		_bep.position = LO_SUOI
		_cua_phai.rotation.y = 0.0
	elif TienTrinh.roi(&"chia"):
		var moc := _moc_xuat_phat()
		lao.xuat_hien(true, TUYEN[moc], PI)
		nao.bat_dau(moc + 1)
	else:
		lao.dung_yen(BONG_CHO, 0.35)
	gd.man_den(0.0, 1.6)
	gd.viec(_viec_can_lam())
	_kho_goi_y = 0.0


## Mỗi lần về điểm lưu lão xuất phát ở một mốc khác, đủ xa và khuất, để không lặp lại đúng cảnh vừa bị bắt.
func _moc_xuat_phat() -> int:
	var duoc: Array[int] = []
	for i in TUYEN.size():
		if i == _moc_cu or TUYEN[i].distance_to(nguoi.global_position) < 11.0:
			continue
		var tia := PhysicsRayQueryParameters3D.create(TUYEN[i] + Vector3.UP * 1.7, nguoi.mat.global_position, NaoAI.LOP_TUONG)
		if not get_world_3d().direct_space_state.intersect_ray(tia).is_empty():
			duoc.append(i)
	_moc_cu = duoc.pick_random() if not duoc.is_empty() else 0
	return _moc_cu


func _process(delta: float) -> void:
	gd.suc(nguoi.suc / nguoi.suc_toi_da)
	gd.trong_tu(nguoi.dang_tron())
	var trong_nha := nguoi.global_position.z < 2.3 and nguoi.global_position.z > -2.5 and absf(nguoi.global_position.x) < 4.2
	if trong_nha != _dang_trong_nha:
		_dang_trong_nha = trong_nha
		AmThanh.trong_nha(trong_nha)
	_am_luong(_gio_loa, -60.0 if _cho_dien else (-26.0 if trong_nha else -13.0), delta)
	var gan := lao.global_position.distance_to(nguoi.global_position) if lao.hoat_dong else INF
	_am_luong(_tim, lerpf(-4.0, -40.0, clampf(gan / tam_nghe_tim, 0.0, 1.0)) if gan < tam_nghe_tim else -60.0, delta)
	var cang := lao.hoat_dong and nao.trang_thai == NaoAI.TrangThai.DUOI
	_am_luong(_nen, -8.0 if cang else (-24.0 if lao.hoat_dong else -60.0), delta)
	if not lao.hoat_dong and lao.visible:
		lao.nhin_vao = nguoi.mat.global_position  # đứng yên mà đầu cứ quay theo
	if not lao.hoat_dong and lao.visible and not _cho_dien and not nguoi.khoa and not _bong_trong_anh:
		_xoa_bong()
	_kho_goi_y += delta
	_nhac_thay_chia()
	if _kho_goi_y > giay_goi_y and not lao.hoat_dong and not TienTrinh.roi(&"cua"):
		_kho_goi_y = 0.0
		gd.noi(_goi_y(), 5.0)


## Lần đầu mang đèn sáng vào lán thì nhắc nhìn chỗ chìa loé.
func _nhac_thay_chia() -> void:
	if _da_nhac_chia or not nguoi.den_sang or TienTrinh.roi(&"chia") or nguoi.global_position.distance_to(_vat[&"chia"].global_position) > 3.0:
		return
	_da_nhac_chia = true
	gd.noi("Có cái gì loé lên trên vách, cạnh cái tủ.", 4.0)


func _am_luong(loa: AudioStreamPlayer, db: float, delta: float) -> void:
	loa.volume_db = move_toward(loa.volume_db, db, delta * 24.0)


## Bóng lão đứng ở góc nhà lúc đầu: lại gần hoặc quay đi thì biến mất.
func _xoa_bong() -> void:
	var toi := lao.global_position + Vector3.UP * 1.2 - nguoi.mat.global_position
	var dang_nhin := -nguoi.mat.global_basis.z.dot(toi.normalized()) > 0.45
	if toi.length() < 6.5 or (not dang_nhin and (toi.length() < 10.0 or TienTrinh.roi(&"den") or TienTrinh.roi(&"dau"))):
		lao.xuat_hien(false)


# ---------- Mạch chơi ----------
func _viec_can_lam() -> String:
	if TienTrinh.roi(&"cua"):
		return "Xem trong nhà có gì"
	if TienTrinh.roi(&"chia"):
		return "Quay lại mở cửa nhà chính. Đừng để bị thấy"
	if TienTrinh.roi(&"den") and TienTrinh.roi(&"dau"):
		return "Tìm chìa khóa trong lán củi sau nhà" if TienTrinh.roi(&"so") else "Tìm cách mở cửa nhà chính"
	if TienTrinh.roi(&"so"):
		return "Tìm đèn bão và chai dầu"
	return "Vào nhà chính"


func _goi_y() -> String:
	var gan_chia := nguoi.global_position.distance_to(_vat[&"chia"].global_position) < 3.5
	if nguoi.co_den and gan_chia:
		return "Chìa treo trên vách trong cùng, bên phải cái tủ." if nguoi.den_sang else "Tối quá. Bật đèn lên đã."
	if nguoi.co_den:
		return "Lán củi ở phía sau nhà. Đi vòng bên hông trái là thấy."
	if gan_chia:
		return "Tối thế này thì tìm chìa kiểu gì. Phải có đèn đã."
	if TienTrinh.roi(&"den"):
		return "Đèn có rồi, còn thiếu dầu. Gốc cây chẻ củi ngoài sân, bên phải cổng vào."
	if TienTrinh.roi(&"dau"):
		return "Có dầu rồi. Dưới sàn hiên, gần cửa chính, hình như có cái đèn bão."
	return "Trên cái ghế ngoài hiên có quyển sổ thì phải."


func _tien(ten: StringName) -> void:
	TienTrinh.dat(ten)
	_kho_goi_y = 0.0
	gd.viec(_viec_can_lam())


func _dung_vat(vat: VatTuongTac, _nguoi: NguoiChoi) -> void:
	match vat.ma:
		&"so":
			AmThanh.phat(self, "giay", -10.0)
			gd.doc("Sổ trực", SO_TRUC)
			_tien(&"so")
		&"qua":
			AmThanh.phat(self, "giay", -10.0)
			gd.doc("Hộp quà", THE_QUA)
		&"den":
			vat.hien(false)
			AmThanh.phat(self, "kim_loai", -14.0)
			_tien(&"den")
			_thu_cham_den("Đèn bão. Lắc lên không nghe tiếng dầu.")
		&"dau":
			vat.hien(false)
			AmThanh.phat(self, "tu", -14.0)
			_tien(&"dau")
			_thu_cham_den("Chai dầu hỏa, còn nửa.")
		&"chia":
			_lay_chia(vat)
		&"xich":
			_mo_xich(vat)
		&"lo":
			gd.noi("Than còn đỏ. Có người vừa đốt lò này.", 4.5)
		&"danh_sach":
			_doc_danh_sach(vat)
		&"pin":
			vat.hien(false)
			AmThanh.phat(self, "kim_loai", -18.0)
			TienTrinh.dat(&"pin")
			nguoi.may.them_pin(1)
			gd.noi(tr("bao_nhat_pin"))


# ---------- Máy ảnh ----------
## Lão chỉ có mặt trong tấm ảnh: hiện đúng lúc màn trập mở rồi mất. Một lần, khi chưa bị đuổi lần nào.
func _dan_bong_trong_anh() -> void:
	_so_tam += 1
	if _da_co_bong or _so_tam < 2 or lao.visible or TienTrinh.roi(&"chia"):
		return
	var truoc := -nguoi.mat.global_basis.z * Vector3(1, 0, 1)
	if truoc.length() < 0.5:
		return
	truoc = truoc.normalized().rotated(Vector3.UP, 0.1)
	var ban_do := get_world_3d().navigation_map
	for xa: float in [9.0, 7.5, 6.0, 4.5]:
		var cho := nguoi.global_position * Vector3(1, 0, 1) + truoc * xa
		var tren_duong := NavigationServer3D.map_get_closest_point(ban_do, cho)
		if Vector2(tren_duong.x - cho.x, tren_duong.z - cho.z).length() > 0.3:
			continue
		var tia := PhysicsRayQueryParameters3D.create(nguoi.mat.global_position, tren_duong + Vector3.UP * 1.6, NaoAI.LOP_TUONG)
		if not get_world_3d().direct_space_state.intersect_ray(tia).is_empty():
			continue
		_bong_trong_anh = true
		_da_co_bong = true
		lao.dung_yen(tren_duong, atan2(-truoc.x, -truoc.z))
		lao.nhin_vao = nguoi.mat.global_position
		return


func _xong_tam_anh(_kq: BangChung.KetQua, _ma: StringName, tam: Image) -> void:
	if not _bong_trong_anh:
		return
	_bong_trong_anh = false
	lao.xuat_hien(false)
	gd.khung.xem_tam(tam, 4.5)
	await get_tree().create_timer(1.3, false).timeout
	AmThanh.phat(self, "luc_lac_1", -20.0)
	gd.noi(tr("c1_05_ha"), 4.0)


func _thu_cham_den(neu_thieu: String) -> void:
	if not (TienTrinh.roi(&"den") and TienTrinh.roi(&"dau")):
		gd.noi(neu_thieu)
		return
	nguoi.co_den = true
	nguoi.dat_den(true)
	AmThanh.phat(self, "quet_diem", -8.0)
	gd.noi("Sáng rồi. [F] để tắt hoặc bật.", 5.0)
	TienTrinh.luu(nguoi.global_transform)


func _lay_chia(vat: VatTuongTac) -> void:
	if not nguoi.den_sang:
		gd.noi("Tối quá, sờ soạng chẳng thấy gì. Phải có đèn." if not nguoi.co_den else "Tối quá. Bật đèn lên đã.")
		return
	vat.hien(false)
	AmThanh.phat(self, "kim_loai", -6.0)
	_tien(&"chia")
	TienTrinh.luu(nguoi.global_transform)
	lao.xuat_hien(true, TUYEN[0], PI)
	nao.bat_dau(1)
	AmThanh.phat_tai(self, "chuong_1", TUYEN[0] + Vector3.UP, 8.0, 9.0)
	gd.noi("Tiếng chuông… ngoài sân trước, đang tới đây. Trong lán có cái tủ.", 6.0)
	await get_tree().create_timer(6.5, false).timeout
	if lao.hoat_dong and not nguoi.khoa:
		gd.noi("Nó nghe được tiếng chân. Giữ [Alt] để đi rón rén.", 6.0)


## Lục lạc rung dồn đúng lúc lão bắt đầu lao tới vì nghe hoặc thấy, để người chơi biết mà chạy.
func _lao_doi_trang_thai(moi: NaoAI.TrangThai) -> void:
	var gio := Time.get_ticks_msec()
	if moi in [NaoAI.TrangThai.DUOI, NaoAI.TrangThai.KIEM_TRA] and gio - _luc_lac_luc > 5000:
		_luc_lac_luc = gio
		AmThanh.phat_tai(self, "luc_lac_dai", lao.global_position + Vector3.UP, 4.0, 7.0, 0.04)


func _mo_xich(vat: VatTuongTac) -> void:
	if not TienTrinh.roi(&"chia"):
		gd.noi("Xích khóa chặt. Bên trong có ánh lửa…")
		AmThanh.phat_tai(self, "xich", vat.global_position, -10.0)
		return
	_tien(&"cua")
	vat.hien(false)
	AmThanh.phat_tai(self, "xich", vat.global_position, 0.0)
	AmThanh.phat_tai(self, "cua", vat.global_position, 0.0)
	nguoi.bao_tieng(tieng_mo_xich)
	if nao.trang_thai in [NaoAI.TrangThai.KIEM_TRA, NaoAI.TrangThai.VONG, NaoAI.TrangThai.DUOI]:
		gd.noi("Nó nghe thấy rồi. Vào nhà mau!", 3.0)
	_xoay_cua(goc_cua_mo, 1.1)
	_chan_cua.set_deferred(&"disabled", true)
	_vat[&"danh_sach"].cho_dung(true)


func _xoay_cua(goc: float, giay: float) -> void:
	var t := create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
	t.tween_property(_cua_trai, "rotation:y", deg_to_rad(goc), giay)
	t.tween_property(_cua_phai, "rotation:y", deg_to_rad(-goc), giay)


func _vao_nha(than: Node3D) -> void:
	if than != nguoi or not TienTrinh.roi(&"cua") or TienTrinh.roi(&"trong_nha"):
		return
	TienTrinh.dat(&"trong_nha")
	lao.xuat_hien(false)
	_chan_cua.set_deferred(&"disabled", false)
	_xoay_cua(0.0, 0.45)
	AmThanh.phat_tai(self, "tu", _vat[&"xich"].global_position, 4.0)
	create_tween().tween_property(_bep, "position", LO_SUOI, 1.5)
	gd.noi("Cài then lại. Tiếng chuông xa dần…", 5.0)
	AmThanh.phat_tai(self, "chuong_2", Vector3(0, 1, 9), 0.0, 4.0)
	TienTrinh.luu(nguoi.global_transform)


## Bị bắt: lão vồ tới, mặt nạ dí sát mắt, giật hai cú, máu bắn, rồi tối đen và về điểm lưu.
func _bi_bat(_ai: NguoiChoi) -> void:
	if nguoi.khoa:
		return
	nguoi.khoa = true
	TienTrinh.so_lan_bi_bat += 1
	TienTrinh.ghi_tep()
	_an_ngo(true)
	await _canh_bat.vo(nguoi, lao, gd, _anh_mat, "Mùi vải cháy. Tiếng chuông sát bên tai.")
	_khoi_phuc()


## Ngô treo ngang tầm mắt dưới hiên che mất mặt nạ, nên giấu đi trong lúc bị vồ.
func _an_ngo(co: bool) -> void:
	if _ngo.is_empty():
		for luoi: MeshInstance3D in $GocHien.find_children("*", "MeshInstance3D", true, false):
			for k in luoi.get_surface_override_material_count():
				var vl := luoi.get_active_material(k)
				if vl != null and vl.resource_path.get_file() in ["ngo.tres", "be_ngo.tres"]:
					_ngo.append([luoi, k, luoi.get_surface_override_material(k)])
	for m: Array in _ngo:
		(m[0] as MeshInstance3D).set_surface_override_material(m[1], _trong_suot if co else m[2])


# ---------- Cảnh dàn sẵn cuối ----------
func _doc_danh_sach(vat: VatTuongTac) -> void:
	vat.hien(false)
	AmThanh.phat(self, "giay", -8.0)
	gd.doc("Mảnh giấy cháy dở", DANH_SACH)
	_cho_dien = true
	await gd.dong_giay
	gd.noi("Đinh Văn Thọ… là tên ông ngoại mình.", 4.0)
	# Gây căng: lửa tàn dần, gió tắt, im hẳn
	create_tween().tween_property(_bep, "muc", 0.12, 3.5)
	create_tween().tween_property(_lua, "volume_db", -40.0, 3.0)
	if nguoi.den_sang:
		nguoi.dat_den(false)
	nguoi.co_den = false
	await get_tree().create_timer(5.0, false).timeout
	AmThanh.phat_tai(self, "go_ket", CUA_SO + Vector3.UP * 1.6, 2.0, 5.0)
	lao.dung_yen(CUA_SO, PI)
	await _cho_nhin_cua_so(7.0)
	_hu_cua_so()


## Đợi người chơi quay ra cửa sổ; quá lâu thì rung chuông gọi rồi đợi tiếp.
func _cho_nhin_cua_so(giay: float) -> void:
	var cho: float = 0.0
	while true:
		var toi := (CUA_SO + Vector3.UP * 1.8 - nguoi.mat.global_position).normalized()
		if -nguoi.mat.global_basis.z.dot(toi) > 0.86:
			return
		await get_tree().physics_frame
		cho += get_physics_process_delta_time()
		if cho > giay:
			cho = 0.0
			AmThanh.phat_tai(self, "chuong_3", CUA_SO + Vector3.UP * 1.2, 2.0, 5.0)


func _hu_cua_so() -> void:
	nguoi.khoa = true
	CanhBat.quay_mat_ve(nguoi, CUA_SO + Vector3.UP * 1.84, 0.12)
	AmThanh.phat(self, "hu", linear_to_db(maxf(0.001, CaiDat.am_luong_hu)))
	create_tween().tween_property(_anh_mat, "light_energy", 0.75, 0.5 if CaiDat.giam_nhap_nhay else 0.06)
	create_tween().tween_property(lao, "position:z", CUA_SO.z - 0.12, 0.1)
	await get_tree().create_timer(1.5, false).timeout
	await gd.man_den(1.0, 0.1)
	lao.xuat_hien(false)
	_anh_mat.light_energy = 0.0
	await get_tree().create_timer(1.6, false).timeout
	AmThanh.phat_tai(self, "bo_hong", LO_SUOI + Vector3.UP, 4.0, 5.0)
	_bep.muc = 0.35
	await gd.man_den(0.0, 1.2)
	gd.noi("Cửa sổ trống trơn. Có gì đó vừa rơi trong ống khói.", 5.0)
	nguoi.khoa = false
	await get_tree().create_timer(6.0, false).timeout
	await gd.man_den(1.0, 1.5)
	TienTrinh.xoa_tep()
	da_xong.emit()
	gd.mo_bang("Hết chương 1", "Bị bắt %d lần." % TienTrinh.so_lan_bi_bat, "Chơi lại từ đầu", false)
	await gd.tiep_tuc
	_bep.muc = 1.0
	_lua.volume_db = 0.0
	choi_moi()
