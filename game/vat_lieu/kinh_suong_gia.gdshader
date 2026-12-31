shader_type spatial;
render_mode depth_draw_never;
// Kính cửa sổ đóng băng ở mép và góc dưới, giữa trong để thấy bên trong nhà.

uniform sampler2D nhieu : filter_linear_mipmap, repeat_enable;
uniform vec3 mau_bang : source_color = vec3(0.93, 0.78, 0.58);
uniform float phat_sang : hint_range(0.0, 3.0) = 0.35;

void fragment() {
	vec2 o = fract(UV * vec2(2.0, 1.0));
	float mep = min(min(o.x, 1.0 - o.x) * 1.4, min(UV.y * 1.2, (1.0 - UV.y) * 2.2));
	float n = texture(nhieu, UV * 1.4).r * 0.6 + texture(nhieu, UV * 5.0).r * 0.4;
	float bang = smoothstep(0.30, 0.02, mep + (n - 0.5) * 0.35);
	float hat = texture(nhieu, UV * 14.0).r;
	ALBEDO = mau_bang;
	EMISSION = mau_bang * vec3(1.0, 0.62, 0.28) * bang * phat_sang * (0.6 + 0.8 * hat);
	ALPHA = clamp(0.06 + bang * (0.55 + 0.4 * hat), 0.0, 0.95);
	ROUGHNESS = mix(0.06, 0.6, bang);
	SPECULAR = 0.6;
}
