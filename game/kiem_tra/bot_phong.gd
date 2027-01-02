extends SceneTree
## Kiểm mở đầu ở phòng trọ bằng phím và chuột thật: dậy, đọc tin trên laptop, lấy máy ảnh, ra cửa, sang nhà ông Lâm.
## godot --headless --fixed-fps 60 --path game -s res://kiem_tra/bot_phong.gd -- [thư mục ảnh] [canh: chỉ chụp phòng] [huong: chỉ cảnh thắp hương]

class Tay:
	extends Node
	var huong := Vector2.ZERO
	var dung := false
	func cap_nhat(y: YDinh) -> void:
		y.xoa()
		y.huong = huong
		y.dung = dung
		dung = false


const GOC: Array[Array] = [
	["1_giuong", Vector3(2.8, 1.12, -3.7), Vector3(2.2, 0.95, 0)], ["2_tu_cua", Vector3(0.75, 1.6, -0.35), Vector3(2.0, 0.9, -4.5)],
	["3_ban", Vector3(1.7, 1.55, -1.7), Vector3(2.35, 0.8, -0.3)], ["4_tuong_trai", Vector3(2.0, 1.5, -2.2), Vector3(0, 1.2, -2.3)],
	["5_bep", Vector3(1.6, 1.6, -3.0), Vector3(1.2, 1.0, -5.6)], ["6_tran", Vector3(2.86, 0.68, -4.02), Vector3(2.7, 3.2, -3.4)],
	["7_giuong_khen", Vector3(1.0, 1.55, -2.4), Vector3(3.2, 0.9, -3.4)], ["8_tu_lanh", Vector3(1.5, 1.45, -3.2), Vector3(0.4, 1.05, -3.2)],
	["91_mat_ban", Vector3(2.1, 1.25, -1.0), Vector3(2.45, 0.76, -0.3)], ["92_ban_tho", Vector3(1.0, 1.7, -1.62), Vector3(0.1, 1.58, -1.62)],
	["93_can_giuong", Vector3(1.75, 1.2, -3.1), Vector3(2.9, 0.5, -3.6)], ["94_can_bep", Vector3(1.0, 1.3, -4.5), Vector3(1.0, 0.85, -5.4)],
	["95_tho_trai", Vector3(0.66, 1.62, -1.34), Vector3(0.14, 1.56, -1.40)], ["96_tho_phai", Vector3(0.62, 1.62, -1.86), Vector3(0.18, 1.50, -1.80)],
	["97_tho_anh", Vector3(0.56, 1.62, -1.62), Vector3(0.1, 1.58, -1.62)], ["98_tho_xa", Vector3(2.0, 1.6, -2.1), Vector3(0.1, 1.6, -1.62)],
]

var _loi := 0
var _tay := Tay.new()
var _tham_so := OS.get_cmdline_user_args()


func _init() -> void:
	_chay.call_deferred()


func _kt(dung: bool, ten: String) -> void:
	print(("DAT  " if dung else "HONG ") + ten)
	_loi += 0 if dung else 1


func _anh(ten: String) -> void:
	if _tham_so.is_empty():
		return
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(_tham_so[0].path_join(ten + ".png"))


func _cho(giay: float) -> void:
	for _i in int(giay * 60):
		await process_frame


func _phim(phim: Key) -> void:
	for nhan: bool in [true, false]:
		var p := InputEventKey.new()
		p.physical_keycode = phim
		p.keycode = phim
		p.pressed = nhan
		Input.parse_input_event(p)
		await process_frame
		await process_frame


## Bấm chuột đúng vào một nút trên màn hình laptop, qua toạ độ màn hình thật.
func _bam_chuot(c: PhongTro, nut: Control) -> void:
	var giua := nut.get_global_rect().get_center()
	var tl := giua / Vector2(1280, 800) - Vector2(0.5, 0.5)
	var diem := c._man.to_global(Vector3(tl.x * PhongTro.MAN_RONG.x, -tl.y * PhongTro.MAN_RONG.y, 0))
	var cho := c._mat.unproject_position(diem)
	_kt(root.get_visible_rect().has_point(cho), "nut nam trong khung nhin")
	for kieu in 3:
		var s: InputEventMouse = InputEventMouseMotion.new() if kieu == 0 else InputEventMouseButton.new()
		s.position = cho
		s.global_position = cho
		if kieu > 0:
			(s as InputEventMouseButton).button_index = MOUSE_BUTTON_LEFT
			(s as InputEventMouseButton).pressed = kieu == 1
		root.push_input(s, true)
		await process_frame


