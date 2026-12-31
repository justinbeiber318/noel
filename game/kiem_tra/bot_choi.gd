extends SceneTree
## Bot chơi thử chương 1 bằng ý định, đi lại và va chạm như người thật. Không dùng trong game.
## godot --headless --fixed-fps 60 --path game -s res://kiem_tra/bot_choi.gd -- <kịch bản> [thư mục ảnh]
## Thêm theo_doi để in các lần lão đổi trạng thái, hat=<số> để đổi chuỗi ngẫu nhiên.
## Kịch bản: ve_cua (có sẵn đèn và chìa, từ lán về cửa), thang (chơi tới hết), bi_bat (cho bắt 3 lần rồi chơi tiếp), thu_tu (làm lộn thứ tự), tuan_tra (lão đi 10 phút),
## trong_nha (vào thẳng đoạn cuối), phim (gửi phím thật qua bàn phím),
## thoat (bị đuổi ở nhiều khoảng cách thì chạy có thoát được không),
## thay_duoi (lão thấy người ở xa thì chạy ngay),
## vong_sau (nghe tiếng thì lão im chuông vòng ra sau lưng rồi vồ; bị nhìn thấy thì lao thẳng),
## tieng_chan (lão nghe thấy đi thường và chạy, không nghe thấy rón rén và cúi),
## goc_bat (mặt nạ ở giữa màn hình dù bị vồ ở góc nào),
## luu (tắt mở lại game, file lưu hỏng, chơi xong),
## canh_duoi (chụp lão đi tới rồi đuổi),
## may_anh (giơ máy, lấy nét, chụp, báo lỗi, pin, sổ tay, lưu),
## canh_bat (chụp cảnh bị bắt ở sân, trong tủ, sát tường).

class BotDieuKhien:
	extends Node
	var bot: SceneTree
	func cap_nhat(y: YDinh) -> void:
		bot.call(&"dien", y)

var _c: Node
var _nguoi: NguoiChoi
var _lao: LaoKhang
var _nao: NaoAI
var _y := YDinh.new()
var _ngam := Vector3.INF
var _anh := ""
var _loi: int = 0
var _xong := false
var _ron_ren := false
## Giây chờ thêm trong tủ, để mỗi lượt gặp lão ở chỗ khác.
var _nan_na: float = 0.0


func _init() -> void:
	_chay.call_deferred()


func dien(y: YDinh) -> void:
	y.huong = _y.huong
	y.chay = _y.chay
	y.cui = _y.cui
	y.ron_ren = _y.ron_ren
	y.dung = _y.dung
	y.giu_dung = _y.giu_dung
	y.bat_den = _y.bat_den
	y.giu_may = _y.giu_may
	y.chup = _y.chup
	y.lay_net = _y.lay_net
	y.mo_so = _y.mo_so
	_y.dung = false
	_y.bat_den = false
	_y.chup = false
	_y.lay_net = 0
	_y.mo_so = false
	y.nhin = Vector2.ZERO
	if _ngam != Vector3.INF:
		var toi := _ngam - _nguoi.mat.global_position
		var lech := angle_difference(_nguoi.rotation.y, atan2(-toi.x, -toi.z))
		var len := atan2(toi.y, Vector2(toi.x, toi.z).length()) - _nguoi.dau.rotation.x
		y.nhin = Vector2(-clampf(lech, -0.12, 0.12), clampf(len, -0.1, 0.1))


func _kt(dung: bool, ten: String) -> void:
	print(("DAT  " if dung else "HONG ") + ten)
	if not dung:
		_loi += 1


func _cho(giay: float) -> void:
	for _i in int(giay * 60.0):
		await physics_frame


func _chup(ten: String) -> void:
	if _anh.is_empty():
		return
	await RenderingServer.frame_post_draw
	print("     GPU %s: %.1f ms" % [ten, RenderingServer.viewport_get_measured_render_time_gpu(root.get_viewport_rid())])
	root.get_texture().get_image().save_png(_anh.path_join(ten + ".png"))


## Đi theo đường; dung_khi trả về true thì bỏ dở.
func _di(toi: Vector3, chay := false, sai := 0.35, dung_khi := Callable()) -> bool:
	var duong := NavigationServer3D.map_get_path(_nguoi.get_world_3d().navigation_map, _nguoi.global_position, toi, true)
	duong.append(toi)
	var gio: float = 0.0
	for i in duong.size():
		var diem := duong[i]
		while Vector2(diem.x - _nguoi.global_position.x, diem.z - _nguoi.global_position.z).length() > (sai if i == duong.size() - 1 else 0.15):
			if _nguoi.khoa or dung_khi.is_valid() and dung_khi.call():
				_y.huong = Vector2.ZERO
				_y.cui = false
				return false
			_ngam = Vector3(diem.x, _nguoi.mat.global_position.y, diem.z)
			var lech := absf(angle_difference(_nguoi.rotation.y, atan2(_nguoi.global_position.x - diem.x, _nguoi.global_position.z - diem.z)))
			_y.huong = Vector2(0, 1) if lech < 0.6 else Vector2.ZERO
			var bi_duoi := _ron_ren and _nao.trang_thai in [NaoAI.TrangThai.DUOI, NaoAI.TrangThai.KIEM_TRA, NaoAI.TrangThai.VONG]
			_y.chay = chay or bi_duoi
			# Lão ở gần thì cúi: không tiếng và khó bị nhìn thấy
			_y.cui = _ron_ren and not _y.chay and _lao.global_position.distance_to(_nguoi.global_position) < 11.0
			await physics_frame
			gio += 1.0 / 60.0
			if gio > 60.0:
				_y.huong = Vector2.ZERO
				_kt(false, "kẹt khi đi tới %s, đang ở %s" % [toi, _nguoi.global_position])
				return false
	_y.huong = Vector2.ZERO
	_y.chay = false
	_y.cui = false
	return true


func _dung(ma: StringName, giu: float = 0.0) -> void:
	var vat: VatTuongTac = _c._vat[ma]
	_ngam = (vat.get_node("Vung") as Node3D).global_position
	await _cho(0.7)
	_kt(_nguoi._dang_nham == vat, "ngắm trúng '%s'" % ma)
	_y.dung = true
	_y.giu_dung = giu > 0.0
	await _cho(maxf(0.1, giu))
	_y.giu_dung = false


func _gap_giay() -> void:
	for _i in 30:
		await process_frame
	_kt(_c.gd.dang_doc and paused, "đang đọc thì game dừng")
	await _chup("doc_%d" % randi_range(100, 999))
	_c.gd._dong_giay()
	await physics_frame


