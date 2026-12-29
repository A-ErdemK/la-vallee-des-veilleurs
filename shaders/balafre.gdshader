shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never, blend_premul_alpha;
#include "commun.gdshaderinc"
#include "braise_teinte.gdshaderinc"
// l'arc du coup resté dans le sol : une entaille qui rougeoie, refroidit, et ne laisse que du noir
uniform vec3 teinte : source_color; uniform float chaude = 0.0; uniform float age = 0.0; uniform float duree = 2.4; uniform float graine = 0.0;
void fragment() {
	float m = UV2.x, y = UV.y, bouts = smoothstep(0.0, 0.14, UV.x) * smoothstep(1.0, 0.92, UV.x), n = fbm(vec2(m * 0.9 + graine, y * 2.2)), g = fbm(vec2(m * 3.4, y * 7.0 + graine)), axe = 0.66 + (n - 0.5) * 0.34;
	float d = abs(y - axe), la = (0.055 + 0.17 * n) * bouts, brul = smoothstep(la * 3.2, la * 0.6, d + (g - 0.5) * 0.20), coeur = smoothstep(la, la * 0.10, d + (g - 0.5) * 0.10);
	float chaud = exp(-age * 3.6) * (0.25 + 0.95 * smoothstep(0.35, 0.65, g)), fin = smoothstep(duree, duree * 0.55, age) * smoothstep(0.0, 0.03, age), h = clamp(coeur * chaud, 0.0, 1.0) * smoothstep(0.42, 0.72, g) * 0.55;
	float al = smoothstep(0.10, 0.5, h) * bouts, no = brul * 0.72 * fin; ALBEDO = chaleur_de(h, teinte, chaude) * al * fin; ALPHA = max(no, al * 0.7 * fin);
}
