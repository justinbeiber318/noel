class_name ManTieuDe
extends Control
## Màn hình đầu: nhà ông Lâm trong đêm, một ô cửa sáng, bóng bốn đứa trẻ trên tuyết mà không có ai đứng đó.
## Mặt nạ gỗ hiện dần trong trời, ngoái theo con chuột. Poster và icon chụp từ chính cảnh này (cong_cu/chup_poster.gd).

const NHA := "res://canh/nha_ong_lam.tscn"
const PHONG_TRO := "res://canh/phong_tro.tscn"
## Những phần của nhà ông Lâm dùng làm phông, còn lại (kịch bản, người chơi, trại cháy…) bỏ.
const GIU: Array[String] = ["MoiTruong", "Trang", "Chung", "NhaBayGio", "Ngoai", "BienLam", "VungCao", "TuyetRoi", "CuaTruoc", "SanTruoc"]
const VANG := Color(1.0, 0.7, 0.28)
const CAY := Vector3(-5.9, 0.0, 2.5)
const MAU_BONG: Dictionary[String, Color] = {"bong_do": Color(1, 0.07, 0.04), "bong_xanh": Color(0.06, 0.9, 0.24), "bong_vang": Color(1, 0.55, 0.14)}
const GIAY := Color(0.88, 0.85, 0.8)

@export var mat_may := Vector3(-7.2, 1.75, 7.6)
@export var nhin_may := Vector3(-2.4, 2.75, 0.0)
@export var fov_may: float = 58.0
## Giây im lặng trước khi gương mặt hiện ra.
@export var cho_hien: float = 2.5
## Giây giữ màn đen ghi lời hư cấu; sau giây đầu bấm phím bất kỳ là qua.
@export var giay_hu_cau: float = 6.0

## Đặt trước khi thêm vào cây: chỉ dựng hình, không menu, không tiếng (để chụp poster).
var chi_hinh := false

var _canh := SubViewport.new()
var _o_mat := SubViewport.new()
var _may := Camera3D.new()
var _may_mat := Camera3D.new()
var _dang := DangLao.new()
var _lua := OmniLight3D.new()
var _cua_so: Array[Light3D] = []
var _vl_cua := StandardMaterial3D.new()
var _vl := ShaderMaterial.new()
var _hinh := ColorRect.new()
var _man := ColorRect.new()
var _cot := VBoxContainer.new()
var _bang_chon := VBoxContainer.new()
var _vl_bong: Dictionary[String, StandardMaterial3D] = {}
var _vl_day := StandardMaterial3D.new()
var _den_cay: Array[OmniLight3D] = []
var _gio: float = 0.0
var _sang: float = 1.0  # lửa dưới mặt
var _sang_cua: float = 1.0
var _liec := Vector2.ZERO
var _co_ban_luu := false
var _dang_di := false
var _bo_qua := false


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_dung_canh()
	_dung_mat()
	_vl.shader = preload("res://giao_dien/tieu_de/ghep.gdshader")
	_vl.set_shader_parameter(&"canh", _canh.get_texture())
	_vl.set_shader_parameter(&"mat", _o_mat.get_texture())
	_hinh.material = _vl
	_hinh.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_hinh.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_hinh)
	resized.connect(_xep)
	_xep()
	if chi_hinh:
		return
	CaiDat.doc()
	_bang_chon.draw.connect(func() -> void:  # nền tối để đọc được chữ trước dây đèn
		_bang_chon.draw_rect(Rect2(Vector2(-22, -14), _bang_chon.size + Vector2(44, 28)), Color(0.01, 0.018, 0.03, 0.72)))
	if CaiDat.da_xong_demo:
		_them_bong_an()
	TienTrinh.dung_ban_demo()
	_co_ban_luu = TienTrinh.doc_tep()
	AmThanh.dung_kenh()
	AmThanh.trong_nha(false)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_dung_menu()
	_tieng()
	_vl.set_shader_parameter(&"hien", 0.0)
	_man.color = Color.BLACK
	create_tween().tween_property(_man, "color:a", 0.0, 2.0)
	var t := create_tween().set_trans(Tween.TRANS_SINE)
	t.tween_interval(cho_hien)
	t.tween_method(_dat_hien, 0.0, 1.0, 5.0)


