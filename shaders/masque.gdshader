shader_type spatial;
render_mode specular_disabled, cull_disabled;
#include "commun.gdshaderinc"
#include "peinture.gdshaderinc"
// masque de bois peint : yeux en fente, flamme au front, deux traits aux joues
uniform float eclat = 1.25; uniform float mort = 0.0; uniform vec3 iris_ : source_color = vec3(1.0, 0.50, 0.16); uniform float cache = 0.0; uniform float chaleur = 0.0; uniform float revenu = 0.0; varying float ha;
void vertex() { ha = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz).y; }
float trait_c(vec2 p, vec2 c, float r, float e, float g) { vec2 q = p - c; return smoothstep(e, e - 0.012, abs(length(q) - r)) * smoothstep(g, g - 0.05, abs(q.x)); }
void fragment() {
	float braise_ = 0.0;
	vec2 p = UV * 2.0 - 1.0; vec2 m = vec2(abs(p.x), p.y); float gros = vn(UV * vec2(16.0, 40.0)), fin = vn(UV * vec2(150.0, 60.0)); touche = gros * 0.6 + fin * 0.4;
	vec3 c = L(vec3(0.86, 0.81, 0.73)) * (0.86 + 0.16 * gros + 0.06 * fin);
	c = mix(c, L(vec3(0.45, 0.30, 0.24)), smoothstep(0.80, 0.98, max(abs(p.x), abs(p.y) * 0.98) + (fin - 0.5) * 0.14) * 0.8);          // bords usés
	vec2 e = m - vec2(0.42, 0.10); float arc = e.y + 0.03 + 0.42 * e.x - 0.5 * e.x * e.x, bout = smoothstep(0.27, 0.10, abs(e.x));                       // yeux en lame, tirés vers les tempes
	float oeil = smoothstep(0.02, 0.0, abs(arc) - 0.062 * bout) * step(0.02, bout), bordo = smoothstep(0.02, 0.0, abs(arc + 0.075 * bout) - 0.040 * bout) * step(0.02, bout);
	vec3 rouge = L(vec3(0.70, 0.20, 0.14)) * (0.8 + 0.4 * gros);
	c = mix(c, rouge, bordo);
	float hy = (p.y + 0.80) / 0.62; float fl = 0.17 * sin(pow(clamp(hy, 0.0, 1.0), 1.7) * PI) * (hy < 0.0 ? 0.0 : 1.0);          // flamme au front (y vers le bas)
	fl *= smoothstep(1.0, 0.9, hy); float dx = abs(p.x + 0.05 * sin(hy * 7.0)); c = mix(c, rouge, smoothstep(0.02, -0.01, dx - fl) * step(0.02, fl)); c = mix(c, L(vec3(0.95, 0.62, 0.25)), smoothstep(0.02, -0.01, dx - fl * 0.45 + 0.01) * step(0.35, hy) * step(0.05, fl));
	c = mix(c, rouge, smoothstep(0.03, 0.0, abs(m.x - 0.52 + (m.y - 0.60) * 0.35) - 0.028 * smoothstep(0.15, 0.03, abs(m.y - 0.58))) * step(0.02, 0.15 - abs(m.y - 0.58)));
	c = mix(c, c * 0.72, smoothstep(0.02, 0.0, abs(p.y - 0.70 - 0.05 * p.x * p.x)) * step(abs(p.x), 0.16));                                   // bouche à peine creusée
	float qm = vn(UV * 9.0 + 2.0) * 0.7 + vn(UV * 31.0) * 0.3, mo_ = mort * (1.0 - smoothstep(0.0, 0.03, revenu * 1.12 - qm)), fm = smoothstep(0.08, 0.0, abs(revenu * 1.12 - qm - 0.01)) * step(0.001, revenu) * step(revenu, 0.999);
	float brule = smoothstep(0.30, 0.52, p.y + (gros - 0.5) * 0.45 - 0.10 * abs(p.x)) * (1.0 - mort); c = mix(c, L(vec3(0.11, 0.085, 0.095)) * (0.7 + 0.7 * gros), brule);                 // le bas du masque a brûlé
	float fente = abs(p.x + 0.30 + 0.10 * sin(p.y * 9.0) + 0.05 * sin(p.y * 23.0)); c = mix(c, L(vec3(0.10, 0.06, 0.06)), smoothstep(0.020, 0.006, fente) * smoothstep(0.02, -0.10, p.y));                          // fêlure, du front à l'œil
	c = mix(c, L(vec3(0.13, 0.13, 0.16)) * (0.55 + 0.8 * gros) + c * 0.10, mo_); if (vn(UV * 14.0) < cache) discard;
	float fe = abs(vn(UV * vec2(7.0, 9.0) + 3.0) - 0.5); braise_ = smoothstep(0.02 + 0.05 * chaleur, 0.0, fe) * chaleur * mo_ + fm * 1.3;
	c = mix(c, L(vec3(0.08, 0.045, 0.05)), oeil);
	float iris = oeil * smoothstep(0.24, 0.02, abs(m.x - 0.42)) * smoothstep(0.050, 0.0, abs(arc));
	ALBEDO = volume(c, ha * (FRONT_FACING ? 1.0 : -1.0)); ROUGHNESS = 1.0; EMISSION = iris_ * iris * eclat * 2.4 + c * 0.03 + L(vec3(1.0, 0.44, 0.12)) * braise_ * 3.0;
	NORMAL = FRONT_FACING ? NORMAL : -NORMAL;
}