func _doi(dk: Callable, giay: float) -> bool:
	for _i in int(giay * 60):
		if dk.call():
			return true
		await process_frame
	return false


func _di(nguoi: NguoiChoi, duong: Array) -> void:
	for toi: Vector3 in duong:
		for _k in 60 * 5:
			var lech := toi - nguoi.global_position
			lech.y = 0
			if lech.length() < 0.12:
				break
			nguoi.rotation.y = atan2(-lech.x, -lech.z)
			_tay.huong = Vector2(0, 1)
			await physics_frame
		_tay.huong = Vector2.ZERO


## Nhìn vào vật rồi bấm dùng; trả về có nhắm trúng không.
func _dung(nguoi: NguoiChoi, vat: VatTuongTac) -> bool:
	for _i in 30:  # đứng hẳn lại đã
		await physics_frame
	var tu := nguoi.global_position + Vector3(0, nguoi.mat_dung, 0)
	var h := vat.global_position - tu
	nguoi.rotation.y = atan2(-h.x, -h.z)
	nguoi.dau.rotation.x = atan2(h.y, Vector2(h.x, h.z).length())
	for _i in 12:
		await physics_frame
	var trung := nguoi._dang_nham == vat
	_tay.dung = true
	await physics_frame
	await physics_frame
	return trung


