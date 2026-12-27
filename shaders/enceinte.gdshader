shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, shadows_disabled, depth_draw_never;
#include "commun.gdshaderinc"
// la muraille d'une arène : une brume pâle qui monte en voiles, des braises prises dedans, un pied ardent. UV.x en mètres autour du feu, UV.y monte
uniform vec3 teinte : source_color = vec3(0.5, 0.7, 0.8); uniform float leve = 0.0; uniform float rage = 0.0; uniform float tour = 60.0;
void fragment() {
	float x = UV.x, v = UV.y, cou = smoothstep(0.0, 1.5, x) * smoothstep(tour, tour - 1.5, x), haut = leve * (0.62 + 0.38 * vnv(vec2(x * 0.35 - TIME * 0.15, 3.0)));
	float n = vnv(vec2(x * 0.55 + TIME * 0.22, v * 2.2 - TIME * 0.35)), f = vnv(vec2(x * 3.2 + n * 2.0, v * 1.6 - TIME * 0.75)), voile = smoothstep(0.28, 0.85, n * 0.6 + f * 0.4);
	float corps = smoothstep(haut, haut * 0.35, v) * smoothstep(0.02, 0.10, v), pied = smoothstep(0.26, 0.08, v + 0.10 * (f - 0.5)) * smoothstep(0.03, 0.09, v);
	vec2 q = vec2(x * 2.6, v * 11.0 - TIME * (1.1 + rage)), c = floor(q), w = fract(q) - 0.5; float g = h21(c), br = smoothstep(0.10, 0.02, length(w - vec2(g - 0.5, fract(g * 7.0) - 0.5) * 0.7)) * step(0.80 - 0.18 * rage, g);
	vec3 brume = mix(L(vec3(0.60, 0.58, 0.64)), teinte, 0.55), feu_ = mix(L(vec3(0.95, 0.56, 0.24)), L(vec3(1.0, 0.36, 0.14)), rage);
	vec3 col = mix(brume * (0.45 + 0.55 * voile), feu_ * 1.15, clamp(pied * (0.55 + 0.45 * rage) + rage * 0.30 * voile, 0.0, 1.0)); col = mix(col, L(vec3(1.0, 0.82, 0.50)) * 1.5, br);
	float loin = smoothstep(0.6, 2.6, -VERTEX.z);
	ALBEDO = col; ALPHA = clamp(corps * (0.26 + 0.58 * voile) + pied * 0.55 + br * corps * 0.9, 0.0, 0.92) * leve * mix(0.6, 1.0, cou) * loin;
}