func _dat_hien(k: float) -> void:
	_vl.set_shader_parameter(&"hien", k)


# ---------- Cảnh ----------
func _dung_canh() -> void:
	_canh.own_world_3d = true
	_canh.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	_canh.msaa_3d = Viewport.MSAA_2X
	add_child(_canh)
	var nha := (load(NHA) as PackedScene).instantiate()
	nha.set_script(null)
	for n in nha.get_children():
		if not String(n.name) in GIU:
			nha.remove_child(n)
			n.free()
	for n in nha.get_node(^"NhaBayGio").get_children():
		if n.get_script() and n.name != &"Hinh":  # câu đố, chuyện lạ
			n.get_parent().remove_child(n)
			n.free()
	_canh.add_child(nha)
	var troi: Environment = (nha.get_node(^"MoiTruong") as WorldEnvironment).environment.duplicate()
	troi.volumetric_fog_density = 0.017
	troi.ambient_light_energy = 0.3
	(nha.get_node(^"MoiTruong") as WorldEnvironment).environment = troi
	var trang := nha.get_node(^"Trang") as DirectionalLight3D  # trăng ở sau nhà: nhà tối, tuyết sáng, bóng đổ về phía mình
	trang.rotation_degrees = Vector3(-24, 148, 0)
	trang.light_energy = 1.0
	trang.light_volumetric_fog_energy = 1.0
	trang.directional_shadow_max_distance = 45.0
	_dung_cua_so()
	_dung_noel()
	var bong := Decal.new()
	bong.texture_albedo = load("res://giao_dien/tieu_de/bong_tre.png") as Texture2D
	bong.size = Vector3(3.5, 1.5, 3.4)
	bong.position = Vector3(-2.75, 0.1, 3.3)
	bong.rotation_degrees.y = -32.0
	bong.upper_fade = 0.001
	bong.lower_fade = 0.001
	_canh.add_child(bong)
	_canh.add_child(_may)
	_may.look_at_from_position(mat_may, nhin_may)
	_may.fov = fov_may
	_may.make_current()


## Easter egg: chơi hết demo rồi thì cạnh bốn đứa trẻ có thêm bóng một người lớn tóc dài. Poster không có.
func _them_bong_an() -> void:
	var bong := Decal.new()
	bong.name = "BongAn"
	bong.texture_albedo = load("res://giao_dien/tieu_de/bong_an.png") as Texture2D
	bong.size = Vector3(0.85, 1.5, 1.5)
	bong.rotation_degrees.y = -32.0
	bong.position = Vector3(-3.65, 0.1, 4.09)  # đứng riêng phía trước, quay về bốn đứa trẻ
	bong.upper_fade = 0.001
	bong.lower_fade = 0.001
	_canh.add_child(bong)


## Ô cửa duy nhất còn sáng đèn.
func _dung_cua_so() -> void:
	_vl_day.albedo_color = Color(0.02, 0.05, 0.03)
	_vl_cua.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_vl_cua.albedo_color = VANG
	var o := MeshInstance3D.new()
	var tam := QuadMesh.new()
	tam.size = Vector2(1.24, 1.34)
	o.mesh = tam
	o.material_override = _vl_cua
	o.position = Vector3(-3.7, 1.55, -0.12)
	o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_canh.add_child(o)
	var hat := SpotLight3D.new()  # vệt sáng hắt xuống tuyết
	hat.position = Vector3(-3.7, 1.7, 0.15)
	hat.rotation_degrees = Vector3(-38, 180, 0)
	hat.light_color = VANG
	hat.light_energy = 5.0
	hat.spot_range = 7.0
	hat.spot_angle = 48.0
	hat.light_volumetric_fog_energy = 1.5
	_canh.add_child(hat)
	var quanh := OmniLight3D.new()
	quanh.position = Vector3(-3.7, 1.55, 0.35)
	quanh.light_color = VANG
	quanh.light_energy = 0.8
	quanh.omni_range = 2.2
	_canh.add_child(quanh)
	_cua_so = [hat, quanh]
	for d in _cua_so:
		d.set_meta(&"goc", d.light_energy)


