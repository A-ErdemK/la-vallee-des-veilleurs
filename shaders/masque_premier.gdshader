shader_type spatial;
render_mode specular_disabled, cull_disabled;
#include "commun.gdshaderinc"
#include "peinture.gdshaderinc"
// le masque du Premier Veilleur : le même bois peint, mais il cède. Quatre fentes, une par palier ; à la dernière un éclat tombe, et l'on devine un visage chaud, paupière close.
// Rendu à la vallée, il est recousu d'or.
uniform float fente = 0.0; uniform float eclat_seul = 0.0;                 // fente : 0 à 4 ; eclat_seul : ce n'est plus que le morceau qui tombe
uniform float sursaut = 0.0;                                               // 1 au moment où le bois casse
float seg(vec2 p, vec2 a, vec2 b, float la, float lb, float o0, float o1, float o) {      // une ligne brisée qui s'ouvre de a vers b entre les instants o0 et o1
	vec2 d = b - a; float h = clamp(dot(p - a, d) / dot(d, d), 0.0, 1.0), k = clamp((o - o0) / (o1 - o0), 0.0, 1.0); float w = mix(la, lb, h) * smoothstep(0.0, 0.18, k - h * 0.98) * (0.95 + 0.75 * o); return step(0.001, k) * step(h, k) > 0.5 ? length(p - a - d * h) - w : 1.0; }
float fissures(vec2 p, float f) {
	vec4 o = clamp(vec4(f, f - 1.0, f - 2.0, f - 3.0), 0.0, 1.0); float d = 1.0; vec2 q = p + (vec2(vnv(p * 38.0), vnv(p * 38.0 + 17.0)) - 0.5) * 0.075;
	// du front à la joue gauche, à travers l'œil
	d = min(d, seg(q, vec2(-0.16, -1.0), vec2(-0.27, -0.62), 0.040, 0.030, 0.0, 0.3, o.x)); d = min(d, seg(q, vec2(-0.27, -0.62), vec2(-0.20, -0.30), 0.030, 0.026, 0.25, 0.55, o.x)); d = min(d, seg(q, vec2(-0.20, -0.30), vec2(-0.38, 0.10), 0.026, 0.020, 0.5, 0.8, o.x)); d = min(d, seg(q, vec2(-0.38, 0.10), vec2(-0.31, 0.52), 0.020, 0.003, 0.7, 1.0, o.x)); d = min(d, seg(q, vec2(-0.27, -0.62), vec2(-0.62, -0.40), 0.018, 0.002, 0.4, 1.0, o.x));
	// de la tempe droite au nez, puis l'autre joue
	d = min(d, seg(q, vec2(1.0, -0.36), vec2(0.58, -0.28), 0.040, 0.028, 0.0, 0.35, o.y)); d = min(d, seg(q, vec2(0.58, -0.28), vec2(0.14, -0.40), 0.028, 0.024, 0.3, 0.65, o.y)); d = min(d, seg(q, vec2(0.14, -0.40), vec2(-0.20, -0.30), 0.024, 0.016, 0.6, 1.0, o.y)); d = min(d, seg(q, vec2(0.58, -0.28), vec2(0.72, 0.22), 0.020, 0.004, 0.5, 1.0, o.y));
	// du menton à la pommette
	d = min(d, seg(q, vec2(0.10, 1.0), vec2(0.05, 0.66), 0.042, 0.030, 0.0, 0.35, o.z)); d = min(d, seg(q, vec2(0.05, 0.66), vec2(0.17, 0.40), 0.030, 0.026, 0.3, 0.6, o.z)); d = min(d, seg(q, vec2(0.17, 0.40), vec2(0.72, 0.22), 0.026, 0.012, 0.55, 1.0, o.z)); d = min(d, seg(q, vec2(0.05, 0.66), vec2(-0.31, 0.52), 0.020, 0.010, 0.5, 1.0, o.z));
	d = min(d, seg(q, vec2(0.17, 0.40), vec2(0.14, -0.40), 0.022, 0.022, 0.0, 0.25, o.w)); return d; }
float morceau(vec2 p) {                                                    // l'éclat qui tombe : entre la tempe, le nez et la pommette ; négatif : dedans
	p += (vec2(vnv(p * 38.0), vnv(p * 38.0 + 17.0)) - 0.5) * 0.075; vec2 a = vec2(0.14, -0.40), b = vec2(0.58, -0.28), c = vec2(0.72, 0.22), e = vec2(0.17, 0.40); vec2 l[5] = { a, b, c, e, a }; float d = -9.0;
	for (int i = 0; i < 4; i++) { vec2 t = normalize(l[i + 1] - l[i]); d = max(d, dot(p - l[i], vec2(t.y, -t.x))); } return d; }