func _chay() -> void:
	CaiDat.tep = "user://bot_phong.cfg"
	TienTrinh.tep = "user://bot_phong.json"  # không đụng bản lưu của người chơi
	TienTrinh.xoa_tep()
	Input.use_accumulated_input = false
	var c: PhongTro = (load("res://canh/phong_tro.tscn") as PackedScene).instantiate()
	root.add_child(c)
	current_scene = c
	if "canh" in _tham_so:
		await _chup(c)
		quit()
		return
	var nguoi := c.nguoi
	c.add_child(_tay)
	nguoi.dieu_khien = _tay
	_kt(paused, "mo man thi hien bang")
	if "huong" in _tham_so:  # chỉ cảnh thắp hương
		paused = false
		c.gd.dong_bang()
		c._bat_dau = true
		c.gd.man_den(0.0, 0.1)
		c._da_doc = true
		c._ve_nguoi()
		nguoi.dat_cho(Transform3D(Basis.IDENTITY, Vector3(1.4, 0.02, -1.8)))
		c._lay_may()
		await _thap_huong(c)
		print("XONG huong loi=%d" % _loi)
		quit(1 if _loi else 0)
		return
	c.gd._nut.pressed.emit()
	await _cho(3.4)
	await _anh("a_he_mat")
	_kt(await _doi(func() -> bool: return c.gd._nhac.text == tr("pt_day"), 12), "mo mat xong thi nhac ngoi day")
	await _anh("b_mo_mat")
	await _phim(KEY_E)
	await _cho(1.6)
	await _anh("c_ngoi_day")
	_kt(await _doi(func() -> bool: return not nguoi.khoa, 12), "dung day thi di duoc")
	await _anh("d_dung_day")
	await _di(nguoi, [Vector3(1.95, 0, -1.75)])
	_kt(await _dung(nguoi, c._vat_laptop), "nham trung laptop")
	_kt(await _doi(func() -> bool: return c.dang_ngoi, 4), "ngoi vao may")
	await _cho(0.3)
	await _anh("e_man_hinh")
	await _bam_chuot(c, c.may_tinh.thong_bao)
	var chat := c.may_tinh.chat
	_kt(await _doi(func() -> bool: return chat.visible, 1), "bam chuot vao thong bao thi mo chat")
	var lan := 0
	while lan < 2:
		if not await _doi(func() -> bool: return chat.dang_chon(), 60):
			_kt(false, "cho lua chon")
			break
		await _cho(0.3)
		var day: Control = chat._nut.get_child(-1)
		_kt(chat.get_global_rect().encloses(day.get_global_rect()), "nut chon nam gon trong man hinh laptop")
		lan += 1
		await _anh("f_chon_%d" % lan)
		if lan == 1:
			await _bam_chuot(c, chat._nut.get_child(1))
			await _cho(0.4)
			_kt(not chat.dang_chon(), "bam chuot chon cau tra loi")
			await _cho(0.6)
			await _anh("f_go_chu")
		else:
			await _phim(KEY_1)
			await _cho(0.4)
			_kt(not chat.dang_chon(), "bam phim so chon cau tra loi")
	_kt(chat.da_chon.get("chon_01a") == "chon_01b", "dung cau da bam")
	_kt(await _doi(func() -> bool: return chat._nhac.text == tr("mt_bam_me"), 30), "co tin cua me")
	await _cho(0.3)
	await _anh("g_tin_me")
	await _bam_chuot(c, chat._lien_he["dt_me"])
	_kt(await _doi(func() -> bool: return chat._nhac.text == tr("dt_nghe"), 4), "bam ten me thi mo khung chat cua me")
	await _phim(KEY_E)
	await _cho(1.5)
	await _anh("h_me_noi")
	_kt(await _doi(func() -> bool: return chat._nhac.text == tr("mt_roi"), 40), "nghe het tin cua me")
	await _phim(KEY_E)
	_kt(await _doi(func() -> bool: return not nguoi.khoa, 4), "dung day khoi ban")
	await _di(nguoi, [Vector3(1.2, 0, -1.4), Vector3(0.8, 0, -0.7)])
	await _dung(nguoi, c._cua)
	_kt(not c.co_may and not nguoi.khoa, "chua co may anh thi chua ra duoc")
	for x: Array in [["c0_08_ha", Vector3(1.0, 0, -1.7)], ["c0_18_ha", Vector3(1.3, 0, -3.2)], ["c0_19_ha", Vector3(1.9, 0, -3.1)], ["c0_20_ha", Vector3(1.6, 0, -3.6)],
			["c0_21_ha", Vector3(1.45, 0, -0.95)], ["c0_17_ha", Vector3(1.75, 0, -1.0)], ["lich", Vector3(1.4, 0, -1.0)]]:
		await _di(nguoi, [Vector3(1.4, 0, -1.8), x[1]])
		await _xem(c, String(x[0]))
	# Các tờ không đi thẳng tới được thì đặt người sát bên
	for x: Array in [["c0_16_ha", Vector3(3.15, 0.0, -0.95)], ["bao_cu", Vector3(2.35, 0.0, -4.7)]]:
		nguoi.dat_cho(Transform3D(Basis.IDENTITY, x[1]))
		await _xem(c, String(x[0]))
	nguoi.dat_cho(Transform3D(Basis.IDENTITY, Vector3(1.4, 0.02, -1.8)))
	for lan2 in 2:
		await _xem_lai_may(c, lan2)
	await _di(nguoi, [Vector3(1.4, 0, -1.8), Vector3(1.2, 0, -3.1)])
	_kt(await _dung(nguoi, c._vat_may) and c.co_may, "lay duoc may anh")
	await _di(nguoi, [Vector3(1.2, 0, -1.6), Vector3(0.8, 0, -0.7)])
	await _dung(nguoi, c._cua)
	_kt(not nguoi.khoa and not c.da_thap, "chua thap huong thi chua ra duoc")
	await _thap_huong(c)
	await _di(nguoi, [Vector3(1.2, 0, -1.6), Vector3(0.8, 0, -0.7)])
	_kt(await _dung(nguoi, c._cua), "nham trung cua")
	_kt(await _doi(func() -> bool: return current_scene is NhaOngLam, 6), "ra cua thi sang nha ong Lam")
	var nha := current_scene as NhaOngLam
	_kt(nha != null and not paused and await _doi(func() -> bool: return not nha.nguoi.khoa, 25), "vao thang nha, di duoc")
	print("XONG loi=%d" % _loi)
	quit(1 if _loi else 0)


## Bấm xem một vật: giấy thì phải phóng to rồi cất được, bàn thờ thì máy quay ghé vào rồi trả lại.
func _xem(c: PhongTro, ma: String) -> void:
	var nguoi := c.nguoi
	_kt(await _dung(nguoi, c.get_node("XemDuoc/" + ma)), "xem duoc " + ma)
	var co_giay := false
	for x: Array in PhongTro.XEM:
		co_giay = co_giay or (x[0] == ma and x.size() > 3)
	if co_giay:
		await _cho(0.6)
		var to: TextureRect = c.gd._to_anh
		_kt(c.gd._to.visible and nguoi.khoa and not paused, "phong to giay " + ma)
		_kt(c.gd._to.get_global_rect().encloses(to.get_global_rect()) and to.size.y > root.get_visible_rect().size.y * 0.45, "to giay nam gon va du lon " + ma)
		await _anh("k_giay_" + ma)
		var truoc := to.size.y
		var lan := InputEventMouseButton.new()
		lan.button_index = MOUSE_BUTTON_WHEEL_UP
		lan.pressed = true
		Input.parse_input_event(lan)
		await _cho(0.1)
		_kt(to.size.y > truoc * 1.1, "lan chuot phong to them " + ma)
		await _phim(KEY_E)
		await _cho(0.5)
		_kt(not c.gd._to.visible and not nguoi.khoa, "cat giay, di tiep duoc, khong tu mo lai " + ma)
	elif ma == PhongTro.BAN_THO:
		_kt(c._mat.current and nguoi.khoa, "ghe sat ban tho")
		await _cho(2.2)
		await _anh("l_ban_tho")
		_kt(await _doi(func() -> bool: return not nguoi.khoa and nguoi.mat.current, 8), "xong thi tra lai nguoi choi")