## Cây thông treo đèn, vòng lá trên cửa, hộp quà, dây đèn màu dưới mái. Trang trí tươm tất mà không có ai ở.
func _dung_noel() -> void:
	var goc := (load("res://models/tu_dung/do_noel.glb") as PackedScene).instantiate()
	for x: Array in [["cay_noel", CAY, 0.6, 1.05], ["qua_noel", CAY + Vector3(1.15, 0.02, 0.35), 0.5, 1.0], ["vong_noel", Vector3(-4.75, 1.72, 0.1), 0.0, 1.0]]:
		var n := goc.get_node(NodePath(x[0] as String)) as Node3D
		n.owner = null
		goc.remove_child(n)
		n.position = x[1]
		n.rotation.y = x[2]
		n.scale = Vector3.ONE * (x[3] as float)
		_canh.add_child(n)
		for m: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
			for i in m.mesh.get_surface_count():
				_gan_bong(m, i)
	goc.free()
	_day_den(Vector3(-7.4, 2.52, 0.42), Vector3(-1.75, 2.52, 0.42), 5, 0.20)
	for i in 3:  # ánh đèn màu hắt lên lá và tuyết
		var d := OmniLight3D.new()
		d.position = CAY + Vector3(0, 0.7 + 0.75 * i, 0) + Vector3(0.75 - 0.2 * i, 0, 0.7 - 0.2 * i).rotated(Vector3.UP, i * 1.9)
		d.light_color = [Color(1, 0.25, 0.15), Color(0.3, 1, 0.45), Color(1, 0.7, 0.3)][i]
		d.light_energy = 0.9
		d.omni_range = 1.9
		_canh.add_child(d)
		_den_cay.append(d)


## Bóng đèn màu có vật liệu riêng để chớp theo nhịp.
func _gan_bong(m: MeshInstance3D, i: int) -> void:
	var ten := (m.mesh.surface_get_material(i) as Material).resource_name
	if ten == "la_kim":
		var la := m.mesh.surface_get_material(i) as StandardMaterial3D
		la.cull_mode = BaseMaterial3D.CULL_DISABLED
		la.vertex_color_use_as_albedo = true
		la.albedo_color = Color(1.7, 1.9, 1.7)
		la.backlight_enabled = true
		la.backlight = Color(0.05, 0.1, 0.05)
	if ten in MAU_BONG:
		m.set_surface_override_material(i, _bong_mau(ten))
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _bong_mau(ten: String) -> StandardMaterial3D:
	if not _vl_bong.has(ten):
		var v := StandardMaterial3D.new()
		v.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		v.albedo_color = MAU_BONG[ten]
		_vl_bong[ten] = v
	return _vl_bong[ten]


