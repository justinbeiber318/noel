class_name MayTinh
extends Control
## Màn hình laptop của Hạ An: trang quản lý bài viết, thông báo tin mới góc dưới, bấm vào thì mở chat.
## Nằm trong SubViewport của phong_tro.tscn.

signal da_mo_chat

const BAI: Array[Array] = [["mt_bai_1", "41"], ["mt_bai_2", "17"], ["mt_bai_3", "9"]]
const DEN := Color(0.12, 0.14, 0.17)
const MO := Color(0.46, 0.49, 0.54)

var chat := ChatMayTinh.new()
var thong_bao := Button.new()
var xem_anh := ColorRect.new()


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_dung_trang()
	_dung_thong_bao()
	add_child(chat)
	_dung_xem_anh()


func _chu(chu: String, co: int, mau: Color) -> Label:
	var l := Label.new()
	l.text = chu
	l.add_theme_font_size_override(&"font_size", co)
	l.add_theme_color_override(&"font_color", mau)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


func _nen(mau: Color, le: int = 0, bo: int = 0) -> StyleBoxFlat:
	var o := StyleBoxFlat.new()
	o.bg_color = mau
	o.set_content_margin_all(le)
	o.set_corner_radius_all(bo)
	return o


func _dung_trang() -> void:
	var cot := VBoxContainer.new()
	cot.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	cot.add_theme_constant_override(&"separation", 0)
	add_child(cot)
	var tab := PanelContainer.new()  # thanh trình duyệt
	tab.add_theme_stylebox_override(&"panel", _nen(Color(0.84, 0.86, 0.89), 9))
	var o_dia_chi := PanelContainer.new()
	o_dia_chi.add_theme_stylebox_override(&"panel", _nen(Color.WHITE, 7, 14))
	o_dia_chi.add_child(_chu("    toasoan.noibo / bai-viet", 15, MO))
	tab.add_child(o_dia_chi)
	cot.add_child(tab)
	var than := PanelContainer.new()
	than.size_flags_vertical = Control.SIZE_EXPAND_FILL
	than.add_theme_stylebox_override(&"panel", _nen(Color(0.96, 0.965, 0.97), 54))
	cot.add_child(than)
	var trang := VBoxContainer.new()
	trang.add_theme_constant_override(&"separation", 16)
	than.add_child(trang)
	trang.add_child(_chu(tr("mt_trang"), 38, DEN))
	trang.add_child(_chu(tr("mt_tac_gia"), 19, MO))
	_dong_bai(trang, tr("mt_bai"), tr("mt_luot"), 17, MO, Color(0.9, 0.91, 0.93))
	for b in BAI:
		_dong_bai(trang, tr(b[0]), b[1], 24, DEN, Color.WHITE)
	var gio := PanelContainer.new()  # thanh tác vụ
	gio.add_theme_stylebox_override(&"panel", _nen(Color(0.13, 0.15, 0.19), 9))
	var chu := _chu("11:07    24/12/2026  ", 16, Color(0.9, 0.92, 0.94))
	chu.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	gio.add_child(chu)
	cot.add_child(gio)


func _dong_bai(cha: Control, trai: String, phai: String, co: int, mau: Color, nen: Color) -> void:
	var o := PanelContainer.new()
	o.add_theme_stylebox_override(&"panel", _nen(nen, 16, 6))
	var hang := HBoxContainer.new()
	var ten := _chu(trai, co, mau)
	ten.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hang.add_child(ten)
	hang.add_child(_chu(phai, co, mau))
	o.add_child(hang)
	cha.add_child(o)


func _dung_thong_bao() -> void:
	thong_bao.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	thong_bao.offset_left = -452
	thong_bao.offset_right = -22
	thong_bao.offset_top = -196
	thong_bao.offset_bottom = -62
	thong_bao.focus_mode = Control.FOCUS_NONE
	for kieu: Array in [[&"normal", Color.WHITE], [&"hover", Color(0.9, 0.95, 1.0)], [&"pressed", Color(0.82, 0.9, 1.0)]]:
		var o := _nen(kieu[1], 0, 10)
		o.shadow_color = Color(0, 0, 0, 0.35)
		o.shadow_size = 14
		o.border_width_left = 7
		o.border_color = ChatMayTinh.XANH
		thong_bao.add_theme_stylebox_override(kieu[0], o)
	var cot := VBoxContainer.new()
	cot.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 18)
	cot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cot.add_child(_chu("%s   (5)" % tr("sep_ten"), 23, DEN))
	cot.add_child(_chu("%s (3)" % tr("mt_goi_nho"), 17, Color(0.8, 0.2, 0.2)))
	cot.add_child(_chu(tr("sep_01"), 19, MO))
	thong_bao.add_child(cot)
	thong_bao.pressed.connect(func() -> void:
		thong_bao.visible = false
		da_mo_chat.emit())
	add_child(thong_bao)


## Bấm ảnh trong chat thì phóng to kín màn hình laptop, bấm lần nữa thì đóng.
func _dung_xem_anh() -> void:
	xem_anh.color = Color(0.02, 0.02, 0.025, 0.96)
	xem_anh.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	xem_anh.visible = false
	var hinh := TextureRect.new()
	hinh.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 24)
	hinh.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	hinh.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	hinh.mouse_filter = Control.MOUSE_FILTER_IGNORE
	xem_anh.add_child(hinh)
	add_child(xem_anh)
	chat.bam_anh.connect(func(anh: Texture2D) -> void:
		hinh.texture = anh
		xem_anh.visible = true)
	xem_anh.gui_input.connect(func(su_kien: InputEvent) -> void:
		var bam := su_kien as InputEventMouseButton
		if bam and bam.pressed and bam.button_index == MOUSE_BUTTON_LEFT:
			xem_anh.visible = false)
