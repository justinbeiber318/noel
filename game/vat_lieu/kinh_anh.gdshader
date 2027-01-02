shader_type spatial;
render_mode unshaded, blend_premul_alpha, shadows_disabled;
// Kính khung ảnh thờ: soi lại căn phòng (ảnh từ máy quay đối xứng của kinh_soi.gd), thêm bụi, vệt tay lau và vệt loá chéo.
uniform sampler2D guong : source_color, hint_default_black, filter_linear;
uniform float soi = 0.0;  // độ rõ của hình soi
uniform float toi : hint_range(0.0, 1.0) = 0.12;  // kính làm ảnh bên dưới tối đi
uniform float loa = 0.05;
uniform float ngang = 1.0;  // mặt gương chiếm bao nhiêu bề ngang hình soi
uniform bool vua_mat = false;  // hình soi vừa khít mặt gương (guong_tam.gd), không phải cả khung nhìn

float bam(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float nhieu(vec2 p) {
	vec2 i = floor(p), f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(bam(i), bam(i + vec2(1, 0)), f.x), mix(bam(i + vec2(0, 1)), bam(i + vec2(1, 1)), f.x), f.y);
}

void fragment() {
	// Mặt kính cũ không phẳng tuyệt đối: hình soi hơi lượn
	vec2 s = vec2(1.0 - (vua_mat ? 0.5 + (UV.x - 0.5) * ngang : SCREEN_UV.x), vua_mat ? UV.y : SCREEN_UV.y) + (vec2(nhieu(UV * 5.0), nhieu(UV * 5.0 + 9.0)) - 0.5) * 0.004;
	vec3 hinh = texture(guong, s).rgb * soi;
	float vet = nhieu(vec2(UV.x * 5.0 + UV.y * 3.0, UV.y * 60.0 - UV.x * 42.0));  // vệt giẻ lau
	float bui = smoothstep(0.90, 1.0, nhieu(UV * 190.0)) * 0.5 + smoothstep(0.35, 0.0, min(min(UV.x, 1.0 - UV.x), min(UV.y, 1.0 - UV.y)) * 5.0) * 0.5;
	float cheo = UV.x + UV.y * 0.55 + VIEW.x * 1.4;  // vệt loá trượt theo góc nhìn
	float vach = smoothstep(0.62, 0.66, cheo) * smoothstep(0.86, 0.80, cheo) + 0.6 * smoothstep(0.91, 0.93, cheo) * smoothstep(0.99, 0.96, cheo);
	ALBEDO = hinh * (1.0 + (vet - 0.5) * 0.35) + vec3(0.86, 0.93, 1.0) * loa * (vach + bui * 0.45 + vet * 0.18);
	ALPHA = toi;
}
