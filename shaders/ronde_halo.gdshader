// Le halo autour de la flamme : discret d'ordinaire, large quand elle s'embrase.
shader_type spatial;
render_mode unshaded, cull_disabled, blend_add, depth_draw_never, fog_disabled;
#include "res://shaders/ronde_commun.gdshaderinc"
uniform float force = 0.0;
uniform float efface = 0.0;
varying float pres;
void vertex() {
	pres = smoothstep(2.5, 6.0, distance(CAMERA_POSITION_WORLD, MODEL_MATRIX[3].xyz));
	float fort = clamp(force - 1.0, 0.0, 1.0);
	float l = mix(1.3, 4.6, fort);
	vec3 o = MODEL_MATRIX[3].xyz + vec3(0.0, mix(0.2, 0.9, fort), 0.0);
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], vec4(o, 1.0));
	VERTEX = vec3(VERTEX.x * l, (VERTEX.y - 0.5) * l, 0.0);
}
void fragment() {
	float d = length(UV - 0.5) * 2.0;
	float fort = clamp(force - 1.0, 0.0, 1.0);
	float g = pow(max(1.0 - d, 0.0), 3.4) * 1.15;
	ALBEDO = BRAISE * mix(0.30, 0.75, fort) * (0.9 + 0.1 * sin(temps * 11.0));
	ALPHA = g * min(force, 1.0);
	ALPHA *= pres * (1.0 - efface);
}