func _giu(phim: Key, nhan: bool) -> void:
	var p := InputEventKey.new()
	p.physical_keycode = phim
	p.keycode = phim
	p.pressed = nhan
	Input.parse_input_event(p)
	await process_frame


## Hai lần châm bằng phím thật: tắt, rồi bùng cháy; khung ảnh đổ rồi dựng lại.
func _thap_huong(c: PhongTro) -> void:
	var nguoi := c.nguoi
	var h := c.huong
	var luc := Engine.get_process_frames()
	var luc_hu := luc
	await _di(nguoi, [Vector3(1.4, 0, -1.8), Vector3(1.0, 0, -1.7)])
	_kt(await _dung(nguoi, c.get_node("XemDuoc/" + PhongTro.BAN_THO)), "toi ban tho thap huong")
	for lan in 2:
		_kt(await _doi(func() -> bool: return c.gd._nhac.text == tr("pt_cham"), 20), "lan %d: nhac giu phim cham huong" % (lan + 1))
		if lan == 0:  # buông giữa chừng
			await _giu(KEY_E, true)
			await _cho(0.6)
			await _giu(KEY_E, false)
			await _cho(0.3)
			_kt(c.gd._nhac.text == tr("pt_cham") and not h._khoi[0].emitting, "buong ra som thi chua chay")
		await _giu(KEY_E, true)
		await _cho(1.3)
		await _anh("t1_cham_%d" % lan)
		_kt(h._chay[0].visible and h._bat_lua.visible and c._tay_huong.visible, "lan %d: tay cam bat lua, dau huong ben lua" % (lan + 1))
		await _doi(func() -> bool: return h._khoi[0].emitting, 4)
		await _giu(KEY_E, false)
		_kt(h._dom.all(func(v: StandardMaterial3D) -> bool: return v.emission_energy_multiplier > 1.0), "lan %d: ba nen deu do" % (lan + 1))
		_kt(not h._chay[0].visible, "lan %d: vay roi thi tat ngon" % (lan + 1))
		if lan == 0:
			await _cho(1.7)
			await _anh("t1_vai")
			_kt(await _doi(func() -> bool: return h._nen[0].get_parent() == h, 9), "vai xong thi cam vao bat")
			await _anh("t1_cam")
			_kt(await _doi(func() -> bool: return not c._tay_huong.visible, 3), "rut tay ve")
		if lan == 0:
			await _cho(1.6)
			await _anh("t2_khoi_%d" % lan)
			_kt(await _doi(func() -> bool: return h._dom.all(func(v: StandardMaterial3D) -> bool: return v.emission_energy_multiplier < 0.01), 20), "lan 1: huong tat")
	_kt(await _doi(func() -> bool: return absf(angle_difference(c._mat.rotation.y, PI * 0.5)) > 0.9, 6), "lan 2: An ngo sang cho co tieng dong")
	_kt(await _doi(func() -> bool: return absf(angle_difference(c._mat.rotation.y, PI * 0.5)) < 0.05, 4) and h.anh_dang == 0, "quay lai anh bo van nhu cu")
	_kt(await _doi(func() -> bool: return h.anh_dang == 1, 3), "anh bo giat sang mat den")
	luc_hu = Engine.get_process_frames()
	var doi := 0
	var cu := 1
	var may_yen := c._mat.transform
	var yen := true
	var thay: Dictionary[int, bool] = {1: true}
	while c.gd._phu_de.text != tr("c0_28_ha") and Engine.get_process_frames() - luc_hu < 240:
		await process_frame
		yen = yen and (h.anh_dang == 0 or c._mat.transform.is_equal_approx(may_yen))
		if h.anh_dang != cu:
			doi += 1
			cu = h.anh_dang
			thay[cu] = true
			if doi in [1, 4, 10]:
				await _anh("t3_b_giat_%d" % doi)
	_kt(doi >= 10 and thay.size() == 4, "giat qua lai giua anh tho va mat den (%d lan doi)" % doi)
	_kt(yen, "anh giat ma man hinh dung yen")
	_kt(h._nen.all(func(n: Node3D) -> bool: return n.is_visible_in_tree()) and h._than.all(func(n: Node3D) -> bool: return n.visible) and h._dom.all(func(v: StandardMaterial3D) -> bool: return v.emission_energy_multiplier > 1.0), "lua tat ba nen huong van con nguyen")
	_kt(await _doi(func() -> bool: return c.gd._phu_de.text == tr("c0_28_ha"), 3) and h.anh_dang == 0, "anh nhu cu, An tu tran an")
	var luc_noi := Engine.get_process_frames()
	await _cho(0.5)
	await _anh("t3_c2_tran_an")
	_kt(await _doi(func() -> bool: return c._tay_huong._dui[0].visible, 3) and h.anh_dang == 0, "anh bo lai nhu cu, dua tay len dui mat")
	var giay_doc := (Engine.get_process_frames() - luc_noi) / 60.0
	_kt(giay_doc > 1.5 and giay_doc < 2.1, "doc kip cau tran an truoc khi dui mat (%.1f giay)" % giay_doc)
	_kt(await _doi(func() -> bool: return (c._mi.material as ShaderMaterial).get_shader_parameter(&"mo") < 0.02, 2), "dui thi mat nham lai")
	_kt(await _doi(func() -> bool: return c._mat.get_child_count() == 5, 6) and c._tay_huong._dui[0].visible, "tay chua bo xuong thi bi chop, mat va hai tay")
	print("  tu luc rung toi luc bi chop %.1f giay" % ((Engine.get_process_frames() - luc_hu) / 60.0))
	await process_frame
	await _anh("t3_d_lao_0")
	await _cho(0.07)
	_kt(h._dau.position.z > -0.28, "duoi 0,1 giay mat da sat man hinh (%.2f)" % h._dau.position.z)
	await _anh("t3_d_lao_1")
	await _cho(0.2)
	await _anh("t3_d_lao_2")
	await _doi(func() -> bool: return not is_instance_valid(h._dau) or h._dau.position.z > -0.17, 1)
	await _anh("t3_d_lao_3")
	_kt(await _doi(h.khung_dang_nga, 4), "khung anh do")
	_kt(c._mat.get_child_count() == 1 and h.anh_dang == 0, "het lao ra thi don sach")
	_kt(h._nen.filter(func(n: Node3D) -> bool: return n.visible).size() == 1, "sau cu chop huong moi chay rui, con mot nen")
	await _doi(func() -> bool: return c.gd._nhac.text == tr("pt_dung_anh"), 10)
	await _anh("t4_do")
	_kt(await _doi(func() -> bool: return c.gd._nhac.text == tr("pt_dung_anh"), 10), "nhac dung lai khung")
	await _phim(KEY_E)
	_kt(await _doi(func() -> bool: return not h.khung_dang_nga(), 4) and h.kinh.dang_soi and not h.kinh.co_lao(), "dung len thi kinh soi thay phong, chua co ai")
	await _cho(1.8)
	await _anh("t5_a_kinh")
	_kt(h.kinh.net_mat == &"lo", "An trong kinh mat lo")
	_kt(await _doi(h.kinh.co_lao, 5), "den nhay, trong kinh co ke dung sat vai")
	var luc_hien := Engine.get_process_frames()
	var da_quay: Array[float] = [0.0, c._mat.rotation.y, 0.0]  # tổng góc đã quay, góc khung trước, xa nhất
	var do_quay := func() -> void:
		da_quay[0] += angle_difference(da_quay[1], c._mat.rotation.y)
		da_quay[1] = c._mat.rotation.y
		da_quay[2] = maxf(da_quay[2], absf(da_quay[0]))
	process_frame.connect(do_quay)
	_kt(h.kinh._lao.global_position.is_equal_approx(PhongTro.CHO_GAN), "hien ra la sat vai luon, khong dung xa")
	await _cho(0.15)
	_kt(h.kinh.net_mat == &"so", "mat An hoang so")
	await _anh("t5_c_gan")
	_kt(h.kinh._lao.find_children("*", "GeometryInstance3D", true, false).all(func(m: GeometryInstance3D) -> bool: return m.layers & c._mat.cull_mask == 0), "mat thuong khong thay ke trong kinh")
	_kt(await _doi(func() -> bool: return not h.kinh.co_lao(), 5), "quay lai thi khong co ai")
	var mat_giay := (Engine.get_process_frames() - luc_hien) / 60.0
	_kt(mat_giay < 0.75, "chi nhay mot phat roi quay phat lai (%.2f giay)" % mat_giay)
	await _cho(0.5)
	await _anh("t5_d_sau_lung")
	await _cho(2.9)
	_kt(not h.kinh.co_lao(), "nhin lai kinh: khong hien lan hai")
	process_frame.disconnect(do_quay)
	_kt(da_quay[2] > 2.5 and absf(da_quay[0]) < 0.1, "quay ra sau roi quay ve duong cu, khong xoay tron vong (%.0f do, ve con %.0f)" % [rad_to_deg(da_quay[2]), rad_to_deg(da_quay[0])])
	await _anh("t5_e_lai")
	_kt(await _doi(func() -> bool: return not nguoi.khoa, 20) and not h.khung_dang_nga() and c.da_thap, "dung khung xong, di tiep duoc")
	_kt(h._dom.filter(func(v: StandardMaterial3D) -> bool: return v.emission_energy_multiplier > 1.0).size() == 1, "chi con mot nen do")
	_kt(h._bong_den == null or is_equal_approx(h._bong_den.emission_energy_multiplier, h._bong_goc), "den tho sang lai nhu cu")
	await _cho(0.5)
	await _anh("t6_mot_nen")
	print("  thap huong het %.0f giay" % ((Engine.get_process_frames() - luc) / 60.0))


