shader_type spatial;
// Bề mặt bị lửa táp. COLOR.rgb nhuộm màu, COLOR.a là mức cháy: 0 lành, 0.4 ố vàng, 0.7 ám muội, 1 thành than.

uniform sampler2D anh_mau : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D anh_phap_tuyen : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D anh_arm : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nhieu : hint_default_black, filter_linear_mipmap, repeat_enable;
uniform float do_noi : hint_range(0.0, 3.0) = 1.2;
uniform float sang : hint_range(0.0, 6.0) = 1.0;
/** Than còn đỏ trong khe nứt. 0 là nguội hẳn. */
uniform float than_do : hint_range(0.0, 6.0) = 0.0;
/** Tro trắng bám trên mặt than. */
uniform float tro : hint_range(0.0, 1.0) = 0.35;

/** Tường ẩm mốc: chân tường và sát trần đen mốc, vữa ố loang. 0 là sạch. */
uniform float am_moc : hint_range(0.0, 1.0) = 0.0;
// Sơn nứt bong, và vữa lở lòi gạch bên dưới (chỉ dùng khi am_moc > 0)
uniform sampler2D anh_son : source_color, hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D son_phap_tuyen : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D anh_lo : source_color, hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D lo_phap_tuyen : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D mat_na : hint_default_black, filter_linear_mipmap_anisotropic, repeat_enable;
/** Phòng trẻ em ít mốc hơn, để tranh trên tường còn đọc được: x nhỏ, x lớn, z nhỏ, z lớn, chỉ tầng trệt. */
uniform vec4 phong_tranh = vec4(-0.1, 3.8, -13.0, -8.3);

varying vec3 vi_tri;
varying vec3 phap_tg;

void vertex() {
	vi_tri = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	phap_tg = normalize(MODEL_NORMAL_MATRIX * NORMAL);
}

// Chỗ vữa rơi từng mảng: trên 0 là đã rơi
float lo_vua(vec2 o, float cao) {
	return texture(nhieu, o * 0.17 + 0.29).r * 0.62 + texture(nhieu, o * 0.9 + 0.6).r * 0.25 + texture(nhieu, o * 4.1).r * 0.13
		+ 0.10 * exp(-cao * 1.8) - 0.60;
}

