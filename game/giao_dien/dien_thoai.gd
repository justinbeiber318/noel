class_name DienThoai
extends Control
## Điện thoại của Hạ An: chạy một đoạn tin nhắn, cho chọn câu trả lời, nghe tin thoại. Chữ lấy theo mã trong 09_CHU_VIET_ANH.csv.
## Đoạn tin là mảng các bước:
##   ["toi", mã]                              người kia gửi, có "Đang nhập…" trước
##   ["san", mã]                             tin đã có sẵn khi mở máy
##   ["nho", giờ]                            cuộc gọi nhỡ
##   ["chon", mã, mã...]                     người chơi chọn, một mã thì vẫn phải bấm
##   ["neu", {mã đã chọn: mã trả lời}]       sếp đáp tuỳ câu vừa chọn, không có thì bỏ qua
##   ["hong"]                                tin vừa gửi không đi được
##   ["anh", đường dẫn ảnh, mã chú thích]
##   ["ngap", giây]                          đang nhập rồi dừng, không gửi gì
##   ["dung", giây]                          im lặng
##   ["thoai", [mã...]]                      tin thoại, bấm nghe thì chạy phụ đề

signal phat_thoai(ma: String)
## Bấm vào ảnh trong khung chat.
signal bam_anh(anh: Texture2D)

const NEN := Color(0.055, 0.06, 0.07)
const RONG: float = 470.0
const CAO: float = 850.0

## Giây chờ cho mỗi chữ sếp gõ, và giới hạn mỗi tin.
@export var giay_moi_chu: float = 0.035
@export var cho_ngan: float = 0.7
@export var cho_dai: float = 2.6

## Màu và cỡ chữ, ứng dụng trên laptop đổi lại.
var o_nhan := Color(0.17, 0.18, 0.2)
var o_gui := Color(0.16, 0.3, 0.42)
var mau_chu := Color(0.91, 0.91, 0.89)
var mau_mo := Color(0.6, 0.62, 0.64)
var co_chu: int = 21
var rong_bong: float = 320.0

## Bấm vào tin thoại đã nghe thì nghe lại.
var nghe_lai := false
var da_chon: Dictionary[String, String] = {}
var _than := PanelContainer.new()
var _ten := Label.new()
var _gio := Label.new()
var _cuon := ScrollContainer.new()
var _cot := VBoxContainer.new()
var _nut := VBoxContainer.new()
var _nhac := Label.new()
var _nhanh := false
var _bam := false
var _lan_chon := ""
var _nghe: Tween


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false
	_dung()


func _unhandled_input(su_kien: InputEvent) -> void:
	if not visible or get_tree().paused:
		return
	if su_kien is InputEventKey and su_kien.pressed and not su_kien.echo:
		var so: int = su_kien.physical_keycode - KEY_1
		if so >= 0 and so < _nut.get_child_count():
			get_viewport().set_input_as_handled()
			(_nut.get_child(so) as Button).pressed.emit()
			return
	if su_kien.is_action_pressed(&"dung"):
		get_viewport().set_input_as_handled()
		_bam = true
		_nhanh = true


## Mở máy, chạy hết đoạn tin rồi đợi người chơi cất máy.
func chay(ten: String, gio: String, doan: Array) -> void:
	for con in _cot.get_children():
		_cot.remove_child(con)
		con.queue_free()
	_ten.text = tr(ten)
	_gio.text = gio
	_lan_chon = ""
	await _mo()
	for buoc: Array in doan:
		match buoc[0]:
			"toi": await _toi(buoc[1])
			"san": _bong(tr(buoc[1]), false)
			"nho": _bong("%s  %s" % [tr("mt_goi_nho"), buoc[1]], false, mau_mo)
			"neu":
				if buoc[1].has(_lan_chon):
					await _toi(buoc[1][_lan_chon])
			"chon": await _chon(buoc.slice(1))
			"hong": await _hong()
			"anh": await _anh(buoc[1], buoc[2])
			"dung": await _cho(buoc[1])
			"ngap": await _ngap(buoc[1])
			"thoai": await _tin_thoai(buoc[1])
	await _dong()


func _mo() -> void:
	visible = true
	_than.modulate.a = 0.0
	create_tween().tween_property(_than, "modulate:a", 1.0, 0.35)
	AmThanh.phat(self, "rung_may", -8.0)
	await _cho(1.3)


func _dong() -> void:
	await _doi_bam("dt_cat")
	var t := create_tween()
	t.tween_property(_than, "modulate:a", 0.0, 0.3)
	await t.finished
	visible = false


func dang_chon() -> bool:
	return visible and _nut.get_child_count() > 0


