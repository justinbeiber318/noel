extends "res://kiem_tra/bot_demo.gd"
## Bot chơi cho người xem: một mạch từ giường phòng trọ tới màn kết, quay đầu từ từ như người.
## Mở cửa sổ và có tiếng, không đụng bản lưu của người chơi:
##   godot --path game -s res://kiem_tra/bot_xem.gd [-- nha: bỏ qua phòng trọ | huong: chỉ cảnh thắp hương
##     | them: những thứ không bắt buộc mà lượt chính không ghé: ghế trùm vải, gương, 12 ảnh phụ, Chồng ảnh 2 và 3, kẹt ở 23:59]

const QUAY := 3.2  # rad mỗi giây
var _dich := Vector2.INF  # hướng nhìn đang quay tới: ngang, ngửa
var _phong: PhongTro
## Người xem đọc được ngần này tiếng (từ) mỗi giây.
const DOC := 5.2
var _to_da_doc: Texture2D


func _chay() -> void:
	CaiDat.tep = "user://bot_xem.cfg"
	TienTrinh.tep = "user://bot_xem_%d.json" % OS.get_process_id()  # hai bot chạy cùng lúc không giẫm nhau
	TienTrinh.xoa_tep()
	Input.use_accumulated_input = false
	if "them" in _tham_so:
		await _them()
		TienTrinh.xoa_tep()
		print("XONG xem them loi=%d, %d giay" % [_loi, Engine.get_physics_frames() / 60])
		quit(1 if _loi else 0)
		return
	if "nha" in _tham_so:
		_tham_so = []
		await _vao([])
	else:
		await _phong_tro()
		if "huong" in _tham_so:
			TienTrinh.xoa_tep()
			print("XONG xem huong loi=%d" % _loi)
			quit(1 if _loi else 0)
			return
	nhip_dt = 150
	print("--- vao nha, chup hom thu, chong anh")
	await _dau()
	_c.gd.mo_so()
	await _cho(5.0)
	_c.gd.so_tay.visible = false
	_c.gd._dong_so()
	_kt(not _c.gd.so_tay.visible and not paused, "gap so lai")
	await _cho(0.5)
	print("--- tieng chuong, tron tu, bi vo")
	SoTay.pin = 1.0
	await _tron()
	print("--- lam on cho lao chay vong ra sau")
	await _bi_duoi()
	print("--- luc nha tim chia, tron tim voi Bo")
	await _chia()
	print("--- phong tre em, man ket")
	_nhin(_c.kich.tranh.cho_buc_cuoi())
	_kt(await _toi_doan(KichBanDemo.Doan.HET, 75), "toi man ket")
	_kt(await _doi(func() -> bool: return _c.gd._bang.visible, 35), "hien bang het ban demo")
	await _cho(12)
	TienTrinh.xoa_tep()
	print("XONG xem loi=%d, %d giay" % [_loi, Engine.get_physics_frames() / 60])
	quit(1 if _loi else 0)


func _nhip() -> void:
	await physics_frame
	if Input.mouse_mode != Input.MOUSE_MODE_VISIBLE:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE  # người xem vẫn dùng được chuột
	if _dich != Vector2.INF and is_instance_valid(_nguoi):
		if _nguoi.khoa or _quay(_dich):
			_dich = Vector2.INF


## Quay thêm một nhịp, gần tới thì chậm lại. Trả về true khi đã tới.
func _quay(toi: Vector2) -> bool:
	var ngang := angle_difference(_nguoi.rotation.y, toi.x)
	var ngua := toi.y - _nguoi.dau.rotation.x
	_nguoi.rotation.y += signf(ngang) * minf(absf(ngang), clampf(absf(ngang) * 5.0, 0.3, QUAY) / 60.0)
	_nguoi.dau.rotation.x += signf(ngua) * minf(absf(ngua), clampf(absf(ngua) * 5.0, 0.3, QUAY) / 60.0)
	return absf(ngang) < 0.004 and absf(ngua) < 0.004


func _nhin(diem: Vector3) -> void:
	var h := diem - _nguoi.global_position - Vector3(0, _nguoi.mat_dung, 0)
	_dich = Vector2(atan2(-h.x, -h.z), clampf(atan2(h.y, Vector2(h.x, h.z).length()), -1.35, 1.3))  # quá mức cổ cúi được thì quay mãi không tới


