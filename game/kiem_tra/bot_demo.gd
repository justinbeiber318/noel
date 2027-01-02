extends SceneTree
## Chơi bản demo từ cổng tới màn kết. Các kịch bản:
##   dau         cổng, vào nhà, chồng ảnh, chụp dấu tay, tới hai tiếng chuông
##   tron        từ bản lưu: chuông, chụp flash thấy lão, trốn tủ, bị bắt sắp đặt, tỉnh dậy trong nhà
##   khong_tron  không chụp, không trốn: vẫn phải qua được
##   ngoi_li     trốn rồi ngồi lì trong tủ
##   san         từ sảnh: bị bắt thật một lần, rồi lẻn tới phòng trẻ em, xem hết tranh, tới màn kết
##   chia        lão đứng ngoài: cửa phòng cuối khóa, đọc ba tờ giấy, thò tay vào lò, trốn tìm với Bo lấy chìa, mở cửa; gợi ý, lưu giữa chừng
##   la          từng chuyện lạ trong nhà (chuyen_la.gd)
##   hu          đồ vật hù: nồi, châu rụng, ghế, bóng, hơi thở (hu_vat.gd)
##   hu_ma       ba kiểu chuột, lão tới gần theo đèn chớp, người cháy bò theo cầu thang, tiếng vu vơ
##   gian        ăn gian khi úp mặt đếm: hai lần hù, lần ba bị bắt; nhặt pin chữ H
##   luc_nha     như trên nhưng lão săn thật: đo xem né lão lục nhà mất bao lâu, bị bắt mấy lần
##   kinh_di     gương phòng tắm, ghế trùm vải xoay theo người rồi vải tuột
##   phu         đổi chế độ máy ảnh, chụp đủ 12 ảnh phụ, hai tấm Chồng ảnh sau (lão lên lầu), sổ tay, lưu và đọc lại
##   bi_mat      easter egg: gương, vạch đo, ngồi lâu trong tủ, đếm tới 24
##   menu        chơi tiếp và chơi lại từ phòng trọ
## godot --headless --fixed-fps 60 --path game -s res://kiem_tra/bot_demo.gd -- <kịch bản> [thư mục ảnh]

class Tay:
	extends Node
	var y := YDinh.new()
	func cap_nhat(ra: YDinh) -> void:
		ra.xoa()
		ra.huong = y.huong
		ra.giu_may = y.giu_may
		ra.chup = y.chup
		ra.doi_che_do = y.doi_che_do
		ra.lay_net = y.lay_net
		ra.dung = y.dung
		ra.giu_dung = y.giu_dung
		ra.ron_ren = y.ron_ren
		ra.bat_den = y.bat_den
		y.bat_den = false
		y.chup = false
		y.doi_che_do = false
		y.dung = false
		y.lay_net = 0

var _loi := 0
var _tay := Tay.new()
var _c: NhaOngLam
var _nguoi: NguoiChoi
## Ngần này khung hình thì bấm điện thoại một lần.
var nhip_dt: int = 20
var _so_dt: int = 0
var _luot_dt: int = 0
var _tham_so := OS.get_cmdline_user_args()


func _init() -> void:
	_chay.call_deferred()


func _kt(dung: bool, ten: String) -> void:
	print(("DAT  " if dung else "HONG ") + ten)
	_loi += 0 if dung else 1


func _anh(ten: String) -> void:
	if _tham_so.size() < 2:
		return
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(_tham_so[1].path_join(ten + ".png"))


func _cho(giay: float) -> void:
	for _i in int(giay * 60):
		await physics_frame


func _doi(dk: Callable, giay: float) -> bool:
	for _i in int(giay * 60):
		if dk.call():
			return true
		await physics_frame
	return false


func _di(toi: Vector3, giay := 12.0) -> bool:
	var duong := NavigationServer3D.map_get_path(_nguoi.get_world_3d().navigation_map, _nguoi.global_position, toi, true)
	duong.append(toi)
	var i := 0
	for _k in int(giay * 60):
		if i >= duong.size():
			break
		var lech := (duong[i] - _nguoi.global_position) * Vector3(1, 0, 1)
		if lech.length() < 0.15:
			i += 1
			continue
		_nguoi.rotation.y = atan2(-lech.x, -lech.z)
		_tay.y.huong = Vector2(0, 1)
		await physics_frame
	_tay.y.huong = Vector2.ZERO
	await _cho(0.4)
	return i >= duong.size()


func _nhin(diem: Vector3) -> void:
	var h := diem - _nguoi.global_position - Vector3(0, _nguoi.mat_dung, 0)
	_nguoi.rotation.y = atan2(-h.x, -h.z)
	_nguoi.dau.rotation.x = atan2(h.y, Vector2(h.x, h.z).length())


func _chay() -> void:
	var ten: String = _tham_so[0] if not _tham_so.is_empty() else "dau"
	CaiDat.tep = "user://bot_demo_%s.cfg" % ten  # không giữ lựa chọn cũ, để --language có tác dụng
	if FileAccess.file_exists(CaiDat.tep):
		DirAccess.remove_absolute(CaiDat.tep)
	TienTrinh.tep = "user://bot_demo_%s.json" % ten
	TienTrinh.xoa_tep()
	match ten:
		"dau":
			await _vao([])
			await _dau()
		"tron", "khong_tron", "ngoi_li":
			await _vao([&"d_chong", &"d_khoa"], Vector3(0.9, 0.05, -0.9))
			await call("_" + ten)
		"san":
			await _vao([&"d_chong", &"d_bat", &"d_khoa", &"d_chia"], NhaOngLam.CHO_BAT_DAU)
			await _san()
		"chia", "luc_nha":
			await _vao([&"d_chong", &"d_bat"], NhaOngLam.CHO_BAT_DAU)
			await call("_" + ten)
		"cung_duong":
			await _cung_duong()
		"gian":
			await _vao([&"d_chong", &"d_bat", &"d_khoa", &"d_giay_1", &"d_giay_2", &"d_ung", &"d_giay_3", &"d_giay_4"], NhaOngLam.CHO_BAT_DAU)
			await _gian()
		"la", "hu", "hu_ma":
			await _vao([&"d_chong", &"d_bat", &"d_khoa", &"d_giay_1", &"d_giay_2"], NhaOngLam.CHO_BAT_DAU)
			await call("_" + ten)
		"kinh_di":
			await _vao([&"d_chong", &"d_bat", &"d_khoa", &"d_giay_1"], NhaOngLam.CHO_BAT_DAU)
			await _kinh_di()
		"phu":
			await _vao([&"d_chong", &"d_bat", &"d_khoa"], NhaOngLam.CHO_BAT_DAU)
			await _phu()
		"bi_mat":
			await _vao([&"d_chong", &"d_bat", &"d_khoa"], NhaOngLam.CHO_BAT_DAU)
			await _bi_mat()
		"menu":
			await _menu()
	TienTrinh.xoa_tep()
	print("XONG %s loi=%d" % [ten, _loi])
	quit(1 if _loi else 0)


func _vao(co: Array[StringName], cho := Vector3.ZERO) -> void:
	_bam_dien_thoai()
	if not co.is_empty():
		TienTrinh.lam_moi(Transform3D(Basis.IDENTITY, cho))
		for c in co:
			TienTrinh.dat(c)
		SoTay.them(&"bc01", null)
		TienTrinh.luu(Transform3D(Basis.IDENTITY, cho))
		_kt(TienTrinh.doc_tep(), "ban luu doc lai duoc")
		NhaOngLam.tu_phong_tro = true
	_c = (load("res://canh/nha_ong_lam.tscn") as PackedScene).instantiate()
	_c.co_mo_dau = false
	root.add_child(_c)
	current_scene = _c
	_nguoi = _c.nguoi
	_c.add_child(_tay)
	_nguoi.dieu_khien = _tay
	if co.is_empty():
		_c.gd._nut.pressed.emit()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_kt(await _doi(func() -> bool: return not _nguoi.khoa, 9), "vao choi, di duoc")


## Mỗi lần bị bắt, An rút điện thoại ra xem tin: bot bấm cho qua.
func _bam_dien_thoai() -> void:
	process_frame.connect(func() -> void:
		if not is_instance_valid(_c) or not _c.gd.dien_thoai.visible or not _c.is_inside_tree():
			return
		var dt := _c.gd.dien_thoai
		_so_dt += 1
		if _so_dt < nhip_dt:
			return
		_so_dt = 0
		_luot_dt += 1
		if dt.dang_chon():
			(dt._nut.get_child(0) as Button).pressed.emit()
		else:
			dt._bam = true
			dt._nhanh = true)


func _toi_doan(d: KichBanDemo.Doan, giay: float) -> bool:
	return await _doi(func() -> bool: return _c.kich.doan == d, giay)


