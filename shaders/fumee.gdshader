shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never;
#include "commun.gdshaderinc"
// la fumée peinte : des volutes à l'encre lavée, rousses près du feu, bleues plus haut. INSTANCE_CUSTOM : y âge (0 à 1), x angle
varying float age; varying float gr;
void vertex() {
	age = INSTANCE_CUSTOM.y; gr = h21(vec2(float(INSTANCE_ID), 3.0)); mat4 mv = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]); float e = length(MODEL_MATRIX[0].xyz); MODELVIEW_MATRIX = mv * mat4(vec4(e, 0, 0, 0), vec4(0, e, 0, 0), vec4(0, 0, e, 0), vec4(0, 0, 0, 1));
}
void fragment() {
	vec2 q = (UV - 0.5) * 2.0; float t = floor(TIME * 12.0) / 12.0, r = length(q), a = atan(q.y, q.x) + r * (2.6 + 1.5 * gr) - t * 0.5 + gr * 6.0;
	float bord = 0.60 + 0.55 * (vn(q * 1.7 + vec2(gr * 30.0, age * 1.5 - t * 0.12)) - 0.5) + 0.05 * sin(a * 2.0), d = bord - r, vo = 0.6 * vn(q * vec2(2.2, 3.6) + vec2(gr * 9.0 + 0.8 * r, -t * 0.25)) + 0.4 * vn(vec2(a * 1.6, r * 5.0));
	vec3 c = mix(L(vec3(0.62, 0.35, 0.27)), L(vec3(0.40, 0.38, 0.50)), smoothstep(0.05, 0.45, age)); c *= mix(0.72, 1.18, step(0.52, vo)); c *= mix(1.0, 0.42, 0.75 * smoothstep(0.55, 0.95, heure));
	ALBEDO = c; ALPHA = step(0.0, d) * mix(0.55, 1.0, step(0.10, d)) * step(age * 0.85, 0.12 + vo) * smoothstep(0.0, 0.12, age) * smoothstep(1.0, 0.55, age) * 0.26;
}
