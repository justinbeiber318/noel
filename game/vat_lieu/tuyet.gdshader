shader_type spatial;
// Tuyết: vân lấy theo toạ độ thế giới ba mặt nên không bị kéo giãn ở mép; lấp lánh theo góc nhìn.

uniform sampler2D anh_phap_tuyen : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nhieu : filter_linear_mipmap, repeat_enable;
uniform vec3 mau : source_color = vec3(0.82, 0.84, 0.87);
uniform float co_uv = 0.6;
uniform float do_noi : hint_range(0.0, 3.0) = 1.15;
uniform float lap_lanh : hint_range(0.0, 4.0) = 1.2;

varying vec3 vi_tri;
varying vec3 phap_tg;

void vertex() {
	vi_tri = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	phap_tg = normalize(MODEL_NORMAL_MATRIX * NORMAL);
}

vec3 bam(vec3 p) {
	p = fract(p * vec3(0.1031, 0.1030, 0.0973));
	p += dot(p, p.yxz + 33.33);
	return fract((p.xxy + p.yxx) * p.zyx);
}

vec2 gon(vec2 uv) {
	return (texture(anh_phap_tuyen, uv).xy - 0.5) * 1.1 + (texture(anh_phap_tuyen, uv * 4.7 + 0.37).xy - 0.5) * 0.9;
}

void fragment() {
	vec3 n = normalize(phap_tg);
	vec3 w = pow(abs(n), vec3(5.0));
	w /= w.x + w.y + w.z;
	vec3 p = vi_tri * co_uv;
	vec2 gx = gon(p.zy), gy = gon(p.xz), gz = gon(p.xy);
	vec3 lech = vec3(0.0, gx.y, gx.x) * w.x + vec3(gy.x, 0.0, gy.y) * w.y + vec3(gz.x, gz.y, 0.0) * w.z;
	NORMAL = normalize((VIEW_MATRIX * vec4(normalize(n + lech * do_noi), 0.0)).xyz);
	float loang = texture(nhieu, vi_tri.xz * 0.35).r;
	ALBEDO = mau * mix(0.8, 1.0, loang);
	float xa = length(VERTEX);
	vec3 h = bam(floor(vi_tri * 250.0));
	vec3 huong = normalize((INV_VIEW_MATRIX * vec4(VIEW, 0.0)).xyz);
	float trung = step(0.985, h.x) * pow(max(dot(normalize(h * 2.0 - 1.0), huong), 0.0), 24.0) * smoothstep(6.0, 1.5, xa);
	ROUGHNESS = 0.8 - trung * 0.55 * lap_lanh;
	SPECULAR = 0.35 + trung * 0.6;
	BACKLIGHT = vec3(0.03, 0.035, 0.04);
}
