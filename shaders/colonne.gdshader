shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled, depth_draw_never, blend_premul_alpha;
#include "commun.gdshaderinc"
#include "braisier.gdshaderinc"
// la colonne de l'ulti : une trombe de feu qui monte, se tord et se déchire. UV dressé, y = 0 en bas
uniform float tete = 1.0; uniform float queue = 0.0; uniform float graine = 0.0; uniform float elance = 5.6;
void fragment() {
	float t = TIME, x = UV.x * 2.0 - 1.0, v = 1.0 - UV.y, y = v * elance;
	float n1 = fbm(vec2(x * 2.0 + graine, y * 0.9 - t * 5.0)), n2 = fbm(vec2(x * 8.0 + graine * 2.0 + n1 * 4.0, y * 2.4 - t * 13.0)), n3 = fbm(vec2(x * 21.0 + n2 * 6.0, y * 6.0 - t * 26.0));
	float axe = (0.10 * sin(y * 1.3 - t * 6.0 + graine) + 0.30 * (n1 - 0.5)) * smoothstep(0.0, 0.35, v);
	float bout = smoothstep(tete + 0.02, tete - 0.45, v + 0.35 * (n1 - 0.5)), pied = smoothstep(queue - 0.35, queue + 0.20, v + 0.40 * (n1 - 0.5)), vie = bout * mix(1.0, pied, step(0.001, queue));
	float l = (0.36 + 0.50 * exp(-y * 1.5) + 0.14 * v) * mix(0.4, 1.0, vie), s = 1.0 - abs(x - axe) / l;
	float h = s * 0.95 + (n2 - 0.5) * (0.85 + 0.55 * v) + (n3 - 0.5) * 0.42 - 0.30 * v * v - (1.0 - vie) * 0.9;
	h *= smoothstep(1.0, 0.72, abs(x));
	float a = smoothstep(0.0, 0.32, h) * vie * smoothstep(1.0, 0.86, v); ALBEDO = chaleur_feu(clamp(h * 1.05, 0.0, 1.0)) * a; ALPHA = a * smoothstep(0.02, 0.60, h) * 0.9;
}
