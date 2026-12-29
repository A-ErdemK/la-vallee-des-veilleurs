shader_type spatial;
render_mode specular_disabled, cull_disabled;
#include "commun.gdshaderinc"
#include "loin.gdshaderinc"
uniform sampler2D controle : filter_linear, repeat_disable;
uniform float taille = 320.0; uniform sampler2D peint : source_color, filter_linear_mipmap, repeat_enable; uniform float peint_e = 0.0; uniform sampler2D terre_p : source_color, filter_linear_mipmap, repeat_enable; uniform float terre_e = 0.0;
varying vec3 w; varying vec2 f; varying vec3 wn; varying vec3 hc; varying vec4 na; varying vec3 lj; varying float ve; varying vec4 pay; varying vec3 rv;
void vertex() { w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; wn = NORMAL; f = feux(w); hc = herbe_couleur(w.xz); float ouv; vec3 te = teinte_champ(w.xz, ouv); na = vec4(te, ouv); float r = grande_vague(w.xz); if (r > -100.0) { na.a += 6.0 * smoothstep(24.0, 0.0, abs(r)) + 3.6 * smoothstep(0.0, 22.0, r); }
	lj = eclaire(jour(w, 0.0), distance(w, CAMERA_POSITION_WORLD)); ve = vnv(w.xz * 0.055 - vec2(TIME * 0.9, TIME * 0.35));
	// tout ce qui varie lentement se calcule aux sommets : plaques de la prairie, semis de fleurs, corniches, dérive des bancs, et la pente des contreforts
	pay = vec4(vnl(w.xz * 0.19 + 31.0) * 0.62 + vnl(w.xz * 0.47 + 7.0) * 0.38, vnl(w.xz * 0.085 + 60.0), 0.0, 0.0); rv = vec3(0.5, 0.0, 0.0);
	if (wn.y < 0.85) { vec2 q = w.xz * 0.105 + 17.0; float e0 = vnl(q); rv = vec3(e0, vnl(q + vec2(0.16, 0.0)) - e0, vnl(q + vec2(0.0, 0.16)) - e0); pay.z = vnl(w.xz * 0.075 + 80.0); pay.w = vnl(w.xz * 0.031 + 5.0); } }
