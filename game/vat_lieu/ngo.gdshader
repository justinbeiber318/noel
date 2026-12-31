shader_type spatial;
// Bắp ngô khô: hạt xếp hàng tạo bằng UV (u quanh bắp, v dọc bắp).

uniform float so_hang = 14.0;
uniform float so_hat = 30.0;

void fragment() {
	vec2 o = UV * vec2(so_hang, so_hat);
	vec2 tam = fract(o) - 0.5;
	vec2 ma = floor(o);
	float r = fract(sin(dot(ma, vec2(12.9898, 78.233))) * 43758.5453);
	float hat = smoothstep(0.52, 0.25, length(tam * vec2(1.0, 0.95)));
	// Nhìn xa thì hoà về màu trung bình cho khỏi nhiễu
	float gan = clamp(1.0 - fwidth(o.y) * 1.4, 0.0, 1.0);
	vec3 mau = COLOR.rgb * mix(0.78, mix(0.3, 0.8 + 0.3 * r, hat), gan);
	ALBEDO = mau;
	NORMAL_MAP = vec3(0.5 + tam * vec2(0.8, -0.8) * hat * gan, 1.0);
	NORMAL_MAP_DEPTH = 1.3;
	ROUGHNESS = mix(0.6, 0.38, hat * gan);
}
