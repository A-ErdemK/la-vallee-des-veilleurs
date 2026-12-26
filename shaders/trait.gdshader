shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled, depth_draw_never;
#include "commun.gdshaderinc"
// coup de pinceau de feu : UV.x suit le geste (0 = départ, 1 = pointe), UV.y traverse le trait
uniform float tete = 0.0; uniform float queue = 0.0; uniform float graine = 0.0; uniform float long = 6.0; uniform float froid = 0.0;
void fragment() {
	float v = abs(UV.y * 2.0 - 1.0), x = UV.x, t = floor(TIME * 15.0) / 15.0;                 // l'encre vit à 15 images par seconde, comme dessinée
	float poils = vn(vec2(x * long * 0.9 - t * 5.0 + graine, UV.y * 15.0 + graine)), gros = vn(vec2(x * long * 1.6 - t * 7.0, UV.y * 4.0 + graine * 2.0));
	float vie = smoothstep(queue - 0.05, queue + 0.35, x + (poils - 0.5) * 0.5) * step(x + (gros - 0.5) * 0.10, tete);
	float bord = v + (gros - 0.5) * 0.55 + (1.0 - vie) * 0.9;
	float encre = step(bord, 0.98) * step(0.30, vie + poils * 0.35), feu = step(bord, 0.80), clair = step(bord, 0.50 + (poils - 0.5) * 0.4), blanc = step(bord, 0.20 + 0.16 * x);
	vec3 c = L(vec3(0.42, 0.07, 0.08)); c = mix(c, L(vec3(0.96, 0.30, 0.08)) * 1.5, feu); c = mix(c, L(vec3(1.0, 0.66, 0.18)) * 1.8, clair); c = mix(c, L(vec3(1.0, 0.96, 0.78)) * 2.2, blanc);
	if (froid > 0.5) { c = L(vec3(0.05, 0.06, 0.11)); c = mix(c, L(vec3(0.16, 0.22, 0.42)), feu); c = mix(c, L(vec3(0.42, 0.58, 0.92)), clair); c = mix(c, L(vec3(0.92, 0.96, 1.0)) * 1.4, blanc); }
	ALBEDO = c; ALPHA = encre;
}
