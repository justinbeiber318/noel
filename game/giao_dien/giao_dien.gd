class_name GiaoDien
extends CanvasLayer
## Lời nhắc, phụ đề, việc cần làm, trang giấy, bảng chọn. Chỉ hiển thị, không quyết định kết quả.

signal bat_dau_moi
signal tiep_tuc
signal dong_giay

const MAU_CHU := Color(0.88, 0.86, 0.8)
const MAU_MUC := Color(0.16, 0.12, 0.09)

const THOAI := "res://am_thanh/voice/%s.wav"

var dang_doc := false
var khung := KhungNgam.new()
var so_tay := TrangSo.new()
var dien_thoai := DienThoai.new()

var _nhac := _nhan(24)
var _phu_de := _nhan(26)
var _dong := _nhan(34)
var _loa_thoai := AudioStreamPlayer.new()
var _viec := _nhan(22)
var _tam := ColorRect.new()
var _vong_giu := ProgressBar.new()
var _thanh_suc := ProgressBar.new()
var _man := ColorRect.new()
var _mau := ColorRect.new()
var _giay := PanelContainer.new()
var _to := Control.new()  # tờ giấy cầm lên xem
var _to_anh := TextureRect.new()
var _to_dich := PanelContainer.new()  # bản dịch bên cạnh tờ giấy, chỉ hiện khi chơi tiếng khác
var _to_chu := Label.new()
var _to_lon: float = 1.0
var _to_lech := Vector2.ZERO
var _tieu_de := Label.new()
var _noi_dung := Label.new()
var _bang := ColorRect.new()
var _ten_bang := _nhan(64)
var _chu_bang := _nhan(22)
var _nut := Button.new()
var _nut_lai := Button.new()
var _nut_thoat := Button.new()
var _gio_thu := AudioStreamPlayer.new()
var _cho_thu := Timer.new()
var _gio_phu_de: float = 0.0
var _gio_viec: float = 0.0
var _o_tu := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	CaiDat.doc()
	_dung_man_choi()
	_dung_giay()
	add_child(dien_thoai)
	dien_thoai.phat_thoai.connect(thoai)
	_dat(_dong, 0.1, 0.4, 0.9, 0.6)
	_dong.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_dong.modulate.a = 0.0
	add_child(_loa_thoai)
	add_child(so_tay)
	so_tay.dong.connect(_dong_so)
	_dung_bang()


func _process(delta: float) -> void:
	if get_tree().paused:
		return
	_gio_phu_de -= delta
	_gio_viec -= delta
	_phu_de.modulate.a = clampf(_gio_phu_de * 2.0, 0.0, 1.0)
	_viec.modulate.a = clampf(_gio_viec, 0.0, 1.0)


func _unhandled_input(su_kien: InputEvent) -> void:
	if so_tay.visible:
		return
	if _to.visible:
		_xem_ky(su_kien)
	if dang_doc and (su_kien.is_action_pressed(&"dung") or su_kien.is_action_pressed(&"ui_cancel")):
		get_viewport().set_input_as_handled()
		_dong_giay()
	elif su_kien.is_action_pressed(&"ui_cancel") and not _bang.visible:
		get_viewport().set_input_as_handled()
		mo_bang(tr("ui_tam_dung"), "", tr("ui_choi_tiep"), true)


# ---------- Gọi từ cảnh ----------
func noi(cau: String, giay: float = 4.0) -> void:
	_phu_de.text = cau
	_gio_phu_de = giay


func dang_noi() -> bool:
	return _gio_phu_de > 0.0 and _phu_de.text != ""


## Một câu thoại: hiện phụ đề, có file am_thanh/voice/<mã>.wav thì phát. Đợi được tới khi nói xong.
func thoai(ma: String) -> void:
	var giay := giay_thoai(ma)
	noi(tr(ma), giay)
	if ResourceLoader.exists(THOAI % ma):
		_loa_thoai.stream = load(THOAI % ma)
		_loa_thoai.play()
	await get_tree().create_timer(giay, false).timeout


## Câu đang nói bị cắt ngang.
func cat_thoai() -> void:
	_loa_thoai.stop()
	_phu_de.text = ""
	_gio_phu_de = 0.0


static func giay_thoai(ma: String) -> float:
	if ResourceLoader.exists(THOAI % ma):
		return (load(THOAI % ma) as AudioStream).get_length() + 0.4
	return clampf(1.2 + String(TranslationServer.translate(ma)).length() * 0.06, 1.8, 6.0)