func _chay() -> void:
	var ts := OS.get_cmdline_user_args()
	var kich_ban := ts[0] if ts.size() > 0 else "thang"
	_anh = ts[1] if ts.size() > 1 else ""
	var hat: int = 24
	for t: String in ts:
		if t.begins_with("hat="):
			hat = int(t.trim_prefix("hat="))
	seed(hat)
	# File lưu riêng cho từng kịch bản, không đụng bản lưu và tùy chọn của người chơi
	TienTrinh.tep = "user://bot_%s_%d.json" % [kich_ban, hat]
	CaiDat.tep = "user://bot_%s_%d.cfg" % [kich_ban, hat]
	TienTrinh.xoa_tep()
	RenderingServer.viewport_set_measure_render_time(root.get_viewport_rid(), true)
	_mo_canh()
	if "theo_doi" in ts:
		_nao.doi_trang_thai.connect(func(m: int) -> void: print("       %6.1fs lão %s ở %s, người %s ẩn=%s" % [Engine.get_physics_frames() / 60.0, NaoAI.TrangThai.keys()[m], _lao.global_position.snappedf(0.1), _nguoi.global_position.snappedf(0.1), _nguoi.dang_tron()]))
	for _i in 10:
		await process_frame
	await _chup("bang")
	_kt(paused and _c.gd._bang.visible, "mở game có bảng cảnh báo, game dừng")
	_c.gd.dong_bang()
	# Người ngồi máy lỡ bấm phím thì không ảnh hưởng, và không bị giữ mất chuột
	_c.gd.set_process_unhandled_input(false)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	await _cho(2.0)
	await _chup("bat_dau")
	match kich_ban:
		"thang": await _thang()
		"bi_bat": await _bi_bat()
		"thu_tu": await _thu_tu()
		"tuan_tra": await _tuan_tra()
		"canh_bat": await _canh_bat()
		"may_anh": await _may_anh()
		"goc_bat": await _goc_bat()
		"phim": await _phim()
		"ve_cua": await _chi_ve_cua()
		"luu": await _luu()
		"canh_duoi": await _canh_duoi()
		"thoat": await _thoat()
		"thay_duoi": await _thay_duoi()
		"tieng_chan": await _tieng_chan()
		"vong_sau": await _vong_sau()
		"trong_nha": await _chi_trong_nha()
	TienTrinh.xoa_tep()
	if FileAccess.file_exists(CaiDat.tep):
		DirAccess.remove_absolute(CaiDat.tep)
	print("KET QUA %s: %s" % [kich_ban, "ĐẠT" if _loi == 0 else "%d HỎNG" % _loi])
	quit(1 if _loi else 0)


func _mo_canh() -> void:
	_c = (load("res://canh/chuong_1.tscn") as PackedScene).instantiate()
	root.add_child(_c)
	current_scene = _c
	_nguoi = _c.nguoi
	_lao = _c.lao
	_nao = _c.nao
	_c.da_xong.connect(func() -> void: _xong = true)
	var bdk := BotDieuKhien.new()
	bdk.bot = self
	_c.add_child(bdk)
	_nguoi.dieu_khien = bdk


func _lay_den_dau() -> void:
	await _di(Vector3(-1.2, 0.4, 4.0))
	await _dung(&"so")
	await _gap_giay()
	await _dung(&"den")
	_kt(not _nguoi.co_den, "có đèn chưa có dầu thì chưa sáng")
	await _di(Vector3(1.9, 0, 8.2))
	await _dung(&"dau")
	_kt(_nguoi.den_sang, "đủ đèn và dầu thì sáng")
	await _chup("co_den")


func _lay_chia() -> void:
	await _di(Vector3(-4.6, 0, -8.6))
	_ngam = _c._vat[&"chia"].global_position
	await _cho(0.6)
	await _chup("trong_lan")
	await _dung(&"chia")
	_kt(TienTrinh.roi(&"chia") and _lao.hoat_dong, "lấy chìa thì lão xuất hiện")


## Về cửa: hễ lão thấy hoặc ở gần thì chui tủ gần nhất, nếu không thì đi tiếp.
func _ve_cua() -> void:
	if _nguoi.den_sang:
		_y.bat_den = true
	_ron_ren = true
	await _tron()
	for _lan in 8:
		var den := await _di(Vector3(0, 0.4, 3.3), false, 0.35, _lao_gan)
		if den:
			break
		print("     quay lại trốn: người ở %s, lão ở %s" % [_nguoi.global_position.snappedf(0.1), _lao.global_position.snappedf(0.1)])
		await _tron()
	_ron_ren = false
	await _dung(&"xich", 2.4)
	_kt(TienTrinh.roi(&"cua"), "giữ E thì mở được xích")


## Người chơi thật sẽ trốn khi lão ở sát, hoặc ở gần mà không có gì che.
func _lao_gan() -> bool:
	var xa := _lao.global_position.distance_to(_nguoi.global_position)
	if xa > 8.0:
		return false
	var cua := Vector3(0, 0.4, 3.3)
	if xa > 5.0 and _nguoi.global_position.distance_to(cua) + 2.0 < _lao.global_position.distance_to(cua):
		return false  # sắp tới cửa mà lão còn xa thì đi luôn
	var tia := PhysicsRayQueryParameters3D.create(_lao.diem_mat(), _nguoi.mat.global_position, 1)
	return xa < 3.5 or _nguoi.get_world_3d().direct_space_state.intersect_ray(tia).is_empty()


func _tron() -> void:
	var tu: ChoTron = null
	for t: ChoTron in [_c.get_node("TuLan"), _c.get_node("TuSauNha"), _c.get_node("TuSan")]:
		var d_nguoi := t.global_position.distance_to(_nguoi.global_position)
		if t.global_position.distance_to(_lao.global_position) < d_nguoi + 2.0:
			continue  # lão tới tủ này trước
		if tu == null or d_nguoi < tu.global_position.distance_to(_nguoi.global_position):
			tu = t
	if tu == null:
		tu = _c.get_node("TuLan")
	# Chỉ chạy khi đã bị đuổi, còn lại rón rén
	await _di(tu.vi_tri_ra(), _nao.trang_thai == NaoAI.TrangThai.DUOI)
	if _nguoi.khoa:
		print("     bị bắt trên đường tới tủ")
		await _cho(7.0)
		return
	_ngam = (tu.get_node("Vung") as Node3D).global_position
	await _cho(0.5)
	if _nguoi.khoa:
		print("     bị bắt ngay trước tủ")
		await _cho(7.0)
		return
	_y.dung = true
	await _cho(0.2)
	_kt(_nguoi.dang_tron(), "chui được vào tủ %s" % tu.name)
	_ngam = Vector3.INF
	await _cho(1.0)
	await _chup("trong_tu")
	var gan := 99.0
	for _i in 60 * 40:
		await physics_frame
		var d := _lao.global_position.distance_to(_nguoi.global_position)
		if d < gan:
			gan = d
			if d < 3.0 and int(d * 10.0) % 5 == 0:
				await _chup("lao_qua_tu")
		if _nguoi.khoa:
			print("     bị lôi ra khỏi tủ")
			await _cho(7.0)
			return
		if gan < 8.0 and d > 9.0:
			await _cho(randf_range(0.0, _nan_na))
			break
	print("     lão lại gần nhất %.1f m khi đang trốn" % gan)
	_y.dung = true
	await _cho(0.3)
	_kt(not _nguoi.dang_tron(), "ra được khỏi tủ")