func _dau() -> void:
	_kt(_nguoi.global_position.z > 6.5, "bat dau o trong cong")
	await _cho(1.2)
	await _anh("a_cong")
	var k := _c.kich
	await _di(Vector3(0.1, 0, 1.0), 12)
	_nhin(Vector3(0, 1.1, 0))
	await _cho(0.2)
	_tay.y.dung = true
	await _cho(0.2)
	_kt(_c.gd._phu_de.text == tr("c1_24_ha") and not k._cua_truoc_mo, "chua chup hom thu thi cua khoa")
	_tay.y.huong = Vector2(0, 1)
	await _cho(1.5)
	_tay.y.huong = Vector2.ZERO
	_kt(_nguoi.global_position.z > 0.1, "cua dong thi khong vao duoc")
	await _di(Vector3(0.6, 0, 7.6), 12)
	_nhin(Vector3(1.25, 1.24, 6.1))
	await _anh("a_hom_thu")
	_tay.y.giu_may = true
	await _cho(0.6)
	await _anh("a_ngam_thu")
	_tay.y.chup = true
	await _cho(0.4)
	_tay.y.giu_may = false
	_nhin(Vector3(0, 1.2, 0))
	await _cho(2.6)
	await _anh("a_cua_he")
	_kt(await _doi(func() -> bool: return k._cua_truoc_mo, 8), "chup hom thu xong thi cua tu mo")
	await _anh("a_cua_mo")
	_kt(SoTay.bang_chung.is_empty(), "anh hom thu khong tinh la bang chung")
	_kt(await _di(Vector3(0.4, 0, -2.2), 14), "di bo tu cong vao nha")
	_kt(await _toi_doan(KichBanDemo.Doan.CHONG_ANH, 2) and _c.trong_nha and is_zero_approx(k._cua_truoc.rotation.y), "vao nha thi cua sap lai")
	_nhin(Vector3(0, 1.2, 0))
	await _cho(0.8)
	await _anh("a_cua_sap")
	await _chong_anh()
	_kt(await _doi(func() -> bool: return _c.gd._phu_de.text == tr("c1_77_ha"), 4), "ha may thi An thac mac sao nguoi huong len")
	await _doi(func() -> bool: return _c.kich.doan == KichBanDemo.Doan.KHOC, 8)
	_kt(await _toi_doan(KichBanDemo.Doan.KHOC, 4), "ha may thi nghe tieng khoc")
	_kt(FileAccess.file_exists(TienTrinh.tep) and TienTrinh.roi(&"d_chong"), "da luu sau bang chung 1")
	_kt(await _doi(func() -> bool: return _c.gd._viec.text == tr("d_khoc"), 14), "co viec: toi xem tieng khoc")
	_kt(await _di(LUC[0][1], 16), "toi cua phong cuoi")
	_nhin(LUC[0][2])
	k._loa_khoc.play()
	await _cho(0.3)
	_tay.y.dung = true
	_tay.y.giu_dung = true
	await _cho(0.3)
	_tay.y.giu_dung = false
	_kt(TienTrinh.roi(&"d_khoa") and not k._loa_khoc.playing, "cua khoa, tieng khoc im bat")
	_kt(await _toi_doan(KichBanDemo.Doan.CHUONG, 12), "roi toi tieng chuong thu nhat")


func _tron() -> void:
	var k := _c.kich
	_kt(k.doan == KichBanDemo.Doan.CHUONG, "choi tiep dung doan chuong")
	await _di(Vector3(-0.9, 0, -1.8))
	_kt(await _doi(func() -> bool: return k._cho_bong, 16), "mot tieng chuong roi den pin tat")
	_kt(not _nguoi.den_sang and not _c.kich.lao.visible, "toi, chua thay lao")
	_nhin(Vector3(-1.0, 1.4, -11.5))
	_tay.y.giu_may = true
	await _cho(0.6)
	var luc_chup: Array[Vector3] = []
	_nguoi.may.sap_chup.connect(func() -> void: luc_chup.append(k.lao.global_position if k.lao.visible else Vector3.INF))
	_tay.y.chup = true
	await _doi(func() -> bool: return not luc_chup.is_empty() and not k._co_bong, 2.0)
	_kt(luc_chup.size() == 1 and luc_chup[0].distance_to(Vector3(-1, 0, -8.6)) < 0.3, "chup flash: lao dung trong hanh lang")
	if _tham_so.size() > 1:
		SoTay.anh_tam[0].get_image().save_png(_tham_so[1].path_join("z_flash.png"))
	_kt(not k.lao.visible, "chup xong thi khong co ai")
	await _cho(0.5)
	await _anh("b_tam_anh")
	_tay.y.giu_may = false
	_kt(await _toi_doan(KichBanDemo.Doan.TRON, 8), "sang doan tron")
	await _cho(0.3)
	var tu: ChoTron = _c.get_node(^"NhaBayGio/TuSanh")
	_kt(await _di(tu.vi_tri_ra(), 8), "chay toi tu")
	_nhin(tu.global_position + Vector3.UP)
	await _cho(0.2)
	_tay.y.dung = true
	await _cho(0.2)
	_kt(_nguoi.dang_tron(), "chui vao tu")
	_kt(await _doi(func() -> bool: return k._buoc_tron == 2, 30), "lao toi dung truoc tu")
	await _cho(1.6)
	_kt(k.lao.global_position.distance_to(_nguoi.global_position) < 1.9 and _c.gd._phu_de.text == tr("c1_08_tre"), "lao sat tu (%.1f m), co tieng suyt" % k.lao.global_position.distance_to(_nguoi.global_position))
	await _anh("c_truoc_tu")
	_kt(await _toi_doan(KichBanDemo.Doan.BAT, 14) and not k.lao.visible, "lao di khuat")
	await _cho(1.0)
	_tay.y.dung = true
	await _cho(0.3)
	_kt(not _nguoi.dang_tron(), "ra khoi tu")
	await _bi_bat_sap_dat()
	_kt((_c.get_node(^"NhaBayGio/ChuyenLa") as ChuyenLa)._ung.size() > 6, "quay lai thi co loi ung toi cai tu vua nap")


func _bi_bat_sap_dat() -> void:
	var k := _c.kich
	_kt(await _doi(func() -> bool: return k._dang_bat, 40), "bi vo")
	await _cho(0.6)
	await _anh("d_bi_vo")
	_kt(await _toi_doan(KichBanDemo.Doan.SAN, 12) and await _doi(func() -> bool: return not _nguoi.khoa, 30), "tinh day va di duoc")
	_kt(_luot_dt > 0, "rut dien thoai xem tin cua sep")
	_kt(k._vet_lan.visible and not k._cua_truoc_mo and is_zero_approx(k._cua_truoc.rotation.y), "co vet keo le, cua truoc van ket")
	_kt(_nguoi.global_position.distance_to(NhaOngLam.CHO_TINH) < 1.0 and _c.trong_nha and _nguoi.den_sang, "tinh day trong nha, den pin sang")
	_kt(_c.gd._viec.text == tr("d_viec_lau") or not TienTrinh.roi(&"d_khoa"), "viec noi ro: len lau tim phong chu nha")
	_kt(_c.gd._nhac.text == "", "khong con loi nhac ra khoi tu")
	_kt(TienTrinh.so_lan_bi_bat == 0 and SoTay.pin > 0.8 and SoTay.co(&"bc01") and TienTrinh.roi(&"d_bat"), "lan sap dat: khong mat gi, da luu")
	await _cho(1.5)
	await _anh("e_tinh_day")


func _khong_tron() -> void:
	_kt(await _toi_doan(KichBanDemo.Doan.TRON, 55), "khong chup thi tu qua")
	await _di(Vector3(-3.0, 0, -2.9))
	await _bi_bat_sap_dat()


func _ngoi_li() -> void:
	_c.kich.giay_cho_chup = 1.0
	_kt(await _toi_doan(KichBanDemo.Doan.TRON, 25), "toi doan tron")
	var tu: ChoTron = _c.get_node(^"NhaBayGio/TuPhongKhach")
	await _di(tu.vi_tri_ra(), 10)
	_nhin(tu.global_position + Vector3.UP)
	await _cho(0.2)
	_tay.y.dung = true
	await _bi_bat_sap_dat()


func _san() -> void:
	var k := _c.kich
	_kt(k.doan == KichBanDemo.Doan.SAN and _nguoi.global_position.distance_to(NhaOngLam.CHO_TINH) < 0.5, "choi tiep trong nha du ban luu cu ghi o cong")
	_kt(not k.lao.hoat_dong, "vua tinh thi lao chua ra")
	_kt(not k._cua_truoc_mo and is_zero_approx(k._cua_truoc.rotation.y), "cua truoc dong kin")
	await _di(Vector3(-0.4, 0, -3.5), 14)
	_kt(await _doi(func() -> bool: return k.lao.hoat_dong and k.nao.is_physics_processing(), 1), "di khoi cho nam thi lao ra san")
	_kt(k.lao.global_position.distance_to(_nguoi.global_position) > 4.0, "lao khong hien ngay canh")
	# Đứng ầm ĩ giữa sảnh cho lão bắt
	var giay := 0
	while not k._dang_bat and giay < 60:
		giay += 1
		_nguoi.bao_tieng(12.0)
		await _cho(1.0)
	_kt(k._dang_bat, "dung giua sanh lam on thi bi bat sau %d s" % giay)
	_kt(await _doi(func() -> bool: return not k._dang_bat and not _nguoi.khoa, 20), "tinh day di duoc")
	_kt(TienTrinh.so_lan_bi_bat == 1 and SoTay.pin < 0.2 and _nguoi.global_position.distance_to(NhaOngLam.CHO_TINH) < 1.0, "mat vien pin, tinh lan bat")
	_kt(not k._cua_truoc_mo and is_zero_approx(k._cua_truoc.rotation.y), "bi bat xong cua truoc van ket")
	_kt(range(7).map(KichBanDemo.gio) == ["22:40", "23:00", "23:20", "23:40", "23:59", "23:59", "23:59"], "dem demo khong qua nua dem")
	# Lẻn tới phòng trẻ em: chờ lão ở xa hành lang rồi mới đi
	var lan := 0
	while k.doan == KichBanDemo.Doan.SAN and lan < 8:
		lan += 1
		if await _len():
			break
		await _doi(func() -> bool: return not _nguoi.khoa and not k._dang_bat, 14)
	_kt(k.doan == KichBanDemo.Doan.TRE, "len toi phong tre em (%d luot, bi bat %d lan)" % [lan, TienTrinh.so_lan_bi_bat])
	if k.doan != KichBanDemo.Doan.TRE:
		return
	await _cho(0.6)
	_kt(not k.lao.visible and not k._cua_dang_mo(), "vao la cua dong, lao o ngoai")
	_nhin(k.tranh.cho_buc_cuoi())
	_kt(await _doi(func() -> bool: return _nguoi.khoa, 9), "lao dap cua thi An giat minh")
	await _cho(0.4)
	_kt((k._vat_cua.global_position - _nguoi.mat.global_position).normalized().dot(-_nguoi.mat.global_basis.z) > 0.9, "An quay phat ra cua")
	await _anh("e_giat_minh")
	_kt(await _doi(func() -> bool: return not _nguoi.khoa, 3), "roi tra chuot lai")
	_nhin(k.tranh.cho_buc_cuoi())
	await _doi(func() -> bool: return k.tranh._vl[5].get_shader_parameter(&"tien") > 0.45, 40)
	await _anh("f_dang_ve")
	_kt(await _doi(func() -> bool: return k.tranh._vl[5].get_shader_parameter(&"tien") >= 1.0, 10), "ve xong buc cuoi")
	await _cho(1.0)
	await _anh("g_ve_xong")
	_kt(await _toi_doan(KichBanDemo.Doan.HET, 30), "toi man ket")
	for ten: StringName in [&"may", &"gac", &"ham", &"xe"]:
		_kt(await _doi(func() -> bool: return k.ket.buoc == ten, 9), "doan ket: %s" % ten)
	_kt(await _doi(func() -> bool: return _c.gd._bang.visible, 15), "hien bang het ban demo")
	await _anh("h_het")
	_kt(not FileAccess.file_exists(TienTrinh.tep), "xong thi xoa ban luu")
	_kt(CaiDat.da_xong_demo and FileAccess.get_file_as_string(CaiDat.tep).contains("da_xong_demo=true"), "nho la da xong demo, de man dau co bong thu nam")


