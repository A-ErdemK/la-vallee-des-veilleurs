shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, shadows_disabled, depth_draw_never, fog_disabled;
#include "commun.gdshaderinc"
#include "crosse.gdshaderinc"
// le feu froid : il brûle à l'envers, clair au bord et noir au cœur. D'abord un trait de givre au sol, puis les flammes se lèvent dans le sens du balayage. UV.x suit le geste, UV.y monte ; UV2.x : 0 givre au sol, 1 et 2 flammes
uniform float age = 0.0; uniform float duree = 3.4; uniform float rap = 9.0; uniform float graine = 0.0; varying flat float couche;
void vertex() { couche = UV2.x; }
void fragment() {
	float t = floor(TIME * 12.0) / 12.0, x = UV.x, v = UV.y, X = x * rap, a = age - x * 0.16, bouts = smoothstep(0.0, 0.06, x) * smoothstep(1.0, 0.94, x), fin = smoothstep(duree, duree - 0.55, age + vnv(vec2(X * 3.0, graine)) * 0.4);
	if (couche < 0.5) {                                                    // le givre : l'annonce, puis la trace
		float n = vnv(vec2(X * 5.0 + graine, v * 7.0)), g = vnv(vec2(X * 1.3 + graine, 2.0)), d = abs(v - 0.5) * 2.0, k = smoothstep(0.0, 0.10, a) * bouts * fin, br = smoothstep(0.50, 0.62, abs(fract(X * 2.7 + g * 1.5 + (v - 0.5) * 1.8 * sign(v - 0.5)) - 0.5) * 2.0);
		float coeur = smoothstep(0.16, 0.05, d + (n - 0.5) * 0.12), aig = smoothstep(0.95, 0.15, d + (n - 0.5) * 0.5) * br, vif = 1.0 + 1.6 * smoothstep(0.45, 0.0, a);
		ALBEDO = mix(L(vec3(0.28, 0.46, 0.86)), L(vec3(0.86, 0.95, 1.0)) * vif, max(coeur, aig * 0.4)); ALPHA = max(coeur, max(aig * 0.55, smoothstep(1.0, 0.0, d) * 0.28)) * k;
	} else {
		float leve = smoothstep(0.30, 0.52, a), bond = 1.0 + 0.45 * sin(leve * PI), taille = leve * bond * bouts * fin * (couche < 1.5 ? 1.0 : 0.72); if (taille < 0.03) discard;
		// des langues droites et effilées, tirées vers le haut, qui ne s'enroulent qu'à la pointe
		float d = 0.10 * taille - v;
		for (int k = 0; k < 2; k++) {
			float i = float(k), P = X * (1.0 + 0.37 * i) + i * 0.41 + couche * 0.31, n = floor(P), g = h21(vec2(n + graine, i + couche * 5.0)), e = (0.46 + 0.50 * g * g + 0.10 * sin(t * (5.0 + 3.0 * g) + n * 2.3)) * taille, h = v / max(e, 0.02); if (h > 1.0) continue;
			float penche = 0.16 * sin(h * 3.4 - t * 6.0 + n * 1.7) * h + 0.42 * (g - 0.4) * pow(h, 3.0), l = 0.46 * pow(1.0 - h, 0.72) * (0.72 + 0.28 * sin(h * 7.0 - t * 9.0 + n)) ; d = max(d, (l - abs(fract(P) - 0.5 - penche)) * 0.55); }
		float fil = vnv(vec2(X * 9.0 + graine, v * 9.0 - t * 5.0)), dd = d + (fil - 0.5) * 0.045; if (d < -0.012) discard;
		vec3 c = L(vec3(0.05, 0.07, 0.20)); c = mix(c, L(vec3(0.80, 0.92, 1.0)) * 1.5, step(-0.002, dd)); c = mix(c, L(vec3(0.34, 0.50, 0.84)), step(0.018, dd)); c = mix(c, L(vec3(0.12, 0.17, 0.36)), step(0.046, dd)); c = mix(c, L(vec3(0.035, 0.035, 0.09)), step(0.080, dd));
		ALBEDO = c; ALPHA = mix(0.97, 0.80, step(0.080, dd)) * (couche < 1.5 ? 1.0 : 0.85);
	}
}