func _trong_nha() -> void:
	await _cho(0.4)
	await _chup("cua_mo")
	await _di_thang(Vector3(0, 0.4, 1.2))
	await _cho(0.8)
	_kt(TienTrinh.roi(&"trong_nha") and not _lao.hoat_dong, "vào nhà thì lão thôi đuổi")
	await _cho(1.2)
	_ngam = Vector3(1.2, 1.2, -0.6)
	await _cho(0.8)
	await _chup("trong_nha")
	await _di_thang(Vector3(2.3, 0.4, 1.0))
	await _dung(&"lo")
	await _di_thang(Vector3(0, 0.4, 1.75))
	await _di_thang(Vector3(-2.2, 0.4, 1.75))
	await _dung(&"danh_sach")
	await _gap_giay()
	await _cho(5.5)
	await _chup("truoc_hu")
	_ngam = _c.CUA_SO + Vector3.UP * 1.8
	await _cho(0.5)
	await _chup("hu_1")
	await _cho(0.5)
	await _chup("hu_2")
	_kt(_lao.visible, "lão hiện ở cửa sổ")
	await _cho(3.5)
	_kt(not _lao.visible, "hù xong lão biến mất")
	for _i in 60 * 15:
		if _xong:
			break
		await process_frame
	_kt(_xong, "tới màn kết")
	_kt(not FileAccess.file_exists(TienTrinh.tep), "xong chương thì bản lưu được xoá")
	await _chup("ket")


## Đứng trước một bằng chứng, giơ máy, đặt nét rồi bấm. Trả về kết quả của lần chụp.
func _chup_thu(cho: Vector3, nhin: Vector3, net: float) -> int:
	_nguoi.global_position = cho
	_ngam = nhin
	_y.giu_may = true
	await _cho(1.2)
	_y.lay_net = roundi((1.0 / _nguoi.may.net - 1.0 / net) / _nguoi.may.nac_net)
	await _cho(0.1)
	var ra: Array = []
	var nghe := func(kq: BangChung.KetQua, _ma: StringName, _tam: Image) -> void: ra.append(kq)
	_nguoi.may.da_chup.connect(nghe)
	_y.chup = true
	await _cho(0.25)
	_nguoi.may.da_chup.disconnect(nghe)
	await _cho(0.9)
	return ra[0] if ra.size() == 1 else -1


func _may_anh() -> void:
	var kq := BangChung.KetQua
	# Chữ trong game phải trùng file gốc của người làm game
	var goc := ProjectSettings.globalize_path("res://").path_join("../09_CHU_VIET_ANH.csv")
	_kt(FileAccess.get_file_as_string(goc) == FileAccess.get_file_as_string("res://he_thong/chu.csv"), "chữ trong game trùng 09_CHU_VIET_ANH.csv")
	for k: String in ["bao_mo", "bao_can_pin", "hd_ngam", "so_tieu_de", "bc01_dau", "bc01_sau"]:
		_kt(TranslationServer.translate(k) != k, "có chữ cho %s: %s" % [k, TranslationServer.translate(k)])
	var thieu := ""
	for c in FileAccess.get_file_as_string("res://he_thong/chu.csv"):
		if c.unicode_at(0) > 32 and not TrangSo.PHONG.has_char(c.unicode_at(0)) and not c in thieu:
			thieu += c
	_kt(thieu == "", "font viết tay đủ dấu (thiếu: '%s')" % thieu)
	var may := _nguoi.may
	var bua := _c.get_node("BangChung/Bua") as Node3D
	var tay := _c.get_node("BangChung/DauTay") as Node3D
	var truoc_bua := Vector3(-1.2, 0.05, 6.0)
	await _cho(0.5)
	_lao.xuat_hien(false)
	_kt(await _chup_thu(truoc_bua, bua.global_position, 0.5) == kq.MO, "sai nét thì mờ")
	await _chup("mo")
	_kt(not SoTay.co(&"bc07"), "ảnh mờ không vào sổ")
	_kt(await _chup_thu(truoc_bua + Vector3(0, 0, 3.0), bua.global_position, 4.6) == kq.XA, "đứng xa thì báo xa")
	_kt(await _chup_thu(Vector3(-1.2, 0.45, 3.4), bua.global_position, 1.0) == kq.KHONG, "đứng sau cột thì không thấy bùa")
	_kt(await _chup_thu(truoc_bua, bua.global_position, 1.6) == kq.DUOC, "đủ gần, đúng nét thì được")
	await _chup("ngam_bua")
	_kt(may.giua_net, "khung ngắm báo đã nét")
	for c: Control in [_c.gd.khung, _c.gd.so_tay]:
		_kt(c.size.is_equal_approx(root.get_visible_rect().size), "%s phủ kín màn hình (%s)" % [c.get_script().get_global_name(), c.size])
	_kt(SoTay.co(&"bc07") and FileAccess.file_exists(TienTrinh.tep), "vào sổ và lưu ngay")
	_kt(await _chup_thu(truoc_bua, bua.global_position, 1.6) == kq.CO_ROI, "chụp lại thì báo có rồi")
	_kt(await _chup_thu(Vector3(1.0, 0.45, 3.9), tay.global_position, 1.4) == kq.DUOC, "chụp được dấu tay")
	await _chup("ngam_dau_tay")
	_kt(await _chup_thu(Vector3(0.7, 0.05, 5.2), _c.get_node("BangChung/QuaDo").global_position, 2.0) == kq.DUOC, "chụp được chỗ quà")
	await _chup("ngam_qua")
	_y.giu_may = false
	await _cho(1.0)
	_kt(not may.dang_giu and absf(_nguoi.mat.fov - 70.0) < 1.0 and _nguoi.mat.attributes == null, "hạ máy thì góc nhìn trở lại")
	# Đang ngắm thì chậm và không chạy được
	for ngam: bool in [false, true]:
		_nguoi.global_position = Vector3(0, 0.05, 9.0)
		_ngam = Vector3(0, 1.6, 0)
		_y.giu_may = ngam
		await _cho(0.6)
		_y.huong = Vector2(0, 1)
		_y.chay = true
		await _cho(0.8)
		var v := Vector2(_nguoi.velocity.x, _nguoi.velocity.z).length()
		_y.huong = Vector2.ZERO
		_y.chay = false
		_kt(v < 1.4 if ngam else v > 4.0, "chạy khi %s: %.1f m/s" % ["đang ngắm" if ngam else "không ngắm", v])
	# Bóng trong ảnh: chỉ có mặt trong lúc màn trập mở
	_c._da_co_bong = false
	var thay: Array = [false]
	var theo := func() -> void: thay[0] = _lao.visible
	may.sap_chup.connect(theo)
	await _chup_thu(Vector3(0, 0.05, 6.5), Vector3(0, 1.5, 14.0), 6.0)
	may.sap_chup.disconnect(theo)
	_kt(thay[0] and _c._da_co_bong and not _lao.visible, "lão chỉ có trong ảnh, nhìn lại thì không có ai")
	await _chup("bong_trong_anh")
	# Pin
	SoTay.pin = may._moi_tam()
	SoTay.pin_du = 1
	var con := func() -> int: return roundi(SoTay.pin * may.so_lan_moi_pin)
	await _chup_thu(truoc_bua, Vector3(5, 3, 6), 2.0)
	await _chup_thu(truoc_bua, Vector3(5, 3, 6), 2.0)
	_kt(SoTay.pin_du == 0 and con.call() == may.so_lan_moi_pin - 1, "hết pin thì tự thay viên dự phòng (còn %d tấm)" % con.call())
	SoTay.pin = 0.0
	var het: Array = [0]
	may.het_pin.connect(func() -> void: het[0] += 1)
	_kt(await _chup_thu(truoc_bua, Vector3(5, 3, 6), 2.0) == -1 and het[0] == 1, "hết sạch pin thì không chụp được")
	_y.giu_may = false
	may.giay_u_pin = 2.0
	await _cho(2.1)
	_kt(await _chup_thu(truoc_bua, Vector3(5, 3, 6), 2.0) == kq.KHONG, "ủ ấm một lúc thì chụp thêm được một tấm")
	_y.giu_may = false
	# Sổ tay
	_y.mo_so = true
	for _i in 100:
		await process_frame
	_kt(paused and _c.gd.so_tay.visible, "mở sổ thì game dừng")
	_kt(_c.gd.so_tay._so.scale.x > 0.4, "cuốn sổ vừa màn hình (tỉ lệ %.2f)" % _c.gd.so_tay._so.scale.x)
	await _chup("so_1")
	for i in _c.gd.so_tay._so_doi() - 1:
		_c.gd.so_tay.lat(1)
		await process_frame
		await process_frame
		await _chup("so_%d" % (i + 2))
	_kt(SoTay.doi_nghia(&"bc01") and not SoTay.doi_nghia(&"bc01"), "ghi chú đổi nghĩa đúng một lần")
	_c.gd.so_tay.mo()
	for _i in 160:
		await process_frame
	await _chup("so_doi_nghia")
	_c.gd.so_tay.visible = false
	_c.gd.so_tay.dong.emit()
	_kt(not paused, "gấp sổ thì chơi tiếp")
	# Bị vồ lúc đang ngắm
	_nguoi.global_position = Vector3(0, 0.05, 8.6)
	_y.giu_may = true
	await _cho(0.6)
	_lao.xuat_hien(true, Vector3(0.8, 0, 8.0), 0.0)
	_c._bi_bat(_nguoi)
	await _cho(0.4)
	_kt(not may.dang_giu and is_equal_approx(_nguoi.mat.fov, 70.0) and _nguoi.mat.attributes == null, "bị vồ lúc đang ngắm thì máy hạ ngay")
	_y.giu_may = false
	await _cho(6.0)
	_kt(SoTay.bang_chung.size() == 3 and not _nguoi.khoa, "bị bắt không mất bằng chứng")
	# Tắt mở lại
	SoTay.pin = 0.5
	SoTay.pin_du = 2
	TienTrinh.ghi_tep()
	await _tat_mo()
	_kt(SoTay.bang_chung == ({&"bc07": false, &"bc01": true, &"bc03": false} as Dictionary[StringName, bool]) and is_equal_approx(SoTay.pin, 0.5) and SoTay.pin_du == 2, "mở lại còn đủ sổ và pin")
	_kt(_anh == "" or SoTay.anh.size() == 3, "mở lại còn ảnh (%d)" % SoTay.anh.size())
	for hong: Variant in [null, [], {}, {"bang_chung": [["bc99", true]]}, {"bang_chung": [["bc01", 1]]}, {"bang_chung": [], "pin": "x"}]:
		_kt(not SoTay.nhap(hong) and SoTay.bang_chung.size() == 3, "bỏ qua sổ hỏng: %s" % str(hong))
	await _vao_choi()


