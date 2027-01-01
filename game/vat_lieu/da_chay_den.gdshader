shader_type spatial;
render_mode cull_disabled;
// Da người cháy: than đen, tro xám, chỗ lột đỏ ướt, kẽ nứt. Màu đỉnh: đỏ = hốc tối, lục = con ngươi, lam = răng, lục + lam = chuông đồng ám muội.
uniform float sang = 1.0;
uniform float mat_sang = 0.16;
// Thấp hơn mức này (mét, theo vật) thì không vẽ: chỉ lấy khuôn mặt.
uniform float cat = -10.0;
// 1: nhiều mảng lột đỏ, 0: chỉ còn than.
uniform float lot_da = 1.0;
varying vec3 cho;
varying vec4 m;

float bam(vec3 p) {
	p = fract(p * 0.3183099 + 0.1);
	p *= 17.0;
	return fract(p.x * p.y * p.z * (p.x + p.y + p.z));
}

float nhieu(vec3 p) {
	vec3 i = floor(p), f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(mix(bam(i), bam(i + vec3(1, 0, 0)), f.x), mix(bam(i + vec3(0, 1, 0)), bam(i + vec3(1, 1, 0)), f.x), f.y),
		mix(mix(bam(i + vec3(0, 0, 1)), bam(i + vec3(1, 0, 1)), f.x), mix(bam(i + vec3(0, 1, 1)), bam(i + vec3(1, 1, 1)), f.x), f.y), f.z);
}

float lop(vec3 p) {
	return 0.5 * nhieu(p) + 0.27 * nhieu(p * 2.1) + 0.15 * nhieu(p * 4.3) + 0.08 * nhieu(p * 9.1);
}

void vertex() {
	cho = VERTEX;
	m = COLOR;
}

void fragment() {
	if (cho.y < cat) {
		discard;
	}
	vec3 p = cho * 38.0;
	float a = lop(p), b = lop(p * 0.42 + 9.0), nut = abs(lop(p * 1.3 + 4.0) - 0.5);
	vec3 than_ = mix(vec3(0.010, 0.008, 0.007), vec3(0.062, 0.052, 0.046), smoothstep(0.42, 0.78, a));
	float lot = smoothstep(0.57, 0.68, b) * lot_da;
	than_ = mix(than_, mix(vec3(0.075, 0.007, 0.004), vec3(0.17, 0.026, 0.015), a), lot * 0.85);
	than_ *= 0.35 + 0.65 * smoothstep(0.0, 0.05, nut);
	float dong = min(m.g, m.b), ngd = m.g - dong, rang = m.b - dong;
	than_ = mix(than_, vec3(0.26, 0.20, 0.11) * (0.5 + 0.6 * a), rang);
	than_ = mix(than_, vec3(0.002), clamp(m.r * 1.3, 0.0, 1.0));
	vec3 dong_ = mix(vec3(0.30, 0.17, 0.06), vec3(0.02, 0.016, 0.012), smoothstep(0.42, 0.68, a));
	ALBEDO = mix(mix(than_ * sang * 0.7, vec3(0.22, 0.22, 0.18), ngd), dong_, dong);
	METALLIC = 0.55 * dong;
	ROUGHNESS = mix(mix(mix(0.85, 0.32, lot), 1.0, m.r), 0.45, dong);
	SPECULAR = 0.5 * (1.0 - m.r);
	EMISSION = vec3(0.85, 0.9, 0.82) * ngd * mat_sang;
	float h = a * 0.006;
	vec3 dx = dFdx(VERTEX), dy = dFdy(VERTEX);
	vec3 r1 = cross(dy, NORMAL), r2 = cross(NORMAL, dx);
	float det = dot(dx, r1);
	vec3 g = sign(det) * (dFdx(h) * r1 + dFdy(h) * r2);
	NORMAL = normalize(abs(det) * NORMAL - g);
}
