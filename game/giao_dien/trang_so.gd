class_name TrangSo
extends Control
## Cuốn sổ tay: trang đầu là sổ chi tiêu, các trang sau dán ảnh bằng chứng và ghi chú, cuối là ảnh trong máy.

signal dong

const PHONG: Font = preload("res://giao_dien/font/PatrickHand-Regular.ttf")
const GIAY: Texture2D = preload("res://models/tu_dung/anh/giay_so.png")
const CO_TRANG := Vector2(760, 900)
const MUC := Color(0.12, 0.13, 0.24)
const MUC_MOI := Color(0.07, 0.06, 0.07)
## Khoản, số tiền, đã trả chưa. Viện phí và tiền phòng khớp với hai tờ giấy trong phòng trọ (cong_cu/tao_anh_phong.py).
const CHI: Array[Array] = [["so_vien_phi", "14.600.000", false], ["so_phong", "2.114.000", false], ["so_thuoc", "1.850.000", true], ["so_cho_minh", "", false]]

var _so := Control.new()
var _doi: int = 0


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_IGNORE
	visible = false
	var nen := ColorRect.new()
	nen.color = Color(0.01, 0.012, 0.02, 0.82)
	nen.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	nen.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(nen)
	add_child(_so)
	resized.connect(_can_giua)


## Có dòng mới thì mở đúng trang đó, không thì mở trang chi tiêu.
func mo() -> void:
	_doi = 0
	if not SoTay.chua_xem.is_empty():
		var ma := SoTay.chua_xem[0]
		if ma in SoTay.MA_PHU:
			_doi = floori((_trang_phu_dau() + floori(SoTay.MA_PHU.find(ma) / 6.0)) / 2.0)
		else:
			_doi = _doi_cua(SoTay.bang_chung.keys().find(ma))
	visible = true
	_ve()


func _unhandled_input(su_kien: InputEvent) -> void:
	if not visible:
		return
	if su_kien.is_action_pressed(&"so_tay") or su_kien.is_action_pressed(&"dung") or su_kien.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		visible = false
		dong.emit()
	elif su_kien.is_action_pressed(&"phai") or su_kien.is_action_pressed(&"trai"):
		get_viewport().set_input_as_handled()
		lat(1 if su_kien.is_action_pressed(&"phai") else -1)


func lat(buoc: int) -> void:
	var moi := clampi(_doi + buoc, 0, _so_doi() - 1)
	if moi == _doi:
		return
	_doi = moi
	AmThanh.phat(self, "giay", -12.0, 0.08)
	_ve()


## Trang 0 là chi tiêu, trang 1 trở đi mỗi trang hai bằng chứng, trang cuối là ảnh trong máy.
func _so_trang() -> int:
	return _trang_phu_dau() + 1 + (2 if not SoTay.anh_phu.is_empty() else 0)


## Trang đầu của ảnh phụ. Chưa có tấm nào thì chưa có hai trang này.
func _trang_phu_dau() -> int:
	return 1 + maxi(1, ceili(SoTay.bang_chung.size() / 2.0))


func _so_doi() -> int:
	return ceili(_so_trang() / 2.0)


func _doi_cua(thu_tu: int) -> int:
	return floori((1 + floori(maxi(0, thu_tu) / 2.0)) / 2.0)


func _can_giua() -> void:
	var ti := minf(1.0, minf(size.x / 1640.0, size.y / 1040.0))
	_so.scale = Vector2(ti, ti)
	_so.position = (size - Vector2(CO_TRANG.x * 2.0, CO_TRANG.y + 50.0) * ti) * 0.5


