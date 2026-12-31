shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, shadows_disabled, depth_draw_never;
// Tia loé bốn cánh, luôn quay về mắt người xem.

uniform float muc = 0.0;
uniform vec3 mau : source_color = vec3(1.0, 0.82, 0.5);

void vertex() {
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
}

void fragment() {
	vec2 p = abs(UV - 0.5) * 2.0;
	float tam = exp(-dot(p, p) * 22.0);
	float tia = exp(-p.x * 26.0 - p.y * 4.0) + exp(-p.y * 26.0 - p.x * 4.0);
	float ria = smoothstep(1.0, 0.6, max(p.x, p.y));
	ALBEDO = mau * (tam + tia * 0.8) * ria * muc * 1.6;
}