## Mở mắt sớm ba lần liền, rồi nhặt pin.
func _gian() -> void:
	var k := _c.kich
	var bo := k.chia.bo
	var b := _c.bong_ma
	k.giay_yen = INF
	k._gio_yen = INF
	await _cho(1.5)
	for lan in [1, 2, 3]:
		await _dat_nguoi(LUC[6][1], LUC[6][2])
		await _cho(0.3)
		print("  nham %s khoa %s nao %s" % [_nguoi._dang_nham, _nguoi.khoa, k.nao.trang_thai])
		_tay.y.dung = true
		_kt(await _doi(func() -> bool: return bo.buoc == BoTronTim.Buoc.DEM and bo._dem == 3, 8), "dem lan %d" % lan)
		bo.ti_hi()
		if lan == 3:
			_kt(await _doi(func() -> bool: return k._dang_bat, 6), "an gian lan ba thi bi bat that")
			_kt(await _doi(func() -> bool: return not k._dang_bat and not _nguoi.khoa, 30) and TienTrinh.so_lan_bi_bat == 1 and not bo.dang_choi, "tinh day, tinh mot lan bi bat")
			break
		_kt(await _doi(func() -> bool: return b.lao.visible if lan == 1 else b.dau.visible, 5), "lan %d: co thu hien ra" % lan)
		await _cho(0.3)
		await _anh("gian_%d" % lan)
		_kt(bo.dang_choi and not k.lao.hoat_dong, "dang hu thi lao that khong ra")
		_kt(await _doi(func() -> bool: return not _nguoi.khoa, 6) and not b.lao.visible and not b.dau.visible and TienTrinh.so_lan_bi_bat == 0, "lan %d: hu xong thi mat, chua bi bat" % lan)
		await _cho(1.0)
	k.set_physics_process(false)
	k.lao.xuat_hien(false)
	SoTay.pin = 1.0
	var du := SoTay.pin_du
	for v in _c.pin_nhat.vat:
		var duong := NavigationServer3D.map_get_path(_nguoi.get_world_3d().navigation_map, _nguoi.global_position, v.global_position, true)
		_kt(await _di(duong[-1], 30), "di toi %s" % v.ma)
		_nhin(v.global_position)
		await _cho(0.3)
		_kt(_nguoi._dang_nham == v, "%s nham trung, cach %.1f m" % [v.ma, _nguoi.mat.global_position.distance_to(v.global_position)])
		await _anh(String(v.ma))
		_tay.y.dung = true
		await _cho(0.3)
		du += 1
		_kt(TienTrinh.roi(v.ma) and not v.visible and SoTay.pin_du == du, "nhat %s" % v.ma)
	TienTrinh.tai_lai()
	_kt(TienTrinh.roi(&"d_pin_5"), "ve diem luu thi pin da nhat khong moc lai")


# ---------- Lục nhà tìm chìa ----------
## Chỗ đứng và chỗ nhìn của từng việc.
const LUC: Array[Array] = [
	[&"d_khoa", Vector3(-0.75, 0, -9.95), Vector3(-0.15, 1.05, -9.95)],
	[&"d_giay_1", Vector3(-6.0, 3.2, -9.55), Vector3(-6.72, 4.0, -10.3)],
	[&"d_giay_2", Vector3(-1.3, 0, -0.9), Vector3(-1.96, 1.0, -0.9)],
	[&"d_ung", Vector3(-2.75, 3.2, -9.9), Vector3(-2.3, 3.3, -11.8)],
	[&"d_giay_3", Vector3(-2.75, 3.2, -10.9), Vector3(-2.4, 3.21, -11.75)],
	[&"d_giay_4", Vector3(-6.05, 0, -3.1), Vector3(-6.9, 0.6, -3.1)],
	[&"d_chia", Vector3(-6.05, 0, -3.1), Vector3(-6.9, 0.6, -3.1)],
]
## Chỗ đứng để tìm Bo.
const DUNG_BO: Dictionary[StringName, Vector3] = {&"ban_an": Vector3(-3.3, 0, -8.3), &"giuong": Vector3(-2.85, 3.2, -11.5), &"giay": Vector3(-1.3, 0, -0.95), &"ke_sach": Vector3(-3.5, 0, -5.3)}


## Đang đứng ở lò: úp mặt đếm rồi tìm đủ ba chỗ. ky: kiểm kỹ cả mở mắt sớm, tìm hụt, nhịp gõ.
func _choi_bo(ky := false) -> bool:
	var k := _c.kich
	var bo := k.chia.bo
	_nhin(LUC[6][2])
	await _cho(0.2)
	_tay.y.dung = true
	if not await _doi(func() -> bool: return bo.buoc == BoTronTim.Buoc.DEM, 1):
		return false
	if ky:
		await _doi(func() -> bool: return bo._dem == 6, 12)
		_kt(_nguoi.khoa and _c.gd._man.color.a > 0.95 and not k.lao.hoat_dong, "dang dem thi toi den, lao khong co mat")
		await _anh("b0_dem")
		bo.ti_hi()
		_tay.y.dung = true  # chính phím mở mắt, không được tính là đếm lại
		_kt(await _doi(func() -> bool: return bo.buoc == BoTronTim.Buoc.NGHI and not _nguoi.khoa, 9), "mo mat som thi bi hu roi phai dem lai")
		await _cho(1.0)
		_kt(not bo.dang_choi and _c.gd._viec.text == tr("d_viec_dem"), "nhac quay lai dem")
		_nhin(LUC[6][2])
		await _cho(0.2)
		_tay.y.dung = true
	await _doi(func() -> bool: return bo._dem > BoTronTim.SO_DEM, 20)
	bo.ti_hi()  # đủ mười rồi thì mở mắt không phải ăn gian
	_kt(await _doi(func() -> bool: return bo.buoc == BoTronTim.Buoc.TIM, 2) and bo.dang_choi, "dem du muoi thi mo mat di tim")
	_kt(not _nguoi.khoa and not k.lao.hoat_dong, "di duoc, lao khong ra trong luc choi")
	_tay.y.ron_ren = false
	for i in BoTronTim.TRON.size():
		await _doi(func() -> bool: return not bo._ban_chay, 12)
		var ma := BoTronTim.TRON[i]
		if ky:
			await _cho(1.6)
			var xa := bo.nhip_go
			if i == 0:
				await _di(DUNG_BO[&"ke_sach"], 15)
				_nhin(BoTronTim.CHO[&"ke_sach"][0])
				await _cho(0.2)
				_tay.y.dung = true
				await _cho(0.3)
				_kt(bo._hut == 1 and bo.luot == 0, "tim nham cho thi la tim hut")
			await _di(DUNG_BO[ma], 20)
			await _cho(maxf(3.0, xa))
			_kt(bo.nhip_go < xa * 0.6, "%s: lai gan thi go don hon (%.1f -> %.1f s)" % [ma, xa, bo.nhip_go])
		else:
			await _di(DUNG_BO[ma], 20)
		_nhin(BoTronTim.CHO[ma][0])
		await _cho(0.2)
		if ky:
			await _anh("b%d_%s" % [i + 1, ma])
		_tay.y.dung = true
		await _cho(0.3)
		if ky:
			_kt(bo._dau[ma].visible, "%s: tim dung, hien dau tay tro" % ma)
			await _anh("b%d_%s_tay" % [i + 1, ma])
	return TienTrinh.roi(&"d_chia")


## Phòng ngủ: loé đèn flash thì vết ủng mới hiện.
func _chup_giuong(nhin: Vector3, ten_anh: String) -> bool:
	_nhin(nhin)
	await _cho(0.15)
	if ten_anh != "":
		await _anh(ten_anh + "_truoc")
	_tay.y.giu_may = true
	await _cho(0.6)
	_tay.y.chup = true
	await _doi(func() -> bool: return TienTrinh.roi(&"d_ung") or _c.kich._dang_bat, 2.5)
	_tay.y.giu_may = false
	await _cho(0.5)
	if ten_anh != "":
		await _anh(ten_anh)
	return TienTrinh.roi(&"d_ung")


