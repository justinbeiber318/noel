shader_type spatial;
render_mode unshaded, blend_mix, shadows_disabled, cull_disabled;
// Hạ An trong kính: trộn hai ảnh góc đầu kề nhau.
uniform sampler2D tu : source_color, filter_linear_mipmap;
uniform sampler2D sang : source_color, filter_linear_mipmap;
uniform float k : hint_range(0.0, 1.0) = 0.0;
uniform float sang_to = 1.0;

void fragment() {
	vec4 a = texture(tu, UV), b = texture(sang, UV);
	float m = mix(a.a, b.a, k);
	ALBEDO = mix(a.rgb * a.a, b.rgb * b.a, k) / max(m, 0.001) * sang_to;
	ALPHA = m;
}