## Dây đèn võng giữa hai điểm.
func _day_den(tu: Vector3, toi: Vector3, nhip: int, vong: float) -> void:
	var bong := SphereMesh.new()
	bong.radius = 0.026
	bong.height = 0.075
	bong.radial_segments = 10
	bong.rings = 6
	var day := CylinderMesh.new()
	day.top_radius = 0.005
	day.bottom_radius = 0.005
	day.height = 1.0
	day.radial_segments = 4
	var so := nhip * 10
	var truoc := tu
	for i in range(1, so + 1):
		var t := float(i) / so
		var k := fposmod(t * nhip, 1.0)
		var p := tu.lerp(toi, t) + Vector3(0, -vong * 4.0 * k * (1.0 - k), 0)
		var s := MeshInstance3D.new()
		s.mesh = day
		s.material_override = _vl_day
		_canh.add_child(s)
		s.look_at_from_position((truoc + p) * 0.5, p, Vector3(0.1, 1, 0.2))
		s.rotate_object_local(Vector3.RIGHT, PI * 0.5)
		s.scale_object_local(Vector3(1, truoc.distance_to(p), 1))
		truoc = p
		if i % 2 == 0:
			var b := MeshInstance3D.new()
			b.mesh = bong
			b.material_override = _bong_mau(["bong_do", "bong_xanh", "bong_vang"][(i / 2) % 3]) if i not in [14, 36] else _vl_day
			b.position = p + Vector3(0, -0.045, 0)
			b.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			_canh.add_child(b)


func _chop_den() -> void:
	var i := 0
	for ten: String in MAU_BONG:
		var s := 1.0
		if not chi_hinh and not CaiDat.giam_nhap_nhay:  # từng màu sáng lên rồi dịu xuống, thỉnh thoảng cả dây hụt điện
			s = 0.55 + 0.45 * sin(_gio * 1.7 + i * 2.1)
			s *= 0.25 if fposmod(_gio, 13.0) > 12.6 and fposmod(_gio * 11.0, 1.0) > 0.4 else 1.0
		s *= _sang_cua
		_bong_mau(ten).albedo_color = (MAU_BONG[ten] as Color) * (2.6 * s + 0.05)
		_den_cay[i].light_energy = 0.9 * s
		i += 1


func _dung_mat() -> void:
	_o_mat.own_world_3d = true
	_o_mat.transparent_bg = true
	_o_mat.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	_o_mat.msaa_3d = Viewport.MSAA_4X
	add_child(_o_mat)
	var troi := WorldEnvironment.new()
	troi.environment = Environment.new()
	troi.environment.background_mode = Environment.BG_COLOR
	troi.environment.background_color = Color.BLACK
	troi.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	troi.environment.ambient_light_color = Color(0.3, 0.42, 0.6)
	troi.environment.ambient_light_energy = 0.10
	troi.environment.tonemap_mode = Environment.TONE_MAPPER_ACES
	_o_mat.add_child(troi)
	var lao := (preload("res://nhan_vat/lao_khang.tscn") as PackedScene).instantiate() as Node3D
	_o_mat.add_child(lao)
	_dang.process_mode = Node.PROCESS_MODE_DISABLED
	add_child(_dang)
	_dang.gan(lao)
	_dang.toc_ngoai_dau = 1.6
	_lua.position = Vector3(0.22, 1.32, 0.95)  # lửa hắt từ dưới lên
	_lua.light_color = Color(1.0, 0.68, 0.45)
	_lua.omni_range = 3.0
	_lua.shadow_enabled = true
	_o_mat.add_child(_lua)
	var vien := SpotLight3D.new()  # ánh trăng viền mũ và lông
	vien.light_color = Color(0.55, 0.72, 1.0)
	vien.light_energy = 5.0
	vien.spot_range = 6.0
	vien.spot_angle = 40.0
	_o_mat.add_child(vien)
	vien.look_at_from_position(Vector3(-1.3, 2.9, -1.1), Vector3(0, 1.85, 0.1))
	_o_mat.add_child(_may_mat)
	_may_mat.look_at_from_position(Vector3(0.0, 1.66, 2.6), Vector3(0, 1.86, 0.1))
	_may_mat.fov = 24.0
	_may_mat.make_current()


