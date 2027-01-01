class_name KhungNgam
extends Control
## Khung ngắm của máy ảnh và tấm ảnh vừa chụp. Chỉ hiển thị.

const MAU := Color(0.92, 0.93, 0.9)
const MAU_NET := Color(1.0, 0.78, 0.36)

var may: MayAnh
## Mũi tên chỉ chỗ cần bước tới: x sang phải, y âm là tiến lên, tính bằng mét. ZERO là không hiện.
var mui_ten := Vector2.ZERO
## Vòng tròn cần đưa tâm máy vào, tính bằng điểm ảnh. INF là không hiện.
var vong := Vector2.INF
## Đã giữ được bao nhiêu phần, vẽ thành cung chạy quanh vòng.
var phan_giu: float = 0.0

var _huong_dan := GiaoDien._nhan(28)
var _bao := GiaoDien._nhan(28)
var _tam := PanelContainer.new()
var _hinh := TextureRect.new()
var _chop := ColorRect.new()
var _gio_bao: float = 0.0
## Lời dẫn của trò đang chơi trong ống kính, trống thì hiện hướng dẫn thường.
var _dan := ""
var _hien_tam: Tween


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_IGNORE
	_chop.color = Color(0.9, 0.95, 1.0, 0.0)
	_chop.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_chop.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(_chop)
	var vien := StyleBoxFlat.new()
	vien.bg_color = Color(0.86, 0.85, 0.81)
	vien.set_content_margin_all(12)
	vien.content_margin_bottom = 34
	vien.shadow_color = Color(0, 0, 0, 0.6)
	vien.shadow_size = 18
	_tam.add_theme_stylebox_override(&"panel", vien)
	_tam.mouse_filter = MOUSE_FILTER_IGNORE
	_hinh.custom_minimum_size = Vector2(510, 340)
	_hinh.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_hinh.mouse_filter = MOUSE_FILTER_IGNORE
	_tam.add_child(_hinh)
	add_child(_tam)
	_tam.visible = false
	for l: Label in [_huong_dan, _bao]:
		l.set_anchors_preset(PRESET_CENTER_BOTTOM)
		l.anchor_left = 0.2
		l.anchor_right = 0.8
		add_child(l)
	_huong_dan.anchor_top = 0.72
	_huong_dan.anchor_bottom = 0.76
	_bao.anchor_top = 0.64
	_bao.anchor_bottom = 0.69


func _process(delta: float) -> void:
	_gio_bao -= delta
	_bao.modulate.a = clampf(_gio_bao * 2.0, 0.0, 1.0)
	_huong_dan.visible = may != null and may.dang_giu and not may._dang_phoi and (SoTay.bang_chung.size() + SoTay.anh_phu.size() < 3 or _dan != "")
	_huong_dan.text = tr(_dan if _dan != "" else ("hd_phoi" if may != null and may.hai_che_do and may.phoi_dem else ("hd_ngam_tu" if may != null and may.tu_net else "hd_ngam")))
	queue_redraw()


func chi_dan(khoa: String) -> void:
	_dan = khoa


func bao(khoa: String) -> void:
	_bao.text = tr(khoa)
	_gio_bao = 2.2


## Cho xem tấm vừa chụp ở góc màn hình trong số giây cho trước.
## to: phóng to ra giữa màn hình, cho tấm có thứ phải nhìn kỹ.
func xem_tam(anh: Image, giay: float, to := false) -> void:
	if anh == null:
		return
	_hinh.texture = ImageTexture.create_from_image(anh)
	_tam.visible = true
	_tam.reset_size()
	_tam.pivot_offset = _tam.size * 0.5
	_tam.rotation = randf_range(-0.04, 0.02)
	_tam.scale = Vector2.ONE * (minf(size.y * 0.62 / _tam.size.y, size.x * 0.6 / _tam.size.x) if to else 1.0)
	var cho := (size - _tam.size) * 0.5 - Vector2(0, size.y * 0.05) if to else size - _tam.size - Vector2(56, 60)
	_tam.position = cho + Vector2(0, 60)
	_tam.modulate.a = 0.0
	if _hien_tam:
		_hien_tam.kill()
	_hien_tam = create_tween()
	_hien_tam.tween_property(_tam, "modulate:a", 1.0, 0.18)
	_hien_tam.parallel().tween_property(_tam, "position", cho, 0.3).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	_hien_tam.tween_interval(giay)
	_hien_tam.tween_property(_tam, "modulate:a", 0.0, 0.4)
	_hien_tam.tween_callback(_tam.hide)


func cat_tam() -> void:
	_tam.visible = false


func chop() -> void:
	if CaiDat.giam_nhap_nhay:
		return
	_chop.color.a = 0.32
	create_tween().tween_property(_chop, "color:a", 0.0, 0.22)


