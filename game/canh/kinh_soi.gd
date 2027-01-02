class_name KinhSoi
extends Node3D
## Mặt kính khung ảnh bố soi được thật: một máy quay đối xứng qua mặt kính, nhìn lại căn phòng.
## Hạ An và kẻ đội mũ đỏ chỉ máy quay này thấy, nên quay lại thì không có ai.

const LOP := 1 << 19
## Ảnh An quay đầu: mỗi ảnh cách nhau BUOC độ, từ GOC_DAU (blender/chup_an.py). Dương là quay về vai trái, phía lão đứng.
const AN := "res://models/tu_dung/anh/an_soi/%02d.png"
const SO_ANH := 21
## Nét mặt An, mỗi nét cũng đủ các góc đầu. nham: nhắm mắt; buon_noi: buồn, miệng đang mở để nói.
const NET := "res://models/tu_dung/anh/an_soi/%s_%02d.png"
const CAC_NET: Array[StringName] = [&"lo", &"so", &"buon", &"buon_noi", &"nham"]
const GOC_DAU := -35.0
const BUOC := 5.0
const AN_RONG := 0.6  # mét, bằng RONG trong chup_an.py; mắt cao hơn tâm ảnh 0,1
## Giữa mặt kính và hướng kính, theo toạ độ của khung (blender/dung_ban_tho.py).
const GIUA := Vector3(0.0776, 0.254, 0.0)
const HUONG := Vector3(0.9945, 0.1048, 0.0)

@export var ro: float = 0.13  # độ rõ thường ngày
@export var ro_bong: float = 0.75  # độ rõ lúc dựng khung lên, phòng đang tối

## Khung bàn thờ là mặc định; gương phòng tắm (guong_tam.gd) đặt lại.
var giua := GIUA
var huong := HUONG
var xoay_an := -PI * 0.5
var goc_nhin := PI * 0.5
var toan_cuc := false
var an_sang: float = 1.0
var toi_ro: float = 0.78  # lúc soi rõ, kính che bao nhiêu thứ phía sau
var nen_them: float = 1.0  # phòng trong kính sáng hơn phòng thật mấy lần
var loa: float = 0.05  # vệt loá và bụi trên mặt kính
var _lan_ro: int = 0
var vat_lieu := ShaderMaterial.new()
var dang_soi := false
var _soi: float = 0.0
var _nen_goc: float = 1.0
var _toi: float = 0.12
var _khung: Node3D
var _mat: Camera3D
var _may := Camera3D.new()
var _hinh := SubViewport.new()
var _an := MeshInstance3D.new()
var _vl_an := ShaderMaterial.new()
var _anh_an: Array[Texture2D] = []
var goc_dau: float = 0.0  # độ, đang hiện trong kính
var _them: float = 0.0
var net_mat: StringName = &""  # nét đang hiện; rỗng là bình thường
var _anh_net := {}  # tên nét -> mảng ảnh theo góc
var _lop: Array[StringName] = [&"lo", &"lo", &"buon_noi", &"nham"]  # bốn lớp của an_soi.gdshader
var _muc := Vector4.ZERO
var _t_net: Tween
var _noi_con: float = 0.0
var _cho_chop: float = 2.0  # giây tới lần chớp mắt sau
var _luc_chop: float = -1.0  # đang chớp được bao lâu, âm là không
var _tho: float = 0.0
var _lao: LaoKhang
var _den := OmniLight3D.new()


func _ready() -> void:
	vat_lieu.shader = preload("res://vat_lieu/kinh_anh.gdshader")
	_hinh.render_target_update_mode = SubViewport.UPDATE_DISABLED
	_hinh.positional_shadow_atlas_size = 1024
	add_child(_hinh)
	_hinh.add_child(_may)
	_dung_an()
	_lao = (preload("res://nhan_vat/lao_khang_song.tscn") as PackedScene).instantiate()
	add_child(_lao)
	_lao.process_mode = Node.PROCESS_MODE_DISABLED
	_lao.collision_layer = 0
	_lao.visible = false
	_den.light_cull_mask = LOP
	_den.light_color = Color(1.0, 0.62, 0.42)
	_den.omni_range = 3.5
	_den.light_volumetric_fog_energy = 0.0
	_den.light_energy = 0.0
	add_child(_den)


## Chỉ máy quay trong kính thấy, không đổ bóng ra phòng thật.
func _rieng(goc: Node) -> void:
	for m: GeometryInstance3D in goc.find_children("*", "GeometryInstance3D", true, false):
		m.layers = LOP
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


