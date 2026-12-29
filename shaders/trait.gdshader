shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled, depth_draw_never;
#include "commun.gdshaderinc"
#include "crosse.gdshaderinc"
// la trace d'une lame : un fil incandescent sur le bord d'attaque, puis un voile strié que l'air déchire. UV.x suit le geste (0 = départ, 1 = pointe), UV.y va du tranchant (0) vers la main (1)
uniform float tete = 0.0; uniform float queue = 0.0; uniform float graine = 0.0; uniform float long = 6.0; uniform float froid = 0.0; uniform float plein = 0.0;
void fragment() {
	float v = UV.y, x = UV.x, t = floor(TIME * CADENCE) / CADENCE;
	float poils = vn(vec2(x * long * 0.55 - t * 3.0 + graine, v * 34.0 + graine)), gros = vn(vec2(x * long * 1.5 - t * 5.0, v * 5.0 + graine * 2.0));
	float vie = smoothstep(queue - 0.10, queue + 0.55, x + (poils - 0.5) * 0.55) * smoothstep(tete + 0.01, tete - 0.05, x + (gros - 0.5) * 0.05), bouts = smoothstep(0.0, 0.45, x) * smoothstep(1.0, 0.90, x);
	float fil = smoothstep(0.075, 0.0, abs(v - 0.10 - 0.02 * (gros - 0.5))) * bouts, voile = smoothstep(0.03, 0.12, v) * pow(clamp(1.0 - v, 0.0, 1.0), 1.7) * mix(0.35, 1.0, smoothstep(0.38, 0.66, poils)) * bouts * smoothstep(0.05, 0.85, x);
	float k = clamp(fil + voile * 0.62, 0.0, 1.0) * vie; vec3 c = teinte_feu(k, 0.0, 0.20, 0.42, 0.68, 0.92);
	if (froid > 0.5) { c = L(vec3(0.10, 0.13, 0.24)); c = mix(c, L(vec3(0.34, 0.45, 0.72)), fondu(0.05, 0.45, k)); c = mix(c, L(vec3(0.90, 0.95, 1.0)) * 1.5, fondu(0.5, 0.95, k)); }
	if (plein > 0.5) {                                                        // le coup du héros : un croissant d'or blanc, plein sous le tranchant, tiré en fils vers la main ; rien d'autre au combat n'a cette couleur
		float fils = fbm(vec2(x * 1.3 + graine, v * 13.0 + graine)), fin_ = vn(vec2(x * long * 0.8, v * 58.0 + graine)), use = smoothstep(queue - 0.25, queue + 0.65, x + (fils - 0.5) * 0.9 - 0.22 * v);
		float corps_ = smoothstep(0.015, 0.05, v) * pow(clamp(1.0 - v, 0.0, 1.0), 1.25) * mix(0.42, 1.0, smoothstep(0.36, 0.62, fils + 0.16 * (fin_ - 0.5))) * bouts, tr = smoothstep(0.10, 0.03, abs(v - 0.055)) * bouts;
		float q = clamp(corps_ * 0.80 + tr, 0.0, 1.0) * use * smoothstep(tete + 0.01, tete - 0.05, x); c = mix(vec3(0.42, 0.14, 0.03), vec3(1.15, 0.62, 0.22), smoothstep(0.05, 0.40, q)); c = mix(c, vec3(1.75, 1.45, 0.98), smoothstep(0.38, 0.85, q));
		ALBEDO = c; ALPHA = smoothstep(0.02, 0.55, q) * 0.94 * smoothstep(1.0, 3.6, -VERTEX.z);
	} else {
	ALBEDO = c; ALPHA = clamp(fil * 1.1 + voile * 0.85, 0.0, 1.0) * vie * smoothstep(1.0, 3.6, -VERTEX.z);      // trop près de l'œil, le feu s'efface au lieu de boucher la vue
	}
}