func _draw() -> void:
	if may == null or not may.dang_giu:
		return
	var k := MayAnh.khung(size)
	var o := Rect2(k.position * size, k.size * size)
	var toi := Color(0.01, 0.012, 0.018, 0.8)
	draw_rect(Rect2(0, 0, size.x, o.position.y), toi)
	draw_rect(Rect2(0, o.end.y, size.x, size.y - o.end.y), toi)
	draw_rect(Rect2(0, o.position.y, o.position.x, o.size.y), toi)
	draw_rect(Rect2(o.end.x, o.position.y, size.x - o.end.x, o.size.y), toi)
	draw_rect(o, Color(MAU, 0.25), false, 1.5)
	_goc(o.grow(-26), 46, Color(MAU, 0.75))
	# Ngoặc giữa: khép lại và vàng lên khi thứ ở giữa đã nét
	var giua := o.get_center()
	var co := Vector2(150, 100) if may.giua_net else Vector2(182, 124)
	var mau := MAU_NET if may.giua_net else Color(MAU, 0.6)
	if not may.khoa_chup:
		_goc(Rect2(giua - co * 0.5, co), 22, mau)
	if may.co_bang_chung:
		draw_circle(giua + Vector2(0, co.y * 0.5 + 16), 5.0, mau)
	else:
		draw_circle(giua, 5.0, MAU_NET)
	if mui_ten != Vector2.ZERO:
		_ve_mui_ten(giua)
	if vong != Vector2.INF:
		_ve_vong(giua)
	if not may.tu_net and not may.khoa_chup:
		_thuoc_net(Vector2(o.end.x - 84, giua.y), o.size.y * 0.5)
	if may.phan_phoi > 0.0:
		draw_arc(giua, 64.0, 0.0, TAU, 64, Color(0, 0, 0, 0.5), 9.0, true)
		draw_arc(giua, 64.0, -PI * 0.5, -PI * 0.5 + TAU * may.phan_phoi, 64, MAU_NET, 6.0, true)
	if may.hai_che_do:
		_che_do(o.position + Vector2(46, 70))
	_pin(Vector2(o.end.x - 128, o.position.y + 44))


## Tên chế độ đang dùng ở góc trái, kèm phím đổi nếu đổi được.
func _che_do(cho: Vector2) -> void:
	var phong := get_theme_default_font()
	var ten := tr("ma_phoi" if may.phoi_dem else "ma_thuong").to_upper()
	draw_string(phong, cho, ten, HORIZONTAL_ALIGNMENT_LEFT, -1, 24, MAU_NET if may.phoi_dem else MAU)
	if not may.khoa_che_do:
		draw_string(phong, cho + Vector2(0, 30), "[Q] " + tr("ma_thuong" if may.phoi_dem else "ma_phoi"), HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color(MAU, 0.65))


func _ve_mui_ten(giua: Vector2) -> void:
	var h := mui_ten.normalized()
	var ngang := h.orthogonal()
	var nhip := 10.0 * sin(Time.get_ticks_msec() * 0.006)
	var dau := giua + h * (120.0 + nhip)
	var hinh := PackedVector2Array([dau, dau - h * 52 + ngang * 40, dau - h * 52 + ngang * 15, giua + h * (26.0 + nhip) + ngang * 15,
		giua + h * (26.0 + nhip) - ngang * 15, dau - h * 52 - ngang * 15, dau - h * 52 - ngang * 40])
	draw_colored_polygon(hinh, Color(MAU_NET, 0.9))
	hinh.append(hinh[0])
	draw_polyline(hinh, Color(0, 0, 0, 0.6), 3.0, true)


func _ve_vong(giua: Vector2) -> void:
	var r := 34.0
	var toi := vong - giua
	if toi.length() > r + 14.0:
		draw_line(giua + toi.normalized() * 12.0, vong - toi.normalized() * r, Color(MAU_NET, 0.6), 3.0, true)
	draw_arc(vong, r, 0.0, TAU, 48, Color(0, 0, 0, 0.6), 9.0, true)
	draw_arc(vong, r, 0.0, TAU, 48, MAU_NET, 4.0, true)
	if phan_giu > 0.0:
		draw_arc(vong, r + 10.0, -PI * 0.5, -PI * 0.5 + TAU * phan_giu, 48, MAU, 7.0, true)


func _goc(o: Rect2, dai: float, mau: Color) -> void:
	for x: int in [0, 1]:
		for y: int in [0, 1]:
			var g := o.position + o.size * Vector2(x, y)
			draw_line(g, g + Vector2(dai * (1 - 2 * x), 0), mau, 3.0)
			draw_line(g, g + Vector2(0, dai * (1 - 2 * y)), mau, 3.0)


func _thuoc_net(giua: Vector2, cao: float) -> void:
	var phong := get_theme_default_font()
	draw_line(giua - Vector2(0, cao * 0.5), giua + Vector2(0, cao * 0.5), Color(MAU, 0.35), 2.0)
	for m: float in [0.5, 0.7, 1.0, 1.5, 3.0, 12.0]:
		var y := _y_net(m, giua.y, cao)
		draw_line(Vector2(giua.x - 8, y), Vector2(giua.x, y), Color(MAU, 0.6), 2.0)
		draw_string(phong, Vector2(giua.x + 10, y + 7), "∞" if m > 10.0 else ("%.1f" % m).replace(".", ","), HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color(MAU, 0.6))
	var tai := _y_net(may.net, giua.y, cao)
	draw_colored_polygon(PackedVector2Array([Vector2(giua.x - 12, tai), Vector2(giua.x - 28, tai - 9), Vector2(giua.x - 28, tai + 9)]), MAU_NET)


func _y_net(m: float, giua: float, cao: float) -> float:
	return giua + cao * (inverse_lerp(1.0 / MayAnh.NET_XA, 1.0 / MayAnh.NET_GAN, 1.0 / m) - 0.5)


func _pin(cho: Vector2) -> void:
	var mau := MAU_NET if SoTay.pin < 0.26 else Color(MAU, 0.8)
	draw_rect(Rect2(cho, Vector2(62, 28)), mau, false, 2.5)
	draw_rect(Rect2(cho + Vector2(63, 8), Vector2(5, 12)), mau)
	for i in ceili(SoTay.pin * 4.0 - 0.01):
		draw_rect(Rect2(cho + Vector2(5 + i * 13.5, 5), Vector2(11, 18)), mau)
	if SoTay.pin_du > 0:
		draw_string(get_theme_default_font(), cho + Vector2(-44, 23), "+%d" % SoTay.pin_du, HORIZONTAL_ALIGNMENT_LEFT, -1, 22, mau)
