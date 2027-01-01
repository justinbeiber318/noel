shader_type spatial;
// Ảnh thờ của bố: chuyển dần từ ảnh này sang ảnh khác, mặt ảnh gợn như nước khi đang đổi.
uniform sampler2D tu : source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D sang : source_color, filter_linear_mipmap_anisotropic;
uniform float k : hint_range(0.0, 1.0) = 0.0;
uniform float gon : hint_range(0.0, 1.0) = 0.0;
uniform float tu_sang : hint_range(0.0, 1.0) = 0.0;
uniform float dam : hint_range(0.0, 1.0) = 1.0;  // dìm ảnh xuống khi lửa rọi sát, kẻo cháy trắng

void fragment() {
	vec2 uv = UV;
	uv.x += sin(UV.y * 24.0 + TIME * 17.0) * 0.006 * gon;
	uv.y += sin(UV.x * 17.0 - TIME * 13.0) * 0.005 * gon;
	// Hiện dần từ chỗ tối (mắt, miệng) ra chỗ sáng
	vec3 a = texture(tu, uv).rgb, b = texture(sang, uv).rgb;
	float q = smoothstep(0.0, 0.45, k * 1.45 - dot(b, vec3(0.33)));
	ALBEDO = mix(a, b, clamp(max(q, k * k), 0.0, 1.0));
	EMISSION = ALBEDO * tu_sang;  // phòng tối đen vẫn thấy mặt
	ALBEDO = mix(pow(ALBEDO, vec3(1.6)), ALBEDO, smoothstep(0.5, 1.0, dam)) * dam;
	ROUGHNESS = 0.42;
	SPECULAR = 0.5 * smoothstep(0.5, 1.0, dam);  // ảnh bóng bắt ánh lửa thành quầng sáng ngay giữa mặt
}
