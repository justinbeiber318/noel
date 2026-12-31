shader_type canvas_item;
// Máu bắn lên màn hình: vệt loang, tia văng từ giữa ra, giọt li ti và dòng chảy xuống.
// tien: 0 chưa có, 1 đã chảy hết. mam: mỗi lần bắn một hình khác.

uniform float tien : hint_range(0.0, 1.0) = 0.0;
uniform float mam = 0.0;
uniform float ti_le = 1.778;

float ma(float n) {
	return fract(sin(n * 127.1 + mam * 311.7) * 43758.5453);
}

float ma2(vec2 p) {
	// Băm số nguyên: không lệch ở ranh giới ô như sin
	uvec2 q = uvec2(ivec2(floor(p + 0.5)) + ivec2(4096)) * uvec2(1597334673u, 3812015801u);
	uint n = (q.x ^ q.y ^ uint(mam * 97.0)) * 1597334673u;
	n ^= n >> 15u;
	n *= 2246822519u;
	n ^= n >> 13u;
	return float(n >> 8u) / 16777215.0;
}

float nhieu(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(ma2(i), ma2(i + vec2(1.0, 0.0)), f.x), mix(ma2(i + vec2(0.0, 1.0)), ma2(i + vec2(1.0, 1.0)), f.x), f.y);
}

float gop(float a, float b, float k) {
	float h = max(k - abs(a - b), 0.0) / k;
	return min(a, b) - h * h * k * 0.25;
}

float doan(vec2 p, vec2 a, vec2 b, float ra, float rb) {
	vec2 pa = p - a;
	vec2 ba = b - a;
	float h = clamp(dot(pa, ba) / max(dot(ba, ba), 1e-6), 0.0, 1.0);
	return length(pa - ba * h) - mix(ra, rb, h);
}

// Khoảng cách tới mép máu, âm là bên trong.
float mep(vec2 goc_p) {
	vec2 meo = vec2(nhieu(goc_p * 7.0), nhieu(goc_p * 7.0 + 31.0)) - 0.5;
	meo += (vec2(nhieu(goc_p * 23.0 + 7.0), nhieu(goc_p * 23.0 + 53.0)) - 0.5) * 0.35;
	vec2 p = goc_p + meo * 0.075;
	float d = 1.0;
	for (int i = 0; i < 22; i++) {
		float k = float(i);
		float no = smoothstep(0.0, 0.10, tien - ma(k + 60.0) * 0.08);
		if (no <= 0.0) {
			continue;
		}
		float g = (k + ma(k)) / 22.0 * TAU;
		vec2 huong = vec2(cos(g), sin(g));
		// Dồn ra rìa để vẫn thấy mặt nạ ở giữa
		vec2 tam = huong * vec2(ti_le * 0.5, 0.5) * mix(0.72, 1.12, ma(k + 20.0));
		float r = mix(0.014, 0.10, pow(ma(k + 40.0), 2.0)) * no;
		d = gop(d, length(p - tam) - r, 0.05);
		// Tia văng ra ngoài, thuôn nhọn
		d = gop(d, doan(p, tam, tam + huong * (r * 1.6 + 0.07 * ma(k + 90.0)) * no, r * 0.45, 0.002), 0.03);
		// Dòng chảy, đầu dòng đọng thành giọt
		float dai = (0.10 + r * 4.5) * ma(k + 100.0) * smoothstep(0.12, 1.0, tien);
		vec2 dau = tam + vec2((ma(k + 120.0) - 0.5) * r, r * 0.6);
		vec2 q = vec2(goc_p.x + 0.004 * sin(goc_p.y * 30.0 + k), goc_p.y);
		d = gop(d, doan(q, dau, dau + vec2(0.0, dai), 0.005 * no, 0.0025 * no), 0.02);
		d = gop(d, length(q - dau - vec2(0.0, dai)) - (0.0035 + r * 0.05) * no, 0.012);
	}
	// Giọt li ti, lệch tâm ô để không thành hàng
	for (int lop = 0; lop < 2; lop++) {
		vec2 o = goc_p * (lop == 0 ? 15.0 : 34.0) + float(lop) * 9.7;
		vec2 id = floor(o);
		float co = ma2(id + 3.0);
		vec2 lech = vec2(ma2(id + 11.0), ma2(id + 23.0)) * 0.6 + 0.2;
		float day_dac = smoothstep(0.18, 0.6, length(goc_p)) * smoothstep(0.35, 0.7, nhieu(goc_p * 4.0 + 17.0));
		float r = mix(0.05, 0.19, ma2(id + 41.0)) * step(1.0 - 0.45 * day_dac, co) * step(0.02, tien);
		if (r > 0.0) {
			d = min(d, (length(fract(o) - lech) - r) / (lop == 0 ? 15.0 : 34.0));
		}
	}
	return d;
}

void fragment() {
	vec2 p = vec2((UV.x - 0.5) * ti_le, UV.y - 0.5);
	float d = mep(p);
	float phu = smoothstep(0.0015, -0.0015, d);
	float day = smoothstep(0.0, 0.035, -d);
	// Mép mỏng đỏ tươi, chỗ dày gần như đen
	vec3 mau = mix(vec3(0.19, 0.003, 0.003), vec3(0.028, 0.0, 0.001), day * (0.7 + 0.3 * nhieu(p * 12.0)));
	// Ánh ướt trên gờ quay về phía sáng
	vec2 doc = vec2(dFdx(d), dFdy(d)) / max(fwidth(p.y), 1e-5);
	float go = smoothstep(0.0, 0.006, -d) * (1.0 - smoothstep(0.006, 0.02, -d));
	mau += vec3(0.30, 0.10, 0.08) * go * pow(max(0.0, dot(normalize(doc + 1e-5), normalize(vec2(-0.5, -0.85)))), 6.0);
	float vien = smoothstep(0.35, 0.95, length(p / vec2(ti_le * 0.6, 0.6))) * smoothstep(0.0, 0.1, tien) * 0.88;
	float a = max(phu * 0.97, vien);
	COLOR = vec4(mix(vec3(0.05, 0.0, 0.0), mau, phu), a);
}
