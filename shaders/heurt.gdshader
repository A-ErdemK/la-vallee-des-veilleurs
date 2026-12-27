shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled, depth_draw_never, depth_test_disabled;
#include "commun.gdshaderinc"
#include "crosse.gdshaderinc"
// l'éclat du coup : une étoile de pinceau, dessinée à 15 images par seconde
uniform float age = 0.0; uniform float graine = 0.0; uniform float angle = 0.0; uniform float fil = 0.0;      // fil : 1 quand l'éclat suit la lame
void vertex() { vec3 o = MODEL_MATRIX[3].xyz; float e = length(MODEL_MATRIX[0].xyz), a = angle; vec4 v = VIEW_MATRIX * vec4(o, 1.0); v.xy += mat2(vec2(cos(a), sin(a)), vec2(-sin(a), cos(a))) * (VERTEX.xy * mix(vec2(1.0), vec2(1.45, 0.74), fil)) * e; POSITION = PROJECTION_MATRIX * v; }
void fragment() {
	vec2 p = UV * 2.0 - 1.0; float k = floor(age * 6.0) / 6.0, r = length(p), a = atan(p.y, p.x) / TAU + 0.5, n = floor(a * 34.0), h = h21(vec2(n, graine)), g = h21(vec2(n + 7.0, graine + 3.0));
	float dedans = k * (0.25 + 0.75 * h), dehors = dedans + (0.16 + 0.34 * g) * (1.0 - 0.6 * k), fin = smoothstep(0.5, 0.0, abs(fract(a * 34.0) - 0.5) * (1.3 + 7.0 * r)), ray = fin * smoothstep(dedans, dedans + 0.05, r) * smoothstep(dehors, dehors - 0.12, r) * step(0.70, g);
	float coeur = exp(-r * r * mix(46.0, 130.0, k)) * (1.0 - k) * 1.15, ligne = exp(-abs(p.y) * 42.0) * smoothstep(1.0 - 0.3 * k, 0.15, abs(p.x)) * smoothstep(0.55, 0.0, k), m = clamp(max(max(ray, coeur), ligne), 0.0, 1.0);
	ALBEDO = teinte_feu(m, 0.0, 0.18, 0.40, 0.62, 0.80) * 1.35; ALPHA = smoothstep(0.03, 0.55, m) * (1.0 - smoothstep(0.75, 1.0, age));
}
