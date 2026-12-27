shader_type spatial;
render_mode specular_disabled, cull_disabled;
#include "commun.gdshaderinc"
// un veilleur éteint : étoffe de suie, bas qui part en fumée, liseré froid ; chaque coup rallume des braises sous la suie
uniform vec3 laine : source_color = vec3(0.1); uniform vec3 aura : source_color = vec3(0.42, 0.60, 0.92); uniform float propre = 0.0;      // un gardien porte sa couleur, pas seulement sa suie
uniform float pied = 0.0; uniform float nait = 1.0; uniform float chaleur = 0.0; uniform float eclair = 0.0; uniform float graine = 0.0; uniform float parti = 0.0; uniform float base = 1.0; uniform float revenu = 0.0; uniform float habit = 0.0; uniform float taille = 1.0; uniform float lisere = 0.0;
varying vec3 w; varying vec3 ob;
void vertex() { w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; ob = VERTEX; }
void fragment() {
	float bas = w.y - pied, n = vn(vec2((w.x + w.z * 0.7) * 6.0 + graine, w.y * 4.0 - TIME * 1.5)), f = vn(vec2((w.x - w.z) * 34.0, w.y * 26.0 - TIME * 3.0 + graine));
	if (bas < (0.12 + 0.62 * n) * base || nait < 0.999 && bas > nait * 2.8 * taille - 0.35 * n || f * 0.8 + 0.1 < parti) discard;
	float suie = vn(ob.xy * 24.0 + ob.z * 17.0), v = abs(vn(ob.xy * 13.0 + vec2(ob.z * 11.0, graine)) - 0.5), fente = smoothstep(0.016 + 0.065 * chaleur, 0.0, v) * smoothstep(0.02, 0.25, chaleur), souffle = 0.75 + 0.25 * sin(TIME * 2.6 + suie * 6.0);
	vec3 nn = dot(NORMAL, VIEW) < 0.0 ? -NORMAL : NORMAL; float bord = pow(1.0 - clamp(dot(nn, VIEW), 0.0, 1.0), 2.6);
	ALBEDO = mix(L(vec3(0.085, 0.085, 0.115)), L(vec3(0.17, 0.16, 0.20)), suie * 0.8); ALBEDO = mix(ALBEDO, mix(laine, vec3(dot(laine, vec3(0.33))), 0.35) * (0.30 + 0.70 * suie) * mix(1.0, 0.45, smoothstep(0.5, 1.0, UV.y)) * (0.70 + 0.45 * vn(vec2(atan(ob.x, ob.z) * 9.0, ob.y * 2.0))), propre); ALBEDO *= (FRONT_FACING ? 1.0 : 0.45); ROUGHNESS = 1.0; NORMAL = nn;
	if (revenu > 0.001) {                                          // la suie brûle par plaques et rend les couleurs d'avant : laine ivoire, liserés d'or
		float q = vn(ob.xy * 5.5 + ob.z * 4.7 + graine) * 0.62 + vn(ob.xy * 19.0 + ob.z * 13.0) * 0.38, k = smoothstep(0.0, 0.03, revenu * 1.12 - q), front = smoothstep(0.09, 0.0, abs(revenu * 1.12 - q - 0.01)) * step(revenu, 0.999);
		float trame = vn(vec2(ob.x + ob.z, ob.y) * vec2(150.0, 110.0)), pli = vn(vec2(atan(ob.x, ob.z) * 9.0, ob.y * 2.0)), haut = smoothstep(-0.7, 0.8, (INV_VIEW_MATRIX * vec4(nn, 0.0)).y);
		vec3 ivoire = (habit < 0.5 ? L(vec3(0.34, 0.24, 0.22)) : habit < 1.5 ? L(vec3(0.95, 0.87, 0.72)) : L(vec3(0.84, 0.66, 0.38)) * (0.80 + 0.26 * smoothstep(0.25, 0.6, abs(fract(UV.y * 26.0) - 0.5) * 2.0))) * (0.74 + 0.20 * pli + 0.12 * trame); ivoire = mix(ivoire, L(vec3(0.80, 0.42, 0.16)), min(habit, 1.0) * smoothstep(0.030, 0.018, abs(fract(UV.y * 1.0) - 0.90)) );
		if (habit > 0.5 && habit < 1.5) {                       // la laine est tissée : plis profonds qui s'ouvrent vers le bas, ombres violettes, une frise de losanges brodée au-dessus de l'ourlet
			float an = atan(ob.x, ob.z) / TAU, creux = smoothstep(0.44, 0.10, abs(fract(an * 13.0 + (pli - 0.5) * 1.3) - 0.5)) * smoothstep(0.10, 0.75, UV.y); ivoire *= mix(vec3(1.0), vec3(0.60, 0.45, 0.50), creux * 0.85);
			ivoire *= mix(vec3(1.0), vec3(0.80, 0.62, 0.50), smoothstep(0.55, 1.0, UV.y + (trame - 0.5) * 0.35) * 0.6);
			float lo = abs(fract(an * 24.0) - 0.5) * 2.0 + abs(UV.y - 0.775) * 26.0; ivoire = mix(ivoire, L(vec3(0.62, 0.23, 0.13)) * (0.8 + 0.4 * trame), smoothstep(0.92, 0.80, lo) * smoothstep(0.34, 0.46, lo) + smoothstep(0.20, 0.12, lo));
		}
		ALBEDO = mix(ALBEDO, ivoire * mix(vec3(0.62, 0.60, 0.78), vec3(1.05), haut) * (FRONT_FACING ? 1.0 : 0.55), k); vec3 or_ = L(vec3(1.0, 0.70, 0.34)) * (bord * 0.55 + 0.05) + ivoire * 0.10;
		EMISSION = mix(L(vec3(1.0, 0.44, 0.12)) * (fente * 3.2 * souffle + bord * chaleur * 0.8), or_, k) + L(vec3(1.0, 0.55, 0.16)) * (front * 3.4 + smoothstep(0.10, 0.0, abs(f * 0.8 + 0.1 - parti)) * step(0.01, parti) * 3.0) + L(vec3(1.0, 0.52, 0.20)) * eclair * (0.10 + 1.5 * bord * bord);
	} else EMISSION = mix(L(vec3(0.42, 0.60, 0.92)), aura * 0.42, propre) * (bord * (0.50 + 0.55 * heure) + heure * 0.045 * (0.5 + suie) * smoothstep(-0.6, 0.9, (INV_VIEW_MATRIX * vec4(nn, 0.0)).y) + melee * 0.62 * smoothstep(0.40, 0.62, bord + (suie - 0.5) * 0.22)) * (1.0 - chaleur) + mix(L(vec3(0.62, 0.88, 1.0)), aura * 1.1, propre) * lisere * (1.0 - 0.6 * chaleur) * smoothstep(0.42, 0.56, bord + (suie - 0.5) * 0.16) * (FRONT_FACING ? 1.0 : 0.0) + L(vec3(1.0, 0.44, 0.12)) * (fente * 3.2 * souffle + bord * chaleur * 1.1 + smoothstep(0.10, 0.0, abs(f * 0.8 + 0.1 - parti)) * step(0.01, parti) * 3.0) + L(vec3(1.0, 0.62, 0.26)) * eclair * (0.05 + 1.3 * bord * bord + 0.45 * suie * suie);
}