func _cho(giay: float) -> void:
	while _dich != Vector2.INF:
		await _nhip()
	var gd: GiaoDien = _phong.gd if is_instance_valid(_phong) else (_c.gd if is_instance_valid(_c) else null)
	if gd != null and gd.dang_doc and gd._to.visible and gd._to_anh.texture != _to_da_doc:  # dừng theo độ dài chữ, mỗi tờ một lần
		_to_da_doc = gd._to_anh.texture
		giay += clampf(1.5 + gd._to_chu.text.replace("\n", " ").split(" ", false).size() / DOC, 3.5, 16.0)
	for _i in int(giay * 60):
		await _nhip()


func _doi(dk: Callable, giay: float) -> bool:
	for _i in int(giay * 60):
		if dk.call():
			return true
		await _nhip()
	return false


## Đi theo đường, đầu quay dần về phía trước.
func _di(toi: Vector3, giay := 12.0) -> bool:
	var ban_do := _nguoi.get_world_3d().navigation_map
	var duong := PackedVector3Array()
	if _phong == null:
		duong = NavigationServer3D.map_get_path(ban_do, _nguoi.global_position, toi, true)
	duong.append(toi)
	_dich = Vector2.INF
	var i := 0
	for _k in int(giay * 60):
		if i >= duong.size():
			break
		var lech := (duong[i] - _nguoi.global_position) * Vector3(1, 0, 1)
		if lech.length() < 0.15:
			i += 1
			continue
		if lech.length() > 0.4:
			_quay(Vector2(atan2(-lech.x, -lech.z), -0.06))
		var h := _nguoi.global_basis.inverse() * lech.normalized()
		var toc := 1.0 if h.z < -0.5 else 0.35  # đang quay người thì bước chậm
		_tay.y.huong = Vector2(h.x, -h.z) * toc
		await _nhip()
	_tay.y.huong = Vector2.ZERO
	await _cho(0.4)
	return i >= duong.size()


## Đứng giữa sảnh làm ồn cho lão tới vồ, rồi cất lão đi để bot lục nhà.
func _bi_duoi() -> void:
	var k := _c.kich
	await _di(Vector3(-0.5, 0, -3.6), 16)
	for _i in 60:
		if k._dang_bat:
			break
		_nguoi.bao_tieng(12.0)
		await _cho(1.0)
	_kt(k._dang_bat, "lam on thi bi bat")
	_kt(await _doi(func() -> bool: return not k._dang_bat and not _nguoi.khoa, 40), "tinh day di duoc")
	k.lao.hoat_dong = false
	k.nao.set_physics_process(false)


