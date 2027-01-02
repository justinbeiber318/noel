class_name AmThanh
extends RefCounted
## Phát âm thanh ngắn tại chỗ, chuẩn bị âm thanh lặp, và các kênh vang, kênh nghe qua tường.

const THU_MUC := "res://am_thanh/%s.wav"
const KENH := &"TheGioi"
const KENH_TUONG := &"SauTuong"
## Tiếng nền lặp: gió, tiếng ù, tiếng hẻm. Có thanh chỉnh riêng.
const KENH_NEN := &"Nen"

static var _vang: AudioEffectReverb


## Dựng kênh một lần: TheGioi có vang, SauTuong lọc đục rồi đổ vào TheGioi.
static func dung_kenh() -> void:
	if AudioServer.get_bus_index(KENH) >= 0:
		return
	for ten: StringName in [KENH, KENH_TUONG, KENH_NEN]:
		AudioServer.add_bus()
		AudioServer.set_bus_name(AudioServer.bus_count - 1, ten)
	AudioServer.set_bus_send(AudioServer.get_bus_index(KENH_TUONG), KENH)
	_vang = AudioEffectReverb.new()
	AudioServer.add_bus_effect(AudioServer.get_bus_index(KENH), _vang)
	var loc := AudioEffectLowPassFilter.new()
	loc.cutoff_hz = 900.0
	AudioServer.add_bus_effect(AudioServer.get_bus_index(KENH_TUONG), loc)
	var chan := AudioEffectHardLimiter.new()  # lúc bị vồ nhiều tiếng chồng nhau, chặn đỉnh cho khỏi vỡ
	chan.ceiling_db = -0.8
	AudioServer.add_bus_effect(0, chan)
	CaiDat.dat_am_nen(CaiDat.am_nen)
	trong_nha(false)


## Trong nhà vang ngắn và rõ; ngoài sân tuyết hút tiếng nên chỉ vọng rất nhẹ từ núi.
static func trong_nha(co: bool) -> void:
	_vang.room_size = 0.32 if co else 0.9
	_vang.damping = 0.55 if co else 0.85
	_vang.wet = 0.16 if co else 0.06
	_vang.predelay_msec = 12.0 if co else 140.0
	_vang.dry = 1.0


static var _thu_luc: int = 0


## Một tiếng tách để nghe thử khi kéo thanh âm lượng, không dồn dập.
static func thu(cha: Node) -> void:
	if Time.get_ticks_msec() - _thu_luc > 140:
		_thu_luc = Time.get_ticks_msec()
		phat(cha, "cong_tac", -12.0)


static func lay(ten: String) -> AudioStreamWAV:
	return load(THU_MUC % ten) as AudioStreamWAV


static func lay_lap(ten: String) -> AudioStreamWAV:
	var tieng := lay(ten).duplicate() as AudioStreamWAV
	tieng.loop_mode = AudioStreamWAV.LOOP_FORWARD
	tieng.loop_begin = 0
	tieng.loop_end = int(tieng.get_length() * tieng.mix_rate)
	return tieng


## Phát một lần tại vị trí trong thế giới rồi tự xoá. lech: đổi cao độ ngẫu nhiên để không lặp y hệt.
static func phat_tai(cha: Node, ten: String, vi_tri: Vector3, db: float = 0.0, co: float = 4.0, lech: float = 0.0, kenh: StringName = KENH) -> void:
	var loa := AudioStreamPlayer3D.new()
	loa.stream = lay(ten)
	loa.volume_db = db
	loa.unit_size = co
	loa.max_distance = 50.0
	loa.bus = kenh
	loa.pitch_scale = 1.0 + randf_range(-lech, lech)
	cha.add_child(loa)
	loa.global_position = vi_tri
	loa.finished.connect(loa.queue_free)
	loa.play()


static func phat(cha: Node, ten: String, db: float = 0.0, lech: float = 0.0) -> void:
	var loa := AudioStreamPlayer.new()
	loa.stream = lay(ten)
	loa.volume_db = db
	loa.pitch_scale = 1.0 + randf_range(-lech, lech)
	cha.add_child(loa)
	loa.finished.connect(loa.queue_free)
	loa.play()
