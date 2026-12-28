// Le filet de fumée d'une chandelle éteinte.
shader_type spatial;
render_mode unshaded, cull_disabled, blend_mix, depth_draw_never, fog_disabled;
#include "res://shaders/ronde_commun.gdshaderinc"
uniform float force = 0.0;
varying float pres;
uniform float graine = 0.0;
void vertex() {
	pres = smoothstep(2.5, 6.0, distance(CAMERA_POSITION_WORLD, MODEL_MATRIX[3].xyz));
	vec3 o = MODEL_MATRIX[3].xyz;
	vec3 vers = CAMERA_POSITION_WORLD - o; vers.y = 0.0;
	vec3 cote = normalize(cross(vec3(0.0, 1.0, 0.0), vers));
	float y = VERTEX.y * 1.9;
	vec3 p = o + cote * (VERTEX.x * (0.10 + y * 0.30) + sin(y * 3.0 - temps * 1.7 + graine * 9.0) * 0.09 * y) + vec3(0.0, y, 0.0);
	POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(p, 1.0);
}
void fragment() {
	float h = 1.0 - UV.y;
	float a = texture(bruit, vec2(UV.x * 0.30 + graine, h * 0.55 - temps * 0.22)).g;
	float x = UV.x - 0.5 + (a - 0.5) * 0.6 * h;
	ALBEDO = vec3(0.30, 0.38, 0.55);
	ALPHA = smoothstep(0.22, 0.0, abs(x)) * smoothstep(1.0, 0.15, h) * smoothstep(0.25, 0.7, a) * 0.85 * clamp(1.0 - force * 2.0, 0.0, 1.0);
	ALPHA *= pres;
}
