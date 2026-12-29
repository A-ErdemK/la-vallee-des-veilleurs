shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never, fog_disabled, blend_premul_alpha;
#include "commun.gdshaderinc"
#include "braise_teinte.gdshaderinc"
// le passage de l'arme d'un géant. UV.x : du plus vieux (0) au plus neuf (1), UV.y : du manche (0) au bout (1).
// Pleine et claire sous l'arme, tirée en fils dans le sens du coup, puis mangée par derrière : on lit d'où il part et où il va.
uniform vec3 teinte : source_color = vec3(0.62, 0.68, 0.64); uniform float chaude = 0.0; uniform float force = 0.34; uniform float graine = 0.0;
void fragment() {
	float x = UV.x, y = UV.y, fils = fbm(vec2(x * 1.6 + graine, y * 15.0)), gros = fbm(vec2(x * 3.4 - TIME * 1.5, y * 4.0 + graine)), fin = vn(vec2(x * 7.0, y * 62.0 + graine));
	float bord = smoothstep(1.0, 0.965, y), creux = smoothstep(0.18, 0.88, y), neuf = pow(x, 1.25);
	float trou = smoothstep(0.33, 0.76, fils + 0.30 * (gros - 0.5) + 0.20 * (fin - 0.5) + 0.16 * (x - 0.5) + 0.14 * creux);
	float h = (0.16 + 0.50 * neuf) * (0.35 + 0.65 * creux) * mix(0.30, 1.0, trou) + (fin - 0.5) * 0.14 - 0.30 * (1.0 - x) * (1.3 - trou);
	float fil = smoothstep(0.90, 0.965, y) * bord * smoothstep(0.10, 0.75, x), tete = smoothstep(0.90, 0.99, x) * creux;
	float rase = smoothstep(0.03, 0.30, abs(dot(normalize(VIEW), normalize(cross(dFdx(VERTEX), dFdy(VERTEX))))));      // vue par la tranche, la nappe se tasse : elle s'allège
	h = clamp(h * bord + 0.40 * fil * (0.5 + 0.5 * trou) + 0.12 * tete, 0.0, 1.0); float al = smoothstep(0.10, 0.50, h) * bord * clamp(force, 0.0, 1.0) * smoothstep(1.4, 3.4, -VERTEX.z) * smoothstep(1.0, 0.985, x) * smoothstep(0.0, 0.30, x);
	float large = 1.0 / max(1e-4, fwidth(y) * VIEWPORT_SIZE.y); al *= mix(1.0, 0.40, smoothstep(0.09, 0.26, large) * (1.0 - 0.7 * fil));      // une nappe qui remplit l'écran s'efface : il en reste le fil
	vec3 c = chaleur_de(h, teinte, chaude); al *= mix(0.42, 1.0, rase) * mix(0.62, 1.0, max(trou * neuf, fil)); ALBEDO = c * al; ALPHA = al * 0.66;
}
