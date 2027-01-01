shader_type canvas_item;
// Ghép cảnh nhà với gương mặt khổng lồ trong trời đêm. Mặt tan dần ở phía mái nhà.
uniform sampler2D canh : filter_linear;
uniform sampler2D mat : filter_linear, source_color;
uniform vec4 o_mat = vec4(0.45, -0.05, 0.6, 0.9);  // chỗ đặt ô mặt: x, y, rộng, cao (phần của màn hình)
uniform vec2 tan_day = vec2(0.60, 0.84);  // mặt mờ từ đâu tới đâu (phần của ô mặt)
uniform float hien : hint_range(0.0, 1.0) = 1.0;
uniform float toi_mep = 0.55;

void fragment() {
	vec3 c = texture(canh, UV).rgb;
	vec2 p = (UV - o_mat.xy) / o_mat.zw;
	if (p.x > 0.0 && p.x < 1.0 && p.y > 0.0 && p.y < 1.0) {
		vec4 m = texture(mat, p);
		float a = m.a * (1.0 - smoothstep(tan_day.x, tan_day.y, p.y));
		a *= smoothstep(0.08, 0.22, p.x) * smoothstep(0.84, 0.64, p.x);
		vec3 sac = m.a > 0.01 ? m.rgb / m.a : vec3(0.0);
		c = mix(c, sac, a * hien);
	}
	vec2 q = UV - 0.5;
	c *= 1.0 - toi_mep * smoothstep(0.25, 0.85, dot(q, q) * 2.0);
	COLOR = vec4(c, 1.0);
}