# ---------- Những thứ không bắt buộc ----------
func _them() -> void:
	_tham_so = []
	nhip_dt = 150
	await _vao([&"d_chong", &"d_bat", &"d_khoa", &"d_giay_1"], NhaOngLam.CHO_BAT_DAU)
	var k := _c.kich
	await _toi_doan(KichBanDemo.Doan.SAN, 8)
	await _doi(func() -> bool: return not _nguoi.khoa, 10)
	k.set_physics_process(false)  # lão đợi tới tấm ảnh cuối
	k.lao.xuat_hien(false)
	k.nao.set_physics_process(false)
	print("--- ghe trum vai")
	_kt(await _di(Vector3(-3.6, 0, -3.2), 30), "vao phong khach")
	_nhin(HoangPhe.GHE + Vector3.UP)
	await _cho(2.0)
	await _phu_di(&"a_lich")
	_nhin(HoangPhe.GHE + Vector3.UP)
	await _cho(2.0)
	await _phu_di(&"a_giay")
	print("--- guong phong tam")
	var g: GuongTam = _c.get_node(^"NhaBayGio/GuongTam")
	_kt(await _di(Vector3(1.75, 0, -7.1), 30), "vao phong tam")
	_nhin(GuongTam.CHO)
	(_c.get_node(^"NhaBayGio/ChuyenLa") as ChuyenLa)._nghi = 0.0
	_kt(await _doi(func() -> bool: return g.da_hu, 9), "guong dong")
	await _cho(6.0)
	print("--- anh phu tang tret")
	for ma: StringName in [&"p_keo", &"p_ung", &"p_tay", &"a_bat"]:
		await _phu_di(ma)
	print("--- nhat pin")
	for v: VatTuongTac in [_c.pin_nhat.vat[3], _c.pin_nhat.vat[0]]:
		var duong := NavigationServer3D.map_get_path(_nguoi.get_world_3d().navigation_map, _nguoi.global_position, v.global_position, true)
		var ve := (duong[-2] - duong[-1]) * Vector3(1, 0, 1)
		await _di(duong[-1] + ve.limit_length(0.7), 30)  # đứng trước viên pin, không giẫm lên
		_nhin(v.global_position)
		await _cho(0.6)
		_tay.y.dung = true
		await _cho(3.0)
		_kt(TienTrinh.roi(v.ma), "nhat %s" % v.ma)
	print("--- ba kieu chuot")
	await _chuot()
	var hp: HoangPhe = _c.get_node(^"NhaBayGio/HoangPhe")
	_kt(hp.da_tuot, "vai trum ghe da tuot")
	_kt(await _di(Vector3(-3.6, 0, -3.2), 30), "quay lai phong khach")
	_nhin(HoangPhe.GHE + Vector3.UP * 0.6)
	await _cho(2.5)
	await _chong(1, &"p_bong")
	print("--- an gian khi tron tim, hai lan")
	await _an_gian()
	print("--- len thang, co thu bo theo")
	await _bo_theo()
	print("--- anh phu tren lau")
	for ma: StringName in [&"a_kho", &"a_ket", &"p_giuong", &"a_giuong"]:
		await _phu_di(ma)
	print("--- lao toi gan theo den chop")
	await _lao_toi()
	print("--- chong anh cuoi, lao len lau")
	TienTrinh.so_lan_bi_bat = KichBanDemo.LAN_KET_GIO - 1  # như đã bị bắt ba lần
	# Lên tới nơi rồi mới gọi lão ra: gọi lúc còn dưới nhà thì lão đứng cách 4 m, vồ luôn
	var ch := _c.cac_chong[2]
	_kt(await _di(ch.global_position + ch.global_basis * Vector3(0.2, 0, 0.3), 40), "len lau truoc khi lao ra")
	k.lao.xuat_hien(true, KichBanDemo.TUYEN[0], 0.0)
	k.nao.set_physics_process(true)
	k.nao.bat_dau(0)
	k.set_physics_process(true)
	await _chong(2, &"p_mu")
	_c.gd.mo_so()
	await _cho(7.0)
	_c.gd.so_tay.visible = false
	_c.gd._dong_so()
	_kt(SoTay.anh_phu.size() == 12, "du 12 anh phu")
	print("--- bi bat hai lan, dien thoai ket o 23:59")
	await _bi_vo()
	await _cho(2.0)
	await _di(Vector3(-0.5, 0, -3.6), 16)
	await _bi_vo()
	await _cho(4.0)


func _hu_vat() -> HuVat:
	var h: HuVat = _c.get_node(^"NhaBayGio/HuVat")
	(_c.get_node(^"NhaBayGio/ChuyenLa") as ChuyenLa)._nghi = 0.0
	return h


func _chuot() -> void:
	for x: Array in [[Vector3(-4.2, 0, -6.9), Vector3(-6.6, 0.6, -6.9)], [Vector3(-1.0, 0, -7.4), Vector3(-1.0, 0.7, -12.9)], [Vector3(-4.6, 0, -3.3), Vector3(-7.0, 1.2, -3.3)]]:
		var h := _hu_vat()
		var lan: int = h.da.get(&"chuot", 0)
		if lan >= 3:
			return
		await _di(x[0], 30)
		_nhin(x[1])
		await _cho(0.6)
		_hu_vat()._cho_chuot = 0.0
		_kt(await _doi(func() -> bool: return h.da.get(&"chuot", 0) > lan, 5), "chuot lan %d" % (lan + 1))
		await _cho(6.0)


func _an_gian() -> void:
	var bo := _c.kich.chia.bo
	for lan: int in [1, 2]:
		await _di(LUC[6][1], 30)
		_nhin(LUC[6][2])
		await _cho(0.8)
		bo.bat_dau()
		await _doi(func() -> bool: return bo._dem == 4, 12)
		bo.ti_hi()
		_kt(await _doi(func() -> bool: return not _nguoi.khoa, 12), "an gian lan %d: bi hu" % lan)
		await _cho(2.5)
	_c.gd.viec("")


