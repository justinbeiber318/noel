shader_type spatial;
// Ngọn lửa nhỏ trên tấm thẻ luôn quay về mắt nhìn: giọt nước lay theo gió, lõi vàng trắng, gốc xanh.
render_mode skip_vertex_transform, unshaded, blend_mix, depth_draw_never, shadows_disabled, cull_disabled;

uniform float manh : hint_range(0.0, 4.0) = 1.0;
uniform float lay = 1.0;
uniform float lech = 0.0;

float bam(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }

float nhieu(vec2 p) {
	vec2 i = floor(p), f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(bam(i), bam(i + vec2(1, 0)), f.x), mix(bam(i + vec2(0, 1)), bam(i + vec2(1, 1)), f.x), f.y);
}

void vertex() {
	// Quay quanh trục đứng về phía mắt
	vec3 goc = MODEL_MATRIX[3].xyz;
	vec3 toi = CAMERA_POSITION_WORLD - goc;
	toi.y = 0.0;
	toi = normalize(toi);
	vec3 ngang = normalize(cross(vec3(0, 1, 0), toi));
	float cx = length(MODEL_MATRIX[0].xyz), cy = length(MODEL_MATRIX[1].xyz);
	vec3 p = goc + ngang * VERTEX.x * cx + vec3(0, 1, 0) * VERTEX.y * cy;
	VERTEX = (VIEW_MATRIX * vec4(p, 1.0)).xyz;
	NORMAL = (VIEW_MATRIX * vec4(toi, 0.0)).xyz;
}

void fragment() {
	float y = 1.0 - UV.y;
	float x = (UV.x - 0.5) * 2.0;
	float mep = (1.0 - smoothstep(0.6, 0.98, abs(x))) * (1.0 - smoothstep(0.6, 0.97, y));  // không để lửa bị cắt vuông ở mép thẻ
	x *= 1.3;
	float t = TIME + lech;
	// Nhiễu cuộn lên, xé ngọn lửa thành nhiều lưỡi; gốc thì gần như đứng yên
	vec2 q = vec2(x * 1.6, y * 2.2 - t * 2.6);
	float n = nhieu(q) * 0.6 + nhieu(q * 2.3 + 7.0) * 0.28 + nhieu(q * 4.9 - 3.0) * 0.12;
	x += (nhieu(vec2(t * 1.7, y * 1.5)) - 0.5) * 0.5 * y * lay;
	float vo = 1.0 - pow(abs(x) * (1.15 + 0.5 * y), 1.6) - y * 0.95;
	float d = vo + (n - 0.5) * 1.7 * lay * smoothstep(0.0, 0.5, y) * 0.8;
	d *= smoothstep(0.0, 0.05, y + 0.03);
	d *= mep;
	float a = smoothstep(0.02, 0.3, d);
	vec3 mau = mix(vec3(0.75, 0.035, 0.002), vec3(1.0, 0.13, 0.006), smoothstep(0.1, 0.45, d));
	mau = mix(mau, vec3(1.0, 0.42, 0.06), smoothstep(0.5, 1.0, d));
	ALBEDO = mau * 1.5;
	ALPHA = clamp(a * manh, 0.0, 1.0) * 0.94;
}
