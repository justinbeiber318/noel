class_name ChatMayTinh
extends DienThoai
## Ứng dụng nhắn tin trên laptop, kiểu máy tính để bàn: cột người liên hệ bên trái, khung chat bên phải.
## Bố cục quen mắt nhưng tên và biểu tượng đều hư cấu.

signal bam_lien_he(ma: String)

const XANH := Color(0.0, 0.38, 0.83)
const DEN := Color(0.07, 0.12, 0.2)
const VIEN := Color(0.84, 0.87, 0.9)
## [mã tên, mã tin cuối, giờ, số tin chưa đọc, màu avatar]
const LIEN_HE: Array[Array] = [
	["sep_ten", "sep_02", "11:06", 5, Color(0.2, 0.28, 0.42)],
	["mt_nhom", "mt_nhom_1", "10:40", 0, Color(0.2, 0.55, 0.45)],
	["mt_chu_tro", "mt_chu_tro_1", "08:15", 1, Color(0.75, 0.45, 0.2)],
	["dt_me", "", "", 0, Color(0.72, 0.3, 0.38)],
]

var _lien_he: Dictionary[String, Button] = {}
var _tin_cuoi: Dictionary[String, Label] = {}
var _so_moi: Dictionary[String, Label] = {}
var _o_nhap := Label.new()
var _mat_tren := PanelContainer.new()
var _dang_voi := ""
var _lich_su: Dictionary[String, Array] = {}  # tên -> [giờ, các dòng tin]


func _init() -> void:
	o_nhan = Color.WHITE
	o_gui = Color(0.83, 0.91, 1.0)
	mau_chu = DEN
	mau_mo = Color(0.42, 0.48, 0.56)
	co_chu = 19
	rong_bong = 460.0


func chay(ten: String, gio: String, doan: Array) -> void:
	_chuyen_sang(ten, gio)
	await super(ten, gio, doan)


## Cất các dòng tin đang hiện, đổi tên và ảnh ở đầu khung.
func _chuyen_sang(ten: String, gio: String) -> void:
	if _dang_voi != "":
		_lich_su[_dang_voi] = [_gio.text, _cot.get_children()]
		for con in _cot.get_children():
			_cot.remove_child(con)
	_dang_voi = ten
	_ten.text = tr(ten)
	_gio.text = gio
	_so_moi[ten].get_parent().visible = false
	for ma in _lien_he:
		_lien_he[ma].add_theme_stylebox_override(&"normal", _o(Color(0.87, 0.93, 1.0) if ma == ten else Color.WHITE, 0))
	for con in _mat_tren.get_children():
		con.queue_free()
	_mat_tren.add_child(_mat(ten, 46))


## Đọc xong thì bấm tên ai cũng mở lại được tin cũ của người đó, bấm vào tin thoại thì nghe lại.
func cho_xem_lai() -> void:
	nghe_lai = true
	if not bam_lien_he.is_connected(xem_lai):
		bam_lien_he.connect(xem_lai)
	_nhac.text = tr("mt_roi")
	_cuoi()


func thoi_xem() -> void:
	_nhac.text = ""
	ngung_nghe()


func xem_lai(ten: String) -> void:
	if ten == _dang_voi:
		return
	ngung_nghe()
	var cu: Array = _lich_su.get(ten, [])
	_chuyen_sang(ten, cu[0] if not cu.is_empty() else tr("mt_hom_nay"))
	if cu.is_empty():
		_bong(_tin_cuoi[ten].text, false)
	else:
		for con: Node in cu[1]:
			_cot.add_child(con)
	_cuoi()


func _exit_tree() -> void:
	for ten in _lich_su:
		for con: Variant in _lich_su[ten][1]:
			if is_instance_valid(con) and (con as Node).get_parent() == null:
				(con as Node).queue_free()


## Có tin mới từ người khác: đẩy số chưa đọc và cho dòng đó sáng lên.
func tin_moi(ma: String, chu: String) -> void:
	_tin_cuoi[ma].text = chu
	_so_moi[ma].text = "1"
	_so_moi[ma].get_parent().visible = true
	_lien_he[ma].get_parent().move_child(_lien_he[ma], 1)  # dưới ô tìm kiếm
	AmThanh.phat(self, "tin_den", -8.0)
	_nhac.text = tr("mt_bam_me")
	var t := _lien_he[ma].create_tween().set_loops(4)
	t.tween_property(_lien_he[ma], "modulate", Color(0.82, 0.9, 1.0), 0.45)
	t.tween_property(_lien_he[ma], "modulate", Color.WHITE, 0.45)


