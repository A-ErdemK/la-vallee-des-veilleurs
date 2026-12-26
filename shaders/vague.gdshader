shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, shadows_disabled, depth_draw_never, fog_disabled;
#include "commun.gdshaderinc"
// le souffle froid : une petite vague de cendre bleue qui court au ras de la pierre, crêtes déchirées ; il faut sauter par-dessus
uniform float age = 0.0; uniform float graine = 0.0; uniform float tour = 40.0;
void fragment() {
	float h = 1.0 - UV.y, u = UV.x, n = vn(vec2(u * tour, graine + TIME * 2.2)), g = vn(vec2(u * tour * 3.1 + TIME * 1.4, h * 2.6 - TIME * 3.2 + graine)), crete = 0.42 + 0.58 * n;
	float corps = smoothstep(crete, crete - 0.10, h + (g - 0.5) * 0.34), fil = smoothstep(0.16, 0.03, abs(h + (g - 0.5) * 0.34 - crete + 0.09)), fin = smoothstep(1.0, 0.72, age);
	ALBEDO = mix(L(vec3(0.10, 0.15, 0.30)), L(vec3(0.42, 0.62, 0.98)), smoothstep(0.15, 0.8, h + g * 0.35)) + L(vec3(0.86, 0.94, 1.0)) * fil * 1.3;
	ALPHA = max(corps * (0.55 + 0.35 * g), fil) * fin * smoothstep(0.0, 0.08, age);
}
