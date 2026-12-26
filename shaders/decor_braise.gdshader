shader_type spatial;
render_mode specular_disabled, cull_disabled, shadows_disabled;
#include "commun.gdshaderinc"
#include "peinture.gdshaderinc"
// le verre des lanternes déposées : de la suie, et au fond une braise qui reconnaît celle du veilleur. Elle s'éveille à son approche, chacune à son tour, et s'endort après lui
uniform float porte = 7.5;
varying float eveil; varying float g; varying float y;
void vertex() {
	vec3 o = MODEL_MATRIX[3].xyz; g = h21(o.xz * 3.1); y = VERTEX.y; float d = distance(joueur.xz, o.xz) + 1.6 * g; eveil = smoothstep(porte, porte * 0.38, d) * smoothstep(5.0, 2.5, abs(joueur.y - o.y));
}
void fragment() {
	float n = vn(vec2(atan(NORMAL.x, NORMAL.z) * 2.0 + g * 30.0, y * 60.0)), t = floor(TIME * 12.0) / 12.0, v = 0.82 + 0.18 * sin(t * (4.0 + g * 3.0) + g * 40.0) * vn(vec2(t * 2.0, g * 50.0)); touche = n;
	vec3 suie = mix(L(vec3(0.24, 0.20, 0.25)), L(vec3(0.48, 0.41, 0.41)), smoothstep(0.35, 0.65, n)); float k = eveil * v, bas = smoothstep(0.13, -0.10, y + (n - 0.5) * 0.08);      // la lueur monte du fond
	ALBEDO = volume(suie, 0.4) * (1.0 - 0.7 * k); ROUGHNESS = 1.0;
	vec3 f = mix(L(vec3(0.85, 0.22, 0.06)), L(vec3(1.0, 0.72, 0.30)), smoothstep(0.35, 0.95, k * (0.45 + 0.75 * bas))); EMISSION = f * k * (0.55 + 1.9 * bas);
}
