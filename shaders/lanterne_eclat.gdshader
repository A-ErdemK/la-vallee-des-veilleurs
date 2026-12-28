// L'éclat où le rayon touche le verre.
shader_type spatial;
render_mode unshaded, cull_disabled, blend_add, depth_draw_never, fog_disabled;
#include "res://shaders/lanterne_commun.gdshaderinc"
uniform float rai_force = 0.0;
void vertex() {
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
	VERTEX *= 7.0;
}
void fragment() {
	vec2 q = (UV - 0.5) * 2.0;
	float d = length(q);
	float etoile = exp(-abs(q.y) * 28.0) * max(1.0 - abs(q.x), 0.0) + exp(-abs(q.x) * 28.0) * max(0.6 - abs(q.y), 0.0);
	ALBEDO = OR * 1.6;
	ALPHA = clamp(pow(max(1.0 - d, 0.0), 3.0) + etoile * 0.8, 0.0, 1.0) * smoothstep(0.4, 0.95, rai_force) * (0.85 + 0.15 * sin(temps * 30.0));
}