## Dòng chữ giữa màn hình đen, tự hiện rồi tự mờ.
func dong_chu(ma: String, giay: float, co: int = 34) -> void:
	_dong.text = tr(ma)
	_dong.add_theme_font_size_override(&"font_size", co)
	var t := create_tween()
	t.tween_property(_dong, "modulate:a", 1.0, 0.7)
	t.tween_interval(giay)
	t.tween_property(_dong, "modulate:a", 0.0, 0.7)
	await t.finished


func hien_tam(co: bool) -> void:
	_tam.visible = co


## giu: để nguyên trên màn hình tới khi có việc khác.
func viec(cau: String, giu_lai := false) -> void:
	_viec.text = cau
	_gio_viec = INF if giu_lai else 9.0


func nham(vat: VatTuongTac) -> void:
	_nhac.text = "" if vat == null else (tr("hd_giu_e") + "  " if vat.giu_giay > 0.0 else "[E]  ") + tr(vat.loi_nhac)


## Lời nhắc của cảnh dàn sẵn, chữ đã gồm phím.
func nhac(chu: String) -> void:
	_nhac.text = chu


func giu(ti_le: float) -> void:
	_vong_giu.visible = ti_le > 0.0
	_vong_giu.value = ti_le


func suc(ti_le: float) -> void:
	_thanh_suc.value = ti_le
	_thanh_suc.modulate.a = lerpf(_thanh_suc.modulate.a, 0.0 if ti_le > 0.99 else 0.7, 0.1)


func trong_tu(co: bool) -> void:
	if co:
		_nhac.text = tr("hd_ra_tu")
	elif _o_tu:
		_nhac.text = ""
	_o_tu = co


func doc(tieu_de: String, noi_dung: String) -> void:
	_tieu_de.text = tieu_de
	_noi_dung.text = noi_dung
	_giay.visible = true
	dang_doc = true
	get_tree().paused = true


## Cầm một tờ giấy lên xem to. Không dừng game để câu thoại vẫn chạy; cảnh gọi tự khoá người chơi và đợi dong_giay.
func xem_to(anh: Texture2D) -> void:
	AmThanh.phat(self, "giay", -8.0)
	_to_anh.texture = anh
	var ma := "giay_to_" + anh.resource_path.get_file().get_basename()
	_to_chu.text = tr(ma)
	_to_dich.visible = CaiDat.ngon_ngu != "vi" and _to_chu.text != ma
	_to_lon = 1.0
	_to_lech = Vector2.ZERO
	_to.visible = true
	dang_doc = true
	_xep_to()
	_to.modulate.a = 0.0
	_to_anh.scale = Vector2.ONE * 0.45
	_to_anh.rotation = randf_range(-0.12, 0.12)
	var t := create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	t.tween_property(_to, "modulate:a", 1.0, 0.18)
	t.tween_property(_to_anh, "scale", Vector2.ONE, 0.34)
	t.tween_property(_to_anh, "rotation", randf_range(-0.012, 0.012), 0.34)


## Lăn chuột để ghé sát, đưa chuột để dời tờ giấy.
func _xem_ky(su_kien: InputEvent) -> void:
	if su_kien is InputEventMouseButton and su_kien.pressed:
		var nut := (su_kien as InputEventMouseButton).button_index
		if nut == MOUSE_BUTTON_WHEEL_UP or nut == MOUSE_BUTTON_WHEEL_DOWN:
			_to_lon = clampf(_to_lon * (1.18 if nut == MOUSE_BUTTON_WHEEL_UP else 1.0 / 1.18), 1.0, 2.6)
			_xep_to()
			get_viewport().set_input_as_handled()
	elif su_kien is InputEventMouseMotion and _to_lon > 1.0:
		_to_lech -= (su_kien as InputEventMouseMotion).relative * 1.3
		_xep_to()
		get_viewport().set_input_as_handled()


func _xep_to() -> void:
	var khung_nhin := _to.get_viewport_rect().size
	var anh := _to_anh.texture.get_size()
	var cho := Vector2(khung_nhin.x * (0.52 if _to_dich.visible else 0.86), khung_nhin.y * 0.75)
	var co := anh * minf(cho.x / anh.x, cho.y / anh.y) * _to_lon
	var du := ((co - cho) * 0.5).max(Vector2.ZERO)
	_to_lech = _to_lech.clamp(-du, du)
	_to_anh.size = co
	_to_anh.pivot_offset = co * 0.5
	_to_anh.position = Vector2(khung_nhin.x * (0.32 if _to_dich.visible else 0.5), khung_nhin.y * 0.4) - co * 0.5 + _to_lech


