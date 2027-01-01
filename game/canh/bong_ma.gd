class_name BongMa
extends Node3D
## Những thứ hiện ra rồi mất: lão (chỉ là hình, không có não), người cháy nửa thân, người cháy bò lết, kèm một ngọn đèn rọi.
## Ai cần thì gọi hien_...(), xong gọi tat(). Không va chạm, không bắt được người chơi.

const HINH := preload("res://models/tu_dung/ma_chay.glb")
## Cầu thang: đá mỗi bậc sâu 0,28 cao 0,2, bậc đầu ở z = -1,7.
const DOC := 0.62

var lao: LaoKhang
var dau: MeshInstance3D
var bo: MeshInstance3D
var _den := OmniLight3D.new()
var vl := ShaderMaterial.new()


func _ready() -> void:
	vl.shader = preload("res://vat_lieu/da_chay_den.gdshader")
	var goc := HINH.instantiate()
	dau = lay(goc, "ma_dau")
	bo = lay(goc, "ma_bo")
	goc.free()
	for m: MeshInstance3D in [dau, bo]:
		m.material_override = vl
		add_child(m)
	lao = (load("res://nhan_vat/lao_khang_song.tscn") as PackedScene).instantiate()
	lao.process_mode = Node.PROCESS_MODE_DISABLED
	add_child(lao)
	lao.collision_layer = 0
	_den.light_color = Color(0.86, 0.92, 1.0)
	_den.shadow_enabled = false
	_den.light_specular = 0.15  # kính và sơn không loé lên che mất hình
	add_child(_den)
	tat()


static func lay(goc: Node, ten: String) -> MeshInstance3D:
	var m := goc.find_child(ten, true, false) as MeshInstance3D
	m.get_parent().remove_child(m)
	m.owner = null
	return m


func tat() -> void:
	lao.visible = false
	dau.visible = false
	dau.scale = Vector3.ONE
	bo.visible = false
	_den.visible = false
	vl.set_shader_parameter(&"cat", -10.0)
	vl.set_shader_parameter(&"sang", 1.0)
	vl.set_shader_parameter(&"mat_sang", 0.16)


## cui: gập cả người về trước (radian). vo: dáng đang vồ. nhin: chỗ mắt hướng tới.
func hien_lao(cho: Vector3, goc: float, cui := 0.0, vo := false, nhin := Vector3.INF) -> void:
	lao.visible = true
	lao.global_transform = Transform3D(Basis.from_euler(Vector3(cui, goc, 0)), cho)
	lao.dang.kieu = DangLao.Kieu.VO if vo else DangLao.Kieu.SONG
	lao.dang.nhin = nhin
	for _i in 30:
		lao.dang.cap_nhat(1.0 / 20.0)


## cho: điểm giữa hai mắt. toi: mặt quay về đâu.
func hien_dau(cho: Vector3, toi: Vector3, nghieng := 0.0) -> void:
	dau.visible = true
	dau.look_at_from_position(cho, toi, Vector3.UP, true)
	dau.rotate_object_local(Vector3.BACK, nghieng)


## cho: chỗ ngực chạm đất, đầu nhô ra trước chừng 0,6 m. doc: dốc của nền, dương là đầu chúi xuống.
func hien_bo(cho: Vector3, goc: float, doc := 0.0) -> void:
	bo.visible = true
	bo.global_transform = Transform3D(Basis.from_euler(Vector3(doc, goc, 0)), cho)


func roi(cho: Vector3, manh: float, tam := 3.0) -> void:
	_den.visible = true
	_den.global_position = cho
	_den.light_energy = manh
	_den.omni_range = tam
