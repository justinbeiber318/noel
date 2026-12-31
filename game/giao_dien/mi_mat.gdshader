shader_type canvas_item;
// Mắt mở dần: hai mi cong khép vào giữa, hình còn nhoè khi mới dậy.

uniform sampler2D man : hint_screen_texture, filter_linear_mipmap, repeat_disable;
uniform float mo : hint_range(0.0, 1.0) = 0.0;
uniform float nhoe : hint_range(0.0, 5.0) = 3.0;

void fragment() {
	vec2 p = SCREEN_UV - 0.5;
	float cao = mo * 0.95 * (1.0 - 1.1 * p.x * p.x);
	float mi = smoothstep(cao - 0.16 * (1.1 - mo), cao + 0.02, abs(p.y));
	COLOR = vec4(mix(textureLod(man, SCREEN_UV, nhoe).rgb, vec3(0.012, 0.004, 0.003), mo >= 1.0 ? 0.0 : mi), 1.0);
}