func _mo() -> void:
	visible = true
	await _cho(0.5)


func _dong() -> void:
	_nhac.text = ""


func _hien_chuot(_co: bool) -> void:
	pass  # ngồi trước laptop thì lúc nào cũng có chuột


## Chữ chạy trong ô nhập rồi mới gửi.
func _gui(chu: String) -> void:
	_o_nhap.add_theme_color_override(&"font_color", mau_chu)
	_nhanh = false
	for i in chu.length():
		if _nhanh:
			break
		_o_nhap.text = chu.left(i + 1)
		if i % 2 == 0 and chu[i] != " ":
			AmThanh.phat(self, "go_phim", -20.0, 0.15)
		await get_tree().create_timer(randf_range(0.025, 0.07), false).timeout
	_bong(chu, true)
	_o_nhap.text = tr("mt_nhap")
	_o_nhap.add_theme_color_override(&"font_color", mau_mo)


func _toi(ma: String) -> void:
	await super(ma)
	_tin_cuoi[_dang_voi].text = tr(ma)


func _hang(gui: bool) -> PanelContainer:
	var o := super(gui)
	if gui:
		return o
	var hang := HBoxContainer.new()
	hang.add_theme_constant_override(&"separation", 10)
	_cot.remove_child(o)
	hang.add_child(_mat(_dang_voi, 38))
	hang.add_child(o)
	_cot.add_child(hang)
	return o


# ---------- Dựng ----------
func _mat(ten: String, co: float) -> Control:
	var o := PanelContainer.new()
	var mau := Color.GRAY
	for l in LIEN_HE:
		if l[0] == ten:
			mau = l[4]
	var kieu := _o(mau, int(co))
	kieu.set_content_margin_all(0)
	o.add_theme_stylebox_override(&"panel", kieu)
	o.custom_minimum_size = Vector2(co, co)
	o.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	o.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var chu := _chu(tr(ten).get_slice(" ", tr(ten).get_slice_count(" ") - 1).left(1).to_upper(), int(co * 0.45), Color.WHITE)
	chu.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	o.add_child(chu)
	return o


func _nen(mau: Color, le: int = 0) -> StyleBoxFlat:
	var o := StyleBoxFlat.new()
	o.bg_color = mau
	o.set_content_margin_all(le)
	return o


func _dong_lien_he(l: Array) -> Button:
	var nut := Button.new()
	nut.custom_minimum_size.y = 74
	nut.focus_mode = Control.FOCUS_NONE
	for kieu: Array in [[&"normal", Color.WHITE], [&"hover", Color(0.94, 0.96, 0.98)], [&"pressed", Color(0.87, 0.93, 1.0)]]:
		nut.add_theme_stylebox_override(kieu[0], _o(kieu[1], 0))
	nut.pressed.connect(func() -> void: bam_lien_he.emit(l[0]))
	var hang := HBoxContainer.new()
	hang.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 13)
	hang.add_theme_constant_override(&"separation", 11)
	hang.add_child(_mat(l[0], 46))
	var cot := VBoxContainer.new()
	cot.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cot.add_theme_constant_override(&"separation", 0)
	cot.add_child(_chu(tr(l[0]), 17, DEN))
	var cuoi := _chu(tr(l[1]) if l[1] != "" else "", 14, mau_mo)
	cuoi.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	cot.add_child(cuoi)
	hang.add_child(cot)
	var phai := VBoxContainer.new()
	phai.add_child(_chu(l[2], 13, mau_mo))
	var o_so := PanelContainer.new()
	var do_ := _o(Color(0.85, 0.2, 0.2), 10)
	do_.set_content_margin_all(1)
	do_.content_margin_left = 7
	do_.content_margin_right = 7
	o_so.add_theme_stylebox_override(&"panel", do_)
	o_so.size_flags_horizontal = Control.SIZE_SHRINK_END
	var so := _chu(str(l[3]), 13, Color.WHITE)
	o_so.add_child(so)
	o_so.visible = l[3] > 0
	phai.add_child(o_so)
	hang.add_child(phai)
	nut.add_child(hang)
	for c: Control in hang.find_children("*", "Control", true, false) + [hang]:
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_lien_he[l[0]] = nut
	_tin_cuoi[l[0]] = cuoi
	_so_moi[l[0]] = so
	return nut