# ---------- Từng loại tin ----------
func _toi(ma: String) -> void:
	var chu := tr(ma)
	await _ngap(clampf(chu.length() * giay_moi_chu, cho_ngan, cho_dai))
	_bong(chu, false)
	AmThanh.phat(self, "tin_den", -12.0)
	await _cho(0.45)


func _ngap(giay: float) -> void:
	var dang := _bong(tr("sep_dang_nhap"), false, mau_mo)
	await _cho(giay)
	var hang: Node = dang
	while hang.get_parent() != _cot:
		hang = hang.get_parent()
	_cot.remove_child(hang)
	hang.queue_free()


func _chon(ds: Array) -> void:
	_nhac.text = ""
	_hien_chuot(true)
	for i in ds.size():
		var nut := Button.new()
		nut.text = "%d.  %s" % [i + 1, tr(ds[i])]
		nut.alignment = HORIZONTAL_ALIGNMENT_LEFT
		nut.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		nut.add_theme_font_size_override(&"font_size", co_chu)
		for kieu: StringName in [&"font_color", &"font_hover_color", &"font_pressed_color", &"font_focus_color"]:
			nut.add_theme_color_override(kieu, mau_chu)
		for kieu: Array in [[&"normal", o_gui], [&"hover", o_gui.lightened(0.15)], [&"pressed", o_gui.darkened(0.2)], [&"focus", Color(o_gui, 0.0)]]:
			nut.add_theme_stylebox_override(kieu[0], _o(kieu[1], 14))
		nut.pressed.connect(func() -> void:
			if _lan_chon.is_empty():
				_lan_chon = ds[i])
		_nut.add_child(nut)
	_lan_chon = ""
	_cuoi()
	while _lan_chon.is_empty():
		await get_tree().process_frame
	for con in _nut.get_children():
		_nut.remove_child(con)
		con.queue_free()
	da_chon[ds[0]] = _lan_chon
	_hien_chuot(false)
	_nhanh = false
	if not tr(_lan_chon).begins_with("("):  # "(Không trả lời)" thì không gửi gì
		await _gui(tr(_lan_chon))
	await _cho(0.6)


func _hong() -> void:
	var hang := _hang(true)
	var chu := _chu(tr("dt_dang_gui"), 16, mau_mo)
	hang.add_child(chu)
	_cuoi()
	await _cho(1.4)
	chu.text = tr("dt_gui_hong")
	chu.add_theme_color_override(&"font_color", Color(0.95, 0.36, 0.3))
	AmThanh.phat(self, "rung_may", -16.0)
	_cuoi()
	await _cho(0.8)


func _gui(chu: String) -> void:
	_bong(chu, true)


func _hien_chuot(co: bool) -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if co else Input.MOUSE_MODE_CAPTURED


func _anh(duong_dan: String, chu: String) -> void:
	await _ngap(cho_ngan)
	var hang := _hang(false)
	var cot := VBoxContainer.new()
	var hinh := TextureRect.new()
	hinh.texture = load(duong_dan)
	hinh.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	hinh.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	hinh.custom_minimum_size = Vector2(340, 227)
	hinh.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	hinh.gui_input.connect(func(su_kien: InputEvent) -> void:
		var bam := su_kien as InputEventMouseButton
		if bam and bam.pressed and bam.button_index == MOUSE_BUTTON_LEFT:
			bam_anh.emit(hinh.texture))
	cot.add_child(hinh)
	cot.add_child(_chu(tr(chu), 16, mau_mo))
	hang.add_child(cot)
	AmThanh.phat(self, "tin_den", -12.0)
	_cuoi()
	await _cho(1.6)


func _tin_thoai(ds: Array) -> void:
	var o := _bong("", false)
	var vach: Array[ColorRect] = []
	var hang := HBoxContainer.new()
	hang.add_theme_constant_override(&"separation", 3)
	hang.mouse_filter = Control.MOUSE_FILTER_IGNORE
	o.gui_input.connect(func(su_kien: InputEvent) -> void:
		var bam := su_kien as InputEventMouseButton
		if nghe_lai and bam and bam.pressed and bam.button_index == MOUSE_BUTTON_LEFT:
			ngung_nghe()
			_phat_tin(ds, vach))
	hang.add_child(_chu("▶  ", 20, mau_chu))
	for i in 34:
		var v := ColorRect.new()
		v.custom_minimum_size = Vector2(5, 6.0 + 24.0 * absf(sin(i * 1.7) * cos(i * 0.63)))
		v.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		v.color = mau_mo
		v.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hang.add_child(v)
		vach.append(v)
	o.add_child(hang)
	_cuoi()
	await _doi_bam("dt_nghe")
	await _phat_tin(ds, vach)