uniform float eclat = 1.25; uniform float mort = 0.0; uniform vec3 iris_ : source_color = vec3(1.0, 0.50, 0.16); uniform float cache = 0.0; uniform float chaleur = 0.0; uniform float revenu = 0.0; varying float ha;
void vertex() { ha = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz).y; }
float trait_c(vec2 p, vec2 c, float r, float e, float g) { vec2 q = p - c; return smoothstep(e, e - 0.012, abs(length(q) - r)) * smoothstep(g, g - 0.05, abs(q.x)); }
void fragment() {
	float braise_ = 0.0; if (eclat_seul > 0.5 && morceau(UV * 2.0 - 1.0) > -0.01) discard;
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
	float fine = abs(p.x + 0.30 + 0.10 * sin(p.y * 9.0) + 0.05 * sin(p.y * 23.0)); c = mix(c, L(vec3(0.10, 0.06, 0.06)), smoothstep(0.020, 0.006, fine) * smoothstep(0.02, -0.10, p.y));                          // fêlure, du front à l'œil
	c = mix(c, L(vec3(0.40, 0.39, 0.46)) * (0.45 + 0.75 * gros) * (0.8 + 0.4 * fin) + c * 0.10, mo_); if (vn(UV * 14.0) < cache) discard;
	float fe = abs(vn(UV * vec2(7.0, 9.0) + 3.0) - 0.5); braise_ = fm * 1.3;
	c = mix(c, L(vec3(0.08, 0.045, 0.05)), oeil);
	float iris = oeil * smoothstep(0.24, 0.02, abs(m.x - 0.42)) * smoothstep(0.050, 0.0, abs(arc)), voit = 1.0;
	vec3 em = c * 0.03 + L(vec3(1.0, 0.44, 0.12)) * braise_ * 3.0, sous = vec3(0.0); float opaque = 0.0;
	if (fente > 0.001 && eclat_seul < 0.5) {
		float or_ = smoothstep(0.35, 0.85, revenu), d = fissures(p, fente), trou = fente > 3.02 ? morceau(p) + 0.02 : 1.0, ouv = min(d, trou), fort = clamp(fente / 4.0, 0.0, 1.0);
		vec2 vb = vec2(dot(VIEW, normalize(dFdx(VERTEX) / max(length(dFdx(UV)), 1e-5))), 0.0); vec2 pp = p - vec2(clamp(vb.x, -1.0, 1.0), 0.0) * 0.10;                                        // ce qui est dessous glisse un peu quand on tourne autour
		float souffle = 0.78 + 0.22 * sin(TIME * 2.2), chair = vnv(pp * 5.0) * 0.8 + vnv(pp * 22.0) * 0.2, paup = smoothstep(0.030, 0.012, abs(pp.y - 0.10 + 0.20 * (pp.x - 0.43) * (pp.x - 0.43) * 4.0 - 0.05)) * smoothstep(0.25, 0.18, abs(pp.x - 0.43)), cils = smoothstep(0.3, 0.7, abs(fract(pp.x * 17.0) - 0.5) * 2.0) * smoothstep(0.07, 0.0, pp.y - 0.12) * step(0.12, pp.y) * smoothstep(0.22, 0.12, abs(pp.x - 0.43));
		vec3 lum = mix(L(vec3(0.80, 0.16, 0.05)) * 0.9, L(vec3(1.0, 0.60, 0.24)) * 2.2, smoothstep(0.25, 1.0, fort)); vec3 visage = mix(L(vec3(1.0, 0.50, 0.18)) * 1.25, L(vec3(1.0, 0.80, 0.46)) * 1.7, smoothstep(0.35, 0.65, chair + (0.10 - pp.y) * 0.3)); visage = mix(visage, L(vec3(0.42, 0.10, 0.05)), max(paup, cils * 0.7));
		opaque = smoothstep(0.004, -0.004, ouv) * (1.0 - or_); sous = (trou < 0.0 ? visage * mix(1.0, 0.45, smoothstep(-0.10, 0.0, trou)) : lum * smoothstep(0.004, -0.022, d)) * souffle * (1.0 + 2.5 * sursaut);
		c = mix(c, L(vec3(0.05, 0.035, 0.045)), smoothstep(0.030, 0.004, ouv) * (1.0 - or_) * 0.92); c = mix(c, c * 1.6 + 0.02, smoothstep(0.045, 0.030, ouv) * smoothstep(0.022, 0.034, ouv) * (1.0 - or_));      // bord brûlé, puis la tranche claire du bois
		em += L(vec3(1.0, 0.42, 0.12)) * smoothstep(0.16, 0.0, ouv) * fort * fort * 0.45 * souffle * (1.0 - or_) * (1.0 + 3.0 * sursaut);
		float couture = smoothstep(0.020, 0.008, min(d, abs(fente > 3.0 ? trou : 1.0))) * or_; c = mix(c, L(vec3(0.95, 0.70, 0.28)), couture); em += L(vec3(1.0, 0.72, 0.28)) * couture * 0.35; voit = 1.0 - opaque;
	}
	if (cache > 0.0 && vn(UV * 14.0) < cache) discard;
	ALBEDO = mix(volume(c, ha * (FRONT_FACING ? 1.0 : -1.0)), vec3(0.0), opaque); ROUGHNESS = 1.0; EMISSION = mix(iris_ * iris * eclat * 2.4 + em, sous, opaque);
	NORMAL = FRONT_FACING ? NORMAL : -NORMAL;
}