## Nhìn rồi bấm (giữ) phím dùng; có giấy thì cất. Trả về true nếu cờ đã đạt.
func _luc(viec: Array, ten_anh := "") -> bool:
	await _doi(func() -> bool: return not _nguoi.khoa or _c.kich._dang_bat, 6)  # cảnh cửa kính đang giữ người chơi
	if viec[0] == &"d_chia":
		return await _choi_bo(ten_anh != "")
	if viec[0] == &"d_ung":
		return await _chup_giuong(viec[2], ten_anh)
	_nhin(viec[2])
	await _cho(0.15)
	if ten_anh != "":
		await _anh(ten_anh)
	_tay.y.dung = true
	_tay.y.giu_dung = true
	await _doi(func() -> bool: return _c.gd.dang_doc or TienTrinh.roi(viec[0]) or _c.kich._dang_bat, 3.5)
	_tay.y.giu_dung = false
	if _c.gd.dang_doc:
		if ten_anh != "":
			await _cho(0.6)
			await _anh(ten_anh + "_doc")
		_c.gd._dong_giay()
		await _cho(0.2)
	return TienTrinh.roi(viec[0])


## Bếp lò trong bếp là chỗ sai: kêu to, lão nghe.
func _bep_lo() -> void:
	_kt(await _di(Vector3(-6.0, 0, -10.6), 24), "toi bep lo")
	_nhin(TimChia.BEP_LO)
	await _cho(0.2)
	_tay.y.giu_dung = true
	_tay.y.dung = true
	_kt(await _doi(func() -> bool: return _c.gd._phu_de.text == tr("c1_60_ha"), 5), "bep lo la cho sai")
	_tay.y.giu_dung = false
	await _cho(0.3)


func _chia() -> void:
	var k := _c.kich
	k.set_physics_process(false)  # lão không ra
	_kt(not _c.gd._viec.text.is_empty() and not k.chia._giay[2].visible and not k.chia._ung[0].visible, "chua thay gi trong phong ngu")
	for i in LUC.size():
		_kt(await _di(LUC[i][1], 20), "di toi %s" % LUC[i][0])
		if i == 1:
			_kt(k.chia.goi_y() == "d_goi_1" and not k.chia._tho_duoc(), "chua doc thi chua tho tay vao lo duoc")
		_kt(await _luc(LUC[i], "k%d" % i), "xong %s" % LUC[i][0])
		if i == 0:
			_kt(_c.gd._viec.text == tr("d_viec_lau") and not k._cua_dang_mo(), "cua khoa, viec la len lau tim")
		if i == 2:
			_kt(not k.chia._giay[2].visible and k.chia.goi_y() == "d_goi_3", "chua chup flash thi chua thay to giay")
			await _di(Vector3(-2.75, 3.2, -12.3), 24)
			_nhin(TimChia.GOI)
			await _cho(0.2)
			_tay.y.dung = true
			await _cho(0.2)
			_kt(_c.gd._phu_de.text == tr("c1_52_ha"), "duoi goi khong co gi, nhac chup flash")
		if i == 3:
			_kt(k.chia._giay[2].visible and k.chia._ung[0].visible, "chup flash thi thay vet ung va to giay")
		if i == 4:
			await _bep_lo()
	_kt(k.chia.bo.buoc == BoTronTim.Buoc.XONG and k.chia.bo._vung.values().all(func(v: VatTuongTac) -> bool: return v.collision_layer == 0 and v.loi_nhac == tr("d_tim_o_day")), "choi xong thi het cho tim")
	_kt(k.chia._vung.all(func(v: VatTuongTac) -> bool: return v.loi_nhac in [tr("pt_doc"), tr("d_luc_ao")]), "loi nhac dung ngon ngu")
	_kt(_c.gd._viec.text == tr("d_co_chia"), "co chia thi quay lai phong cuoi")
	_kt(FileAccess.get_file_as_string(TienTrinh.tep).contains("d_chia"), "chia da ghi vao ban luu")
	for x: Array in TimChia.XEM:
		_nhin(x[1])
	k.set_physics_process(true)
	k.lao.hoat_dong = true  # coi như đã ra, để không thả thêm
	k.nao.set_physics_process(false)
	await _di(LUC[0][1], 20)
	_nhin(LUC[0][2])
	await _cho(0.2)
	_tay.y.giu_dung = true
	_kt(await _doi(func() -> bool: return k._cua_dang_mo(), 4), "co chia thi mo duoc cua")
	_tay.y.giu_dung = false
	_nguoi.rotation.y = -PI / 2
	_tay.y.huong = Vector2(0, 1)
	_kt(await _toi_doan(KichBanDemo.Doan.TRE, 4), "vao phong tre em")
	_tay.y.huong = Vector2.ZERO


## Từng chuyện lạ: đứng đúng chỗ thì xảy ra, chỉ một lần, lão đang đuổi thì không.
func _la() -> void:
	var k := _c.kich
	var l: ChuyenLa = _c.get_node(^"NhaBayGio/ChuyenLa")
	l.giay_cach = 3.0
	_c.get_node(^"NhaBayGio/HuVat").set_physics_process(false)
	var goc_cua := l._canh_cua.position
	k._tu_ghe = _c.get_node(^"NhaBayGio/TuSanh")
	l._in_dau_ung()
	_kt(l._ung.size() > 6, "co loi ung toi tu (%d dau)" % l._ung.size())
	k.set_physics_process(false)  # lão không ra
	var toi := func(cho: Vector3, nhin: Vector3) -> void:
		_nguoi.dat_cho(Transform3D(Basis.IDENTITY, cho))
		_nhin(nhin)
	_nguoi.dat_cho(Transform3D(Basis.IDENTITY, Vector3(0.6, 0.05, -1.0)))
	_nhin(Vector3(-0.6, 0.0, -3.2))
	await _cho(0.4)
	await _anh("la_ung_loi")
	k.lao.hoat_dong = true
	k.nao.trang_thai = NaoAI.TrangThai.DUOI
	toi.call(Vector3(-0.6, 0.05, -4.2), Vector3(-1.5, 0.4, -4.8))
	await _cho(3.5)
	_kt(l.da.is_empty(), "lao dang duoi thi khong co chuyen la")
	k.nao.trang_thai = NaoAI.TrangThai.TUAN_TRA
	k.lao.hoat_dong = false
	for x: Array in [[&"ung", Vector3(-0.6, 0.05, -4.2), Vector3(-1.5, 0.4, -4.8), 1.0, "c1_43_ha"], [&"kinh", Vector3(-5.0, 0.05, -2.6), Vector3(-5.5, 1.5, 0), 2.9, "c1_44_ha"],
			[&"cua", Vector3(-1.0, 0.05, -7.6), Vector3(-0.15, 1.2, -9.9), 4.9, "c1_45_ha"], [&"den", Vector3(-5.2, 0.05, -3.2), Vector3(-3.05, 1.2, -4.55), 2.6, "c1_46_ha"]]:
		toi.call(x[1], x[2])
		_kt(await _doi(func() -> bool: return l.da.has(x[0]), 12), "xay ra: %s" % x[0])
		if x[0] == &"cua":
			await _cho(0.1)
		if x[0] == &"kinh":
			l._nghi = 10.0  # đứng đây cũng gần cây thông, chưa cho đèn sáng
		_kt(await _doi(func() -> bool: return _c.gd._phu_de.text == tr(x[4]), 8), "co loi: %s" % x[0])
		await _anh("la_%s" % x[0])
		if x[0] == &"kinh":
			_kt(await _doi(func() -> bool: return _c.bong_ma.dau.visible, 6), "bong nguoi chay trong kinh")
			await _cho(2.3)
			await _anh("la_kinh_mat")
			_kt(await _doi(func() -> bool: return _c.gd._phu_de.text == tr("c1_78_ha"), 6) and not _nguoi.khoa and not _c.bong_ma.dau.visible and _nguoi.den_sang, "quay lai khong co ai, den sang, di tiep duoc")
			await _cho(1.5)
			l._nghi = 1.5  # rời chỗ này rồi mới tới chuyện sau
		await _cho(1.0)
	await _doi(func() -> bool: return not l._den.visible, 8)
	_kt(not l._den.visible and is_zero_approx(l._den.light_energy), "xong thi den cay thong tat")
	# Lúc mới vào nhà
	k.doan = KichBanDemo.Doan.CHONG_ANH
	toi.call(Vector3(-3.4, 0.05, -2.0), Vector3(-2.3, 0.1, -3.6))
	_kt(await _doi(func() -> bool: return l.da.has(&"chau"), 8), "qua chau rung")
	await _cho(2.4)
	await _anh("la_chau")
	_kt(await _doi(func() -> bool: return l.da.has(&"tran"), 12), "tieng ung tren tran")
	await _cho(3.5)
	_kt(l._chau.position.distance_to(ChuyenLa.LAN[-1]) < 0.05, "qua chau lan toi giua sanh")
	_kt(l._canh_cua.position.distance_to(goc_cua) < 0.001, "cua tre ve dung cho")
	_kt(l.da.size() == 6, "du sau chuyen")