func _bo_theo() -> void:
	var h := _hu_vat()
	h.da.erase(&"bo")
	await _di(Vector3(1.6, 0, -1.2), 30)
	_hu_vat()
	_nhin(Vector3(1.6, 3.0, -6.0))
	await _cho(0.5)
	_tay.y.huong = Vector2(0, 1)
	_kt(await _doi(func() -> bool: return h.da.has(&"bo"), 6), "co thu bo theo")
	await _cho(1.0)
	_tay.y.huong = Vector2.ZERO
	await _cho(0.8)
	_nhin(Vector3(1.6, 0.6, -1.9))
	await _cho(5.0)


func _lao_toi() -> void:
	TienTrinh.dat(&"d_giay_2")
	var h := _hu_vat()
	h.da[&"bong"] = 1
	h.da[&"gay"] = 1
	h.da.erase(&"dan_toi")
	await _di(Vector3(-1.0, 0, -8.3), 40)
	_hu_vat()
	_nhin(Vector3(-1.0, 1.3, -12.9))
	_kt(await _doi(func() -> bool: return h.da.has(&"dan_toi"), 6), "den chop")
	await _cho(5.0)


## Làm ồn tới khi bị vồ, rồi đợi tỉnh dậy và xem xong điện thoại.
func _bi_vo() -> void:
	var k := _c.kich
	for _i in 60:
		if k._dang_bat:
			break
		_nguoi.bao_tieng(14.0)
		await _cho(1.0)
	_kt(k._dang_bat, "bi vo lan %d" % TienTrinh.so_lan_bi_bat)
	_kt(await _doi(func() -> bool: return not k._dang_bat and not _nguoi.khoa, 50), "xem dien thoai xong")


## Bấm Q cho đúng chế độ rồi giơ máy.
func _gio_may(phoi: bool) -> void:
	SoTay.pin = 1.0
	if _nguoi.may.phoi_dem != phoi:
		_tay.y.doi_che_do = true
		await _cho(0.3)
	_tay.y.giu_may = true
	await _cho(1.3)


func _phu_di(ma: StringName) -> void:
	if SoTay.co(ma):
		return
	# Chỗ đứng trong bảng có khi lọt giữa bàn ghế: dừng ở chỗ gần nhất đi bộ tới được
	var duong := NavigationServer3D.map_get_path(_nguoi.get_world_3d().navigation_map, _nguoi.global_position, DUNG_PHU[ma], true)
	_kt(await _di(duong[-1] if duong.size() > 0 else DUNG_PHU[ma], 30), "di toi %s" % ma)
	_nhin(AnhPhu.CHO[ma][0])
	await _cho(0.5)
	await _gio_may(String(ma).begins_with("p_"))
	_tay.y.chup = true
	_kt(await _doi(func() -> bool: return SoTay.co(ma), 4), "chup %s" % ma)
	await _cho(5.0 if ma in AnhMa.CO else 1.6)  # tấm ảnh có ma phóng to giữa màn hình
	_tay.y.giu_may = false
	await _cho(0.4)


func _chong(so: int, ma: StringName) -> void:
	var ch := _c.cac_chong[so]
	_kt(await _di(ch.global_position + ch.global_basis * Vector3(-0.3 if so == 1 else 0.2, 0, 0.3), 30), "di toi %s" % ch.name)
	_nhin(ch.global_position + ch.global_basis * Vector3(0, 1.2, -3))
	await _cho(0.6)
	await _gio_may(true)
	_kt(await _khop_theo_chi_dan(ch), "%s: khop" % ch.name)
	await _cho(1.6)
	_tay.y.chup = true
	_kt(await _doi(func() -> bool: return SoTay.co(ma), 4), "%s: chup duoc" % ch.name)
	await _cho(1.6)
	_tay.y.giu_may = false
	await _cho(0.4)


# ---------- Phòng trọ ----------
func _phim(phim: Key, giu := 0.05) -> void:
	for nhan: bool in [true, false]:
		var p := InputEventKey.new()
		p.physical_keycode = phim
		p.keycode = phim
		p.pressed = nhan
		Input.parse_input_event(p)
		await _cho(giu if nhan else 0.05)


func _dung_vat(vat: VatTuongTac) -> void:
	_nhin(vat.global_position)
	await _cho(0.35)
	_kt(_nguoi._dang_nham == vat, "nham trung %s" % vat.name)
	_tay.y.dung = true
	await _cho(0.1)


