shader_type spatial;
render_mode cull_disabled;
// Đồ bỏ hoang năm năm: bạc màu, bụi phủ mặt trên, vệt nước chảy, mốc từ chân lên, gỉ sét. GanVatLieu tự đổi vật liệu thường sang đây.

uniform sampler2D anh_mau : source_color, hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D anh_phap_tuyen : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D anh_arm : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nhieu : hint_default_black, filter_linear_mipmap, repeat_enable;
// Gỉ chụp thật và mặt nạ (G: sơn còn bám trên sắt, B: chi tiết bẩn), cong_cu/tao_be_mat.py
uniform sampler2D gi_mau : source_color, hint_default_black, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D gi_phap_tuyen : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D mat_na : hint_default_black, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 mau_goc : source_color = vec3(1.0);
uniform float mau_dinh = 0.0;  // 1: nhân màu đỉnh
uniform float nham = 1.0;
uniform float kim_loai = 0.0;
uniform float do_noi = 1.0;
uniform float bac : hint_range(0.0, 1.0) = 0.62;  // bạc màu
uniform float toi : hint_range(0.0, 1.0) = 0.5;
uniform float bui : hint_range(0.0, 1.0) = 0.75;
uniform float moc : hint_range(0.0, 1.0) = 0.8;
uniform float vet : hint_range(0.0, 1.0) = 0.8;
uniform float gi : hint_range(0.0, 1.0) = 0.0;
/** Vải rách: thủng lỗ chỗ, tả tơi ở mép dưới. */
uniform float rach : hint_range(0.0, 1.0) = 0.0;
uniform float cao_tang = 3.2;

varying vec3 vi_tri;
varying vec3 phap_tg;

void vertex() {
	vi_tri = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	phap_tg = normalize(MODEL_NORMAL_MATRIX * NORMAL);
}

// Nhiễu theo ba mặt, không phụ thuộc UV của từng mẫu
float ba(vec3 p, vec3 w) {
	return texture(nhieu, p.zy).r * w.x + texture(nhieu, p.xz).r * w.y + texture(nhieu, p.xy).r * w.z;
}

// Dựng lại hướng của mặt phẳng đang chiếu: t ngang, b lên
vec3 nghieng(vec3 n, int truc, vec2 g) {
	if (truc == 0) {
		return normalize(n + vec3(0.0, g.y, g.x));
	}
	return normalize(n + (truc == 1 ? vec3(g.x, 0.0, -g.y) : vec3(g.x, g.y, 0.0)));
}