func _dung() -> void:
	_than.add_theme_stylebox_override(&"panel", _nen(Color.WHITE))
	add_child(_than)
	_than.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var ngang := HBoxContainer.new()
	ngang.add_theme_constant_override(&"separation", 0)
	_than.add_child(ngang)
	# Thanh xanh ngoài cùng
	var thanh := PanelContainer.new()
	thanh.custom_minimum_size.x = 62
	thanh.add_theme_stylebox_override(&"panel", _nen(XANH, 9))
	var bieu := VBoxContainer.new()
	bieu.add_theme_constant_override(&"separation", 22)
	bieu.add_child(_chu("", 4, Color.WHITE))
	for i in 5:
		var o := Panel.new()
		o.custom_minimum_size = Vector2(44, 44) if i == 0 else Vector2(28, 24)
		o.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		o.add_theme_stylebox_override(&"panel", _o(Color(0.93, 0.8, 0.72) if i == 0 else Color(1, 1, 1, 0.95 if i == 1 else 0.5), 22 if i == 0 else 7))
		bieu.add_child(o)
	thanh.add_child(bieu)
	ngang.add_child(thanh)
	# Danh sách người liên hệ
	var trai := VBoxContainer.new()
	trai.custom_minimum_size.x = 316
	trai.add_theme_constant_override(&"separation", 0)
	var tim := PanelContainer.new()
	tim.add_theme_stylebox_override(&"panel", _nen(Color.WHITE, 14))
	var o_tim := PanelContainer.new()
	var kieu_tim := _o(Color(0.92, 0.93, 0.95), 7)
	kieu_tim.content_margin_top = 6
	kieu_tim.content_margin_bottom = 6
	o_tim.add_theme_stylebox_override(&"panel", kieu_tim)
	o_tim.add_child(_chu(tr("mt_tim"), 15, mau_mo))
	tim.add_child(o_tim)
	trai.add_child(tim)
	for l in LIEN_HE:
		trai.add_child(_dong_lien_he(l))
	ngang.add_child(trai)
	var vach := ColorRect.new()
	vach.color = VIEN
	vach.custom_minimum_size.x = 1
	ngang.add_child(vach)
	# Khung chat
	var phai := VBoxContainer.new()
	phai.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	phai.add_theme_constant_override(&"separation", 0)
	ngang.add_child(phai)
	var dau := PanelContainer.new()
	dau.add_theme_stylebox_override(&"panel", _nen(Color.WHITE, 11))
	var hang := HBoxContainer.new()
	hang.add_theme_constant_override(&"separation", 12)
	_mat_tren.add_theme_stylebox_override(&"panel", StyleBoxEmpty.new())
	hang.add_child(_mat_tren)
	_ten.add_theme_font_size_override(&"font_size", 22)
	_ten.add_theme_color_override(&"font_color", DEN)
	_ten.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_gio.add_theme_font_size_override(&"font_size", 15)
	_gio.add_theme_color_override(&"font_color", mau_mo)
	hang.add_child(_ten)
	hang.add_child(_gio)
	dau.add_child(hang)
	phai.add_child(dau)
	var nen := PanelContainer.new()
	nen.add_theme_stylebox_override(&"panel", _nen(Color(0.91, 0.93, 0.95), 16))
	nen.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_cuon.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_cuon.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	_cot.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_cot.add_theme_constant_override(&"separation", 7)
	_cuon.add_child(_cot)
	nen.add_child(_cuon)
	phai.add_child(nen)
	var duoi := PanelContainer.new()
	duoi.add_theme_stylebox_override(&"panel", _nen(Color.WHITE, 12))
	var cot := VBoxContainer.new()
	_nut.add_theme_constant_override(&"separation", 6)
	cot.add_child(_nut)
	var nhap := HBoxContainer.new()
	_o_nhap.text = tr("mt_nhap")
	_o_nhap.add_theme_font_size_override(&"font_size", 18)
	_o_nhap.add_theme_color_override(&"font_color", mau_mo)
	_o_nhap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_o_nhap.clip_text = true
	nhap.add_child(_o_nhap)
	_nhac.add_theme_font_size_override(&"font_size", 19)
	_nhac.add_theme_color_override(&"font_color", XANH)
	nhap.add_child(_nhac)
	cot.add_child(nhap)
	duoi.add_child(cot)
	phai.add_child(duoi)
