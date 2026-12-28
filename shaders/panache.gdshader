shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled, depth_draw_never, blend_premul_alpha;
#include "commun.gdshaderinc"
#include "braisier.gdshaderinc"
// une nappe de feu qui suit la lame. UV.x suit le geste, UV.y va de la lame (0) à la crête (1)
uniform float tete = 0.0; uniform float queue = 0.0; uniform float graine = 0.0; uniform float rap = 4.0; uniform float vitesse = 1.0; uniform float force = 1.0; uniform float base = 0.34;
void fragment() {
	float t = TIME, x = UV.x, v = UV.y, X = x * rap;
	float n1 = fbm(vec2(X * 2.4 - t * 3.6 * vitesse + graine, v * 2.0 - t * 3.0)), n2 = fbm(vec2(X * 7.5 - t * 9.0 * vitesse + graine * 2.0 + n1 * 3.5, v * 4.2 - t * 9.0)), n3 = fbm(vec2(X * 19.0 - t * 20.0 * vitesse + n2 * 5.0, v * 11.0 - t * 17.0 + graine));
	float vie = smoothstep(queue - 0.10, queue + 0.34, x + (n1 - 0.5) * 0.5), nez = smoothstep(tete + 0.02, tete - 0.05, x + (n3 - 0.5) * 0.06);
	float taille = smoothstep(0.0, 0.24, x) * smoothstep(1.02, 0.76, x) * vie * force;                          // la nappe s'effile aux deux bouts et meurt par la queue
	float h = taille * (0.86 + 0.5 * base) - v * 1.05 + (n2 - 0.5) * 0.95 * smoothstep(0.0, 0.30, v) + (n1 - 0.5) * 0.45 * v + (n3 - 0.5) * 0.34 * smoothstep(0.0, 0.3, v);
	float coeur = smoothstep(0.20, 0.0, v) * taille; h = max(h, coeur * 1.02);
	float a = smoothstep(0.0, 0.34, h) * mix(1.0, 0.75, v) * nez * 0.92 * smoothstep(0.0, 0.12, taille) * smoothstep(1.0, 3.6, -VERTEX.z); ALBEDO = chaleur_feu(clamp(h, 0.0, 1.0)) * a; ALPHA = a * smoothstep(0.02, 0.60, h) * 0.9;      // trop près de l'oeil, le feu s'efface au lieu de boucher la vue
}