## Bố cục theo khổ màn hình. Khổ đứng (poster): mặt ở giữa phía trên; khổ ngang: mặt bên phải, menu bên trái.
func _xep() -> void:
	var co := size.max(Vector2(64, 64))
	_canh.size = Vector2i(co)
	var cao: float
	var tam: Vector2
	if co.x < co.y:
		cao = co.y * 0.74
		tam = Vector2(0.5, 0.33)
	else:
		cao = co.y * 1.06
		tam = Vector2(0.69, 0.40)
	_o_mat.size = Vector2i(int(cao), int(cao))
	var o := Vector2(cao / co.x, cao / co.y)
	_vl.set_shader_parameter(&"o_mat", Vector4(tam.x - o.x * 0.5, tam.y - o.y * 0.5, o.x, o.y))


func _process(delta: float) -> void:
	_gio += delta
	var muon := Vector2.ZERO
	if not chi_hinh:
		muon = (get_local_mouse_position() / size - Vector2(0.69, 0.4)) * Vector2(1.5, 0.9)
	_liec = _liec.lerp(muon, 1.0 - exp(-delta * 1.2))
	_dang.nhin = Vector3(_liec.x * 1.6, 1.84 - _liec.y * 0.9, 2.6)
	_dang.cap_nhat(delta)
	var n := 0.0 if CaiDat.giam_nhap_nhay or chi_hinh else 0.10 * sin(_gio * 9.0) * sin(_gio * 3.7) + 0.06 * sin(_gio * 23.0)
	_lua.light_energy = 1.15 * _sang * (1.0 + n)
	for d in _cua_so:
		d.light_energy = (d.get_meta(&"goc") as float) * _sang_cua
	_vl_cua.albedo_color = VANG * (2.2 * _sang_cua)
	_chop_den()
	if not chi_hinh:
		_may.position = mat_may + Vector3(sin(_gio * 0.21) * 0.06 + _liec.x * 0.12, sin(_gio * 0.33) * 0.02, 0)


func _tieng() -> void:
	var gio := AudioStreamPlayer.new()
	gio.stream = AmThanh.lay_lap("gio")
	gio.volume_db = -12.0
	gio.bus = AmThanh.KENH_NEN
	add_child(gio)
	gio.play()
	while is_inside_tree() and not _dang_di:
		await get_tree().create_timer(randf_range(14.0, 24.0)).timeout
		if is_inside_tree() and not _dang_di:
			AmThanh.phat(self, "luc_lac_%d" % randi_range(1, 4), -20.0)


# ---------- Menu ----------
func _dung_menu() -> void:
	var ten := TextureRect.new()
	ten.name = "Logo"
	ten.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ten.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_dat(ten, 0.035, 0.09, 0.495, 0.47)
	_dat(_cot, 0.075, 0.50, 0.40, 0.88)
	_dat(_bang_chon, 0.075, 0.48, 0.40, 0.88)
	_cot.add_theme_constant_override(&"separation", 10)
	_bang_chon.add_theme_constant_override(&"separation", 12)
	_bang_chon.visible = false
	_man.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_man.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_man)
	_viet_menu()


func _dat(c: Control, trai: float, tren: float, phai: float, duoi: float) -> void:
	add_child(c)
	c.anchor_left = trai
	c.anchor_top = tren
	c.anchor_right = phai
	c.anchor_bottom = duoi


static func _chu_thuong() -> Font:
	return load("res://giao_dien/font/Lora.ttf") as Font