func _canh_bat() -> void:
	for co: StringName in [&"so", &"den", &"dau", &"chia"]:
		TienTrinh.dat(co)
	TienTrinh.luu(Transform3D(Basis.IDENTITY, Vector3(-4.6, 0.05, -7.6)))
	for ten: String in ["san", "tu", "hien"]:
		_c._khoi_phuc()
		await _cho(1.8)
		var lao_o := Vector3(0.8, 0, 8.0)
		if ten == "tu":
			_nguoi.chui_vao(_c.get_node("TuSan"))
			lao_o = _nguoi.tu.vi_tri_ra()
		else:
			_nguoi.global_position = Vector3(0, 0.05, 8.6) if ten == "san" else Vector3(-2.4, 0.42, 2.95)
			if ten == "hien":
				lao_o = Vector3(-2.4, 0.38, 3.95)
		_lao.xuat_hien(true, lao_o, 0.0)
		await _cho(0.1)
		_c._bi_bat(_nguoi)
		for moc: String in ["1", "2", "3"]:
			await _cho({"1": 0.25, "2": 0.33, "3": 0.42}[moc])
			var mat_na := _lao.global_transform * Vector3(0, LaoKhang.MAT_NA.x, LaoKhang.MAT_NA.y)
			var o_mat := _nguoi.mat.global_transform.affine_inverse() * mat_na
			_kt(_lao.is_visible_in_tree() and o_mat.z < 0.0 and o_mat.length() < 0.5 and Vector2(o_mat.x, o_mat.y).length() < 0.2, "%s %s: mặt nạ dí giữa màn hình (%s, lão ở %s)" % [ten, moc, o_mat, _lao.global_position])
			await _chup("bat_%s_%s" % [ten, moc])
		await _cho(4.5)
		_kt(not _nguoi.khoa and not _nguoi.dang_tron() and _nguoi.den_sang and not _c.gd._mau.visible, "bị bắt ở %s: về điểm lưu, sạch máu" % ten)
		_kt(_nguoi.mat.rotation.is_zero_approx(), "camera hết rung, không lệch")
		_kt(is_equal_approx(_c.gd._phu_de.self_modulate.a, 1.0) and not _c._ngo.is_empty() and _c._ngo.all(func(m: Array) -> bool: return m[0].get_surface_override_material(m[1]) == m[2]), "chữ và ngô dưới hiên hiện lại")


