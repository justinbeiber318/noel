class_name RungThe
extends MultiMeshInstance3D
## Rừng thông ở xa bằng ảnh thẻ (hai tấm chéo nhau). Chỉ dùng từ khoảng 9 m trở ra.

@export var vat_lieu: Material
@export var hat_giong: int = 7
@export var so_cay: int = 170
@export var ban_kinh: Vector2 = Vector2(11.0, 34.0)
@export var chieu_cao: Vector2 = Vector2(6.0, 12.0)


func _ready() -> void:
	var ngau_nhien := RandomNumberGenerator.new()
	ngau_nhien.seed = hat_giong
	multimesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.mesh = _tao_the()
	multimesh.instance_count = so_cay
	for i in so_cay:
		var goc := ngau_nhien.randf() * TAU
		var xa := lerpf(ban_kinh.x, ban_kinh.y, sqrt(ngau_nhien.randf()))
		var cao := ngau_nhien.randf_range(chieu_cao.x, chieu_cao.y)
		var co_so := Basis(Vector3.UP, ngau_nhien.randf() * TAU).scaled(Vector3.ONE * cao)
		var vi_tri := Vector3(cos(goc) * xa, 0.09 * maxf(0.0, xa - 14.0) - 0.15, sin(goc) * xa)
		multimesh.set_instance_transform(i, Transform3D(co_so, vi_tri))


func _tao_the() -> ArrayMesh:
	var cong_cu := SurfaceTool.new()
	cong_cu.begin(Mesh.PRIMITIVE_TRIANGLES)
	for k in 2:
		var ngang := Vector3(0.375, 0, 0).rotated(Vector3.UP, k * PI * 0.5)
		var dinh: Array[Vector3] = [-ngang, ngang, ngang + Vector3.UP, -ngang + Vector3.UP]
		var uv: Array[Vector2] = [Vector2(0, 1), Vector2(1, 1), Vector2(1, 0), Vector2(0, 0)]
		for j: int in [0, 2, 1, 0, 3, 2]:
			# Pháp tuyến hướng lên để thẻ nhận sáng đều, không lộ là tấm phẳng
			cong_cu.set_normal(Vector3(0, 0.8, 0.6))
			cong_cu.set_uv(uv[j])
			cong_cu.add_vertex(dinh[j])
	cong_cu.set_material(vat_lieu)
	return cong_cu.commit()