## Viết lại toàn bộ chữ, gọi cả khi đổi ngôn ngữ.
func _viet_menu() -> void:
	for cot: Node in [_cot, _bang_chon]:
		for n in cot.get_children():
			cot.remove_child(n)
			n.queue_free()
	(get_node(^"Logo") as TextureRect).texture = load("res://giao_dien/tieu_de/logo%s.png" % ("" if CaiDat.ngon_ngu == "vi" else "_en")) as Texture2D
	if _co_ban_luu:
		_nut(_cot, tr("ui_choi_tiep"), _choi_tiep)
	_nut(_cot, tr("ui_choi_moi" if _co_ban_luu else "ui_vao_nha"), _choi_moi)
	_nut(_cot, tr("ui_tuy_chon"), _mo_tuy_chon.bind(true))
	_nut(_cot, "English" if CaiDat.ngon_ngu == "vi" else "Tiếng Việt", func() -> void:  # viết bằng thứ tiếng kia, người không đọc được menu vẫn nhận ra
		_doi_ngon_ngu()
		(_cot.get_child(-2) as Button).grab_focus())
	_nut(_cot, tr("ui_thoat"), func() -> void: get_tree().quit())
	_nut(_bang_chon, "%s:  %s" % [tr("ui_ngon_ngu"), "Tiếng Việt" if CaiDat.ngon_ngu == "vi" else "English"], func() -> void:
		_doi_ngon_ngu()
		(_bang_chon.get_child(0) as Button).grab_focus(), 24)
	_keo(tr("ui_am_luong"), 0.0, 1.0, CaiDat.am_luong, func(v: float) -> void:
		CaiDat.dat_am_luong(v)
		AmThanh.thu(self))
	_keo(tr("ui_am_nen"), 0.0, 1.0, CaiDat.am_nen, CaiDat.dat_am_nen)
	_keo(tr("ui_do_nhay"), 0.0006, 0.006, CaiDat.do_nhay_chuot, func(v: float) -> void: CaiDat.do_nhay_chuot = v)
	_keo(tr("ui_rung"), 0.0, 1.0, CaiDat.muc_rung, func(v: float) -> void: CaiDat.muc_rung = v)
	_nut(_bang_chon, "%s:  %s" % [tr("ui_giam_nhay"), tr("ui_bat" if CaiDat.giam_nhap_nhay else "ui_tat")], func() -> void:
		CaiDat.giam_nhap_nhay = not CaiDat.giam_nhap_nhay
		_viet_menu()
		(_bang_chon.get_child(5) as Button).grab_focus(), 24)
	_nut(_bang_chon, tr("ui_quay_lai"), _mo_tuy_chon.bind(false), 28)
	if not _bang_chon.visible:
		(_cot.get_child(0) as Button).grab_focus()


func _doi_ngon_ngu() -> void:
	CaiDat.chon_ngon_ngu("en" if CaiDat.ngon_ngu == "vi" else "vi")
	_viet_menu()


func _nut(cot: Node, chu: String, lam: Callable, co: int = 38) -> void:
	var n := Button.new()
	n.text = chu
	n.flat = true
	n.alignment = HORIZONTAL_ALIGNMENT_LEFT
	var f := FontVariation.new()
	f.base_font = _chu_thuong()
	f.spacing_glyph = 2
	n.add_theme_font_override(&"font", f)
	n.add_theme_font_size_override(&"font_size", co)
	n.add_theme_stylebox_override(&"focus", StyleBoxEmpty.new())
	n.add_theme_color_override(&"font_color", GIAY.darkened(0.18))
	for ten: StringName in [&"font_hover_color", &"font_focus_color", &"font_hover_pressed_color", &"font_pressed_color"]:
		n.add_theme_color_override(ten, VANG)
	n.add_theme_constant_override(&"outline_size", 10)
	n.add_theme_color_override(&"font_outline_color", Color(0.02, 0.035, 0.06, 0.6))
	n.mouse_entered.connect(n.grab_focus)
	n.focus_entered.connect(func() -> void:
		if _gio > 1.0:
			AmThanh.phat(self, "cong_tac", -26.0))
	n.pressed.connect(func() -> void:
		if not _dang_di:
			lam.call())
	cot.add_child(n)