## Nối với máy ảnh của người chơi.
func gan_may(may: MayAnh) -> void:
	khung.may = may
	may.doi_giu.connect(func(co: bool) -> void: _tam.visible = not co)
	may.sap_chup.connect(hide)  # chữ không được lọt vào ảnh
	may.da_chup.connect(_da_chup)
	may.het_pin.connect(khung.bao.bind("bao_can_pin"))
	may.rung_tay.connect(khung.bao.bind("bao_rung_tay"))


func _da_chup(kq: BangChung.KetQua, ma: StringName, tam: Image) -> void:
	show()
	khung.chop()
	khung.xem_tam(tam, 2.0)
	var khoa: String = {BangChung.KetQua.DUOC: "bao_bang_chung", BangChung.KetQua.MO: "bao_mo", BangChung.KetQua.XA: "bao_xa",
		BangChung.KetQua.CHE: "bao_bi_che", BangChung.KetQua.CO_ROI: "bao_co_roi"}.get(kq, "")
	if kq == BangChung.KetQua.DUOC and ma in SoTay.MA_PHU:
		var so := SoTay.anh_phu.size()
		khung.bao(tr("bao_anh_phu") % [so, SoTay.MA_PHU.size()])
	elif khoa != "" and (kq != BangChung.KetQua.DUOC or SoTay.co(ma)):
		khung.bao(khoa)
	elif SoTay.pin < 0.26 and SoTay.pin_du == 0:
		khung.bao("bao_het_pin")


func mo_so() -> void:
	if dang_doc or dien_thoai.visible or _bang.visible:
		return
	AmThanh.phat(self, "giay", -10.0)
	dang_doc = true
	get_tree().paused = true
	so_tay.mo()


func _dong_so() -> void:
	AmThanh.phat(self, "giay", -14.0)
	dang_doc = false
	get_tree().paused = false


## Giấu nhiệm vụ, gợi ý, phụ đề, thanh sức khi có cảnh dàn sẵn che màn hình.
func an_chu(co: bool) -> void:
	for c: CanvasItem in [_nhac, _phu_de, _viec, _tam, _vong_giu, _thanh_suc]:
		c.self_modulate.a = 0.0 if co else 1.0
	if co:
		khung.cat_tam()
	khung.visible = not co


## Máu bắn lên màn hình rồi chảy xuống trong số giây cho trước.
func mau_ban(giay: float) -> void:
	var vl: ShaderMaterial = _mau.material
	vl.set_shader_parameter(&"mam", randf() * 50.0)
	vl.set_shader_parameter(&"ti_le", _mau.size.x / maxf(1.0, _mau.size.y))
	vl.set_shader_parameter(&"tien", 0.0)
	_mau.visible = true
	create_tween().tween_method(func(t: float) -> void: vl.set_shader_parameter(&"tien", t), 0.05, 1.0, giay)


func lau_mau() -> void:
	_mau.visible = false


## Kéo màn đen tới độ mờ cho trước, trả về khi xong.
func man_den(do_mo: float, giay: float) -> void:
	var t := create_tween()
	t.tween_property(_man, "color:a", do_mo, giay)
	await t.finished


func mo_bang(ten: String, chu: String, nut: String, co_choi_lai: bool) -> void:
	_ten_bang.text = ten
	_chu_bang.text = chu
	_chu_bang.visible = not chu.is_empty()
	_nut.text = nut
	_nut_lai.visible = co_choi_lai
	_bang.visible = true
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_nut.grab_focus()


func dong_bang() -> void:
	CaiDat.ghi()
	_gio_thu.stop()
	_bang.visible = false
	get_tree().paused = dang_doc
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


# ---------- Dựng ----------
func _dong_giay() -> void:
	if _to.visible:
		AmThanh.phat(self, "giay", -14.0)
	_to.visible = false
	_giay.visible = false
	dang_doc = false
	get_tree().paused = false
	dong_giay.emit()


static func _nhan(co: int) -> Label:
	var l := Label.new()
	l.add_theme_font_size_override(&"font_size", co)
	l.add_theme_color_override(&"font_color", MAU_CHU)
	l.add_theme_color_override(&"font_shadow_color", Color(0, 0, 0, 0.9))
	l.add_theme_constant_override(&"shadow_outline_size", 6)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


