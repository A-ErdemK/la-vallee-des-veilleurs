shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, shadows_disabled, depth_draw_never, fog_disabled;
#include "commun.gdshaderinc"
// l'anneau que l'élan laisse dans l'air : un coup de pinceau circulaire qui s'ouvre et se déchire
uniform float age = 1.0; uniform float graine = 0.0;
void fragment() {
	vec2 p = UV * 2.0 - 1.0; float a = atan(p.y, p.x) / TAU, r = length(p), v = a + r * 0.42 - age * 0.10, n = vn(vec2(v * 64.0 * 0.25, graine + r * 1.5)), g = vn(vec2(v * 64.0, r * 30.0 + graine));
	float ou = mix(0.22, 0.86, 1.0 - pow(1.0 - age, 3.0)) + (n - 0.5) * 0.16, ep = mix(0.105, 0.012, age) * (0.35 + 1.3 * n), m = smoothstep(ep, ep * 0.35, abs(r - ou) + (g - 0.5) * ep * 0.9) * smoothstep(age * 0.85 - 0.12, age * 0.85 + 0.10, g * 0.6 + n * 0.5);
	ALBEDO = mix(L(vec3(1.0, 0.95, 0.84)), L(vec3(1.0, 0.70, 0.34)), smoothstep(ou, ou - ep, r) * 0.8); ALPHA = m * smoothstep(1.0, 0.75, age) * 0.85;
}
