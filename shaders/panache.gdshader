shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled, depth_draw_never;
#include "commun.gdshaderinc"
// le grand feu peint : des nappes de traits qui filent, et une crête de crosses de feu — la même boucle que nos arbres et que le fer du bâton. UV.x suit le geste, UV.y va de la lame (0) à la crête (1)
uniform float tete = 0.0; uniform float queue = 0.0; uniform float graine = 0.0; uniform float rap = 4.0; uniform float vitesse = 1.0; uniform float force = 1.0; uniform float base = 0.34;
#include "crosse.gdshaderinc"
void fragment() {
	float t = floor(TIME * CADENCE) / CADENCE, x = UV.x, v = UV.y, X = x * rap;
	float vie = smoothstep(queue - 0.10, queue + 0.30, x + (vn(vec2(X * 2.0 + graine, v * 5.0)) - 0.5) * 0.45), nez = step(x + (vn(vec2(v * 7.0, graine)) - 0.5) * 0.06, tete);
	float taille = smoothstep(0.0, 0.22, x) * smoothstep(1.02, 0.80, x) * vie * force;                          // la nappe s'effile aux deux bouts et meurt par la queue
	float d = -1.0, lit = base * taille + 0.10 * (vn(vec2(X * 1.7 - t * 3.0 * vitesse, graine)) - 0.5) * taille; d = (lit - v) * 1.1;
	for (int k = 0; k < 2; k++) {
		float i = float(k), P = X * (1.45 - 0.35 * i) + i * 0.47 - t * (1.1 + 0.5 * i) * vitesse, n = floor(P), g = h21(vec2(n + graine, i + 4.0)), e = (0.55 + 0.42 * g) * taille; if (e < 0.12) continue;
		vec2 p = vec2(fract(P) - 0.5, (v - lit * 0.72) / ((1.04 - 1.1 * base) * e)); d = max(d, crosse(p, g * 2.0 - 1.0) * 0.52 * e);
	}
	float fil = vn(vec2(X * 1.6 - t * 5.0 * vitesse + graine, v * 21.0 + 1.6 * sin(X * 2.2 - t * 3.0 + v * 4.0))), dd = d + (fil - 0.5) * 0.022;      // les poils du pinceau
	float tr = smoothstep(0.60, 0.80, fil) * smoothstep(0.0, 0.05, d), coeur = smoothstep(0.17 * taille, 0.0, v + 0.05 * (fil - 0.5)) * taille;
	vec3 c = teinte_feu(max(dd * mix(0.55, 1.15, smoothstep(0.35, 0.68, fil)), coeur * 0.42), 0.004, 0.060, 0.160, 0.320, 0.46); c = mix(c, c * vec3(0.86, 0.55, 0.36), tr * (1.0 - coeur) * 0.55);
	// la nappe est pleine contre la lame et devient un voile vers la crête : on voit le décor au travers
	ALBEDO = c; ALPHA = smoothstep(-0.018, 0.050, dd) * mix(1.0, 0.36, smoothstep(0.06, 0.80, v)) * mix(0.72, 1.0, max(coeur, smoothstep(0.32, 0.60, fil))) * nez * 0.82 * smoothstep(0.0, 0.10, taille) * smoothstep(1.0, 3.6, -VERTEX.z);      // trop près de l'œil, le feu s'efface au lieu de boucher la vue
}
