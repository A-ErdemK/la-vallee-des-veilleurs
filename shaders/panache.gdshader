shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled, depth_draw_never;
#include "commun.gdshaderinc"
// le grand feu peint : des nappes de traits qui filent, et une crête de crosses de feu — la même boucle que nos arbres et que le fer du bâton. UV.x suit le geste, UV.y va de la lame (0) à la crête (1)
uniform float tete = 0.0; uniform float queue = 0.0; uniform float graine = 0.0; uniform float rap = 4.0; uniform float vitesse = 1.0; uniform float force = 1.0; uniform float base = 0.34;
#include "crosse.gdshaderinc"
void fragment() {
	float t = floor(TIME * 15.0) / 15.0, x = UV.x, v = UV.y, X = x * rap;
	float vie = smoothstep(queue - 0.10, queue + 0.30, x + (vn(vec2(X * 2.0 + graine, v * 5.0)) - 0.5) * 0.45), nez = step(x + (vn(vec2(v * 7.0, graine)) - 0.5) * 0.06, tete);
	float taille = smoothstep(0.0, 0.22, x) * smoothstep(1.02, 0.80, x) * vie * force;                          // la nappe s'effile aux deux bouts et meurt par la queue
	float d = -1.0, lit = base * taille + 0.10 * (vn(vec2(X * 1.7 - t * 3.0 * vitesse, graine)) - 0.5) * taille; d = (lit - v) * 1.1;
	for (int k = 0; k < 2; k++) {
		float i = float(k), P = X * (1.45 - 0.35 * i) + i * 0.47 - t * (1.1 + 0.5 * i) * vitesse, n = floor(P), g = h21(vec2(n + graine, i + 4.0)), e = (0.55 + 0.42 * g) * taille; if (e < 0.12) continue;
		vec2 p = vec2(fract(P) - 0.5, (v - lit * 0.72) / ((1.04 - 1.1 * base) * e)); d = max(d, crosse(p, g * 2.0 - 1.0) * 0.52 * e);
	}
	float fil = vn(vec2(X * 1.6 - t * 5.0 * vitesse + graine, v * 21.0 + 1.6 * sin(X * 2.2 - t * 3.0 + v * 4.0))), dd = d + (fil - 0.5) * 0.022;      // les poils du pinceau
	float encre = step(-0.020, d), feu = step(0.012, dd), clair = step(0.042, dd), jaune = step(0.082, dd), blanc = step(0.24 + 0.25 * v, dd) + step(v + 0.05 * (fil - 0.5), 0.08 * taille); float tr = step(fract(v * 13.0 + 0.7 * sin(X * 1.9 - t * 4.0 * vitesse) + 0.35 * fil), 0.13) * step(v, lit) * step(0.03, d);
	vec3 c = L(vec3(0.27, 0.035, 0.075)); c = mix(c, L(vec3(0.86, 0.15, 0.06)) * 1.4, feu); c = mix(c, L(vec3(1.0, 0.42, 0.09)) * 1.7, clair); c = mix(c, L(vec3(1.0, 0.72, 0.24)) * 1.9, jaune); c = mix(c, L(vec3(1.0, 0.97, 0.82)) * 2.3, clamp(blanc, 0.0, 1.0)); c = mix(c, L(vec3(0.55, 0.07, 0.06)), tr * (1.0 - clamp(blanc, 0.0, 1.0)));
	ALBEDO = c; ALPHA = encre * nez * step(0.02, taille);
}