func _hu() -> void:
	var k := _c.kich
	var l: ChuyenLa = _c.get_node(^"NhaBayGio/ChuyenLa")
	var h: HuVat = _c.get_node(^"NhaBayGio/HuVat")
	l.set_physics_process(false)
	l._nghi = 0.0
	h.giay_cach = 0.0
	h._cho_chuot = INF
	h._cho_tieng = INF
	h.da[&"dan_toi"] = 1  # thử riêng ở hu_ma
	k.set_physics_process(false)  # lão không ra
	var toi := func(cho: Vector3, nhin: Vector3) -> void:
		_nguoi.dat_cho(Transform3D(Basis.IDENTITY, cho))
		_nhin(nhin)
		_nguoi.dat_den(true)
		l._nghi = 0.0
	k.lao.hoat_dong = true
	k.nao.trang_thai = NaoAI.TrangThai.DUOI
	toi.call(Vector3(-4.2, 0.05, -2.8), Vector3(-3.0, 1.0, -4.5))
	await _cho(1.5)
	_kt(h.da.size() == 1, "lao dang duoi thi khong hu")
	k.nao.trang_thai = NaoAI.TrangThai.TUAN_TRA
	k.lao.hoat_dong = false
	for ten: StringName in [&"ghe", &"rung", &"noi", &"bong", &"gay"]:
		h.da[ten] = 1  # từng chuyện một, tới lượt mới mở
	for x: Array in [[&"ghe", Vector3(-4.6, 0.05, -2.8), Vector3(-3.0, 1.0, -4.5)], [&"rung", Vector3(-4.3, 0.05, -2.9), Vector3(-3.05, 0.5, -4.55)], [&"noi", Vector3(-3.3, 0.05, -8.4), Vector3(-6.6, 0.3, -7.8)],
			[&"bong", Vector3(-1.0, 0.05, -8.6), Vector3(-1.0, 0.7, -12.9)], [&"gay", Vector3(-0.6, 0.05, -4.0), Vector3(-1.0, 1.4, -8.0)]]:
		toi.call(x[1], x[2])
		h.da.erase(x[0])
		_kt(await _doi(func() -> bool: return h.da.has(x[0]), 4), "xay ra: %s" % x[0])
		match x[0]:
			&"ghe":
				_nhin(HuVat.CHO_GHE + Vector3.UP * 0.5)
				await _cho(3.2)
				_kt(absf(h._ghe.rotation.x) > 0.01 or h._bien_ghe > 0.05, "ghe dang dua")
				await _anh("hu_ghe")
				await _di(Vector3(-5.9, 0, -1.9), 5)
				await _cho(0.4)
				_kt(not h._ghe_dua, "lai gan thi ghe dung")
			&"rung":
				await _cho(0.9)
				await _anh("hu_rung")
				await _cho(4.0)
				await _anh("hu_rung_xong")
				_kt(h._chau.all(func(b: RigidBody3D) -> bool: return b.global_position.y < 0.5 and b.global_position.y > 0.0), "chau nam tren san, khong lot san")
			&"noi":
				await _cho(0.3)
				await _anh("hu_noi")
				await _cho(2.5)
				_kt(h._noi.global_position.y < 0.3 and h._noi.global_position.y > 0.0, "noi nam tren san %s" % h._noi.global_position.snappedf(0.01))
				await _anh("hu_noi_xong")
			&"bong":
				await _cho(0.45)
				await _anh("hu_bong")
				await _cho(1.0)
				_kt(not h._bong.visible, "bong chay qua roi mat")
			&"gay":
				await _cho(1.2)
				_kt(not _nguoi.den_sang, "den tat")
				_kt(await _doi(func() -> bool: return _c.bong_ma.dau.visible, 3), "den sang lai thi mat chay ngay truoc mat")
				await _cho(0.15)
				await _anh("hu_gay")
				await _cho(2.2)
				_kt(_nguoi.den_sang and _nguoi.co_den, "den sang lai, dung duoc")
		await _cho(1.5)


func _hu_ma() -> void:
	var k := _c.kich
	var l: ChuyenLa = _c.get_node(^"NhaBayGio/ChuyenLa")
	var h: HuVat = _c.get_node(^"NhaBayGio/HuVat")
	l.set_physics_process(false)
	l._nghi = 0.0
	h.giay_cach = 0.0
	h._cho_chuot = INF
	h._cho_tieng = INF
	k.set_physics_process(false)  # lão không ra
	var toi := func(cho: Vector3, nhin: Vector3) -> void:
		_nguoi.dat_cho(Transform3D(Basis.IDENTITY, cho))
		_nhin(nhin)
		_nguoi.dat_den(true)
		l._nghi = 0.0
	k.lao.xuat_hien(false)
	var b := _c.bong_ma
	# Ba kiểu chuột: đứng nhìn, cả đàn, rơi vào mặt
	for x: Array in [[Vector3(-4.2, 0.05, -6.9), Vector3(-6.6, 0.2, -6.9)], [Vector3(-1.0, 0.05, -7.4), Vector3(-1.0, 0.5, -12.9)], [Vector3(-4.6, 0.05, -3.0), Vector3(-7.0, 1.2, -3.0)]]:
		toi.call(x[0], x[1])
		await _cho(0.1)
		l._nghi = 0.0
		h._cho_chuot = 0.0
		var lan: int = h.da.get(&"chuot", 0) + 1
		_kt(await _doi(func() -> bool: return h.da.get(&"chuot", 0) == lan, 3), "chuot lan %d" % lan)
		match lan:
			1: await _doi(func() -> bool: return h._chuot.visible and h._chuot.global_position.distance_to(h._duong_cu) < 0.05, 4)
			2:
				await _doi(func() -> bool: return h._dan.filter(func(c: Node3D) -> bool: return c.visible).size() > 9, 4)
				await _anh("ma_dan_0")
				_kt(h._dan.filter(func(c: Node3D) -> bool: return c.visible).size() > 9, "ca dan tran ra")
				await _cho(0.35)
			3: await _doi(func() -> bool: return h._dan[0].get_parent() == _nguoi.mat, 3)
		await _cho(0.3)
		await _anh("ma_chuot_%d" % lan)
		await _cho(4.5)
		_kt(not h._chuot.visible and h._dan.all(func(c: Node3D) -> bool: return not c.visible and c.get_parent() == h), "chuot di het")
	h._cho_chuot = INF
	# Lão tới gần theo mỗi lần đèn chớp
	h.da.erase(&"bo")
	h.da[&"gay"] = 1
	h.da[&"bong"] = 1
	toi.call(Vector3(-1.0, 0.05, -8.2), Vector3(-1.0, 1.4, -12.9))
	_kt(await _doi(func() -> bool: return h.da.has(&"dan_toi"), 3), "den chop, lao cuoi hanh lang")
	_kt(await _doi(func() -> bool: return b.lao.visible and _nguoi.den_sang, 3), "thay lao o xa")
	await _cho(0.2)
	await _anh("ma_dan_toi_1")
	_kt(await _doi(func() -> bool: return b._den.visible, 4), "lao sat mat")
	await _cho(0.12)
	await _anh("ma_dan_toi_2")
	await _cho(2.5)
	_kt(not b.lao.visible and _nguoi.den_sang and _nguoi.co_den, "roi khong co ai, den sang lai")
	# Người cháy bò theo cầu thang
	await _cho(2.0)
	toi.call(Vector3(1.6, 0.05, -1.2), Vector3(1.6, 3.0, -6.0))
	_tay.y.huong = Vector2(0, 1)
	_kt(await _doi(func() -> bool: return h.da.has(&"bo"), 6), "len thang thi co thu bo theo")
	await _cho(1.2)
	_tay.y.huong = Vector2.ZERO
	_kt(b.bo.visible, "no o phia sau, cach %.1f m" % b.bo.global_position.distance_to(_nguoi.global_position))
	_nhin(b.bo.global_position + Vector3.UP * 0.2)
	await _cho(0.3)
	await _anh("ma_bo_1")
	await _doi(func() -> bool: return b._den.visible, 2)
	await _cho(0.2)
	await _anh("ma_bo_2")
	await _cho(2.5)
	_kt(not b.bo.visible and _nguoi.den_sang, "quay lai nhin thi no chom len roi mat")
	for i in 6:
		h._cho_tieng = 0.0
		l._nghi = 0.0
		await _cho(1.6)
	_kt(h.da.get(&"tieng", 0) >= 5, "tieng vu vo: %d" % h.da.get(&"tieng", 0))


## Né lão mà lục: lão ở xa và không thấy thì đi tiếp, gần thì chui tủ.
func _luc_nha() -> void:
	var k := _c.kich
	var luc := Engine.get_physics_frames()
	_tay.y.bat_den = true
	var moc := 0
	var da: Array[StringName] = []
	k.nao.doi_trang_thai.connect(func(moi: NaoAI.TrangThai) -> void:
		if moi in [NaoAI.TrangThai.DUOI, NaoAI.TrangThai.KIEM_TRA]:
			print("  %4d s lao %s tai %s, nguoi %s ron=%s tron=%s" % [(Engine.get_physics_frames() - luc) / 60, NaoAI.TrangThai.keys()[moi], k.lao.global_position.snappedf(0.1), _nguoi.global_position.snappedf(0.1), _tay.y.ron_ren, _nguoi.dang_tron()]))
	while (Engine.get_physics_frames() - luc) < 60 * 600 and not TienTrinh.roi(&"d_chia"):
		for viec: Array in LUC:
			if TienTrinh.roi(viec[0]) and not viec[0] in da:
				da.append(viec[0])
				print("  %4d s xong %s" % [(Engine.get_physics_frames() - luc) / 60, viec[0]])
		if Engine.get_physics_frames() - luc > moc:
			moc += 60 * 20
			print("  %4d s nguoi %s tron=%s khoa=%s, lao %s %s" % [(Engine.get_physics_frames() - luc) / 60, _nguoi.global_position.snappedf(0.1), _nguoi.dang_tron(), _nguoi.khoa, k.lao.global_position.snappedf(0.1), NaoAI.TrangThai.keys()[k.nao.trang_thai]])
		if k._dang_bat or _nguoi.khoa:
			await _cho(0.5)
			continue
		for viec: Array in LUC:
			if TienTrinh.roi(viec[0]) or viec[0] == &"d_ung" and not TienTrinh.roi(&"d_giay_2") or viec[0] == &"d_giay_3" and not TienTrinh.roi(&"d_ung") or viec[0] == &"d_giay_4" and not TienTrinh.roi(&"d_giay_3") or viec[0] == &"d_chia" and not TienTrinh.roi(&"d_giay_4"):
				continue
			if _nguoi.den_sang:  # đèn sáng thì lão thấy từ 15 m
				_tay.y.bat_den = true
			if k.lao.hoat_dong and not _di_duoc(viec[0]):
				if not _nguoi.dang_tron():
					await _chui_tu()
				break
			if await _len_toi(viec[1]):
				await _luc(viec)
			break
		await physics_frame
	var giay := (Engine.get_physics_frames() - luc) / 60
	_kt(TienTrinh.roi(&"d_chia"), "ne lao luc nha tim duoc chia: %d giay, bi bat %d lan" % [giay, TienTrinh.so_lan_bi_bat])


