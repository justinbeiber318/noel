shader_type spatial;
// Sân đất vùng cao: đất, lối lát đá, tuyết mỏng loang lổ.
// COLOR.r = lối đá, COLOR.g = độ ẩm, COLOR.a = lượng tuyết.

uniform sampler2D dat_mau : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D dat_pt : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D dat_arm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D da_mau : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D da_pt : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D da_arm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D tuyet_pt : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nhieu : filter_linear_mipmap, repeat_enable;
uniform vec3 nhuom_dat : source_color = vec3(0.78, 0.72, 0.67);
uniform vec3 nhuom_da : source_color = vec3(0.85, 0.88, 0.94);
uniform vec3 mau_tuyet : source_color = vec3(0.82, 0.84, 0.87);

varying vec3 vi_tri;

void vertex() {
	vi_tri = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 uv = vi_tri.xz;
	vec3 arm_d = texture(dat_arm, uv * 0.55).rgb;
	vec3 arm_s = texture(da_arm, uv * 0.42).rgb;
	float n = texture(nhieu, uv * 0.9).r * 0.6 + texture(nhieu, uv * 4.3).r * 0.4;
	float lat = smoothstep(0.35, 0.65, COLOR.r + (n - 0.5) * 0.7);
	vec3 mau = mix(texture(dat_mau, uv * 0.55).rgb * nhuom_dat, texture(da_mau, uv * 0.42).rgb * nhuom_da, lat);
	vec3 pt = mix(texture(dat_pt, uv * 0.55).rgb, texture(da_pt, uv * 0.42).rgb, lat);
	vec3 arm = mix(arm_d, arm_s, lat);
	// Tuyết lấp chỗ trũng trước, chừa mặt đá và cục đất nhô lên
	float day = COLOR.a * 1.25 + (n - 0.5) * 0.75 + (0.6 - arm.r) * 0.55 - 0.28;
	float tuyet = smoothstep(0.12, 0.34, day);
	float suong = smoothstep(-0.25, 0.25, day) * 0.28;
	ALBEDO = mix(mau, mau_tuyet * mix(0.82, 1.0, n), max(tuyet, suong));
	vec3 pts = texture(tuyet_pt, uv * 0.7).rgb * 0.5 + texture(tuyet_pt, uv * 3.1).rgb * 0.5;
	NORMAL_MAP = mix(pt, pts, tuyet);
	NORMAL_MAP_DEPTH = mix(1.4, 1.1, tuyet);
	ROUGHNESS = mix(mix(arm.g, 0.45, COLOR.g * 0.35), 0.8, tuyet);
	SPECULAR = 0.4;
	AO = mix(arm.r, 1.0, tuyet * 0.8);
}