func ngung_nghe() -> void:
	if _nghe and _nghe.is_valid():
		_nghe.kill()


func _phat_tin(ds: Array, vach: Array[ColorRect]) -> void:
	for i in ds.size():
		phat_thoai.emit(ds[i])
		var giay := GiaoDien.giay_thoai(ds[i])
		_nghe = create_tween()
		_nghe.tween_method(func(t: float) -> void:
			for k in vach.size():
				vach[k].color = mau_chu if k < t * vach.size() else mau_mo, float(i) / ds.size(), (i + 1.0) / ds.size(), giay)
		await _nghe.finished


# ---------- Nhịp ----------
## Đợi, bấm E thì qua luôn tin này.
func _cho(giay: float) -> void:
	_nhac.text = tr("dt_bo_qua")
	_nhanh = false
	while giay > 0.0 and not _nhanh:
		giay -= get_process_delta_time()
		await get_tree().process_frame


func _doi_bam(ma: String) -> void:
	_nhac.text = tr(ma)
	_bam = false
	while not _bam:
		await get_tree().process_frame
	_bam = false
	_nhac.text = ""


# ---------- Dựng ----------
func _o(mau: Color, bo: int) -> StyleBoxFlat:
	var o := StyleBoxFlat.new()
	o.bg_color = mau
	o.set_corner_radius_all(bo)
	o.content_margin_left = 16
	o.content_margin_right = 16
	o.content_margin_top = 10
	o.content_margin_bottom = 10
	return o


func _chu(chu: String, co: int, mau: Color) -> Label:
	var l := Label.new()
	l.text = chu
	l.add_theme_font_size_override(&"font_size", co)
	l.add_theme_color_override(&"font_color", mau)
	return l


func _hang(gui: bool) -> PanelContainer:
	var o := PanelContainer.new()
	o.add_theme_stylebox_override(&"panel", _o(o_gui if gui else o_nhan, 16))
	o.size_flags_horizontal = Control.SIZE_SHRINK_END if gui else Control.SIZE_SHRINK_BEGIN
	_cot.add_child(o)
	return o


func _bong(chu: String, gui: bool, mau := Color.TRANSPARENT) -> PanelContainer:
	var o := _hang(gui)
	if not chu.is_empty():
		var l := _chu(chu, co_chu, mau_chu if mau == Color.TRANSPARENT else mau)
		var rong := l.get_theme_font(&"font").get_string_size(chu, HORIZONTAL_ALIGNMENT_LEFT, -1, co_chu).x
		if rong > rong_bong:
			l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			l.custom_minimum_size.x = rong_bong
		o.add_child(l)
	_cuoi()
	return o


## Cuộn xuống tin mới nhất, sau khi khung kịp tính lại chiều cao.
func _cuoi() -> void:
	for _i in 2:
		await get_tree().process_frame
	_cuon.scroll_vertical = int(_cuon.get_v_scroll_bar().max_value)


func _dung() -> void:
	var vo := _o(NEN, 34)
	vo.set_border_width_all(5)
	vo.border_color = Color(0.13, 0.135, 0.15)
	vo.set_content_margin_all(20)
	vo.shadow_color = Color(0, 0, 0, 0.7)
	vo.shadow_size = 40
	_than.add_theme_stylebox_override(&"panel", vo)
	add_child(_than)
	_than.set_anchors_preset(Control.PRESET_CENTER)
	_than.offset_left = -RONG / 2
	_than.offset_right = RONG / 2
	_than.offset_top = -CAO / 2
	_than.offset_bottom = CAO / 2
	var doc := VBoxContainer.new()
	doc.add_theme_constant_override(&"separation", 12)
	_than.add_child(doc)
	var dau := HBoxContainer.new()
	_ten.add_theme_font_size_override(&"font_size", 25)
	_ten.add_theme_color_override(&"font_color", mau_chu)
	_ten.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_gio.add_theme_font_size_override(&"font_size", 19)
	_gio.add_theme_color_override(&"font_color", mau_mo)
	dau.add_child(_ten)
	dau.add_child(_gio)
	doc.add_child(dau)
	doc.add_child(HSeparator.new())
	_cuon.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_cuon.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_cuon.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	_cot.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_cot.add_theme_constant_override(&"separation", 9)
	_cuon.add_child(_cot)
	doc.add_child(_cuon)
	_nut.add_theme_constant_override(&"separation", 8)
	doc.add_child(_nut)
	_nhac.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_nhac.add_theme_font_size_override(&"font_size", 17)
	_nhac.add_theme_color_override(&"font_color", mau_mo)
	doc.add_child(_nhac)