## Như người chơi nghe tiếng chân: lão đang ở phòng khác và quay lưng thì mới ra.
func _di_duoc(viec: StringName) -> bool:
	var k := _c.kich
	if k.nao.trang_thai != NaoAI.TrangThai.TUAN_TRA:
		return false
	if viec == &"d_chia" and _nguoi.global_position.distance_to(LUC[6][1]) < 1.0:
		return true  # đang đứng ngay lò thì úp mặt đếm luôn
	var p := k.lao.global_position
	var minh := _nguoi.global_position
	if absf(p.y - minh.y) > 2.0 and absf(p.y - k.nao.tuyen[0].y) < 0.5:  # lão ở hẳn tầng kia
		return true
	if minh.y > 2.0:  # cùng trên lầu: đợi lão ở phòng bên kia
		return p.x < -4.0 and p.z < -8.5 and minh.x > -3.4 or p.x > -3.3 and minh.x < -3.4
	if viec == &"d_khoa":
		return p.x < -4.0 and p.z > -4.5
	return p.z < -8.3 or p.x < -3.0 and p.z < -6.2  # lão ở cuối hành lang, phòng ăn hay bếp


func _len_toi(toi: Vector3) -> bool:
	var k := _c.kich
	if _nguoi.dang_tron():
		if k.lao.hoat_dong and (k.lao.global_position.distance_to(_nguoi.global_position) < 4.0 or k.nao.trang_thai in [NaoAI.TrangThai.DUOI, NaoAI.TrangThai.TIM]):
			await _cho(0.5)
			return false
		_tay.y.dung = true
		await _cho(0.3)
	_tay.y.ron_ren = true
	var duong := NavigationServer3D.map_get_path(_nguoi.get_world_3d().navigation_map, _nguoi.global_position, toi, true)
	duong.append(toi)
	var i := 0
	var vang := not k.lao.hoat_dong
	for _k in 60 * 30:
		if vang and k.lao.hoat_dong:  # lão vừa xuất hiện: nấp đã
			_tay.y.huong = Vector2.ZERO
			await _chui_tu()
			return false
		if i >= duong.size():
			_tay.y.huong = Vector2.ZERO
			return true
		if k._dang_bat or _nguoi.khoa:
			break
		if k.lao.hoat_dong and k.lao.global_position.distance_to(_nguoi.global_position) < 2.5:
			_tay.y.huong = Vector2.ZERO
			await _chui_tu()
			return false
		var lech := (duong[i] - _nguoi.global_position) * Vector3(1, 0, 1)
		if lech.length() < 0.15:
			i += 1
			continue
		_nguoi.rotation.y = atan2(-lech.x, -lech.z)
		_nguoi.dau.rotation.x = 0.0
		_tay.y.huong = Vector2(0, 1)
		await physics_frame
	_tay.y.huong = Vector2.ZERO
	return false


func _xa_duong(toi: Vector3) -> float:
	var d := NavigationServer3D.map_get_path(_nguoi.get_world_3d().navigation_map, _nguoi.global_position, toi, true)
	var dai := 0.0
	for i in range(1, d.size()):
		dai += d[i - 1].distance_to(d[i])
	return dai


## Chơi một mạch phần giữa với lão săn thật, kiểm lão có đổi tầng theo manh mối không.
func _cung_duong() -> void:
	await _vao([&"d_chong", &"d_bat", &"d_khoa"], NhaOngLam.CHO_BAT_DAU)
	var k := _c.kich
	var tang: Array[bool] = []
	await _di(Vector3(-0.6, 0, -2.0), 14)
	await _doi(func() -> bool: return k.lao.hoat_dong, 3)
	_nguoi.add_to_group(&"khong_bat")
	k.nao.set_physics_process(true)
	# Người đứng khuất trong phòng kho phía sau: chỉ xem lão đi hết hai vòng
	_nguoi.dung_khung(true)
	_nguoi.global_position = Vector3(3.0, 0.05, 6.5)
	for tren: bool in [true, false]:
		k._dat_tang(tren)
		var da := {}
		var toi_het := await _doi(func() -> bool:
			for i in k.nao.tuyen.size():
				if k.lao.global_position.distance_to(k.nao.tuyen[i]) < 1.1:
					da[i] = true
			return da.size() == k.nao.tuyen.size(), 110)
		_kt(toi_het, "lao di het vong tang %s: %d/%d moc" % ["hai" if tren else "tret", da.size(), k.nao.tuyen.size()])


func _chui_tu() -> void:
	var tot: ChoTron
	for ten: String in ["TuSanh", "TuPhongKhach", "TuPhongAn", "TuBep", "TuLamViec", "TuPhongNgu"]:
		var tu: ChoTron = _c.get_node("NhaBayGio/" + ten)
		if tot == null or _xa_duong(tu.vi_tri_ra()) < _xa_duong(tot.vi_tri_ra()):
			tot = tu
	_tay.y.ron_ren = false
	await _di(tot.vi_tri_ra(), 5)
	_nhin(tot.global_position + Vector3.UP)
	await _cho(0.1)
	_tay.y.dung = true
	await _cho(0.3)


## Một lượt lẻn như người chơi: tắt đèn, rón rén vào tủ sảnh, đợi lão qua phòng khách rồi mới ra hành lang mở cửa.
func _len() -> bool:
	var k := _c.kich
	_tay.y.bat_den = _nguoi.den_sang
	await _di(Vector3(1.2, 0, 0.7), 14)
	_tay.y.ron_ren = true
	await _di(Vector3(1.2, 0, -0.75), 6)
	var tu: ChoTron = _c.get_node(^"NhaBayGio/TuSanh")
	await _doi(func() -> bool: return k._dang_bat or k.lao.hoat_dong and k.lao.global_position.z < -6.4, 40)
	await _di(tu.vi_tri_ra(), 8)
	_nhin(tu.global_position + Vector3.UP)
	await _cho(0.1)
	_tay.y.dung = true
	await _cho(0.2)
	if k._dang_bat or not _nguoi.dang_tron():
		print("  chua vao duoc tu: nguoi %s nham %s bat=%s, lao %s %s" % [_nguoi.global_position, _nguoi._dang_nham, k._dang_bat, k.lao.global_position, NaoAI.TrangThai.keys()[k.nao.trang_thai]])
		return false
	# Nghe lão đi qua sảnh, lên hành lang rồi rẽ vào phòng ăn thì ra
	await _doi(func() -> bool: return k._dang_bat or k.lao.global_position.x > -1.6 and k.lao.global_position.z > -5.0, 60)
	await _doi(func() -> bool: return k._dang_bat or k.nao.trang_thai == NaoAI.TrangThai.TUAN_TRA and k.lao.global_position.x < -4.0 and k.lao.global_position.z < -6.0, 60)
	_tay.y.dung = true
	await _cho(0.2)
	await _di(Vector3(-0.75, 0, -9.95), 16)
	_nguoi.rotation.y = -PI / 2
	_nguoi.dau.rotation.x = -0.2
	_tay.y.giu_dung = true
	var mo := await _doi(func() -> bool: return k._cua_dang_mo() or k._dang_bat, 4)
	_tay.y.giu_dung = false
	_tay.y.ron_ren = false
	if not mo or k._dang_bat:
		print("  hong o cua: nguoi %s, lao %s %s" % [_nguoi.global_position, k.lao.global_position, NaoAI.TrangThai.keys()[k.nao.trang_thai]])
		return false
	_tay.y.huong = Vector2(0, 1)
	var vao := await _toi_doan(KichBanDemo.Doan.TRE, 3)
	await _cho(0.5)
	_tay.y.huong = Vector2.ZERO
	return vao


func _menu() -> void:
	TienTrinh.lam_moi(Transform3D(Basis.IDENTITY, NhaOngLam.CHO_BAT_DAU))
	TienTrinh.dat(&"d_chong")
	TienTrinh.dat(&"d_bat")
	SoTay.them(&"bc01", null)
	TienTrinh.luu(Transform3D(Basis.IDENTITY, NhaOngLam.CHO_BAT_DAU))
	change_scene_to_file("res://canh/phong_tro.tscn")
	await _cho_canh("PhongTro")
	_kt(current_scene.gd._bang.visible and current_scene.gd._nut_lai.visible, "co ban luu thi co nut choi tiep va choi lai")
	current_scene.gd._nut.pressed.emit()
	await _cho_canh("NhaOngLam")
	_c = current_scene
	_kt(await _toi_doan(KichBanDemo.Doan.SAN, 4) and SoTay.co(&"bc01"), "choi tiep vao dung doan san, con bang chung")
	_c.gd.mo_bang(tr("ui_tam_dung"), "", tr("ui_choi_tiep"), true)
	await create_timer(0.5).timeout
	await _anh("tam_dung")
	_c.gd.dong_bang()
	_c.gd.bat_dau_moi.emit()
	await _cho_canh("PhongTro")
	_kt(not current_scene.gd._bang.visible and current_scene._bat_dau and not SoTay.co(&"bc01"), "choi lai tu dau thi vao thang, so trong")


