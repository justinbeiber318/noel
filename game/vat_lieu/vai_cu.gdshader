shader_type spatial;
render_mode cull_disabled;
// Vải cũ cháy sém: thủng, viền xém, bẩn, tuyết đọng.
// COLOR.r = độ cháy, COLOR.g = độ bẩn, COLOR.a = mức hứng tuyết. UV2 = toạ độ trụ cho nhiễu lớn.

uniform sampler2D anh_mau : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D anh_phap_tuyen : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D anh_arm : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nhieu : hint_default_black, filter_linear_mipmap, repeat_enable;
uniform vec3 nhuom : source_color = vec3(0.4, 0.06, 0.05);
uniform float sang_goc = 0.5; // độ sáng trung bình của ảnh, để chia ra trước khi nhuộm
uniform float do_noi : hint_range(0.0, 3.0) = 1.2;
uniform float muc_thung : hint_range(0.0, 1.0) = 1.0;
uniform vec3 mau_tuyet : source_color = vec3(0.86, 0.89, 0.93);

varying vec3 phap_tg;

void vertex() {
	phap_tg = normalize(MODEL_NORMAL_MATRIX * NORMAL);
}

void fragment() {
	float n1 = texture(nhieu, UV2 * vec2(1.0, 1.3)).r;
	float n2 = texture(nhieu, UV2 * vec2(4.0, 5.0)).r;
	float n3 = texture(nhieu, UV2 * vec2(13.0, 17.0)).r;
	float n = n1 * 0.45 + n2 * 0.35 + n3 * 0.2;
	float chay = COLOR.r + (n - 0.5) * 1.1;
	float thung = 1.06 - (n2 * 0.7 + n3 * 0.3 - 0.5) * 0.7;
	if (muc_thung > 0.0 && chay > thung) {
		discard;
	}
	vec3 anh = texture(anh_mau, UV).rgb;
	float soi = dot(anh, vec3(0.3, 0.6, 0.1)) / sang_goc;
	vec3 mau = nhuom * soi * mix(0.72, 1.18, n1);
	// Bẩn: bạc màu và ố
	float ban = smoothstep(0.35, 0.85, COLOR.g * 0.6 + n * 0.6);
	mau = mix(mau, vec3(0.10, 0.075, 0.055) * soi, ban * 0.6);
	// Xém nâu rồi hoá than
	float xem = smoothstep(0.22, 0.5, chay);
	float than = smoothstep(0.42, 0.72, chay);
	mau = mix(mau, vec3(0.055, 0.030, 0.020) * soi, xem * 0.85);
	mau = mix(mau, vec3(0.011, 0.010, 0.010) * (0.6 + 0.8 * n3), than);
	// Tro bám sát mép thủng
	mau = mix(mau, vec3(0.10, 0.095, 0.09), smoothstep(0.10, 0.01, thung - chay) * 0.5 * n3);
	vec3 pn = FRONT_FACING ? phap_tg : -phap_tg;
	float len = pn.y + (n3 * 0.6 + n2 * 0.4 - 0.5) * 0.9;
	float tuyet = FRONT_FACING ? smoothstep(0.60, 0.92, len) * clamp(COLOR.a * 1.3 - 0.1, 0.0, 1.0) : 0.0;
	ALBEDO = mix(mau, mau_tuyet, tuyet) * (FRONT_FACING ? 1.0 : 0.45);
	vec3 arm = texture(anh_arm, UV).rgb;
	ROUGHNESS = mix(max(arm.g, 0.8), 0.8, tuyet);
	SPECULAR = 0.25;
	METALLIC = 0.0;
	AO = mix(arm.r, 1.0, tuyet);
	NORMAL_MAP = mix(texture(anh_phap_tuyen, UV).rgb, vec3(0.5, 0.5, 1.0), tuyet * 0.6);
	NORMAL_MAP_DEPTH = do_noi;
	// Lông tơ len bắt sáng ở rìa
	RIM = 0.25 * (1.0 - than);
	RIM_TINT = 0.8;
}
