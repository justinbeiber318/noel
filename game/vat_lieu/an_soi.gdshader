shader_type spatial;
render_mode unshaded, blend_mix, shadows_disabled, cull_disabled;
// Hạ An trong kính: trộn hai ảnh góc đầu kề nhau, rồi chồng nét mặt lên ô vuông quanh mặt (O_MAT trong blender/chup_an.py).
uniform sampler2D tu : source_color, filter_linear_mipmap;
uniform sampler2D sang : source_color, filter_linear_mipmap;
uniform float k : hint_range(0.0, 1.0) = 0.0;
uniform float sang_to = 1.0;
// Bốn lớp: nét cũ, nét mới, miệng đang nói, chớp mắt. Mỗi lớp cũng hai ảnh góc đầu.
uniform sampler2D net_tu[4] : source_color, filter_linear, repeat_disable;
uniform sampler2D net_sang[4] : source_color, filter_linear, repeat_disable;
uniform vec4 muc = vec4(0.0);

vec4 gop(vec4 a, vec4 b) {
	return vec4(mix(a.rgb * a.a, b.rgb * b.a, k), mix(a.a, b.a, k));
}

void fragment() {
	vec4 c = gop(texture(tu, UV), texture(sang, UV));
	vec2 p = (UV * 768.0 - vec2(192.0, 90.0)) / 384.0;
	vec2 le = smoothstep(vec2(0.0), vec2(0.06), p) * smoothstep(vec2(0.0), vec2(0.06), 1.0 - p);
	float trong_o = le.x * le.y;
	if (trong_o > 0.0) {
		if (muc.x > 0.002) c = mix(c, gop(texture(net_tu[0], p), texture(net_sang[0], p)), muc.x * trong_o);
		if (muc.y > 0.002) c = mix(c, gop(texture(net_tu[1], p), texture(net_sang[1], p)), muc.y * trong_o);
		if (muc.z > 0.002) c = mix(c, gop(texture(net_tu[2], p), texture(net_sang[2], p)), muc.z * trong_o);
		float quanh_mat = smoothstep(0.38, 0.40, p.y) * (1.0 - smoothstep(0.48, 0.53, p.y));  // chớp mắt chỉ lấy vùng mí
		if (muc.w > 0.002) c = mix(c, gop(texture(net_tu[3], p), texture(net_sang[3], p)), muc.w * trong_o * quanh_mat);
	}
	ALBEDO = c.rgb / max(c.a, 0.001) * sang_to;
	ALPHA = c.a;
}