## Chỗ đứng chụp từng ảnh phụ.
const DUNG_PHU: Dictionary[StringName, Vector3] = {
	&"a_lich": Vector3(-4.76, 0, -1.8), &"a_giay": Vector3(-1.2, 0, -1.0), &"a_bat": Vector3(-3.6, 0, -11.0), &"a_kho": Vector3(1.05, 3.2, -6.55),
	&"a_ket": Vector3(-5.2, 3.2, -8.5), &"a_giuong": Vector3(-2.5, 3.2, -9.6), &"p_giuong": Vector3(-1.4, 3.2, -8.5), &"p_keo": Vector3(-1.0, 0, -5.4),
	&"p_tay": Vector3(-3.9, 0, -10.75), &"p_ung": Vector3(-1.1, 0, -8.3),
}


func _dat_nguoi(cho: Vector3, nhin: Vector3) -> void:
	_nguoi.global_position = cho + Vector3.UP * 0.05
	_nguoi.velocity = Vector3.ZERO
	_nguoi.reset_physics_interpolation()
	await _cho(0.15)
	_nhin(nhin)


func _kinh_di() -> void:
	var k := _c.kich
	await _toi_doan(KichBanDemo.Doan.SAN, 5)
	k.set_physics_process(false)
	k.lao.xuat_hien(false)
	var hp: HoangPhe = _c.get_node(^"NhaBayGio/HoangPhe")
	var la: ChuyenLa = _c.get_node(^"NhaBayGio/ChuyenLa")
	la.set_physics_process(false)
	(_c.get_node(^"NhaBayGio/HuVat") as Node).set_physics_process(false)
	await _dat_nguoi(Vector3(-5.5, 0, -2.6), HoangPhe.GHE + Vector3.UP)
	await _cho(0.3)
	var goc := hp._ghe.rotation.y
	await _cho(1.5)
	_kt(is_equal_approx(goc, hp._ghe.rotation.y), "dang nhin thi ghe trum vai dung im")
	await _anh("k1_ghe")
	await _dat_nguoi(Vector3(-3.3, 0, -3.4), Vector3(-3.3, 1.5, -9))
	await _cho(3.5)
	var toi := _nguoi.global_position - HoangPhe.GHE
	_kt(absf(angle_difference(hp._ghe.rotation.y, atan2(toi.x, toi.z))) < 0.15, "quay lung thi no xoay theo")
	_nhin(HoangPhe.GHE + Vector3.UP)
	await _cho(0.4)
	await _anh("k2_ghe_xoay")
	_kt(not hp.da_tuot, "con nhin thi vai con do")
	var g: GuongTam = _c.get_node(^"NhaBayGio/GuongTam")
	await _dat_nguoi(Vector3(1.75, 0, -7.1), GuongTam.CHO)
	await _cho(0.8)
	_kt(g.dang_soi, "vao phong tam thi guong soi duoc")
	_kt(g._soi > 0.7 and g._toi > 0.9, "hinh soi ro, khong nhin xuyen ra tuong")
	await _anh("k3_guong")
	_nguoi.rotation.y -= 0.35  # nhìn lệch, để thử lúc quay ra sau rồi quay về
	var da_quay: Array[float] = [0.0, _nguoi.rotation.y, 0.0]
	var do_quay := func() -> void:
		da_quay[0] += angle_difference(da_quay[1], _nguoi.rotation.y)
		da_quay[1] = _nguoi.rotation.y
		da_quay[2] = maxf(da_quay[2], absf(da_quay[0]))
	physics_frame.connect(do_quay)
	la._nghi = 0.0
	_kt(await _doi(func() -> bool: return g.da_hu, 6), "nhin lau thi guong dong")
	_kt(await _doi(func() -> bool: return g.co_lao(), 3) and g.net_mat == &"so" and _nguoi.khoa, "den nhay, lao da cui sat co")
	_kt(g._lao.global_position.distance_to(_nguoi.global_position) < 0.9, "hien ra la o gan luon, khong dung xa")
	await _cho(0.15)
	_kt(g._lao.find_children("*", "GeometryInstance3D", true, false).all(func(m: GeometryInstance3D) -> bool: return m.layers == KinhSoi.LOP), "chi thay lao trong guong")
	await _anh("k5_lao")
	await _cho(0.6)
	_kt(absf(angle_difference(_nguoi.rotation.y, PI)) < 0.4 and not g.co_lao(), "An tu quay lai, sau lung khong co ai")
	await _anh("k5b_sau_lung")
	await _cho(2.1)
	_kt(not g.co_lao() and _nguoi.den_sang and not _nguoi.khoa, "roi het, den sang, di tiep duoc")
	physics_frame.disconnect(do_quay)
	_kt(da_quay[2] > 2.5 and absf(da_quay[0]) < 0.6, "quay ve duong cu, khong xoay tron vong (%.0f do, ve con %.0f)" % [rad_to_deg(da_quay[2]), rad_to_deg(da_quay[0])])
	_kt(await _doi(func() -> bool: return hp.da_tuot, 14), "di khuat lau thi vai tuot")
	_kt(not g.da_hu or g._nhin_duoc >= 0.0, "guong chi dong mot lan")
	await _dat_nguoi(Vector3(-5.5, 0, -2.6), HoangPhe.GHE + Vector3.UP * 0.6)
	await _cho(0.4)
	_kt(not g.dang_soi, "ra khoi phong tam thi thoi ve guong")
	await _anh("k6_vai_tuot")


var _ma_anh: Array[StringName] = []


func _phu() -> void:
	var k := _c.kich
	var may := _nguoi.may
	await _toi_doan(KichBanDemo.Doan.SAN, 5)
	k.set_physics_process(false)  # lão đứng ngoài, chỉ thử máy ảnh
	k.lao.xuat_hien(false)
	_kt(not may.phoi_dem and not may.khoa_che_do, "vao doan san: Chup thuong, doi duoc")
	_c.anh_ma.hien_trong_anh.connect(func(ma: StringName) -> void: _ma_anh.append(ma))
	await _dat_nguoi(DUNG_PHU[&"p_keo"], Vector3(-1, 0.1, -7.6))
	_tay.y.doi_che_do = true
	await _cho(0.1)
	_kt(may.phoi_dem, "bam Q doi sang Phoi dem")
	_tay.y.giu_may = true
	await _cho(0.5)
	var pin := SoTay.pin
	_tay.y.chup = true
	await _cho(0.8)
	var toi := may.phan_phoi
	_tay.y.huong = Vector2(0.3, 0)
	await _cho(0.3)
	_tay.y.huong = Vector2.ZERO
	_kt(toi > 0.3 and may.phan_phoi < toi and is_equal_approx(SoTay.pin, pin) and _c.gd.khung._bao.text == tr("bao_rung_tay"), "dong day thi lui lai, khong mat pin")
	_tay.y.giu_may = false
	await _cho(0.3)
	_kt(may.phan_phoi == 0.0 and SoTay.anh_phu.is_empty(), "ha may giua chung thi thoi")
	for ma in DUNG_PHU:
		await _mot_phu(ma, DUNG_PHU[ma])
	# Hai tấm Chồng ảnh còn lại
	for cap: Array in [[1, &"p_bong"], [2, &"p_mu"]]:
		var ch := _c.cac_chong[cap[0]]
		may.dat_che_do(true)
		SoTay.pin = 1.0
		await _dat_nguoi(ch.global_position + ch.global_basis * Vector3(-0.6 if cap[0] == 1 else 0.3, 0, 0.5), ch.global_position + ch.global_basis * Vector3(0, 1.2, -3))
		if cap[0] == 2:  # lão có mặt dưới nhà
			k.giay_lao_len = 1.0
			k.lao.xuat_hien(true, KichBanDemo.TUYEN[0], 0.0)
			k.nao.set_physics_process(true)
			k.nao.bat_dau(0)
		_tay.y.giu_may = true
		await _cho(0.6)
		_kt(ch.dang_lam, "%s: vao tro" % ch.name)
		await _anh("p%d_lech" % cap[0])
		_kt(await _khop_theo_chi_dan(ch), "%s: khop" % ch.name)
		await _cho(0.3)
		await _anh("p%d_khop" % cap[0])
		_tay.y.chup = true
		_kt(await _doi(func() -> bool: return SoTay.co(cap[1]), 4), "%s: phoi dem chup duoc" % ch.name)
		_tay.y.giu_may = false
		await _cho(0.3)
	_kt(k._da_len and k._lao_tren, "dang chong tren lau thi lao di len")
	_kt(await _doi(func() -> bool: return k.lao.global_position.y > 2.6 or k._dang_bat, 14), "lao len toi lau that")
	_kt(SoTay.anh_phu.size() == 12 and SoTay.pin_du == 0 and SoTay.bang_chung.size() == 1, "du 12 anh phu, khong duoc thuong pin, khong tinh la bang chung")
	_kt(_ma_anh.size() == 9 and _c.anh_ma.dang_hien == &"" and not _c.anh_ma.bong.lao.visible and not _c.anh_ma.bong.dau.visible and not _c.anh_ma.bong.bo.visible, "9 tam co thu chi hien trong anh, chup xong thi mat: %s" % [_ma_anh])
	var so := _c.gd.so_tay
	SoTay.chua_xem.assign([&"p_mu"])
	so.mo()
	_kt(so._doi * 2 <= so._trang_phu_dau() + 1 and so._doi * 2 + 1 >= so._trang_phu_dau() + 1 and SoTay.chua_xem.is_empty(), "mo so dung trang anh phu")
	await _anh("so_phu")
	so.lat(-1)
	await _anh("so_phu_truoc")
	so.visible = false
	var d: Variant = JSON.parse_string(JSON.stringify(SoTay.xuat()))
	_kt(SoTay.nhap(d) and SoTay.anh_phu.size() == 12, "luu va doc lai anh phu")
	d["anh_phu"] = ["bay_ba"]
	_kt(not SoTay.nhap(d) and SoTay.anh_phu.size() == 12, "ma la thi khong nhan")