func _keo(ten: String, nho: float, lon: float, dang: float, dat: Callable) -> void:
	var hang := HBoxContainer.new()
	var chu := Label.new()
	chu.text = ten
	chu.custom_minimum_size.x = 280
	chu.add_theme_font_override(&"font", _chu_thuong())
	chu.add_theme_font_size_override(&"font_size", 22)
	chu.add_theme_color_override(&"font_color", GIAY)
	hang.add_child(chu)
	var k := HSlider.new()
	k.min_value = nho
	k.max_value = lon
	k.step = (lon - nho) / 50.0
	k.value = dang
	k.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	k.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	k.value_changed.connect(dat)
	hang.add_child(k)
	if lon == 1.0:
		hang.add_theme_constant_override(&"separation", 14)
		var so := chu.duplicate() as Label
		so.custom_minimum_size.x = 64
		so.text = "%d%%" % roundi(dang * 100.0)
		so.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		k.value_changed.connect(func(v: float) -> void: so.text = "%d%%" % roundi(v * 100.0))
		hang.add_child(so)
	_bang_chon.add_child(hang)


func _mo_tuy_chon(co: bool) -> void:
	_bang_chon.visible = co
	_cot.visible = not co
	CaiDat.ghi()
	((_bang_chon if co else _cot).get_child(0) as Button).grab_focus()


func _unhandled_input(su_kien: InputEvent) -> void:
	if su_kien.is_action_pressed(&"ui_cancel") and _bang_chon.visible:
		_mo_tuy_chon(false)


func _choi_tiep() -> void:
	NhaOngLam.tu_phong_tro = true
	_di(NHA)


func _choi_moi() -> void:
	PhongTro.vao_thang = true
	_di(PHONG_TRO)


## Chuông hai tiếng rồi ngừng. Gương mặt tắt trước, ô cửa tắt sau.
func _di(canh: String) -> void:
	_dang_di = true
	CaiDat.ghi()
	for n: Control in [_cot, _bang_chon]:
		create_tween().tween_property(n, "modulate:a", 0.0, 0.5)
	AmThanh.phat(self, "chuong_1", -6.0)
	create_tween().set_trans(Tween.TRANS_SINE).tween_property(self, "_sang", 0.0, 0.9)
	create_tween().tween_method(_dat_hien, _vl.get_shader_parameter(&"hien") as float, 0.0, 1.3)
	await get_tree().create_timer(1.5).timeout
	AmThanh.phat(self, "chuong_2", -6.0)
	_sang_cua = 0.0
	await get_tree().create_timer(0.5).timeout
	var t := create_tween()
	t.tween_property(_man, "color:a", 1.0, 1.0)
	await t.finished
	if canh == PHONG_TRO:
		await _hu_cau()
	get_tree().change_scene_to_file(canh)


## Màn đen trước khi vào game mới: chuyện là hư cấu, kèm cảnh báo ánh sáng nhấp nháy (Rules).
func _hu_cau() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	var cot := VBoxContainer.new()
	cot.name = "HuCau"
	cot.alignment = BoxContainer.ALIGNMENT_CENTER
	cot.add_theme_constant_override(&"separation", 16)
	_dat(cot, 0.15, 0.0, 0.85, 1.0)
	for i in 3:
		var chu := Label.new()
		chu.text = tr("ui_hu_cau_%d" % (i + 1))
		chu.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		chu.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		chu.add_theme_font_override(&"font", _chu_thuong())
		chu.add_theme_font_size_override(&"font_size", 32 if i < 2 else 22)
		chu.add_theme_color_override(&"font_color", GIAY if i < 2 else GIAY.darkened(0.4))
		if i == 2:
			var ho := Control.new()
			ho.custom_minimum_size.y = 36
			cot.add_child(ho)
		cot.add_child(chu)
	cot.modulate.a = 0.0
	create_tween().tween_property(cot, "modulate:a", 1.0, 0.8)
	await get_tree().create_timer(1.0).timeout
	_bo_qua = false
	var het := _gio + giay_hu_cau - 1.0
	while _gio < het and not _bo_qua:
		await get_tree().process_frame
	var t := create_tween()
	t.tween_property(cot, "modulate:a", 0.0, 0.7)
	await t.finished


func _input(su_kien: InputEvent) -> void:
	if (su_kien is InputEventKey or su_kien is InputEventMouseButton or su_kien is InputEventJoypadButton) and su_kien.is_pressed():
		_bo_qua = true
