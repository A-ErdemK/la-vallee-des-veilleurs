shader_type spatial;
render_mode unshaded, shadows_disabled, fog_disabled, cull_disabled;
#include "commun.gdshaderinc"
// la grotte derrière la cascade : lumière calculée ici (jour de l'entrée, champignons, lanterne) ; la fresque s'éveille le long de la paroi
uniform sampler2D peint : source_color, filter_linear_mipmap, repeat_enable; uniform sampler2D fresque : filter_linear_mipmap_anisotropic, repeat_disable;
uniform vec4 lueurs[6]; uniform vec3 entree; uniform vec3 axe; uniform vec3 centre; uniform float revele = 0.0; uniform bool decor = false; uniform vec3 teinte : source_color = vec3(0.6);
varying vec3 w; varying vec3 wn;
void vertex() { w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; wn = mat3(MODEL_MATRIX) * NORMAL; }
void fragment() {
	vec3 n = normalize(wn), v = normalize(CAMERA_POSITION_WORLD - w); if (dot(n, v) < 0.0) n = -n;
	vec3 c = decor ? teinte : trois_faces(peint, w, n, 0.13) * vec3(0.92, 0.95, 1.10) * (0.75 + 0.5 * vn(w.xz * 0.9 + w.y));
	float prof = max(0.0, dot(entree - w, axe)), creux = 0.65 + 0.35 * smoothstep(0.0, 2.2, w.y - centre.y);
	vec3 l = vec3(0.075, 0.095, 0.20) * creux + mix(vec3(1.0, 0.74, 0.50), vec3(0.22, 0.30, 0.60), smoothstep(0.3, 0.8, heure)) * 1.25 * exp(-prof * 0.42) * (0.55 + 0.45 * clamp(dot(n, axe) + 0.4, 0.0, 1.0));
	for (int i = 0; i < 6; i++) { vec3 d = lueurs[i].xyz - w; float r2 = dot(d, d); l += vec3(0.20, 0.95, 0.82) * lueurs[i].w * (0.35 + 0.65 * clamp(dot(n, d) / sqrt(r2 + 0.01), 0.0, 1.0)) / (1.0 + r2 * 1.1); }
	vec3 lj = joueur + vec3(0.0, 1.3, 0.0) - w; float lan = 1.0 / (1.0 + dot(lj, lj) * 0.16); l += vec3(1.0, 0.60, 0.30) * 1.15 * lan * (0.45 + 0.55 * clamp(dot(n, normalize(lj)), 0.0, 1.0)) * smoothstep(0.5, 4.0, prof);
	vec3 feu = vec3(0.0);
	if (!decor) {
		vec3 cote = vec3(-axe.z, 0.0, axe.x), q = w - centre; float a = atan(dot(q, cote), -dot(q, axe)), u = 0.5 - a / 3.7, h = 1.0 - (q.y - 0.55) / 3.75;
		if (u > 0.0 && u < 1.0 && h > 0.0 && h < 1.0 && prof > 4.6) {
			vec2 f = texture(fresque, vec2(u, h)).rg; float ou = revele * 1.25 - 0.08, vu = smoothstep(ou, ou - 0.10, u), front = exp(-pow((u - ou) * 14.0, 2.0)) * step(0.001, revele) * step(revele, 0.999);
			float enduit = smoothstep(0.0, 0.05, u) * smoothstep(1.0, 0.95, u) * smoothstep(0.0, 0.10, h) * smoothstep(1.0, 0.90, h) * smoothstep(0.30, 0.55, fbm(vec2(u * 90.0, h * 26.0)) + 0.12); c = mix(c, L(vec3(0.86, 0.74, 0.56)) * (0.55 + dot(c, vec3(1.0))), enduit * (0.22 + 0.38 * vu));      // un enduit pâle sous le dessin
			c = mix(c, L(vec3(0.66, 0.16, 0.09)) * (0.8 + 0.4 * vn(w.xy * 9.0)), f.r * (0.13 + 0.80 * vu)); c = mix(c, L(vec3(1.0, 0.80, 0.42)), f.g * (0.06 + 0.94 * vu));
			feu = L(vec3(1.0, 0.62, 0.22)) * (f.g * vu * (0.85 + 0.25 * sin(TIME * 2.3 + u * 40.0)) + (f.r + f.g) * front * 2.2) + L(vec3(1.0, 0.45, 0.15)) * front * 0.10;
		}
	}
	ALBEDO = c * l + feu;
}
