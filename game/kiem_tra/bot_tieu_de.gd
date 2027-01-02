extends SceneTree
## Kiểm Title Screen: cảnh chính, menu khi chưa có và đã có bản lưu, đổi ngôn ngữ, lưu tùy chọn, vào đúng cảnh.
## godot --headless --fixed-fps 60 --path game -s res://kiem_tra/bot_tieu_de.gd [-- <thư mục ảnh>, bỏ --headless]

var _loi := 0


func _init() -> void:
	_chay.call_deferred()


func _kt(dung: bool, ten: String) -> void:
	print("%s %s" % ["DAT" if dung else "HONG", ten])
	_loi += 0 if dung else 1


func _mo() -> ManTieuDe:
	change_scene_to_file("res://canh/man_tieu_de.tscn")
	await scene_changed
	await create_timer(1.0).timeout
	return current_scene as ManTieuDe


func _chu(cot: Node) -> Array[String]:
	var ra: Array[String] = []
	for n in cot.get_children():
		if n is Button:
			ra.append((n as Button).text)
	return ra


func _cho_canh(duong: String) -> bool:
	for _i in 900:
		if current_scene and current_scene.scene_file_path == duong:
			return true
		await process_frame
	return false


## Chạy có hình thì chụp lại.
func _chup(ten: String) -> void:
	var ra := OS.get_cmdline_user_args()
	if ra:
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(ra[0].path_join(ten + ".png"))


## Mỗi tờ giấy xem được phải có bản dịch, vừa màn hình và không lẫn vào phụ đề; chơi tiếng Việt thì không hiện.
func _giay_to() -> void:
	var gd := GiaoDien.new()
	root.add_child(gd)
	await process_frame
	var thu_muc := "res://models/tu_dung/anh/giay/"
	for tep: String in ResourceLoader.list_directory(thu_muc):
		for ma: String in ["vi", "en"]:
			CaiDat.ngon_ngu = ma
			CaiDat.dat_ngon_ngu()
			gd.xem_to(load(thu_muc + tep) as Texture2D)
			for _i in 30:
				await process_frame
			var o := gd._to_dich.get_global_rect()
			if ma == "vi":
				_kt(not o.has_area() or not gd._to_dich.visible, tep + ": tieng Viet khong hien ban dich")
			else:
				_kt(gd._to_dich.visible and o.position.y > 0.0 and o.end.y < root.get_visible_rect().size.y * 0.8 and o.position.x > gd._to_anh.get_global_rect().end.x, "%s: co ban dich, vua man hinh (%.0f toi %.0f)" % [tep, o.position.y, o.end.y])
				await _chup("giay_" + tep.get_basename())
	gd.queue_free()
	CaiDat.ngon_ngu = "vi"
	CaiDat.dat_ngon_ngu()
	await process_frame