func _mot_phu(ma: StringName, cho: Vector3) -> void:
	var may := _nguoi.may
	var phoi := String(ma).begins_with("p_")
	may.dat_che_do(phoi)
	SoTay.pin = 1.0
	await _dat_nguoi(cho, AnhPhu.CHO[ma][0])
	_tay.y.giu_may = true
	await _cho(0.6)
	await _anh(String(ma))
	_tay.y.chup = true
	var duoc := await _doi(func() -> bool: return SoTay.co(ma), 3.5 if phoi else 0.8)
	var tim := may._tim(MayAnh.khung(root.get_visible_rect().size))
	if _ma_anh.has(ma):
		await _cho(0.5)
		await _anh("t_" + String(ma))
	_kt(duoc and is_equal_approx(SoTay.pin, 1.0 - (3.0 if phoi else 1.0) / 12.0), "chup %s (ket qua %d, cach %.1f m)" % [ma, tim[0], tim[2]])
	_tay.y.giu_may = false
	await _cho(0.2)


## Chỉ làm theo mũi tên và vòng tròn trên màn hình.
func _khop_theo_chi_dan(ch: ChongAnh) -> bool:
	var kh := _c.gd.khung
	for _i in 60 * 30:
		if ch.xong:
			break
		_tay.y.huong = Vector2.ZERO
		if kh.mui_ten != Vector2.ZERO:
			_tay.y.huong = Vector2(kh.mui_ten.x, -kh.mui_ten.y).normalized() * 0.7
		elif kh.vong != Vector2.INF:
			var lech := kh.vong - kh.size * 0.5
			if lech.length() > 90.0:
				_nguoi.rotation.y -= signf(lech.x) * minf(0.012, absf(lech.x) * 0.0004)
				_nguoi.dau.rotation.x -= signf(lech.y) * minf(0.012, absf(lech.y) * 0.0004)
		await physics_frame
	_tay.y.huong = Vector2.ZERO
	return ch.xong


func _cho_canh(ten: String) -> void:
	for _i in 600:
		await process_frame
		if current_scene != null and current_scene.name == ten:
			break
	await process_frame
	await process_frame


func _chong_anh() -> void:
	var ch := _c.chong
	var may := _nguoi.may
	# Đứng xa: ống kính thấy trại cháy, chưa vào trò
	_nhin(Vector3(-1.0, 1.4, -8))
	_tay.y.giu_may = true
	await _cho(0.4)
	if not ch.dang_lam:
		_kt(_c.get_node(^"TraiChay").visible, "o xa thi thay trai chay")
	_kt(not _c.get_node(^"DauTay").visible, "chua khop thi chua co dau tay")
	_tay.y.giu_may = false
	await _cho(0.3)
	await _di(ch.global_position + ch.global_basis * Vector3(-1.5, 0, -0.3))
	_nhin(Vector3(1.2, 1.1, -3.3))
	_tay.y.giu_may = true
	await _cho(0.6)
	_kt(ch.dang_lam and not _c.get_node(^"TraiChay").visible, "gan cau thang gio may thi vao tro, van thay nha bay gio")
	await _anh("1_lech")
	var pin := SoTay.pin
	_tay.y.chup = true
	await _cho(0.2)
	_kt(not SoTay.co(&"bc01") and ch._so_sai == 1 and is_equal_approx(SoTay.pin, pin), "chup khi chua khop: khong an, khong mat pin")
	# Chỉ làm theo mũi tên và vòng tròn trên màn hình, không đọc đáp án
	var kh := _c.gd.khung
	_kt(kh.mui_ten != Vector2.ZERO and kh.vong == Vector2.INF, "vao tro la co mui ten ngay")
	_nguoi.rotation.y += 0.5
	var nhip := 0
	var da_chup_vong := false
	while not ch.xong and nhip < 60 * 30:
		nhip += 1
		_tay.y.huong = Vector2.ZERO
		if kh.mui_ten != Vector2.ZERO:
			_tay.y.huong = Vector2(kh.mui_ten.x, -kh.mui_ten.y).normalized() * 0.7
		elif kh.vong != Vector2.INF:
			if not da_chup_vong:
				da_chup_vong = true
				await _anh("2_vong")
			var lech := kh.vong - kh.size * 0.5
			if lech.length() > 90.0:
				_nguoi.rotation.y -= signf(lech.x) * minf(0.012, absf(lech.x) * 0.0004)
				_nguoi.dau.rotation.x -= signf(lech.y) * minf(0.012, absf(lech.y) * 0.0004)
			elif ch._giu > 0.2:
				await _anh("3_khop")
		await physics_frame
	_tay.y.huong = Vector2.ZERO
	_kt(ch.xong and da_chup_vong, "di theo mui ten roi vong tron thi khop (%.1f s)" % (nhip / 60.0))
	await _cho(0.3)
	_kt(_c.get_node(^"DauTay").visible and _c.get_node(^"TraiChay").visible, "khop thi hien dau tay trong trai chay")
	await _anh("4_dau_tay")
	_kt(may.co_bang_chung and not may.khoa_chup, "dau tay nam trong khung, bam la chup duoc")
	_kt(may.phoi_dem and not may.khoa_che_do, "doan chong anh tu doi sang Phoi dem")
	# Hạ máy, bước lùi rồi giơ lại: máy tự lấy nét, vẫn chụp được
	_tay.y.giu_may = false
	await _cho(0.4)
	_tay.y.huong = Vector2(0, -0.5)
	await _cho(0.25)
	_tay.y.huong = Vector2.ZERO
	_tay.y.giu_may = true
	await _cho(0.5)
	_tay.y.chup = true
	await _cho(3.0)
	_kt(SoTay.co(&"bc01"), "chup duoc bang chung 1")
	await _anh("5_da_chup")
	_tay.y.giu_may = false
	await _cho(0.4)
	_kt(is_equal_approx(may.goc_ngam, 44.0) and _c.get_node(^"NhaBayGio").visible, "ha may thi tro lai binh thuong")


func _bi_mat() -> void:
	var k := _c.kich
	var may := _nguoi.may
	var bm := _c.bi_mat
	await _toi_doan(KichBanDemo.Doan.SAN, 5)
	k.set_physics_process(false)
	k.lao.xuat_hien(false)
	_c.get_node(^"NhaBayGio/ChuyenLa").set_physics_process(false)
	_c.get_node(^"NhaBayGio/HuVat").set_physics_process(false)
	_c.get_node(^"NhaBayGio/GuongTam").da_hu = true
	await _doi(func() -> bool: return not _c.gd.dang_noi(), 12)
	may.dat_che_do(true)
	for x: Array in [[&"vach", Vector3(-1.5, 0, -9.1), BiMat.VACH, "c1_79_ha"], [&"guong", Vector3(1.75, 0, -6.95), BiMat.GUONG, "c1_80_ha"]]:
		SoTay.pin = 1.0
		await _dat_nguoi(x[1], x[2])
		_tay.y.giu_may = true
		await _cho(1.0)
		_nhin(x[2])
		await _cho(0.4)
		_kt(not bm._guong.visible, "%s: dang ngam thi chua co gi la" % x[0])
		await _anh("bm_%s_ngam" % x[0])
		_tay.y.chup = true
		_kt(await _doi(func() -> bool: return bm.da.has(x[0]), 5), "chup duoc: %s" % x[0])
		await _cho(1.0)
		await _anh("bm_%s" % x[0])
		_kt(await _doi(func() -> bool: return _c.gd._phu_de.text == tr(x[3]), 5) and not bm._guong.visible, "%s: An noi, guong mat" % x[0])
		_tay.y.giu_may = false
		await _cho(2.0)
	_kt(SoTay.anh_phu.is_empty() and SoTay.bang_chung.size() == 1, "khong tinh vao so tay")
	for x: Array in [["MauBep", Vector3(-4.5, 0, -10.5)], ["MauSanh", Vector3(-0.6, 0, -4.5)]]:
		var mau: VatTuongTac = _c.get_node("NhaBayGio/XemDuoc/" + x[0])
		await _doi(func() -> bool: return not _c.gd.dang_noi(), 8)
		await _dat_nguoi(x[1], mau.global_position)
		await _cho(0.4)
		_tay.y.dung = true
		_kt(await _doi(func() -> bool: return _c.gd._phu_de.text == tr("c1_83_ha"), 2), "cham vao mau: %s" % x[0])
		_tay.y.dung = false
	await _doi(func() -> bool: return not _c.gd.dang_noi(), 8)
	bm.giay_trong_tu = 3.0
	_nguoi.chui_vao(_c.get_node(^"NhaBayGio/TuSanh") as ChoTron)
	_kt(await _doi(func() -> bool: return bm._tho.playing, 4), "trong tu co hoi tho ben canh")
	_kt(await _doi(func() -> bool: return bm.da.has(&"tu") and _c.gd._phu_de.text == tr("c1_81_tre") and not bm._tho.playing, 3), "ngoi lau thi co dua len tieng")
	_tay.y.dung = true
	_kt(await _doi(func() -> bool: return not _nguoi.dang_tron(), 4), "van ra khoi tu duoc")
	await _cho(1.0)
	var bo := k.chia.bo
	bo.giay_moi_so = 0.25
	await _dat_nguoi(LUC[6][1], LUC[6][2])
	bo.bat_dau()
	_kt(await _doi(func() -> bool: return bo._dem == 12, 8) and bo.buoc == BoTronTim.Buoc.DEM and _nguoi.khoa, "du muoi ma khong bam thi van up mat")
	_kt(await _doi(func() -> bool: return _c.gd._phu_de.text == tr("c1_82_tre"), 8) and bo._dem == 24, "toi 24 thi Bo len tieng")
	_kt(await _doi(func() -> bool: return bo.buoc == BoTronTim.Buoc.TIM and not _nguoi.khoa, 8) and bo._so_gian == 0, "roi tu mo mat, choi tiep, khong tinh an gian")