void fragment() {
	vec3 mau = texture(anh_mau, UV).rgb * mau_goc * mix(vec3(1.0), COLOR.rgb, mau_dinh);
	vec3 arm = texture(anh_arm, UV).rgb;
	vec3 pt = texture(anh_phap_tuyen, UV).rgb;
	vec3 w = pow(abs(phap_tg), vec3(4.0));
	w /= w.x + w.y + w.z;
	float to_ = ba(vi_tri * 0.16, w), vua = ba(vi_tri * 0.5 + 3.1, w), nho = ba(vi_tri * 2.3 + 7.7, w);
	// Mặt hướng về trục nào thì chiếu theo trục đó, mép xé theo nhiễu nên không thấy đường ghép
	vec3 ww = abs(phap_tg) + (nho - 0.5) * vec3(0.25, -0.2, 0.15);
	int truc = ww.y > max(ww.x, ww.z) ? 1 : (ww.x > ww.z ? 0 : 2);
	vec2 uv = truc == 0 ? vec2(vi_tri.z, -vi_tri.y) : (truc == 1 ? vi_tri.xz : vec2(vi_tri.x, -vi_tri.y));
	float ct = texture(mat_na, uv * 0.72 + 0.19).b;
	float n = to_ * 0.5 + vua * 0.3 + nho * 0.2 + (ct - 0.5) * 0.3;
	float ngua = phap_tg.y;
	float cao_tren = mod(vi_tri.y + 0.02, cao_tang);
	float dung_ = 1.0 - smoothstep(0.3, 0.75, abs(ngua));

	if (rach > 0.0 && vua * 0.6 + nho * 0.4 + 0.1 * texture(nhieu, vec2(vi_tri.x + vi_tri.z, 0.3) * 1.6).r > mix(1.0, 0.59 + 0.1 * smoothstep(0.5, 1.9, cao_tren), rach)) {
		discard;
	}

	// Bạc và xỉn, chỗ loang không đều
	float sang = dot(mau, vec3(0.3, 0.59, 0.11));
	mau = mix(mau, vec3(sang) * vec3(1.05, 0.96, 0.82), bac);
	mau *= mix(1.0, 0.25 + 0.95 * smoothstep(0.25, 0.8, n), toi);
	mau *= 0.62 + 0.76 * ct;
	mau = min(mau, vec3(0.27, 0.24, 0.19));  // không còn gì trắng tinh

	// Gỉ: loang thành mảng, rìa cam lõi nâu đen
	float cao = mod(vi_tri.y + 0.02, cao_tang);
	float g = 0.0;  // gi là độ lan: 1 thì sắt gỉ gần hết, 0.5 thì vài mảng
	vec3 mau_gi = vec3(0.12, 0.05, 0.022);
	vec3 phap = phap_tg;
	if (gi > 0.0) {
		vec2 ug = uv * 1.35;
		float muc = clamp((vua * 0.5 + nho * 0.3 + to_ * 0.25 + (1.0 - arm.r) * 0.35 + 0.18 * exp(-cao * 3.0) - 0.30) / 0.36, 0.0, 1.0);
		float son = texture(mat_na, ug).g;
		float s = muc * 0.8 * mix(0.55, 1.0, gi) + (1.0 - son) * 0.42 - (1.0 - gi) * 0.08;
		g = smoothstep(0.57, 0.64, s);
		// Mảng sơn cong lên ở mép: lấy chênh lệch độ cao quanh điểm đang vẽ
		vec2 dd = vec2(son - texture(mat_na, ug + vec2(0.0022, 0.0)).g, texture(mat_na, ug + vec2(0.0, 0.0022)).g - son);
		float ria = smoothstep(0.36, 0.56, s) * (1.0 - smoothstep(0.66, 0.9, s));
		vec2 ur = uv * 1.1 + 0.4;
		vec3 pg = texture(gi_phap_tuyen, ur).rgb * 2.0 - 1.0;
		phap = nghieng(normalize(phap_tg), truc, pg.xy * 1.9 * g + dd * 1.5 * ria);
		mau_gi = texture(gi_mau, ur).rgb * mix(vec3(0.74, 0.62, 0.50), vec3(0.22, 0.185, 0.175), smoothstep(0.42, 0.68, nho * 0.55 + ct * 0.45));
		mau = mix(mau, mau * vec3(0.80, 0.52, 0.31), smoothstep(0.34, 0.57, s) * 0.8);  // ố cam quanh chỗ gỉ
		mau = mix(mau, mau_gi, g * 0.96);
	}

	// Vệt nước bẩn chảy dọc
	float ngang = mix(vi_tri.x, vi_tri.z, step(0.5, abs(phap_tg.x)));
	float chay = texture(nhieu, vec2(ngang * 1.3, vi_tri.y * 0.07)).r * 0.65 + texture(nhieu, vec2(ngang * 4.5, vi_tri.y * 0.13)).r * 0.35;
	float v = smoothstep(0.5, 0.64, chay + (ct - 0.5) * 0.25) * dung_ * vet;
	mau = mix(mau, mau * vec3(0.26, 0.19, 0.13) + mau_gi * 0.25 * gi, v);

	// Mốc đen xanh ăn từ chân đồ lên và trong kẽ
	float m = smoothstep(0.58, 0.70, n + 0.34 * exp(-cao * 2.6) + (1.0 - arm.r) * 0.25) * moc;
	mau = mix(mau, mix(vec3(0.018, 0.022, 0.014), vec3(0.05, 0.062, 0.035), nho), m * 0.9);

	// Bụi dày ở mặt ngửa, vón ở chỗ lõm
	float b = smoothstep(0.35, 0.85, ngua + (n - 0.5) * 0.5) * bui * mix(0.5, 1.0, smoothstep(0.3, 0.65, vua));
	mau = mix(mau, vec3(0.145, 0.132, 0.112) * (0.75 + 0.5 * nho), b * 0.85);

	ALBEDO = mau;
	NORMAL = normalize((VIEW_MATRIX * vec4(phap, 0.0)).xyz) * (FRONT_FACING ? 1.0 : -1.0);
	METALLIC = kim_loai * arm.b * (1.0 - max(max(g, m), b));
	ROUGHNESS = clamp(max(nham * arm.g, mix(0.45, 0.95, max(max(b, g), max(m, n)))), 0.3, 1.0);
	AO = arm.r;
	NORMAL_MAP = mix(pt, vec3(0.5, 0.5, 1.0), b * 0.6);
	NORMAL_MAP_DEPTH = do_noi * (1.0 - 0.5 * g);
}