func _xem_lai_may(c: PhongTro, lan: int) -> void:
	var nguoi := c.nguoi
	var chat := c.may_tinh.chat
	await _di(nguoi, [Vector3(1.4, 0, -1.8), Vector3(1.95, 0, -1.75)])
	_kt(await _dung(nguoi, c._vat_laptop), "laptop van bam duoc, lan %d" % (lan + 2))
	_kt(await _doi(func() -> bool: return c.dang_ngoi, 4), "ngoi lai vao may")
	await _cho(0.3)
	await _bam_chuot(c, chat._lien_he["sep_ten"])
	await _cho(0.2)
	_kt(chat._ten.text == tr("sep_ten") and chat._cot.get_child_count() > 15, "con du tin cu cua sep (%d)" % chat._cot.get_child_count())
	var hinh: TextureRect
	for o: TextureRect in chat._cot.find_children("*", "TextureRect", true, false):
		if o.texture and o.texture.resource_path == PhongTro.ANH_TRAI:
			hinh = o
	chat._cuon.ensure_control_visible(hinh)
	await _cho(0.3)
	await _bam_chuot(c, hinh)
	await _cho(0.3)
	_kt(c.may_tinh.xem_anh.visible, "bam anh cua sep thi phong to")
	await _anh("71_anh_sep")
	await _bam_chuot(c, c.may_tinh.xem_anh)
	await _cho(0.2)
	_kt(not c.may_tinh.xem_anh.visible, "bam lan nua thi dong anh")
	await _anh("m_xem_lai_sep")
	await _bam_chuot(c, chat._lien_he["mt_chu_tro"])
	await _cho(0.2)
	_kt(chat._cot.get_child_count() == 1, "tin cua co chu tro")
	await _bam_chuot(c, chat._lien_he["dt_me"])
	await _cho(0.2)
	c.gd._phu_de.text = ""
	await _bam_chuot(c, chat._cot.get_child(0).get_child(1))
	await _cho(0.3)
	_kt(c.gd._phu_de.text == tr("c0_01_me"), "bam tin thoai thi nghe lai")
	await _anh("m_xem_lai_me")
	await _phim(KEY_E)
	_kt(await _doi(func() -> bool: return not nguoi.khoa, 4) and not chat._nghe.is_valid(), "dung day lai duoc")


func _chup(c: PhongTro) -> void:
	paused = false
	c.gd.visible = false
	c._mat.make_current()
	c._mat.fov = 70.0
	var khung := root.get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(khung, true)
	for g: Array in GOC:
		if "tho" in _tham_so and not "tho" in g[0] and g[0] != "4_tuong_trai":
			continue
		c._mat.look_at_from_position(g[1], g[2])
		await _cho(0.6)
		await _anh(g[0])
		print("ANH %s | GPU %.1f ms" % [g[0], RenderingServer.viewport_get_measured_render_time_gpu(khung)])