## Bị vồ ở nhiều chỗ, nhiều tư thế: từng khung hình mặt nạ phải ở giữa màn hình và không bị tường che.
func _goc_bat() -> void:
	for co: StringName in [&"so", &"den", &"dau", &"chia"]:
		TienTrinh.dat(co)
	TienTrinh.luu(Transform3D(Basis.IDENTITY, Vector3(-4.6, 0.05, -7.6)))
	# tên, chỗ người, hướng tới lão (độ), vận tốc, cao mắt, ngửa/cúi đầu
	var ca: Array[Array] = []
	for i in 8:
		ca.append(["sân %d°" % (i * 45), Vector3(0, 0.05, 8.6), i * 45.0, Vector3(4.1, 0, 0), 1.6 if i % 2 == 0 else 0.95, [-1.4, 0.0, 1.3][i % 3]])
	for i in 4:
		ca.append(["sát tường hông %d°" % (i * 90), Vector3(-4.75, 0.05, 0.0), i * 90.0, Vector3(0, 0, -4.1), 1.6, 0.0])
		ca.append(["cửa chính %d°" % (i * 90), Vector3(0, 0.42, 2.75), i * 90.0, Vector3(-2.1, 0, 0), 0.95, 0.6])
		ca.append(["trong lán %d°" % (i * 90), Vector3(-4.9, 0.05, -9.2), i * 90.0, Vector3.ZERO, 1.6, 0.4])
	for tu: String in ["TuSan", "TuLan", "TuSauNha"]:
		ca.append([tu, Vector3.INF, 0.0, Vector3.ZERO, 1.42, 0.3])
	for c: Array in ca:
		_c._khoi_phuc()
		await _cho(0.2)
		if c[1] == Vector3.INF:
			_nguoi.chui_vao(_c.get_node(c[0]))
			_lao.xuat_hien(true, _nguoi.tu.vi_tri_ra(), 0.0)
		else:
			_nguoi.global_position = c[1]
			_lao.xuat_hien(true, c[1] + Vector3(0, 0, 1).rotated(Vector3.UP, deg_to_rad(c[2])), 0.0)
		_nguoi.velocity = c[3]
		_nguoi.dau.position.y = c[4]
		_nguoi.dau.rotation.x = c[5]
		_c._bi_bat(_nguoi)
		await _cho(0.15)
		var lech: float = 0.0
		var che: int = 0
		var khung := root.get_visible_rect().size
		for _i in 60:
			await process_frame
			var mat_na := _lao.global_transform * Vector3(0, LaoKhang.MAT_NA.x, LaoKhang.MAT_NA.y)
			var cam := _nguoi.mat
			lech = maxf(lech, 9.0 if cam.is_position_behind(mat_na) else (cam.unproject_position(mat_na) - khung * 0.5).length() / khung.y)
			var tia := PhysicsRayQueryParameters3D.create(cam.global_position, mat_na, 1)
			tia.hit_from_inside = true
			if not _nguoi.get_world_3d().direct_space_state.intersect_ray(tia).is_empty():
				che += 1
		_kt(_lao.visible and lech < 0.12 and che == 0, "vồ ở %s: lệch tối đa %.0f%% màn hình, bị che %d khung" % [c[0], lech * 100.0, che])
		await _cho(4.0)
	_kt(not _nguoi.khoa and _nguoi.is_physics_processing(), "xong thì đi lại được")


## Đóng cảnh rồi mở lại như tắt game, xoá sạch những gì còn trong bộ nhớ.
func _tat_mo() -> void:
	paused = false
	_c.queue_free()
	await process_frame
	await process_frame
	TienTrinh.lam_moi(Transform3D.IDENTITY)
	_mo_canh()
	for _i in 10:
		await process_frame


func _vao_choi() -> void:
	_c.gd._nut.pressed.emit()
	_c.gd.set_process_unhandled_input(false)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	await _cho(1.0)


func _luu() -> void:
	_kt(not FileAccess.file_exists(TienTrinh.tep), "mới vào thì chưa ghi file lưu")
	await _lay_den_dau()
	_kt(FileAccess.file_exists(TienTrinh.tep), "có đèn sáng thì ghi file lưu")
	await _lay_chia()
	var cho := _nguoi.global_position
	CaiDat.do_nhay_chuot = 0.004
	CaiDat.giam_nhap_nhay = true
	CaiDat.ghi()
	CaiDat.do_nhay_chuot = 0.0022
	CaiDat.giam_nhap_nhay = false
	await _tat_mo()
	_kt(paused and _c.gd._nut.text == "Chơi tiếp" and _c.gd._nut_lai.visible, "mở lại thì có nút Chơi tiếp")
	await _chup("choi_tiep")
	_kt(is_equal_approx(CaiDat.do_nhay_chuot, 0.004) and CaiDat.giam_nhap_nhay, "nhớ tùy chọn")
	CaiDat.do_nhay_chuot = 0.0022
	CaiDat.giam_nhap_nhay = false
	await _vao_choi()
	_kt(_nguoi.global_position.distance_to(cho) < 0.6 and _nguoi.den_sang and TienTrinh.roi(&"chia") and not _c._vat[&"chia"].visible and _lao.hoat_dong, "chơi tiếp đúng chỗ, còn đèn và chìa, lão vẫn rình")
	# Vào nhà rồi tắt
	_lao.xuat_hien(false)
	_nguoi.global_position = Vector3(0, 0.45, 3.4)
	await _cho(0.4)
	await _dung(&"xich", 2.4)
	await _cho(1.3)
	await _di_thang(Vector3(0, 0.4, 1.2))
	await _cho(0.5)
	await _tat_mo()
	await _vao_choi()
	_kt(TienTrinh.roi(&"trong_nha") and not _lao.hoat_dong and not _lao.visible and not _c._chan_cua.disabled and _nguoi.global_position.z < 2.3, "lưu trong nhà: mở lại vẫn trong nhà, cửa đóng, không có lão")
	await _di_thang(Vector3(-2.2, 0.4, 1.75))
	await _dung(&"danh_sach")
	_kt(_c.gd.dang_doc, "lưu trong nhà rồi vẫn đọc được Danh Sách")
	# File hỏng thì bắt đầu mới chứ không sập
	for hong: String in ["", "{", "[]", "{\"phien_ban\":1}", "{\"phien_ban\":1,\"co\":[\"la_hoac\"],\"cho\":[0,0,0,0]}", "{\"phien_ban\":1,\"co\":[\"den\"],\"cho\":[0,\"x\",0,0]}", "{\"phien_ban\":1,\"co\":[\"den\"],\"cho\":[0,1e9,0,0]}", "{\"phien_ban\":99,\"co\":[\"den\"],\"cho\":[0,0,0,0]}"]:
		var tep := FileAccess.open(TienTrinh.tep, FileAccess.WRITE)
		tep.store_string(hong)
		tep.close()
		_kt(not TienTrinh.doc_tep(), "bỏ qua file hỏng: %s" % hong.left(40))
	await _tat_mo()
	_kt(_c.gd._nut.text == "Bắt đầu" and not TienTrinh.roi(&"den"), "file hỏng thì vào game mới bình thường")
	await _vao_choi()


