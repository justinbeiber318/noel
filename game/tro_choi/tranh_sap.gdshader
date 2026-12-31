shader_type spatial;
render_mode blend_mix, depth_draw_never;
// Tranh sáp màu tự hiện trên tường: nét ló ra từ trên xuống, theo hướng tô nguệch ngoạc.

uniform sampler2D anh : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform vec2 o = vec2(0.0);
uniform float tien : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	vec4 m = texture(anh, (UV + o) / vec2(3.0, 2.0));
	float quet = UV.y * 0.8 + 0.2 * abs(fract(UV.y * 7.0) * 2.0 - 1.0 - (UV.x * 2.0 - 1.0)) * 0.5;
	float hien = smoothstep(0.0, 0.06, tien * 1.08 - quet);
	ALBEDO = m.rgb * 0.75;
	EMISSION = m.rgb * 0.05;  // tắt đèn vẫn lờ mờ thấy
	ALPHA = m.a * hien;
	ROUGHNESS = 0.55;
	SPECULAR = 0.35;
}
