extends SceneTree
## Chơi phần trong nhà của bản demo: chồng ảnh, chụp dấu tay và các đoạn sau.
## godot --headless --fixed-fps 60 --path game -s res://kiem_tra/bot_demo.gd -- [thư mục ảnh]

class Tay:
	extends Node
	var y := YDinh.new()
	func cap_nhat(ra: YDinh) -> void:
		ra.xoa()
		ra.huong = y.huong
		ra.giu_may = y.giu_may
		ra.chup = y.chup
		ra.lay_net = y.lay_net
		ra.dung = y.dung
		ra.giu_dung = y.giu_dung
		ra.ron_ren = y.ron_ren
		y.chup = false
		y.dung = false
		y.lay_net = 0

var _loi := 0
var _tay := Tay.new()
var _c: NhaOngLam
var _nguoi: NguoiChoi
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
	CaiDat.tep = "user://bot_demo.cfg"
	_c = (load("res://canh/nha_ong_lam.tscn") as PackedScene).instantiate()
	_c.co_mo_dau = false
	root.add_child(_c)
	current_scene = _c
	_nguoi = _c.nguoi
	_c.add_child(_tay)
	_nguoi.dieu_khien = _tay
	_c.gd._nut.pressed.emit()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_kt(await _doi(func() -> bool: return not _nguoi.khoa, 6), "vao nha di duoc")
	await _chong_anh()
	print("XONG loi=%d" % _loi)
	quit(1 if _loi else 0)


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
	await _di(ch.global_position + ch.global_basis * Vector3(-0.5, 0, 0.35))
	_nhin(Vector3(1.2, 1.1, -3.3))
	_tay.y.giu_may = true
	await _cho(0.6)
	_kt(ch.dang_lam and not _c.get_node(^"TraiChay").visible, "gan cau thang gio may thi vao tro, van thay nha bay gio")
	await _anh("1_lech")
	_tay.y.chup = true
	await _cho(0.2)
	_kt(not SoTay.co(&"bc01") and ch._so_sai == 1 and SoTay.pin > 0.99, "chup khi chua khop: khong an, khong mat pin")
	await _doi(func() -> bool: return ch._goi_y != "ca_luat", 16)
	_kt(ch._goi_y in ["ca_trai", "ca_phai", "ca_tien", "ca_lui"], "lau qua thi co goi y: " + ch._goi_y)
	# Làm theo đúng gợi ý, không đọc đáp án
	var buoc := 0
	while not ch.xong and buoc < 400:
		buoc += 1
		ch._doi_y = 0.0
		await physics_frame
		await physics_frame
		match ch._goi_y if ch._giu <= 0.0 else "ca_giu":
			"ca_trai": _tay.y.huong = Vector2(-0.6, 0)
			"ca_phai": _tay.y.huong = Vector2(0.6, 0)
			"ca_tien": _tay.y.huong = Vector2(0, 0.6)
			"ca_lui": _tay.y.huong = Vector2(0, -0.6)
			"ca_xoay_trai": _nguoi.rotation.y += deg_to_rad(1.5)
			"ca_xoay_phai": _nguoi.rotation.y -= deg_to_rad(1.5)
			"ca_nguoc": _nguoi.dau.rotation.x += deg_to_rad(1.5)
			"ca_cui": _nguoi.dau.rotation.x -= deg_to_rad(1.5)
			"ca_phong": _tay.y.lay_net = 1
			"ca_thu": _tay.y.lay_net = -1
		if buoc == 25:
			await _anh("2_gan_khop")
		await _cho(0.08)
		_tay.y.huong = Vector2.ZERO
		await _cho(0.08)
		if ch._giu > 0.1 and ch._giu < 0.4:
			await _anh("3_khop")
	_kt(ch.xong, "lam theo goi y thi khop (%d buoc)" % buoc)
	await _cho(0.3)
	_kt(_c.get_node(^"DauTay").visible and _c.get_node(^"TraiChay").visible, "khop thi hien dau tay trong trai chay")
	await _anh("4_dau_tay")
	_kt(may.co_bang_chung and not may.khoa_chup, "dau tay nam trong khung, bam la chup duoc")
	_tay.y.chup = true
	await _cho(1.0)
	_kt(SoTay.co(&"bc01"), "chup duoc bang chung 1")
	await _anh("5_da_chup")
	_tay.y.giu_may = false
	await _cho(0.4)
	_kt(is_equal_approx(may.goc_ngam, 44.0) and _c.get_node(^"NhaBayGio").visible, "ha may thi tro lai binh thuong")
