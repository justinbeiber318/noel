class_name RungThong
extends Node3D
## Rải cây thông quanh sân bằng MultiMesh. Cùng hạt giống thì ra cùng một rừng.

@export var cac_mau: Array[PackedScene] = []
@export var hat_giong: int = 24
@export var so_cay: int = 230
@export var vung: Rect2 = Rect2(-34.0, -42.0, 68.0, 54.0)
## Các khoảng trống không trồng cây (x, z tính theo mét).
@export var vung_trong: Array[Rect2] = []
@export var khoang_cach_toi_thieu: float = 2.0
@export var ti_le: Vector2 = Vector2(0.75, 1.3)


func _ready() -> void:
	if cac_mau.is_empty():
		push_warning("RungThong chưa có mẫu cây")
		return
	var ngau_nhien := RandomNumberGenerator.new()
	ngau_nhien.seed = hat_giong
	var theo_mau: Array[Array] = []
	for _mau in cac_mau:
		theo_mau.append([])
	for diem in _chon_vi_tri(ngau_nhien):
		var co_so := Basis(Vector3.UP, ngau_nhien.randf() * TAU)
		co_so = co_so.scaled(Vector3.ONE * ngau_nhien.randf_range(ti_le.x, ti_le.y))
		var vi_tri := Vector3(diem.x, _do_cao(diem), diem.y)
		theo_mau[ngau_nhien.randi() % cac_mau.size()].append(Transform3D(co_so, vi_tri))
	for i in cac_mau.size():
		_tao_multimesh(cac_mau[i], theo_mau[i])


func _chon_vi_tri(ngau_nhien: RandomNumberGenerator) -> Array[Vector2]:
	var ket_qua: Array[Vector2] = []
	for _lan in so_cay * 12:
		if ket_qua.size() >= so_cay:
			break
		var diem := vung.position + Vector2(ngau_nhien.randf(), ngau_nhien.randf()) * vung.size
		if vung_trong.any(func(o: Rect2) -> bool: return o.has_point(diem)):
			continue
		if ket_qua.any(func(p: Vector2) -> bool: return p.distance_to(diem) < khoang_cach_toi_thieu):
			continue
		ket_qua.append(diem)
	return ket_qua


## Gần đúng độ dốc của nen_tuyet.glb; gốc cây dài xuống 0,6 m nên không bị hở.
func _do_cao(diem: Vector2) -> float:
	return 0.05 * pow(maxf(0.0, diem.length() - 16.0), 1.15)


func _tao_multimesh(mau: PackedScene, cac_vi_tri: Array) -> void:
	var tam := mau.instantiate()
	var cac_luoi := tam.find_children("*", "MeshInstance3D", true, false)
	if cac_luoi.is_empty():
		push_error("Mẫu cây không có mesh: " + mau.resource_path)
		tam.free()
		return
	var nhieu := MultiMesh.new()
	nhieu.transform_format = MultiMesh.TRANSFORM_3D
	nhieu.mesh = (cac_luoi[0] as MeshInstance3D).mesh
	nhieu.instance_count = cac_vi_tri.size()
	for i in cac_vi_tri.size():
		nhieu.set_instance_transform(i, cac_vi_tri[i])
	var node := MultiMeshInstance3D.new()
	node.multimesh = nhieu
	add_child(node)
	tam.free()
