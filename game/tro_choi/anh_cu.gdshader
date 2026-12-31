shader_type canvas_item;
// Tấm ảnh cũ đè lên cảnh thật: lệch nhiều thì nhoè, tách màu và chập chờn; gần khớp thì rõ dần.

uniform float ro : hint_range(0.0, 1.0) = 0.0;
uniform float khop : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	float x = (1.0 - ro) * 0.012;
	float nhoe = (1.0 - ro) * 2.2;
	float r = textureLod(TEXTURE, UV + vec2(x, 0.0), nhoe).r;
	float g = textureLod(TEXTURE, UV, nhoe).g;
	float b = textureLod(TEXTURE, UV - vec2(x, 0.0), nhoe).b;
	vec3 mau = vec3(r, g, b);
	float sang = dot(mau, vec3(0.3, 0.59, 0.11));
	mau = mix(mau, vec3(sang) * vec3(1.35, 0.85, 0.5), 0.55) * (1.25 + 0.5 * khop);
	float mep = smoothstep(0.0, 0.06, UV.x) * smoothstep(1.0, 0.94, UV.x) * smoothstep(0.0, 0.08, UV.y) * smoothstep(1.0, 0.92, UV.y);
	float cho = 1.0 - 0.12 * (1.0 - ro) * sin(TIME * 13.0 + UV.y * 9.0);
	COLOR = vec4(mau * COLOR.rgb, mix(0.2, 0.68, ro) * mix(cho, 1.0, khop) * mep);
}