void fragment() {
	vec4 k = texture(controle, w.xz / taille + 0.5);
	vec3 n = normalize(wn); float d = distance(w, CAMERA_POSITION_WORLD);
	float gr = vn(w.xz * 1.3), fin = vn(w.xz * 6.0);
	float rc = smoothstep(0.63, 0.68, n.y + (gr - 0.5) * 0.12 + (fin - 0.5) * 0.10);
	vec3 c = hc * (0.80 + 0.22 * gr + 0.10 * fin); float berge = smoothstep(5.4, 4.3, w.y + gr * 0.8), ec = 0.0;
	if (rc > 0.0) {                                                         // la prairie, le chemin et la rive ne se calculent plus sous la roche pleine
	c *= mix(vec3(0.76, 0.76, 0.82), vec3(1.0), smoothstep(8.0, 40.0, d));      // sous l'herbe, l'encre : les touffes sortent de l'ombre au lieu d'être posées sur un tapis clair
	if (terre_e > 0.0 && d < 26.0) { vec3 g = texture(terre_p, w.xz * terre_e * 1.6).rgb, g2 = texture(terre_p, w.zx * terre_e * 5.3 + 0.21).rgb; float lg = sqrt(dot(g, vec3(0.3, 0.6, 0.1))), l2_ = sqrt(dot(g2, vec3(0.3, 0.6, 0.1))), pp = smoothstep(26.0, 7.0, d); g = mix(vec3(lg * lg), g, 0.38); vec3 nu_ = mix(c, g * vec3(0.66, 0.62, 0.54), 0.42 + 0.40 * smoothstep(0.42, 0.62, gr)); c = mix(c, nu_ * (0.34 + 1.05 * lg) * (0.42 + 1.15 * l2_), pp); n = normalize(n + vec3(lg - l2_, 0.0, l2_ - 0.5) * 0.55 * pp); NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz); }      // entre les brins, de près : mottes et brindilles
	c = mix(c, L(vec3(0.30, 0.33, 0.20)), k.b * 0.55);
	// la prairie entre les champs : passé les brins, des touches couchées par le vent, des plaques sèches, des semis de petites fleurs, et la vague du vent qui court
	float pr = smoothstep(14.0, 34.0, d) * smoothstep(420.0, 160.0, d), pq = pay.x;
	c = mix(c, c * vec3(1.42, 1.16, 0.80) + vec3(0.012, 0.006, 0.0), smoothstep(0.52, 0.60, pq) * 0.75); c = mix(c, c * vec3(0.62, 0.78, 0.86), smoothstep(0.42, 0.33, pq) * 0.70);
	if (pr > 0.0) {
		vec2 b = vec2(dot(w.xz, vec2(0.93, 0.37)), dot(w.xz, vec2(-0.37, 0.93))); vec2 tt = texture(bruit, vec2(b.x * 0.60, b.y * 2.1) * 0.015625).rg; float to = tt.r * 0.6 + tt.g * 0.4;
		c *= mix(1.0, mix(0.80, 1.22, smoothstep(0.36, 0.64, to)), pr * smoothstep(260.0, 60.0, d)); c += L(vec3(0.95, 0.75, 0.35)) * ve * ve * ve * 0.30 * pr * (1.0 - 0.7 * heure);
		if (d < 120.0 && pay.y > 0.56) { vec2 cf = floor(w.xz * 1.15); float hf = h21(cf * 0.317), se = smoothstep(0.56, 0.68, pay.y) * (1.0 - k.a); vec2 of = fract(w.xz * 1.15) - 0.5 - (vec2(hf, fract(hf * 37.0)) - 0.5) * 0.5;
		c = mix(c, mix(L(vec3(0.97, 0.90, 0.74)), L(vec3(0.95, 0.66, 0.42)), step(0.6, fract(hf * 91.0))), step(0.62, fract(hf * 13.0)) * smoothstep(0.30, 0.16, length(of)) * se * pr * smoothstep(120.0, 70.0, d) * 0.85); } }
	float ch = k.a * smoothstep(20.0, 95.0, d); c = mix(c, na.rgb * mix(0.55, 1.0, min(na.a, 1.0)) * (0.62 + 0.62 * fin * gr * 1.6), ch * 0.80);                  // au loin, le champ n'est plus que sa couleur
	vec3 terre = mix(L(vec3(0.44, 0.38, 0.31)), L(vec3(0.56, 0.50, 0.41)), gr) * (0.85 + 0.25 * fin);
	if (terre_e > 0.0 && k.r > 0.15) {
		vec2 u1 = w.xz * terre_e, u2 = vec2(w.x * 0.8 - w.z * 0.6, w.x * 0.6 + w.z * 0.8) * terre_e * 0.29; vec2 ax = dFdx(u1), ay = dFdy(u1), bx = dFdx(u2), by = dFdy(u2); float loin = smoothstep(14.0, 40.0, d);
		terre = vec3(0.0); if (loin < 1.0) terre = textureGrad(terre_p, u1, ax, ay).rgb * (1.0 - loin); if (loin > 0.0) terre += textureGrad(terre_p, u2, bx, by).rgb * loin;
		terre = mix(vec3(dot(terre, vec3(0.3, 0.6, 0.1))) * vec3(1.06, 1.0, 0.92), terre, 0.38); if (d < 22.0) { float t2 = dot(texture(terre_p, w.zx * terre_e * 4.7 + 0.13).rgb, vec3(0.3, 0.6, 0.1)); terre *= mix(0.50 + 1.7 * sqrt(t2), 1.0, smoothstep(8.0, 22.0, d)); }
		terre = mix(vec3(dot(terre, vec3(0.3, 0.6, 0.1))) * vec3(1.03, 1.0, 0.93), terre, 0.45); terre *= vec3(0.62, 0.64, 0.62) * (0.80 + 0.42 * gr); }
	c = mix(c, terre, smoothstep(0.35, 0.62, k.r + (fin - 0.5) * 0.25));
	if (berge > 0.0) {                                                      // la rive : sable, galets, et une bande sombre que l'eau vient de quitter
		vec3 s = L(vec3(0.52, 0.48, 0.41)); if (terre_e > 0.0 && d < 60.0) { vec3 g = texture(terre_p, w.zx * terre_e * 0.8 + 0.37).rgb; s = mix(s, g * vec3(1.02, 1.12, 1.16) * 1.15, 0.72 * smoothstep(60.0, 25.0, d)); }
		s *= mix(1.0, 0.50, smoothstep(4.42, 4.16, w.y + (gr - 0.5) * 0.35)) * mix(0.62, 1.0, smoothstep(3.0, 4.0, w.y)); c = mix(c, s, berge);
		if (w.y < 4.5 && w.y > 3.7) { float v = 0.13 + 0.07 * sin(TIME * 1.1 + vn(w.xz * 0.8) * 8.0) + (vn(w.xz * 2.1 + TIME * 0.2) - 0.5) * 0.16; ec = smoothstep(0.03, -0.02, w.y - 4.0 - v) * 0.92; c = mix(c, vec3(0.32, 0.33, 0.32), ec); } }      // la vague meurt sur le sable : son bord vivant cache l'arête du terrain
	}
	if (rc < 1.0) {                                                         // la roche ne se calcule que sur les pentes
		// 1. les grandes masses : contreforts et ravines. Un bruit pris au sol donne des colonnes qui descendent toute la paroi, et sa pente donne leurs deux versants
		float e0 = rv.x, ex = rv.y, ez = rv.z, rav = smoothstep(0.40, 0.24, e0 + (gr - 0.5) * 0.10), tout = smoothstep(8.0, 40.0, d);
		n = normalize(n - vec3(ex, 0.0, ez) * 5.2 * mix(0.45, 1.0, tout) * (1.0 - rc)); 
		// 2. les couches : inégales, penchées d'un pays à l'autre, décalées d'un contrefort au suivant
		float y = w.y + dot(w.xz, vec2(0.055, -0.035)) + (e0 - 0.5) * 4.5 + (pay.w - 0.5) * 9.0, banc = vn(vec2(y * 0.23, 3.5)), lit = vn(vec2(y * 0.95 + 40.0, dot(w.xz, vec2(0.03)))), fil = vn(vec2(y * 2.6, dot(w.xz, vec2(0.11))));
		vec3 pd = vec3(w.x, y, w.z), roche = trois_faces(peint, pd, normalize(wn), peint_e);
		float gn = 0.5; if (d < 34.0 && terre_e > 0.0) { float dr = dot(trois_faces(terre_p, w, normalize(wn), terre_e * 1.7), vec3(0.3, 0.6, 0.1)), dq = dot(trois_faces(terre_p, w.yzx + 3.0, normalize(wn.yzx), terre_e * 5.1), vec3(0.3, 0.6, 0.1)); roche *= mix((0.14 + 1.85 * sqrt(dr)) * (0.30 + 1.55 * sqrt(dq)), 1.0, smoothstep(9.0, 34.0, d)); gn = mix(clamp(sqrt(dr) * 0.9 + sqrt(dq) * 0.6, 0.0, 1.0), 0.5, smoothstep(9.0, 34.0, d)); }      // détail de près
		vec3 teint = mix(L(vec3(0.44, 0.43, 0.44)), L(vec3(0.56, 0.51, 0.46)), smoothstep(0.36, 0.46, banc)); teint = mix(teint, L(vec3(0.68, 0.63, 0.55)), smoothstep(0.56, 0.62, banc)); teint = mix(teint, teint * vec3(0.64, 0.64, 0.68), smoothstep(0.40, 0.34, lit)); teint = mix(teint, L(vec3(0.54, 0.50, 0.44)), smoothstep(0.34, 0.60, wn.y) * 0.75);      // sur une pente douce les bancs s'effacent sous l'éboulis
		
		float lr = dot(roche, vec3(0.3, 0.6, 0.1)); roche = mix(vec3(lr) * vec3(1.05, 1.0, 0.94), roche, 0.30); roche = mix(roche, teint * (0.45 + 2.1 * lr), mix(0.45, 0.86, tout)); roche *= mix(0.84, 1.08, smoothstep(0.40, 0.55, fil));
		roche = mix(roche, roche * vec3(0.38, 0.39, 0.44), rav * 0.85); roche *= mix(vec3(1.0), vec3(1.16, 1.10, 1.0), smoothstep(0.55, 0.72, e0)); float ver = smoothstep(-0.06, 0.06, ex * 0.8 + ez * 0.6 + (fin - 0.5) * 0.05); roche *= mix(vec3(0.66, 0.68, 0.74), vec3(1.18, 1.12, 1.02), ver);                    // l'encre dans les ravines, la craie sur les arêtes
		float doux = smoothstep(0.35, 0.68, wn.y); roche = mix(roche, dot(roche, vec3(0.3, 0.6, 0.1)) * vec3(1.06, 0.98, 0.88), doux * 0.4);
		// 3. les corniches : l'herbe s'accroche aux bancs tendres et coule du bord
		float cor = smoothstep(0.50, 0.58, lit) * smoothstep(0.50, 0.62, pay.z + (fin - 0.5) * 0.12) * smoothstep(0.36, 0.52, wn.y), frange = smoothstep(0.555, 0.625, wn.y + (gr - 0.5) * 0.30 - (gn - 0.5) * 0.42);      // la mousse tient dans les creux de la pierre : un bord net, jamais un dégradé
		roche = mix(roche, hc * (0.62 + 0.40 * fin), max(cor * 0.88, frange * 0.80)); c = mix(roche, c, rc);
		NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
	}
	c *= pese(texture(contact, w.xz / taille + 0.5).r * smoothstep(0.62, 0.80, n.y));
	c *= lj; ALBEDO = c; ROUGHNESS = 1.0;
	vec2 bk = brule(w.xz); ALBEDO = mix(ALBEDO, L(vec3(0.17, 0.12, 0.15)), bk.x * 0.88);
	EMISSION = L(vec3(1.0, 0.55, 0.20)) * (f.x * 0.55 + f.y * 0.05) + L(vec3(0.50, 0.55, 0.54)) * 0.55 * mix(1.0, 0.30, heure) * ec + L(vec3(1.0, 0.42, 0.12)) * bk.y * 1.5 + na.rgb * na.a * k.a * heure * mix(0.10, 0.42, smoothstep(20.0, 95.0, d));      // la même écume que sur l'eau, même à l'ombre
	if (distance(w.xz, joueur.xz) < 14.0) { vec2 fk = fauche(w.xz); float li = fk.y * fk.y; ALBEDO = mix(ALBEDO, L(vec3(0.17, 0.12, 0.15)), li * 0.5); EMISSION += mix(L(vec3(0.95, 0.20, 0.05)), L(vec3(1.0, 0.80, 0.36)), li) * li * 1.6; }
}