## Lão từ cuối sân đi tới rồi đuổi, chụp từ mắt người chơi.
func _canh_duoi() -> void:
	_nao.set_physics_process(false)
	for ten: String in ["di", "rinh", "duoi"]:
		_lao.xuat_hien(true, Vector3(-0.5, 0, 11.5), PI)
		_nguoi.global_position = Vector3(0.0, 0.05, 4.6)
		_nguoi.velocity = Vector3.ZERO
		_lao.dich = Vector3(0.0, 0, 5.0)
		_lao.nhip = {"di": LaoKhang.Nhip.DI, "rinh": LaoKhang.Nhip.RINH, "duoi": LaoKhang.Nhip.DUOI}[ten]
		for k in 3:
			for _i in {"di": 70, "rinh": 110, "duoi": 28}[ten]:
				_ngam = _lao.global_position + Vector3.UP * 1.2
				await physics_frame
			await _chup("%s_%d" % [ten, k])
		_kt(_lao.global_position.distance_to(Vector3(-0.5, 0, 11.5)) > 2.0, "lão %s được %.1f m" % [ten, _lao.global_position.distance_to(Vector3(-0.5, 0, 11.5))])


## Bị thấy bên hông nhà, bỏ chạy vòng ra tủ sau nhà. Chỉ đòi thoát được khi lão còn cách từ 7 m.
func _thoat() -> void:
	for xa: float in [9.0, 7.0, 5.0, 3.0]:
		_c.choi_moi()
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		await _cho(0.3)
		_nguoi.global_position = Vector3(-4.9, 0.05, 0.5)
		_lao.xuat_hien(true, Vector3(-4.6, 0, 0.5 + xa), PI)
		_nao.bat_dau(0)
		_nao._doi(NaoAI.TrangThai.TUAN_TRA)
		while _nao.trang_thai != NaoAI.TrangThai.DUOI:
			await physics_frame
		await _cho(0.35)  # người thật cần chừng ấy để phản ứng
		var tu: ChoTron = _c.get_node("TuSauNha")
		await _di(tu.vi_tri_ra(), true)
		if not _nguoi.khoa:
			_ngam = (tu.get_node("Vung") as Node3D).global_position
			await _cho(0.35)
			_y.dung = true
		print("     tới tủ khi lão cách %.1f m, khoá=%s" % [_lao.global_position.distance_to(_nguoi.global_position), _nguoi.khoa])
		await _cho(14.0)
		var thoat := _nguoi.dang_tron() and TienTrinh.so_lan_bi_bat == 0
		print("     lão cách %.0f m: %s" % [xa, "thoát" if thoat else "bị bắt"])
		_kt(thoat or xa < 7.0, "bị đuổi từ %.0f m" % xa)
		await _cho(5.0)


## Người đứng im trước mặt lão ở nhiều khoảng cách: đo bao lâu thì lão chạy hết tốc độ, và có lúc nào đi bộ không.
func _thay_duoi() -> void:
	for ca: Array in [[8.5, false], [6.0, false], [11.0, true]]:
		_c.choi_moi()
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		await _cho(0.3)
		_nao.tuyen = PackedVector3Array()
		_nguoi.global_position = Vector3(0.0, 0.05, 5.5) if ca[0] < 9.0 else Vector3(0, 0.45, 3.5)
		_nguoi.co_den = ca[1]
		_nguoi.dat_den(ca[1])
		_lao.xuat_hien(true, _nguoi.global_position * Vector3(1, 0, 1) + Vector3(0, 0, ca[0]), PI)
		_nao.bat_dau(0)
		_nao._doi(NaoAI.TrangThai.TUAN_TRA)
		var luc: float = -1.0
		var dau := _lao.global_position
		var bat: float = -1.0
		for i in 60 * 8:
			await physics_frame
			if luc < 0.0 and _lao.velocity.length() > 3.6:
				luc = i / 60.0
			if _nguoi.khoa:
				bat = i / 60.0
				break
		_kt(luc >= 0.0 and luc < 0.9, "cách %.1f m%s: chạy hết tốc độ sau %.2f giây" % [ca[0], " cầm đèn" if ca[1] else "", luc])
		_kt(bat > 0.0 and bat < 1.2 + ca[0] / 3.5, "đứng im thì bị tóm sau %.1f giây" % bat)
		await _cho(5.0)


## Lão đứng quay lưng ngoài sân, người đi sau lưng ở 6 m theo bốn kiểu.
func _vong_sau() -> void:
	var sau := 0
	var tong := 0
	# [chỗ người, hướng nhìn, chỗ lão]: lão ở hai bên, chéo trước mặt, sau lưng
	for ca: Array in [[Vector3(0, 0.05, 9.5), 0.0, Vector3(4.6, 0, 9.0)], [Vector3(0, 0.05, 9.5), PI / 2, Vector3(-3.6, 0, 6.0)], [Vector3(0, 0.05, 9.5), -PI / 2, Vector3(4.2, 0, 12.6)],
			[Vector3(0, 0.05, 9.0), PI, Vector3(-4.2, 0, 9.6)], [Vector3(2, 0.05, 9.5), PI / 2, Vector3(2.5, 0, 5.2)], [Vector3(-2, 0.05, 9.5), -PI / 2, Vector3(-1.5, 0, 13.6)]]:
		_c.choi_moi()
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		await _cho(0.3)
		_ngam = Vector3.INF
		_nao.tuyen = PackedVector3Array()
		_nao.ti_le_vong = 1.0
		_nguoi.global_position = ca[0]
		_nguoi.rotation.y = ca[1]
		var ra := ((ca[2] - ca[0]) as Vector3)
		_lao.xuat_hien(true, ca[2], atan2(ra.x, ra.z))  # quay lưng lại người, chỉ nghe chứ không thấy
		_nao.bat_dau(0)
		_nao._doi(NaoAI.TrangThai.TUAN_TRA)
		await _cho(0.3)
		var t0 := Time.get_ticks_usec()
		_nguoi.bao_tieng(9.0)
		var ms := (Time.get_ticks_usec() - t0) / 1000.0
		var vong := _nao.trang_thai == NaoAI.TrangThai.VONG
		var im := _lao.im_lang
		var giay := 0.0
		while giay < 14.0 and not _nguoi.khoa:
			await physics_frame
			giay += 1.0 / 60.0
			if _lao.global_position.distance_to(_nguoi.global_position) < 1.5:
				break
		var toi := (_lao.global_position - _nguoi.global_position) * Vector3(1, 0, 1)
		_lao.xuat_hien(false)
		var goc := rad_to_deg((-_nguoi.global_basis.z).angle_to(toi))
		tong += 1
		sau += 1 if goc > 100.0 else 0
		print("     vòng=%s im=%s, tới nơi sau %.1f s, lệch %.0f° so với mặt, tính đường %.1f ms" % [vong, im, giay, goc, ms])
		_kt(not vong or im, "đang vòng thì im chuông")
		_kt(giay < 14.0, "lão tới nơi")
		await _cho(0.3)
	_kt(sau >= tong - 1, "vồ từ sau lưng %d/%d lần" % [sau, tong])
	# Đang vòng mà quay lại nhìn thấy thì lao thẳng
	_c.choi_moi()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	await _cho(0.3)
	_nao.tuyen = PackedVector3Array()
	_nguoi.global_position = Vector3(0, 0.05, 9.5)
	_nguoi.rotation.y = PI / 2
	_lao.xuat_hien(true, Vector3(-5.6, 0, 8.0), -PI / 2)
	_nao.bat_dau(0)
	_nao._doi(NaoAI.TrangThai.TUAN_TRA)
	await _cho(0.2)
	_nguoi.bao_tieng(9.0)
	_kt(_nao.trang_thai == NaoAI.TrangThai.VONG, "nghe tiếng thì vòng")
	var thay := false
	for _i in 60 * 4:
		_ngam = _lao.global_position + Vector3.UP * 1.6
		await physics_frame
		if _nao.trang_thai == NaoAI.TrangThai.DUOI:
			thay = true
			break
	_kt(thay and not _lao.im_lang, "bị nhìn thấy thì lao thẳng, chuông rung lại")
	_ngam = Vector3.INF


