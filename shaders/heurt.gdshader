shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled, depth_draw_never, depth_test_disabled;
#include "commun.gdshaderinc"
// l'éclat du coup : une étoile de pinceau, dessinée à 15 images par seconde
uniform float age = 0.0; uniform float graine = 0.0; uniform float angle = 0.0; uniform float fil = 0.0;      // fil : 1 quand l'éclat suit la lame
void vertex() { vec3 o = MODEL_MATRIX[3].xyz; float e = length(MODEL_MATRIX[0].xyz), a = angle; vec4 v = VIEW_MATRIX * vec4(o, 1.0); v.xy += mat2(vec2(cos(a), sin(a)), vec2(-sin(a), cos(a))) * (VERTEX.xy * mix(vec2(1.0), vec2(1.45, 0.74), fil)) * e; POSITION = PROJECTION_MATRIX * v; }
void fragment() {
	vec2 p = UV * 2.0 - 1.0; float r = length(p), a = atan(p.y, p.x), k = floor(age * 4.0) / 4.0, br = h21(vec2(floor((a / TAU + 0.5) * 11.0), graine + k));
	float dent = abs(fract((a / TAU + 0.5) * 11.0) - 0.5) * 2.0, long = mix(0.30, 1.0, br) * mix(0.75, 1.05, k), lame = smoothstep(0.0, 0.03, long * (1.0 - dent) * 0.62 + 0.16 - r) , creux = step(k * 1.02 - 0.12 + 0.35 * br * k, r);
	float ligne = smoothstep(0.05, 0.02, abs(p.y + 0.12 * p.x)) * smoothstep(1.0, 0.2, abs(p.x)) * step(k, 0.4);
	float m = max(lame * creux, ligne); vec3 c = mix(L(vec3(1.0, 0.42, 0.10)) * 1.8, L(vec3(1.0, 0.95, 0.76)) * 2.6, smoothstep(0.55 * long, 0.12, r)); ALBEDO = c; ALPHA = m;
}
