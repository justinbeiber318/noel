shader_type spatial;
render_mode cull_disabled, depth_draw_never, specular_disabled, shadows_disabled;
// Tơ nhện phủ bụi. COLOR.r là mức đung đưa: 0 ở chỗ neo vào tường, 1 ở giữa tấm hoặc cuối sợi treo.

uniform sampler2D anh : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform float dam : hint_range(0.0, 2.0) = 1.0;
uniform float gio = 0.018;

void vertex() {
	vec3 p = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float t = TIME * 0.7 + p.x * 1.7 + p.z * 2.3;
	VERTEX += vec3(sin(t), 0.3 * sin(t * 1.3), cos(t * 0.83)) * gio * COLOR.r * (0.6 + 0.4 * sin(TIME * 0.23 + p.z));
}

void fragment() {
	vec4 m = texture(anh, UV);
	float xa = -VERTEX.z;
	ALBEDO = m.rgb * 0.8;
	// Sợi mảnh hơn một điểm ảnh thì mờ hẳn đi: bù lại khi ở xa. Sát mặt thì tan ra.
	ALPHA = clamp(m.a * dam * (1.0 + 0.12 * xa), 0.0, 1.0) * smoothstep(0.25, 0.7, xa);
	ROUGHNESS = 1.0;
	BACKLIGHT = vec3(0.5, 0.48, 0.44);
	NORMAL = normalize(NORMAL + VIEW);  // tơ không có mặt phẳng, quay nửa chừng về phía người nhìn
}