func _chay() -> void:
	var so := OS.get_process_id()
	CaiDat.tep = "user://bot_td_%d.cfg" % so
	TienTrinh.tep = "user://bot_td_%d.json" % so
	_kt(ProjectSettings.get_setting("application/run/main_scene") == "res://canh/man_tieu_de.tscn", "mo game la vao Title Screen")
	for ma: String in ["application/config/icon", "application/config/windows_native_icon", "application/boot_splash/image"]:
		_kt(FileAccess.file_exists(ProjectSettings.get_setting(ma) as String), "co tep " + ma)
	for x: Array in [["vi", "vi"], ["vi_VN", "vi"], ["vi-VN", "vi"], ["en_US", "en"], ["ja_JP", "en"], ["fr", "en"]]:
		_kt(CaiDat.theo_may(x[0]) == x[1], "may %s thi chu %s" % x)
	CaiDat.ghi()
	_kt(not FileAccess.get_file_as_string(CaiDat.tep).contains("ngon_ngu"), "chua tu chon thi khong nho ngon ngu")
	CaiDat.ngon_ngu = "vi"
	await _giay_to()
	var m: ManTieuDe = await _mo()
	_kt(not m._canh.has_node(^"BongAn"), "chua choi xong demo thi chi co bon cai bong")
	_kt(_chu(m._cot) == (["Bắt đầu", "Tùy chọn", "English", "Thoát"] as Array[String]), "chua co ban luu: %s" % [_chu(m._cot)])
	(m._cot.get_child(2) as Button).pressed.emit()
	_kt(_chu(m._cot) == (["Start", "Options", "Tiếng Việt", "Quit"] as Array[String]) and (m.get_node(^"Logo") as TextureRect).texture.resource_path.ends_with("logo_en.png"), "nut doi ngon ngu: %s" % [_chu(m._cot)])
	if OS.get_cmdline_user_args():
		await create_timer(6.0).timeout
		await _chup("tieu_de_en")
	(m._cot.get_child(2) as Button).pressed.emit()
	(m._cot.get_child(1) as Button).pressed.emit()
	_kt(m._bang_chon.visible and not m._cot.visible, "mo tuy chon")
	(m._bang_chon.get_child(0) as Button).pressed.emit()
	_kt(CaiDat.ngon_ngu == "en" and not "Thoát" in _chu(m._cot), "doi sang tieng Anh: %s" % [_chu(m._cot)])
	(m._bang_chon.get_child(5) as Button).pressed.emit()
	_kt(CaiDat.giam_nhap_nhay, "bat giam nhap nhay")
	var am := m._bang_chon.get_child(1).get_child(1) as HSlider
	am.value = 0.5
	_kt(is_equal_approx(CaiDat.am_luong, 0.5) and absf(AudioServer.get_bus_volume_db(0) + 12.04) < 0.1 and (m._bang_chon.get_child(1).get_child(2) as Label).text == "50%", "keo am luong xuong mot nua")
	am.value = 0.0
	_kt(AudioServer.is_bus_mute(0), "keo ve 0 thi tat tieng")
	am.value = 0.6
	_kt(not AudioServer.is_bus_mute(0), "keo len lai co tieng")
	var nen := AudioServer.get_bus_index(AmThanh.KENH_NEN)
	(m._bang_chon.get_child(2).get_child(1) as HSlider).value = 0.3
	_kt(nen > 0 and AudioServer.get_bus_volume_db(nen) < -20.0 and is_equal_approx(CaiDat.am_luong, 0.6), "keo tieng nen khong dung toi am luong tong")
	if OS.get_cmdline_user_args():
		await create_timer(0.5).timeout
		await _chup("tuy_chon")
	m._mo_tuy_chon(false)
	CaiDat.dat_am_luong(1.0)
	CaiDat.dat_am_nen(1.0)
	CaiDat.ngon_ngu = "vi"
	CaiDat.giam_nhap_nhay = false
	CaiDat.da_xong_demo = false
	CaiDat.doc()
	_kt(CaiDat.ngon_ngu == "en" and CaiDat.giam_nhap_nhay and is_equal_approx(CaiDat.am_luong, 0.6) and is_equal_approx(CaiDat.am_nen, 0.3) and AudioServer.get_bus_volume_db(0) < -8.0, "tuy chon con nguyen sau khi doc lai")
	CaiDat.da_xong_demo = true  # lượt mở màn hình đầu sau có bóng thứ năm
	CaiDat.ngon_ngu = "vi"
	CaiDat.ghi()
	(m._cot.get_child(0) as Button).pressed.emit()
	(m._cot.get_child(0) as Button).pressed.emit()  # bấm đúp không chạy hai lần
	var thay := false
	for _i in 400:
		await process_frame
		thay = thay or (is_instance_valid(m) and m.has_node(^"HuCau"))
		if thay:
			break
	_kt(thay and m._man.color.a > 0.99, "man den ghi loi hu cau")
	await create_timer(2.0).timeout
	await _chup("hu_cau")
	_kt(current_scene == m, "con giu man den cho nguoi choi doc")
	var phim := InputEventKey.new()
	phim.keycode = KEY_SPACE
	phim.pressed = true
	Input.parse_input_event(phim)
	_kt(await _cho_canh("res://canh/phong_tro.tscn"), "bat dau thi vao phong tro")
	await create_timer(0.5).timeout
	_kt((current_scene as PhongTro)._bat_dau, "vao thang, khong hien bang lan nua")
	TienTrinh.lam_moi(Transform3D(Basis.IDENTITY, NhaOngLam.CHO_BAT_DAU))
	TienTrinh.dat(&"trong_nha")
	TienTrinh.luu(Transform3D(Basis.IDENTITY, NhaOngLam.CHO_BAT_DAU))
	m = await _mo()
	_kt(m._canh.has_node(^"BongAn"), "xong demo roi thi co cai bong thu nam")
	_kt(_chu(m._cot).size() == 5 and _chu(m._cot)[0] == "Chơi tiếp", "co ban luu: %s" % [_chu(m._cot)])
	(m._cot.get_child(0) as Button).pressed.emit()
	_kt(await _cho_canh("res://canh/nha_ong_lam.tscn"), "choi tiep thi vao nha ong Lam")
	TienTrinh.xoa_tep()
	DirAccess.remove_absolute(CaiDat.tep)
	print("XONG loi=%d" % _loi)
	quit(1 if _loi else 0)