func _phong_tro() -> void:
	print("--- phong tro")
	_phong = (load("res://canh/phong_tro.tscn") as PackedScene).instantiate()
	root.add_child(_phong)
	current_scene = _phong
	var c := _phong
	_nguoi = c.nguoi
	c.add_child(_tay)
	_nguoi.dieu_khien = _tay
	if "huong" in _tham_so:
		paused = false
		c.gd.dong_bang()
		c._bat_dau = true
		c.gd.man_den(0.0, 0.6)
		c._da_doc = true
		c._ve_nguoi()
		_nguoi.dat_cho(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(1.6, 0.02, -2.0)))
		c._lay_may()
		await _cho(1.0)
		await _thap_huong(c)
		await _cho(3.0)
		return
	await _cho(2.0)
	c.gd._nut.pressed.emit()
	await _doi(func() -> bool: return c.gd._nhac.text == tr("pt_day"), 20)
	await _cho(0.8)
	await _phim(KEY_E)
	_kt(await _doi(func() -> bool: return not _nguoi.khoa, 14), "day khoi giuong")
	await _di(Vector3(1.95, 0, -1.75))
	await _dung_vat(c._vat_laptop)
	await _doi(func() -> bool: return c.dang_ngoi, 4)
	await _cho(1.2)
	c.may_tinh.thong_bao.pressed.emit()
	var chat := c.may_tinh.chat
	for lan in 2:
		_kt(await _doi(func() -> bool: return chat.dang_chon(), 60), "tin nhan: cho chon")
		await _cho(2.5)
		await _phim(KEY_1)
	await _doi(func() -> bool: return chat._nhac.text == tr("mt_bam_me"), 40)
	await _cho(1.0)
	(chat._lien_he["dt_me"] as Button).pressed.emit()
	await _doi(func() -> bool: return chat._nhac.text == tr("dt_nghe"), 4)
	await _cho(0.6)
	await _phim(KEY_E)
	await _doi(func() -> bool: return chat._nhac.text == tr("mt_roi"), 50)
	await _cho(0.6)
	await _phim(KEY_E)
	_kt(await _doi(func() -> bool: return not _nguoi.khoa, 4), "doc xong tin, dung day")
	for x: Array in [["c0_17_ha", Vector3(1.75, 0, -1.0)], ["c0_18_ha", Vector3(1.3, 0, -3.2)], ["c0_19_ha", Vector3(1.9, 0, -3.1)], ["c0_20_ha", Vector3(1.6, 0, -3.6)]]:
		await _di(Vector3(1.4, 0, -1.8))
		await _di(x[1])
		await _dung_vat(c.get_node("XemDuoc/" + String(x[0])))
		await _cho(0.3)
		if c.gd.dang_doc:
			c.gd._dong_giay()
			await _cho(0.4)
		else:
			await _cho(3.0)
	await _di(Vector3(1.4, 0, -1.8))
	await _di(Vector3(1.2, 0, -3.1))
	await _dung_vat(c._vat_may)
	_kt(c.co_may, "lay may anh")
	await _thap_huong(c)
	await _di(Vector3(1.2, 0, -1.6))
	await _di(Vector3(0.8, 0, -0.7))
	await _dung_vat(c._cua)
	_kt(await _doi(func() -> bool: return current_scene is NhaOngLam, 10), "sang nha ong Lam")
	_phong = null
	_c = current_scene as NhaOngLam
	_nguoi = _c.nguoi
	_tay = Tay.new()
	_c.add_child(_tay)
	_nguoi.dieu_khien = _tay
	_bam_dien_thoai()
	_kt(await _doi(func() -> bool: return not _nguoi.khoa, 30), "di duoc")


func _thap_huong(c: PhongTro) -> void:
	await _di(Vector3(1.4, 0, -1.8))
	await _di(Vector3(1.0, 0, -1.7))
	await _dung_vat(c.get_node("XemDuoc/" + PhongTro.BAN_THO))
	for lan in 2:
		_kt(await _doi(func() -> bool: return c.gd._nhac.text == tr("pt_cham"), 25), "cham huong lan %d" % (lan + 1))
		await _cho(0.7)
		await _phim(KEY_E, 2.6)
	_kt(await _doi(func() -> bool: return c.gd._nhac.text == tr("pt_dung_anh"), 40), "khung anh do")
	await _cho(1.0)
	await _phim(KEY_E)
	_kt(await _doi(func() -> bool: return not _nguoi.khoa and c.da_thap, 40), "thap huong xong")
