// Les étincelles de l'embrasement.
shader_type spatial;
render_mode unshaded, cull_disabled, blend_add, depth_draw_never, fog_disabled;
#include "res://shaders/ronde_commun.gdshaderinc"
uniform float force = 0.0;
varying float al;
void vertex() {
	vec4 g = INSTANCE_CUSTOM;
	float t = fract(temps * (0.75 + 0.7 * g.z) + g.w);
	float a = g.x * 6.2832 + temps * 0.7;
	float r = 0.15 + g.y * 1.1 * sqrt(t);
	vec3 p = MODEL_MATRIX[3].xyz + vec3(cos(a) * r, t * (1.6 + 3.0 * g.z), sin(a) * r);
	al = clamp(force - 1.0, 0.0, 1.0) * (1.0 - t);
	float e = 0.035 + 0.045 * g.y;
	vec3 vers = normalize(CAMERA_POSITION_WORLD - p);
	vec3 cote = normalize(cross(vec3(0.0, 1.0, 0.0), vers));
	POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(p + (cote * VERTEX.x * e * 0.6 + vec3(0.0, VERTEX.y * e * 2.2, 0.0)) * step(0.001, al), 1.0);
}
void fragment() {
	ALBEDO = vec3(4.0, 0.75, 0.20);
	ALPHA = al * smoothstep(0.5, 0.1, length(UV - 0.5));
}