void fragment() {
	// Toạ độ theo mặt: tường dùng chiều đứng để vệt muội kéo lên như lưỡi lửa
	bool nam = abs(phap_tg.y) > 0.6;
	vec2 o = nam ? vi_tri.xz : vec2(vi_tri.x + vi_tri.z, -vi_tri.y);
	float to = texture(nhieu, o * vec2(0.42, nam ? 0.42 : 0.16)).r;
	float vua = texture(nhieu, o * vec2(1.5, nam ? 1.5 : 0.8) + 0.37).r;
	float nho = texture(nhieu, o * 5.0 + 0.11).r;
	float chay = COLOR.a + (to - 0.5) * 0.75 + (vua - 0.5) * 0.4 + (nho - 0.5) * 0.16;
	chay *= smoothstep(0.02, 0.2, COLOR.a);

	vec3 mau = texture(anh_mau, UV).rgb * COLOR.rgb * sang;
	vec3 arm = texture(anh_arm, UV).rgb;
	vec3 pt = texture(anh_phap_tuyen, UV).rgb;
	float uot = 0.0;
	if (am_moc > 0.0 && !nam) {
		float cao = mod(vi_tri.y + 0.02, 3.2);
		bool tranh = vi_tri.x > phong_tranh.x && vi_tri.x < phong_tranh.y && vi_tri.z > phong_tranh.z && vi_tri.z < phong_tranh.w && vi_tri.y < 3.1;
		float am = am_moc * (tranh ? 0.35 : 1.0);
		float lon = texture(nhieu, o * vec2(0.13, 0.09) + 0.53).r;
		// Hai lượt ảnh sơn, lượt sau lật ngang và to hơn, trộn theo nhiễu để không thấy lặp
		vec2 uv2 = vec2(0.37 - UV.x * 0.63, UV.y * 0.63 + 0.21);
		float chon = smoothstep(0.46, 0.54, texture(nhieu, o * 0.31 + 0.9).r);
		vec3 son = mix(texture(anh_son, UV).rgb, texture(anh_son, uv2).rgb, chon);
		vec3 na = mix(texture(mat_na, UV).rgb, texture(mat_na, uv2).rgb, chon);
		vec3 ps2 = texture(son_phap_tuyen, uv2).rgb;
		ps2.x = 1.0 - ps2.x;
		pt = mix(texture(son_phap_tuyen, UV).rgb, ps2, chon);
		float ct = texture(mat_na, o * 0.47 + 0.13).b;
		float bong = na.r;
		mau = mix(son * COLOR.rgb * vec3(1.18, 0.88, 0.57) * sang * 0.92, son * vec3(0.5, 0.44, 0.36), bong);
		arm = vec3(1.0 - 0.5 * bong, mix(0.72, 0.95, bong), 0.0);
		float lo = tranh ? -1.0 : lo_vua(o, cao);
		float da_lo = smoothstep(0.0, 0.006, lo);
		if (lo > -0.03) {
			vec3 gach = texture(anh_lo, UV * 1.08 + 0.3).rgb;
			mau = mix(mau * (1.0 - 0.45 * smoothstep(-0.02, 0.0, lo)), gach * vec3(0.56, 0.5, 0.44) * smoothstep(-0.006, 0.03, lo), da_lo);
			pt = mix(pt, texture(lo_phap_tuyen, UV * 1.08 + 0.3).rgb, da_lo);
			// Mép vữa dày: nghiêng theo chiều dốc của mảng lở
			float mep = exp(-pow((lo - 0.002) / 0.008, 2.0));
			vec2 doc_ = vec2(lo_vua(o + vec2(0.012, 0.0), cao) - lo, lo_vua(o + vec2(0.0, 0.012), cao) - lo);
			pt.xy = clamp(pt.xy + vec2(0.0, -1.0) * doc_.y * 22.0 * mep + vec2(doc_.x * 12.0 * mep, 0.0), 0.0, 1.0);
			arm = mix(arm, vec3(0.8, 0.95, 0.0), da_lo);
		}
		mau *= 0.6 + 0.8 * ct;
		float rong = lon * 0.6 + to * 0.25 + vua * 0.15 + (ct - 0.5) * 0.12;
		mau = mix(mau, mau * vec3(0.5, 0.4, 0.27), smoothstep(0.42, 0.62, rong) * am * 0.8);  // ố nước
		float ria = exp(-pow((rong - 0.47) / 0.022, 2.0));
		mau *= 1.0 - 0.3 * ria * am * smoothstep(0.35, 0.65, vua);
		float li_ti = texture(nhieu, o * 17.0).r;
		float moc = smoothstep(0.70, 0.84, (li_ti - 0.5) * 0.34 + (ct - 0.5) * 0.28 + vua * 0.45 + nho * 0.3 + lon * 0.3 + 0.55 * exp(-cao * 2.2) + 0.4 * exp(-(3.0 - cao) * 2.6));
		mau = mix(mau, mix(vec3(0.012, 0.016, 0.010), vec3(0.04, 0.05, 0.028), nho), moc * 0.9 * am);
		float chay_doc = smoothstep(0.55, 0.75, texture(nhieu, vec2((vi_tri.x + vi_tri.z) * 1.9, vi_tri.y * 0.06)).r);
		mau *= 1.0 - 0.5 * chay_doc * am * smoothstep(0.6, 2.6, cao);
		uot = chay_doc * smoothstep(0.45, 0.65, lon) * am * (1.0 - da_lo);  // vệt nước còn ẩm, bắt đèn
	}

	mau = mix(mau, mau * vec3(0.6, 0.47, 0.35), smoothstep(0.18, 0.42, chay));
	mau = mix(mau, vec3(0.022, 0.018, 0.016) + mau * 0.08, smoothstep(0.4, 0.66, chay));
	float than = smoothstep(0.72, 0.9, chay);
	// Gỗ thành than nứt ô vuông kiểu da cá sấu
	vec2 q = o * vec2(17.0, 11.0) + (vec2(vua, nho) - 0.5) * 2.2;
	vec2 khung = abs(fract(q) - 0.5);
	float nut = smoothstep(0.38, 0.49, max(khung.x, khung.y)) * than;
	mau = mix(mau, vec3(0.012, 0.011, 0.011), than * 0.7);
	mau = mix(mau, vec3(0.32, 0.31, 0.3), than * tro * smoothstep(0.52, 0.72, nho * 0.5 + vua * 0.5) * (1.0 - nut));

	// Than hồng thở chậm, không nhấp nháy
	float cho = smoothstep(0.55, 0.72, texture(nhieu, o * 0.9 + 0.71).r + (vua - 0.5) * 0.3);
	float tho = 0.75 + 0.25 * sin(TIME * 0.9 + to * 14.0);
	EMISSION = vec3(1.0, 0.24, 0.035) * than_do * tho * cho * (nut + than * 0.05);

	ALBEDO = mau;
	ROUGHNESS = clamp(mix(arm.g, 0.82, smoothstep(0.4, 0.7, chay)) - 0.42 * uot, 0.05, 1.0);
	METALLIC = 0.0;
	AO = arm.r * (1.0 - nut * 0.6);
	NORMAL_MAP = pt;
	NORMAL_MAP_DEPTH = do_noi;
}
