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


func _chay() -> void:
	var so := OS.get_process_id()
	CaiDat.tep = "user://bot_td_%d.cfg" % so
	TienTrinh.tep = "user://bot_td_%d.json" % so
	_kt(ProjectSettings.get_setting("application/run/main_scene") == "res://canh/man_tieu_de.tscn", "mo game la vao Title Screen")
	for ma: String in ["application/config/icon", "application/config/windows_native_icon", "application/boot_splash/image"]:
		_kt(FileAccess.file_exists(ProjectSettings.get_setting(ma) as String), "co tep " + ma)
	var m: ManTieuDe = await _mo()
	_kt(_chu(m._cot) == (["Bắt đầu", "Tùy chọn", "Thoát"] as Array[String]), "chua co ban luu: %s" % [_chu(m._cot)])
	(m._cot.get_child(1) as Button).pressed.emit()
	_kt(m._bang_chon.visible and not m._cot.visible, "mo tuy chon")
	(m._bang_chon.get_child(0) as Button).pressed.emit()
	_kt(CaiDat.ngon_ngu == "en" and not "Thoát" in _chu(m._cot), "doi sang tieng Anh: %s" % [_chu(m._cot)])
	(m._bang_chon.get_child(4) as Button).pressed.emit()
	_kt(CaiDat.giam_nhap_nhay, "bat giam nhap nhay")
	m._mo_tuy_chon(false)
	CaiDat.ngon_ngu = "vi"
	CaiDat.giam_nhap_nhay = false
	CaiDat.doc()
	_kt(CaiDat.ngon_ngu == "en" and CaiDat.giam_nhap_nhay, "tuy chon con nguyen sau khi doc lai")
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
	var ra := OS.get_cmdline_user_args()
	if ra:  # chạy có hình thì chụp lại
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(ra[0].path_join("hu_cau.png"))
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
	_kt(_chu(m._cot).size() == 4 and _chu(m._cot)[0] == "Chơi tiếp", "co ban luu: %s" % [_chu(m._cot)])
	(m._cot.get_child(0) as Button).pressed.emit()
	_kt(await _cho_canh("res://canh/nha_ong_lam.tscn"), "choi tiep thi vao nha ong Lam")
	TienTrinh.xoa_tep()
	DirAccess.remove_absolute(CaiDat.tep)
	print("XONG loi=%d" % _loi)
	quit(1 if _loi else 0)
