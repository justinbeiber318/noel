shader_type spatial;
render_mode cull_disabled;
// Hạ An ba chiều trong gương (canh/an_guong.gd): cổ vặn dần từ vai lên, giống quay() trong blender/chup_an.py.

uniform int loai = 0;  // 0 da, 1 mắt, 2 tóc, 3 răng
uniform float quay_dau = 0.0;  // radian, dương là sang trái cô
uniform float ngua = 0.0;
uniform vec3 tam_mat = vec3(0.0);
uniform vec2 liec = vec2(0.0);  // mét, con ngươi lệch bao nhiêu
varying vec3 goc;
varying vec3 ngoai;

vec3 van(vec3 p, float a, float b, vec3 truc) {
	p -= truc;
	p = vec3(p.x, p.y * cos(b) - p.z * sin(b), p.y * sin(b) + p.z * cos(b));
	p = vec3(p.x * cos(a) + p.z * sin(a), p.y, -p.x * sin(a) + p.z * cos(a));
	return p + truc;
}

void vertex() {
	goc = VERTEX;
	float k = clamp((VERTEX.y - 1.375) / 0.095, 0.0, 1.0);
	k = k * k * (3.0 - 2.0 * k);
	vec3 truc = vec3(0.0, 1.49, 0.04);
	vec3 ra = VERTEX - vec3(0.0, min(VERTEX.y, 1.56), 0.035);
	VERTEX = van(VERTEX, quay_dau * k, ngua * k, truc);
	NORMAL = van(NORMAL, quay_dau * k, ngua * k, vec3(0.0));
	ngoai = (MODELVIEW_MATRIX * vec4(van(ra, quay_dau * k, ngua * k, vec3(0.0)), 0.0)).xyz;
}

void fragment() {
	ROUGHNESS = 0.5;
	SPECULAR = 0.4;
	if (loai == 1) {
		float r = distance(goc.xy, tam_mat.xy + liec) * 100.0;
		vec3 c = mix(vec3(0.002), vec3(0.060, 0.024, 0.010), smoothstep(0.21, 0.26, r));
		c = mix(c, vec3(0.035, 0.013, 0.006), smoothstep(0.26, 0.50, r));
		c = mix(c, vec3(0.006, 0.004, 0.003), smoothstep(0.50, 0.60, r));
		ALBEDO = mix(c, vec3(0.50, 0.43, 0.39), smoothstep(0.60, 0.69, r));
		ROUGHNESS = 0.06;
		SPECULAR = 0.6;
	} else if (loai == 2) {
		ALBEDO = COLOR.rgb * 1.7;
		ROUGHNESS = 0.42;
		SPECULAR = 0.5;
		NORMAL = normalize(normalize(ngoai) + 0.35 * NORMAL * sign(dot(NORMAL, ngoai)));
	} else if (loai == 3) {
		ALBEDO = vec3(0.45, 0.39, 0.30);
		ROUGHNESS = 0.3;
	} else {
		ALBEDO = COLOR.rgb;
		BACKLIGHT = COLOR.rgb * vec3(0.30, 0.10, 0.06);
	}
}