func _tieng_chan() -> void:
	for kieu: Array in [["đi thường", true, 6.0], ["đi thường ở xa", false, 8.0], ["chạy", true, 6.0], ["chạy ở xa", true, 8.0], ["rón rén", false, 6.0], ["cúi", false, 6.0], ["rón rén sát lưng", false, 2.6], ["giữ cả Alt lẫn Shift", false, 6.0]]:
		_c.choi_moi()
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		await _cho(0.3)
		_nao.tuyen = PackedVector3Array()
		_lao.xuat_hien(true, Vector3(4.0, 0, 9.5), PI / 2)
		_nao.bat_dau(0)
		_nao._doi(NaoAI.TrangThai.TUAN_TRA)
		_nguoi.global_position = Vector3(4.0 - kieu[2], 0.05, 8.0)
		_nguoi.rotation.y = PI
		await _cho(0.5)
		_y.chay = kieu[0] in ["chạy", "chạy ở xa", "giữ cả Alt lẫn Shift"]
		_y.ron_ren = String(kieu[0]).contains("rón rén") or String(kieu[0]).contains("Alt")
		_y.cui = kieu[0] == "cúi"
		_y.huong = Vector2(0, 1)
		_ngam = Vector3(4.0 - kieu[2], 1.5, 20.0)
		var nghe := false
		for _i in 90:
			await physics_frame
			nghe = nghe or _nao.trang_thai != NaoAI.TrangThai.TUAN_TRA
		var da_di := _nguoi.global_position.z - 8.0
		_y.huong = Vector2.ZERO
		_y.chay = false
		_y.ron_ren = false
		_y.cui = false
		_kt(nghe == kieu[1] and da_di > 0.8, "%s: đi %.1f m, lão %s" % [kieu[0], da_di, "nghe thấy" if nghe else "không nghe"])
		if kieu[0] == "đi thường":
			var dau := _nguoi.global_position
			var gan := 99.0
			var nhanh: float = 0.0
			for _i in 60 * 8:
				await physics_frame
				nhanh = maxf(nhanh, _lao.velocity.length())
				gan = minf(gan, _lao.global_position.distance_to(dau))
			_kt(nhanh > 3.2, "nghe thấy thì lão chạy (%.1f m/s)" % nhanh)
			_kt(gan < 2.5, "nghe thấy thì lão đi tới chỗ có tiếng (còn %.1f m)" % gan)


func _bam(ma: Key, giu: float = 0.1) -> void:
	for nhan: bool in [true, false]:
		var p := InputEventKey.new()
		p.physical_keycode = ma
		p.keycode = ma
		p.pressed = nhan
		Input.parse_input_event(p)
		for _i in int(giu * 60.0):
			await process_frame


func _nut_chuot(nut: MouseButton, nhan: bool) -> void:
	var c := InputEventMouseButton.new()
	c.button_index = nut
	c.pressed = nhan
	c.position = root.get_visible_rect().size * 0.5
	Input.parse_input_event(c)
	for _i in 4:
		await process_frame


func _phim() -> void:
	_c.gd.set_process_unhandled_input(true)
	_nguoi.dieu_khien = _nguoi.get_node("BanPhim")
	var dau := _nguoi.global_position
	await _bam(KEY_W, 1.5)
	_kt(dau.z - _nguoi.global_position.z > 2.0, "W đi tới được %.1f m" % (dau.z - _nguoi.global_position.z))
	_nguoi.global_position = Vector3(-1.55, 0.4, 4.2)
	_nguoi.rotation.y = 0.0
	_nguoi.dau.rotation.x = -1.0
	await _cho(0.3)
	await _bam(KEY_E)
	_kt(_c.gd.dang_doc and paused, "E mở sổ")
	await _bam(KEY_E)
	_kt(not _c.gd.dang_doc and not paused, "E gấp sổ, không mở lại ngay")
	await _bam(KEY_ESCAPE)
	_kt(paused and _c.gd._bang.visible, "Esc tạm dừng")
	_c.gd._nut.pressed.emit()
	await _cho(0.2)
	_kt(not paused, "bấm Chơi tiếp thì chạy lại")
	await _nut_chuot(MOUSE_BUTTON_RIGHT, true)
	await _cho(0.3)
	var net := _nguoi.may.net
	await _nut_chuot(MOUSE_BUTTON_WHEEL_UP, true)
	await _nut_chuot(MOUSE_BUTTON_WHEEL_UP, false)
	_kt(_nguoi.may.dang_giu and _nguoi.may.net > net, "giữ chuột phải giơ máy, cuộn lên thì nét ra xa (%.1f m -> %.1f m)" % [net, _nguoi.may.net])
	await _bam(KEY_Z)
	_kt(is_equal_approx(_nguoi.may.net, net), "Z vặn nét lại gần")
	var so_tam: Array = [0]
	_nguoi.may.da_chup.connect(func(_a: int, _b: StringName, _t: Image) -> void: so_tam[0] += 1)
	await _nut_chuot(MOUSE_BUTTON_LEFT, true)
	await _nut_chuot(MOUSE_BUTTON_LEFT, false)
	await _cho(0.3)
	await _nut_chuot(MOUSE_BUTTON_RIGHT, false)
	await _cho(0.2)
	_kt(so_tam[0] == 1 and not _nguoi.may.dang_giu, "chuột trái chụp một tấm, thả chuột phải thì hạ máy")
	await _bam(KEY_TAB)
	_kt(paused and _c.gd.so_tay.visible, "Tab mở sổ tay")
	await _bam(KEY_D)
	_kt(_c.gd.so_tay._doi == 1, "D lật trang")
	await _bam(KEY_ESCAPE)
	_kt(not paused and not _c.gd.so_tay.visible and not _c.gd._bang.visible, "Esc gấp sổ, không nhảy ra bảng tạm dừng")
	await _bam(KEY_TAB)
	await _bam(KEY_TAB)
	_kt(not paused and not _c.gd.so_tay.visible, "Tab lần nữa thì gấp sổ")
	_nguoi.co_den = true
	await _bam(KEY_F)
	_kt(_nguoi.den_sang, "F bật đèn")
	await _bam(KEY_CTRL, 0.5)
	var p := InputEventKey.new()
	p.physical_keycode = KEY_ALT
	p.pressed = true
	Input.parse_input_event(p)
	_nguoi.global_position = Vector3(0, 0.05, 8.0)
	await _cho(0.3)
	dau = _nguoi.global_position
	await _bam(KEY_S, 2.0)
	p = p.duplicate()
	p.pressed = false
	Input.parse_input_event(p)
	var xa_di := dau.distance_to(_nguoi.global_position)
	_kt(xa_di > 1.2 and xa_di < 2.6, "giữ Alt thì đi chậm (%.1f m trong 2 giây)" % xa_di)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