## Hạ An trong kính: ảnh chụp nền trong suốt từ mô hình thật (blender/chup_an.py), vì chỉ nhìn thẳng mặt qua kính.
func _dung_an() -> void:
	var the := QuadMesh.new()
	the.size = Vector2.ONE * AN_RONG
	_an.mesh = the
	_vl_an.shader = preload("res://vat_lieu/an_soi.gdshader")
	for i in SO_ANH:
		_anh_an.append(load(AN % i) as Texture2D)
	for ten in CAC_NET:
		var ds: Array[Texture2D] = []
		for i in SO_ANH:
			ds.append(load(NET % [ten, i]) as Texture2D)
		_anh_net[ten] = ds
	_an.material_override = _vl_an
	_an.rotation.y = xoay_an  # mặt nhìn về bàn thờ
	_an.layers = LOP
	_an.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_an.visible = false
	add_child(_an)


## Quay đầu thêm ngần này độ so với hướng máy quay. Tới khoảng 15 độ đầu thì mắt đi trước.
func quay_dau(do: float) -> void:
	_them = do


func _dat_goc(do: float) -> void:
	goc_dau = do
	var x := clampf((do - GOC_DAU) / BUOC, 0.0, SO_ANH - 1.001)
	_vl_an.set_shader_parameter(&"tu", _anh_an[int(x)])
	_vl_an.set_shader_parameter(&"sang", _anh_an[int(x) + 1])
	_vl_an.set_shader_parameter(&"k", smoothstep(0.25, 0.75, fposmod(x, 1.0)))
	_vl_an.set_shader_parameter(&"net_tu", _lop.map(func(ten: StringName) -> Texture2D: return _anh_net[ten][int(x)]))
	_vl_an.set_shader_parameter(&"net_sang", _lop.map(func(ten: StringName) -> Texture2D: return _anh_net[ten][int(x) + 1]))


## Đổi nét mặt An trong ngần này giây. ten rỗng: về bình thường. muc: 0..1, rõ tới đâu.
func net(ten: StringName, giay: float, muc := 1.0) -> void:
	net_mat = ten
	if _t_net:
		_t_net.kill()
	if ten != &"" and ten != _lop[1]:  # nét đang có lùi xuống lớp dưới, nét mới hiện dần lên trên
		_lop[0] = _lop[1]
		_lop[1] = ten
		_muc.x = _muc.y
		_muc.y = 0.0
	_t_net = create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
	_t_net.tween_property(self, "_muc:x", 0.0, giay)
	_t_net.tween_property(self, "_muc:y", muc if ten != &"" else 0.0, giay)


## Miệng mấp máy trong ngần này giây (đi với nét buon).
func noi(giay: float) -> void:
	_noi_con = giay


func chop_mat() -> void:
	_luc_chop = 0.0


func _song_mat(delta: float) -> void:
	_noi_con = maxf(0.0, _noi_con - delta)
	var mieng := clampf(0.45 + 0.5 * sin(_tho * 24.0) + 0.35 * sin(_tho * 9.7 + 1.0), 0.0, 1.0) * minf(1.0, _noi_con * 5.0)
	_muc.z = lerpf(_muc.z, mieng, 1.0 - exp(-delta * 22.0))
	_cho_chop -= delta
	if _cho_chop <= 0.0:
		_cho_chop = randf_range(2.2, 5.0)
		if net_mat != &"so":  # đang sợ thì không dám chớp
			chop_mat()
	if _luc_chop >= 0.0:
		_luc_chop += delta
		_muc.w = smoothstep(0.0, 0.07, _luc_chop) * (1.0 - smoothstep(0.11, 0.24, _luc_chop))
		if _luc_chop > 0.24:
			_luc_chop = -1.0
			_muc.w = 0.0
	_vl_an.set_shader_parameter(&"muc", _muc)


func bat(khung: Node3D, mat: Camera3D) -> void:
	_khung = khung
	_mat = mat
	_mat.cull_mask &= ~LOP
	_rieng(_lao)  # gan_vat_lieu đặt lại lớp hiển thị lúc nạp, nên làm ở đây
	var troi: Environment = get_world_3d().environment.duplicate()
	troi.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	for co: StringName in [&"glow_enabled", &"ssao_enabled", &"ssil_enabled", &"ssr_enabled", &"sdfgi_enabled", &"volumetric_fog_enabled", &"adjustment_enabled"]:
		troi.set(co, false)
	_may.environment = troi
	_nen_goc = maxf(0.01, troi.ambient_light_energy)
	vat_lieu.set_shader_parameter(&"guong", _hinh.get_texture())
	_an.visible = true
	dang_soi = true
	nghi(false)
	dat_ro(ro, 0.5)