func _ve() -> void:
	for c in _so.get_children():
		c.queue_free()
	_can_giua()
	var bia := ColorRect.new()
	bia.color = Color(0.09, 0.065, 0.05)
	bia.position = Vector2(-16, -14)
	bia.size = Vector2(CO_TRANG.x * 2.0 + 32, CO_TRANG.y + 28)
	_so.add_child(bia)
	for ben: int in [0, 1]:
		var trang := Control.new()
		trang.position = Vector2(CO_TRANG.x * ben, 0)
		trang.size = CO_TRANG
		_so.add_child(trang)
		var giay := TextureRect.new()
		giay.texture = GIAY
		giay.flip_h = ben == 0 and _doi > 0
		trang.add_child(giay)
		var so_trang := _doi * 2 + ben
		if so_trang == 0:
			_trang_chi(trang)
		elif so_trang < _trang_phu_dau():
			_trang_bang_chung(trang, so_trang - 1)
		elif so_trang < _so_trang() - 1:
			_trang_phu(trang, so_trang - _trang_phu_dau())
		elif so_trang == _so_trang() - 1:
			_trang_anh(trang)
	var gay := TextureRect.new()  # bóng ở gáy sổ
	var doc := GradientTexture2D.new()
	doc.gradient = Gradient.new()
	doc.gradient.offsets = PackedFloat32Array([0.0, 0.5, 1.0])
	doc.gradient.colors = PackedColorArray([Color(0, 0, 0, 0), Color(0, 0, 0, 0.42), Color(0, 0, 0, 0)])
	gay.texture = doc
	gay.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	gay.position = Vector2(CO_TRANG.x - 60, 0)
	gay.size = Vector2(120, CO_TRANG.y)
	_so.add_child(gay)
	var lat_chu := GiaoDien._nhan(20)
	lat_chu.text = "%s   ·   %d/%d" % [tr("so_lat_trang"), _doi + 1, _so_doi()]
	lat_chu.position = Vector2(0, CO_TRANG.y + 22)
	lat_chu.size = Vector2(CO_TRANG.x * 2.0, 30)
	_so.add_child(lat_chu)


func _chu(cha: Control, chu: String, cho: Vector2, co: int, mau := MUC, rong: float = 640.0) -> RichTextLabel:
	var l := RichTextLabel.new()
	l.bbcode_enabled = true
	l.scroll_active = false
	l.fit_content = true
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.mouse_filter = MOUSE_FILTER_IGNORE
	l.add_theme_font_override(&"normal_font", PHONG)
	l.add_theme_font_size_override(&"normal_font_size", co)
	l.add_theme_color_override(&"default_color", mau)
	l.add_theme_constant_override(&"line_separation", -4)
	l.position = cho
	l.size = Vector2(rong, 10)
	l.text = chu
	cha.add_child(l)
	return l


func _trang_chi(trang: Control) -> void:
	_chu(trang, tr("so_tieu_de"), Vector2(100, 40), 44)
	for i in CHI.size():
		var y := 164.0 + i * 76.0
		var gach: bool = CHI[i][2]
		_chu(trang, ("[s]%s[/s]" if gach else "%s") % tr(CHI[i][0]), Vector2(100, y), 36, Color(MUC, 0.6) if gach else MUC, 360)
		if CHI[i][1] == "":
			var ke := ColorRect.new()  # ô "cho mình" luôn bỏ trống
			ke.color = Color(MUC, 0.5)
			ke.position = Vector2(480, y + 40)
			ke.size = Vector2(190, 2)
			trang.add_child(ke)
		else:
			_chu(trang, ("[right][s]%s[/s][/right]" if gach else "[right]%s[/right]") % CHI[i][1], Vector2(430, y), 36, Color(MUC, 0.6) if gach else MUC, 250)
	_chu(trang, tr("so_dong_dau"), Vector2(100, 560), 40)


func _trang_bang_chung(trang: Control, thu_tu_trang: int) -> void:
	var ds := SoTay.bang_chung.keys()
	if ds.is_empty():
		_chu(trang, tr("so_trong"), Vector2(100, 130), 36, Color(MUC, 0.6))
	for i in 2:
		var k := thu_tu_trang * 2 + i
		if k < ds.size():
			_mot_bang_chung(trang, ds[k], Vector2(100, 40 + i * 430))


