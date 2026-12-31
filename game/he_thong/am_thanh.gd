class_name AmThanh
extends RefCounted
## Phát âm thanh ngắn tại chỗ và chuẩn bị âm thanh lặp.

const THU_MUC := "res://am_thanh/%s.wav"


static func lay(ten: String) -> AudioStreamWAV:
	return load(THU_MUC % ten) as AudioStreamWAV


static func lay_lap(ten: String) -> AudioStreamWAV:
	var tieng := lay(ten).duplicate() as AudioStreamWAV
	tieng.loop_mode = AudioStreamWAV.LOOP_FORWARD
	tieng.loop_begin = 0
	tieng.loop_end = int(tieng.get_length() * tieng.mix_rate)
	return tieng


## Phát một lần tại vị trí trong thế giới rồi tự xoá.
static func phat_tai(cha: Node, ten: String, vi_tri: Vector3, db: float = 0.0, co: float = 4.0) -> void:
	var loa := AudioStreamPlayer3D.new()
	loa.stream = lay(ten)
	loa.volume_db = db
	loa.unit_size = co
	loa.max_distance = 50.0
	cha.add_child(loa)
	loa.global_position = vi_tri
	loa.finished.connect(loa.queue_free)
	loa.play()


static func phat(cha: Node, ten: String, db: float = 0.0) -> void:
	var loa := AudioStreamPlayer.new()
	loa.stream = lay(ten)
	loa.volume_db = db
	cha.add_child(loa)
	loa.finished.connect(loa.queue_free)
	loa.play()