## Có sẵn đèn và chìa, đứng ngay trước cửa.
func _chi_trong_nha() -> void:
	for co: StringName in [&"so", &"den", &"dau", &"chia"]:
		TienTrinh.dat(co)
	TienTrinh.luu(Transform3D(Basis.IDENTITY, Vector3(0, 0.45, 3.4)))
	_c._khoi_phuc()
	await _cho(0.5)
	await _dung(&"xich", 2.4)
	await _trong_nha()


## Chỉ thử đoạn khó: vừa lấy chìa xong, tìm đường về cửa.
func _chi_ve_cua() -> void:
	for co: StringName in [&"so", &"den", &"dau", &"chia"]:
		TienTrinh.dat(co)
	TienTrinh.luu(Transform3D(Basis.IDENTITY, Vector3(-4.6, 0.05, -8.6)))
	_c._khoi_phuc()
	await _cho(0.5)
	var luc := Engine.get_physics_frames()
	_nan_na = 22.0
	await _ve_cua()
	print("     mất %d giây, bị bắt %d lần" % [(Engine.get_physics_frames() - luc) / 60, TienTrinh.so_lan_bi_bat])


func _di_thang(toi: Vector3) -> void:
	for _i in 60 * 12:
		if Vector2(toi.x - _nguoi.global_position.x, toi.z - _nguoi.global_position.z).length() < 0.2:
			break
		_ngam = Vector3(toi.x, _nguoi.mat.global_position.y, toi.z)
		_y.huong = Vector2(0, 1)
		await physics_frame
	_y.huong = Vector2.ZERO
	_kt(Vector2(toi.x - _nguoi.global_position.x, toi.z - _nguoi.global_position.z).length() < 0.35, "đi trong nhà tới %s" % toi)


func _thang() -> void:
	await _lay_den_dau()
	await _di(Vector3(0.2, 0.4, 3.9))
	await _dung(&"qua")
	await _gap_giay()
	await _lay_chia()
	await _ve_cua()
	await _trong_nha()


func _bi_bat() -> void:
	await _lay_den_dau()
	await _lay_chia()
	var cho_luu := _nguoi.global_position
	for lan in 3:
		await _di(Vector3(-2.5, 0, -6.5))
		for _i in 60 * 120:
			await physics_frame
			_ngam = _lao.diem_mat()
			if _nguoi.khoa:
				break
		_kt(_nguoi.khoa, "đứng giữa sân thì bị bắt lần %d" % (lan + 1))
		await _cho(0.3)
		await _chup("bi_bat_%d" % lan)
		await _cho(5.0)
		_kt(_nguoi.global_position.distance_to(cho_luu) < 0.6 and not _nguoi.khoa, "về đúng điểm lưu, điều khiển được")
		_kt(TienTrinh.roi(&"chia") and _nguoi.den_sang and _lao.hoat_dong and _nao.trang_thai == NaoAI.TrangThai.NGHI, "giữ chìa, đèn; lão đang nghỉ")
	_kt(TienTrinh.so_lan_bi_bat == 3, "đếm đúng 3 lần")
	await _ve_cua()
	await _trong_nha()


func _thu_tu() -> void:
	await _di(Vector3(0, 0.4, 3.3))
	await _dung(&"xich", 2.4)
	_kt(not TienTrinh.roi(&"cua"), "chưa có chìa thì không mở được")
	await _di(Vector3(-4.6, 0, -8.6))
	await _dung(&"chia")
	_kt(not TienTrinh.roi(&"chia"), "không đèn thì không lấy được chìa")
	await _di(Vector3(1.9, 0, 8.2))
	await _dung(&"dau")
	await _di(Vector3(-1.2, 0.4, 4.0))
	await _dung(&"den")
	_kt(_nguoi.den_sang, "lấy dầu trước đèn sau vẫn sáng")
	await _di(Vector3(-4.6, 0, -8.6))
	_y.bat_den = true
	await _cho(0.2)
	await _dung(&"chia")
	_kt(not TienTrinh.roi(&"chia"), "tắt đèn thì không lấy được chìa")
	_y.bat_den = true
	await _cho(0.2)
	await _dung(&"chia")
	_kt(TienTrinh.roi(&"chia"), "bật đèn lại thì lấy được, chưa đọc sổ vẫn chơi tiếp được")
	_c.choi_moi()
	await _cho(1.0)
	_kt(not TienTrinh.roi(&"chia") and not _nguoi.co_den and not _lao.hoat_dong and _c._vat[&"chia"].visible, "chơi lại từ đầu thì sạch trạng thái")
	await _thang()


func _tuan_tra() -> void:
	_nguoi.chui_vao(_c.get_node("TuSan"))
	_lao.xuat_hien(true, _c.TUYEN[0], PI)
	_nao.bat_dau(1)
	var qua: Dictionary[int, bool] = {}
	var cu := _lao.global_position
	var dung_im: float = 0.0
	var im_max: float = 0.0
	for i in 60 * 600:
		await physics_frame
		for m in _nao.tuyen.size():
			if _lao.global_position.distance_to(_nao.tuyen[m]) < 1.2:
				qua[m] = true
		if i % 1800 == 900:  # thỉnh thoảng có tiếng động để lão đi kiểm tra
			_nao.nghe(_nao.tuyen[randi() % _nao.tuyen.size()] + Vector3(randf_range(-2, 2), 0, randf_range(-2, 2)), 99.0)
		dung_im = dung_im + 1.0 / 60.0 if _lao.global_position.distance_to(cu) < 0.3 else 0.0
		if dung_im == 0.0:
			cu = _lao.global_position
		im_max = maxf(im_max, dung_im)
	_kt(qua.size() == _nao.tuyen.size(), "10 phút đi qua đủ %d/%d mốc" % [qua.size(), _nao.tuyen.size()])
	_kt(im_max < 12.0, "không đứng kẹt (lâu nhất %.1f giây)" % im_max)
	_kt(_nguoi.dang_tron() and not _nguoi.khoa, "trốn trong tủ cả buổi không bị bắt")