func _dat(c: Control, trai: float, tren: float, phai: float, duoi: float) -> void:
	add_child(c)
	c.anchor_left = trai
	c.anchor_top = tren
	c.anchor_right = phai
	c.anchor_bottom = duoi
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE


func _dung_man_choi() -> void:
	var vl_mau := ShaderMaterial.new()
	vl_mau.shader = preload("res://giao_dien/mau.gdshader")
	_mau.material = vl_mau
	_mau.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_mau.visible = false
	add_child(khung)
	_dat(_mau, 0, 0, 1, 1)
	_man.color = Color(0, 0, 0, 1)
	_dat(_man, 0, 0, 1, 1)
	_tam.color = Color(1, 1, 1, 0.45)
	_dat(_tam, 0.5, 0.5, 0.5, 0.5)
	_tam.offset_left = -2
	_tam.offset_top = -2
	_tam.offset_right = 2
	_tam.offset_bottom = 2
	_dung_to()
	_dat(_nhac, 0.2, 0.56, 0.8, 0.61)
	_phu_de.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_dat(_phu_de, 0.2, 0.8, 0.8, 0.92)
	_viec.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_dat(_viec, 0.03, 0.04, 0.6, 0.1)
	for thanh: ProgressBar in [_vong_giu, _thanh_suc]:
		thanh.max_value = 1.0
		thanh.step = 0.001
		thanh.show_percentage = false
		var day := StyleBoxFlat.new()
		day.bg_color = Color(MAU_CHU, 0.8)
		var nen := StyleBoxFlat.new()
		nen.bg_color = Color(0, 0, 0, 0.45)
		thanh.add_theme_stylebox_override(&"fill", day)
		thanh.add_theme_stylebox_override(&"background", nen)
	_dat(_vong_giu, 0.44, 0.625, 0.56, 0.63)
	_vong_giu.visible = false
	_thanh_suc.modulate.a = 0.0
	_dat(_thanh_suc, 0.44, 0.96, 0.56, 0.964)


## Nằm dưới phụ đề, để vừa xem giấy vừa đọc được lời thoại.
func _dung_to() -> void:
	_dat(_to, 0, 0, 1, 1)
	var toi := ColorRect.new()
	toi.color = Color(0.01, 0.01, 0.012, 0.8)
	toi.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_to.add_child(toi)
	toi.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_to_anh.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_to_anh.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_to_anh.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_to.add_child(_to_anh)
	var nen := StyleBoxFlat.new()
	nen.bg_color = Color(0.02, 0.022, 0.028, 0.82)
	nen.set_content_margin_all(28)
	_to_dich.add_theme_stylebox_override(&"panel", nen)
	_to_dich.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_to.add_child(_to_dich)
	_to_dich.anchor_left = 0.62
	_to_dich.anchor_right = 0.95
	_to_dich.anchor_top = 0.4
	_to_dich.anchor_bottom = 0.4
	_to_dich.grow_vertical = Control.GROW_DIRECTION_BOTH
	_to_chu.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_to_chu.add_theme_font_override(&"font", load("res://giao_dien/font/Lora.ttf") as Font)
	_to_chu.add_theme_font_size_override(&"font_size", 25)
	_to_chu.add_theme_color_override(&"font_color", MAU_CHU)
	_to_dich.add_child(_to_chu)
	var chan := _nhan(20)
	chan.text = tr("ui_cat_giay")
	chan.modulate.a = 0.75
	_to.add_child(chan)
	chan.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	chan.offset_top = -58
	chan.offset_bottom = -24
	_to.visible = false


func _dung_giay() -> void:
	var nen := StyleBoxFlat.new()
	nen.bg_color = Color(0.74, 0.67, 0.52)
	nen.set_content_margin_all(48)
	nen.shadow_color = Color(0, 0, 0, 0.7)
	nen.shadow_size = 40
	_giay.add_theme_stylebox_override(&"panel", nen)
	_dat(_giay, 0.31, 0.12, 0.69, 0.88)
	var cot := VBoxContainer.new()
	cot.add_theme_constant_override(&"separation", 22)
	_giay.add_child(cot)
	for l: Label in [_tieu_de, _noi_dung]:
		l.add_theme_color_override(&"font_color", MAU_MUC)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		cot.add_child(l)
	_tieu_de.add_theme_font_size_override(&"font_size", 32)
	_noi_dung.add_theme_font_size_override(&"font_size", 24)
	_noi_dung.add_theme_constant_override(&"line_spacing", 8)
	_noi_dung.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var gap := Label.new()
	gap.text = tr("hd_gap_lai")
	gap.add_theme_color_override(&"font_color", Color(MAU_MUC, 0.6))
	gap.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	cot.add_child(gap)
	_giay.visible = false