func _mot_bang_chung(trang: Control, ma: StringName, cho: Vector2) -> void:
	var xe := RandomNumberGenerator.new()  # mỗi tấm nghiêng một kiểu, mở lần nào cũng như cũ
	xe.seed = hash(ma)
	_dan_anh(trang, SoTay.anh.get(ma), cho + Vector2(xe.randf_range(0, 90), 0), Vector2(408, 272), xe.randf_range(-0.035, 0.035))
	var dau := tr(SoTay.khoa_chu(ma, false)) if SoTay.co_chu(ma, false) else ""
	var chu_cho := cho + Vector2(0, 300)
	if not SoTay.bang_chung[ma]:
		_chu(trang, dau, chu_cho, 32, MUC, 600)
	else:
		if dau != "":
			_chu(trang, "[s]%s[/s]" % dau, chu_cho, 28, Color(MUC, 0.68), 600)
			chu_cho.y += 38 if PHONG.get_string_size(dau, HORIZONTAL_ALIGNMENT_LEFT, -1, 28).x < 590.0 else 72
		var moi := _chu(trang, tr(SoTay.khoa_chu(ma, true)), chu_cho, 34, MUC_MOI, 600)
		if ma in SoTay.chua_xem:  # dòng mới viết ra trước mắt
			moi.visible_ratio = 0.0
			create_tween().tween_property(moi, "visible_ratio", 1.0, 1.6).set_delay(0.6)
	SoTay.chua_xem.erase(ma)


## Sáu ô mỗi trang: trang đầu là nhà bây giờ, trang sau là trại năm 2006. Ô chưa chụp thì để trống.
func _trang_phu(trang: Control, nua: int) -> void:
	_chu(trang, "%s   %d/%d" % [tr("so_phu_1" if nua == 0 else "so_phu_2"), SoTay.MA_PHU.slice(nua * 6, nua * 6 + 6).filter(SoTay.co).size(), 6], Vector2(100, 40), 36)
	for i in 6:
		var ma := SoTay.MA_PHU[nua * 6 + i]
		var cho := Vector2(94 + (i % 2) * 318, 112 + floori(i / 2.0) * 262)
		if not ma in SoTay.anh_phu:
			var o := ReferenceRect.new()
			o.editor_only = false
			o.border_color = Color(MUC, 0.28)
			o.border_width = 2.0
			o.position = cho + Vector2(8, 8)
			o.size = Vector2(240, 160)
			trang.add_child(o)
			_chu(trang, "?", cho + Vector2(118, 54), 48, Color(MUC, 0.35), 60)
			continue
		_dan_anh(trang, SoTay.anh.get(ma), cho, Vector2(240, 160), 0.014 * (1 if i % 3 == 0 else -1))
		_chu(trang, tr(ma), cho + Vector2(4, 178), 24, MUC, 290)
		SoTay.chua_xem.erase(ma)


func _trang_anh(trang: Control) -> void:
	_chu(trang, tr("so_anh_may"), Vector2(100, 40), 40)
	if SoTay.anh_tam.is_empty():
		_chu(trang, tr("so_trong"), Vector2(100, 130), 36, Color(MUC, 0.6))
	for i in SoTay.anh_tam.size():
		_dan_anh(trang, SoTay.anh_tam[i], Vector2(94 + (i % 2) * 318, 130 + floori(i / 2.0) * 244), Vector2(294, 196), 0.012 * (1 if i % 3 == 0 else -1))


func _dan_anh(trang: Control, anh: Texture2D, cho: Vector2, co: Vector2, nghieng: float) -> void:
	var vien := ColorRect.new()
	vien.color = Color(0.9, 0.89, 0.85)
	vien.position = cho
	vien.size = co + Vector2(16, 16)
	vien.pivot_offset = vien.size * 0.5
	vien.rotation = nghieng
	trang.add_child(vien)
	var hinh := TextureRect.new()
	hinh.texture = anh
	hinh.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	hinh.position = Vector2(8, 8)
	hinh.size = co
	vien.add_child(hinh)
	if anh == null:  # mất file ảnh thì để ô xám, ghi chú vẫn còn
		var xam := ColorRect.new()
		xam.color = Color(0.3, 0.3, 0.3)
		xam.position = Vector2(8, 8)
		xam.size = co
		vien.add_child(xam)
	var bang := ColorRect.new()
	bang.color = Color(0.86, 0.8, 0.6, 0.72)
	bang.size = Vector2(92, 26)
	bang.position = Vector2(vien.size.x * 0.5 - 46, -14)
	bang.rotation = -nghieng * 1.8
	vien.add_child(bang)
