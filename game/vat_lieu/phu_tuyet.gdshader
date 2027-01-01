shader_type spatial;
// Vật liệu PBR có tuyết đọng ở mặt hướng lên. COLOR.rgb nhuộm màu, COLOR.a là mức hứng tuyết.

uniform sampler2D anh_mau : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D anh_phap_tuyen : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D anh_arm : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nhieu : hint_default_black, filter_linear_mipmap, repeat_enable;
uniform float do_noi : hint_range(0.0, 3.0) = 1.2;
uniform float nham_them : hint_range(-0.5, 0.5) = 0.0;
uniform float muc_tuyet : hint_range(0.0, 1.5) = 1.0;
uniform float sang : hint_range(0.0, 6.0) = 1.0;
/** Gỗ để ngoài trời lâu năm: bạc xám, vệt nước đen chảy dọc, mốc loang. */
uniform float cu : hint_range(0.0, 1.0) = 0.0;
uniform vec3 mau_tuyet : source_color = vec3(0.86, 0.89, 0.93);

varying vec3 vi_tri;
varying vec3 phap_tg;

void vertex() {
	vi_tri = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	phap_tg = normalize(MODEL_NORMAL_MATRIX * NORMAL);
}

void fragment() {
	vec3 mau = texture(anh_mau, UV).rgb * COLOR.rgb * sang;
	vec3 arm = texture(anh_arm, UV).rgb;
	vec3 pt = texture(anh_phap_tuyen, UV).rgb;
	float n = texture(nhieu, vi_tri.xz * 1.7 + vi_tri.y * 0.6).r * 0.65 + texture(nhieu, vi_tri.xz * 7.0).r * 0.35;
	if (cu > 0.0) {
		float doc = texture(nhieu, vec2((vi_tri.x + vi_tri.z) * 2.6, vi_tri.y * 0.22)).r;
		float loang = texture(nhieu, vec2(vi_tri.x + vi_tri.z, vi_tri.y) * 0.9 + 0.37).r;
		mau = mix(mau, vec3(dot(mau, vec3(0.3, 0.59, 0.11))) * vec3(1.0, 0.96, 0.88), 0.6 * cu);
		mau *= 1.0 - cu * 0.75 * smoothstep(0.48, 0.66, doc);
		mau = mix(mau, mau * vec3(0.3, 0.36, 0.24), cu * smoothstep(0.5, 0.68, loang));
	}
	// Chỗ lõm trên vân gỗ giữ tuyết trước
	float len = phap_tg.y + (n - 0.5) * 0.9 + (0.5 - arm.r) * 0.3;
	float tuyet = smoothstep(0.62, 0.86, len) * clamp(COLOR.a * muc_tuyet * 1.6 - 0.15, 0.0, 1.0);
	// Sương giá bám mỏng
	float suong = smoothstep(0.1, 0.9, phap_tg.y * 0.5 + n) * COLOR.a * 0.22 * muc_tuyet;
	ALBEDO = mix(mau, mau_tuyet, clamp(max(tuyet, suong), 0.0, 1.0));
	ROUGHNESS = clamp(mix(arm.g + nham_them, 0.8, tuyet), 0.05, 1.0);
	METALLIC = arm.b * (1.0 - tuyet);
	AO = mix(arm.r, 1.0, tuyet);
	NORMAL_MAP = mix(pt, vec3(0.5, 0.5, 1.0), tuyet * 0.8);
	NORMAL_MAP_DEPTH = do_noi;
}