func tat() -> void:
	await dat_ro(0.0, 0.6)
	dang_soi = false
	_an.visible = false
	_hinh.render_target_update_mode = SubViewport.UPDATE_DISABLED


## Đang không thấy kính thì khỏi vẽ.
func nghi(co: bool) -> void:
	_hinh.render_target_update_mode = SubViewport.UPDATE_ALWAYS if dang_soi and not co else SubViewport.UPDATE_DISABLED


func dat_ro(muc: float, giay: float) -> void:
	var toi := toi_ro if muc > ro else 0.12
	_lan_ro += 1
	var lan := _lan_ro  # gọi chồng nhau thì lần sau cùng thắng
	var tu := Vector2(_soi, _toi)
	var t := create_tween()
	t.tween_method(func(k: Vector2) -> void:
		if lan != _lan_ro:
			return
		_soi = k.x
		_toi = k.y
		vat_lieu.set_shader_parameter(&"soi", _soi)
		vat_lieu.set_shader_parameter(&"toi", _toi), tu, Vector2(muc, toi), giay)
	await t.finished


## Cho kẻ mũ đỏ đứng ở đây, mặt quay về phía bàn thờ. INF: biến mất.
func dat_lao(cho: Vector3, sang := 1.0) -> void:
	_lao.visible = cho != Vector3.INF
	_den.light_energy = sang if _lao.visible else 0.0
	if not _lao.visible:
		return
	var nhin := _mat.global_position
	_lao.global_position = cho
	_lao.look_at(Vector3(nhin.x, cho.y, nhin.z), Vector3.UP, true)
	_den.global_position = nhin.lerp(cho, 0.35 if cho.distance_to(nhin) > 2.0 else 0.0) * Vector3(1, 0, 1) + Vector3(0.05, 1.45, 0.22)  # hắt từ dưới lên, trước mặt hắn
	_lao.dang.nhin = nhin
	for _i in 60:
		_lao.dang.cap_nhat(1.0 / 60.0)


func co_lao() -> bool:
	return _lao.visible


func _process(delta: float) -> void:
	if not dang_soi:
		return
	_may.environment.ambient_light_energy = get_world_3d().environment.ambient_light_energy * nen_them  # phòng tối thì trong kính cũng tối
	vat_lieu.set_shader_parameter(&"loa", loa * clampf(_may.environment.ambient_light_energy / _nen_goc, 0.12, 1.0))
	_tho += delta
	_an.global_position = _mat.global_position + Vector3(0.0, -0.1 + sin(_tho * 1.6) * 0.0012, 0)
	_song_mat(delta)
	_an.rotation.x = sin(_tho * 0.45) * 0.012
	_vl_an.set_shader_parameter(&"sang_to", an_sang * lerpf(0.42, 0.95, clampf(_may.environment.ambient_light_energy / _nen_goc, 0.0, 1.0)))
	# Đầu trong kính theo hướng nhìn của An, trễ một chút; đứng yên cũng không bất động
	var goc := rad_to_deg(wrapf((_mat.global_rotation.y if toan_cuc else _mat.rotation.y) - goc_nhin, -PI, PI))
	_dat_goc(lerpf(goc_dau, goc + _them + sin(_tho * 0.7) * 1.6, 1.0 - exp(-delta * 7.0)))
	_dat_may_soi()


## Máy quay đối xứng với mắt qua mặt kính, vẽ cả khung nhìn.
func _dat_may_soi() -> void:
	_hinh.size = Vector2i(get_viewport().get_visible_rect().size * 0.6)
	var n := (_khung.global_basis * huong).normalized()
	var p := _khung.global_transform * giua
	var g := _mat.global_transform
	var cho := g.origin - 2.0 * n * n.dot(g.origin - p)
	var y := g.basis.y - 2.0 * n * n.dot(g.basis.y)
	var z := g.basis.z - 2.0 * n * n.dot(g.basis.z)
	_may.global_transform = Transform3D(Basis(y.cross(z), y, z), cho)
	_may.fov = _mat.fov
	_may.near = clampf((p - cho).dot(-z), 0.05, 3.0)  # bỏ qua bức tường sau khung
