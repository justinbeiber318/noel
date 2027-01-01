extends "res://kiem_tra/bot_demo.gd"
## Bot chơi cho người xem: một mạch từ giường phòng trọ tới màn kết, quay đầu từ từ như người.
## Mở cửa sổ và có tiếng, không đụng bản lưu của người chơi:
##   godot --path game -s res://kiem_tra/bot_xem.gd [-- nha: bỏ qua phòng trọ | huong: chỉ cảnh thắp hương]

const QUAY := 3.2  # rad mỗi giây
var _dich := Vector2.INF  # hướng nhìn đang quay tới: ngang, ngửa
var _phong: PhongTro


func _chay() -> void:
	CaiDat.tep = "user://bot_xem.cfg"
	TienTrinh.tep = "user://bot_xem_%d.json" % OS.get_process_id()  # hai bot chạy cùng lúc không giẫm nhau
	TienTrinh.xoa_tep()
	Input.use_accumulated_input = false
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
	nhip_dt = 130
	print("--- vao nha, chup hom thu, chong anh")
	await _dau()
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
	_kt(await _doi(func() -> bool: return _c.gd._bang.visible, 12), "hien bang het ban demo")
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
	_dich = Vector2(atan2(-h.x, -h.z), atan2(h.y, Vector2(h.x, h.z).length()))


func _cho(giay: float) -> void:
	while _dich != Vector2.INF:
		await _nhip()
	if is_instance_valid(_c) and _c.gd.dang_doc:
		giay += 3.5  # để người xem kịp đọc giấy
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
	await _di(Vector3(-0.6, 0, -2.0), 16)
	for _i in 60:
		if k._dang_bat:
			break
		_nguoi.bao_tieng(12.0)
		await _cho(1.0)
	_kt(k._dang_bat, "lam on thi bi bat")
	_kt(await _doi(func() -> bool: return not k._dang_bat and not _nguoi.khoa, 40), "ve cong di duoc")
	k.lao.hoat_dong = false
	k.nao.set_physics_process(false)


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
	for lan in 3:
		_kt(await _doi(func() -> bool: return c.gd._nhac.text == tr("pt_cham"), 25), "cham huong lan %d" % (lan + 1))
		await _cho(0.7)
		await _phim(KEY_E, 2.6)
	_kt(await _doi(func() -> bool: return c.gd._nhac.text == tr("pt_dung_anh"), 40), "khung anh do")
	await _cho(1.0)
	await _phim(KEY_E)
	_kt(await _doi(func() -> bool: return not _nguoi.khoa and c.da_thap, 40), "thap huong xong")