func _dung_bang() -> void:
	_bang.color = Color(0.01, 0.015, 0.025, 0.86)
	_dat(_bang, 0, 0, 1, 1)
	_bang.mouse_filter = Control.MOUSE_FILTER_STOP
	var cot := VBoxContainer.new()
	cot.add_theme_constant_override(&"separation", 18)
	cot.alignment = BoxContainer.ALIGNMENT_CENTER
	_bang.add_child(cot)
	cot.anchor_left = 0.3
	cot.anchor_right = 0.7
	cot.anchor_bottom = 1.0
	cot.add_child(_ten_bang)
	_chu_bang.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	cot.add_child(_chu_bang)
	for nut: Button in [_nut, _nut_lai, _nut_thoat]:
		nut.add_theme_font_size_override(&"font_size", 28)
		cot.add_child(nut)
	_nut_lai.text = tr("ui_choi_lai")
	_nut_thoat.text = tr("ui_thoat")
	_nut_thoat.pressed.connect(func() -> void:
		CaiDat.ghi()
		get_tree().quit())
	_nut.pressed.connect(func() -> void: tiep_tuc.emit())
	_nut_lai.pressed.connect(func() -> void: bat_dau_moi.emit())
	_thanh_keo(cot, tr("ui_am_luong"), 0.0, 1.0, CaiDat.am_luong, func(v: float) -> void:
		CaiDat.dat_am_luong(v)
		AmThanh.thu(self))
	_thanh_keo(cot, tr("ui_am_nen"), 0.0, 1.0, CaiDat.am_nen, func(v: float) -> void:
		CaiDat.dat_am_nen(v)
		_nghe_thu_nen())
	_thanh_keo(cot, tr("ui_do_nhay"), 0.0006, 0.006, CaiDat.do_nhay_chuot, func(v: float) -> void: CaiDat.do_nhay_chuot = v)
	_thanh_keo(cot, tr("ui_rung"), 0.0, 1.0, CaiDat.muc_rung, func(v: float) -> void: CaiDat.muc_rung = v)
	var nhay := CheckBox.new()
	nhay.text = tr("ui_giam_nhay")
	nhay.button_pressed = CaiDat.giam_nhap_nhay
	nhay.add_theme_font_size_override(&"font_size", 22)
	nhay.toggled.connect(func(co: bool) -> void: CaiDat.giam_nhap_nhay = co)
	cot.add_child(nhay)
	var phim := _nhan(20)
	phim.text = tr("ui_phim")
	phim.modulate.a = 0.7
	cot.add_child(phim)
	_bang.visible = false


## Đang tạm dừng thì tiếng nền im: cho gió thổi một lúc để nghe thử mức vừa kéo.
func _nghe_thu_nen() -> void:
	if _gio_thu.stream == null:
		_gio_thu.stream = AmThanh.lay_lap("gio")
		_gio_thu.volume_db = -8.0
		_gio_thu.bus = AmThanh.KENH_NEN
		add_child(_gio_thu)
		_cho_thu.one_shot = true
		_cho_thu.timeout.connect(_gio_thu.stop)
		add_child(_cho_thu)
	if not _gio_thu.playing:
		_gio_thu.play()
	_cho_thu.start(1.5)


func _thanh_keo(cot: VBoxContainer, ten: String, nho: float, lon: float, dang: float, dat: Callable) -> void:
	var hang := HBoxContainer.new()
	var chu := _nhan(22)
	chu.text = ten
	chu.custom_minimum_size.x = 260
	chu.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	hang.add_child(chu)
	var keo := HSlider.new()
	keo.min_value = nho
	keo.max_value = lon
	keo.step = (lon - nho) / 50.0
	keo.value = dang
	keo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	keo.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	keo.value_changed.connect(dat)
	hang.add_child(keo)
	if lon == 1.0:
		hang.add_theme_constant_override(&"separation", 14)
		var so := _nhan(22)
		so.custom_minimum_size.x = 64
		so.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		so.text = "%d%%" % roundi(dang * 100.0)
		keo.value_changed.connect(func(v: float) -> void: so.text = "%d%%" % roundi(v * 100.0))
		hang.add_child(so)
	cot.add_child(hang)
