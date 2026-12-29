shader_type spatial;
render_mode cull_disabled, specular_disabled, world_vertex_coords, vertex_lighting;
#include "commun.gdshaderinc"
#include "loin.gdshaderinc"
uniform sampler2D relief : filter_linear, repeat_disable;
uniform sampler2D controle : filter_linear, repeat_disable;
uniform float taille = 320.0;
uniform float portee = 44.0; uniform bool libre = false;          // libre : la touffe pousse là où on la pose, entre deux dalles
varying vec3 coul; varying float haut; varying vec3 mw; varying float bord;      // COLOR.r : le ton du brin, de l'encre à la paille
void vertex() {
	vec3 o = MODEL_MATRIX[3].xyz; vec2 uv = o.xz / taille + 0.5; vec4 k = texture(controle, uv);
	vec4 re = textureLod(relief, uv * (256.0 / 257.0) + 0.5 / 257.0, 0.0); float y = re.r; vec3 n = vec3(re.g, sqrt(max(0.0, 1.0 - re.g * re.g - re.b * re.b)), re.b);
	float d = distance(o.xz, CAMERA_POSITION_WORLD.xz), r = h21(o.xz * 0.37), touffe = vnv(o.xz * 0.35);
	float s = (1.0 - smoothstep(0.25, 0.5, k.r)) * (1.0 - smoothstep(0.2, 0.6, k.g)) * smoothstep(0.67, 0.78, n.y) * smoothstep(4.7, 5.3, y);
	if (libre) { y = o.y; n = vec3(0.0, 1.0, 0.0); s = length(MODEL_MATRIX[0].xyz) > 0.0 ? 1.0 : 0.0; k = vec4(0.0); }
	s *= smoothstep(portee, portee * 0.72, d + r * 8.0) * mix(0.46, 1.36, smoothstep(0.30, 0.70, touffe)) * mix(1.0, 0.65, k.b) * step(0.02, s);
	s *= 1.0 - step(h21(o.zx * 0.71), smoothstep(0.35, 0.9, k.a) * 0.62);                                  // sous les fleurs, la plupart des touffes ne se verraient pas
	vec2 bk = brule(o.xz), fk = fauche(o.xz); s *= (1.0 - 0.62 * bk.x) * (1.0 - 0.60 * fk.x);
	s *= smoothstep(0.5, 2.0, distance(vec3(o.x, y + 0.4, o.z), CAMERA_POSITION_WORLD));
	coul = vec3(0.0); mw = vec3(0.0); haut = 0.0; bord = 0.0;
	if (s <= 0.004) VERTEX = vec3(o.x, y - 40.0, o.z);      // rien ne pousse ici : inutile de calculer la suite
	else {
	vec3 v = (VERTEX - o) * s; haut = UV.y; bord = UV.x; float an = (touffe - 0.5) * 2.4, ca = cos(an), sa = sin(an); v.xz = vec2(v.x * ca - v.z * sa, v.x * sa + v.z * ca);      // les touffes voisines se couchent ensemble, en épis
	v.xz *= 1.0 + smoothstep(12.0, 40.0, d) * 1.1;
	vec3 p = v + vec3(o.x, y - 0.03, o.z);
	float souffle = vnv(o.xz * 0.055 - vec2(TIME * 0.9, TIME * 0.35)), t = haut * haut * s;
	float pou = (souffle * 0.95 - 0.30 + 0.10 * sin(TIME * 3.1 + r * 20.0)) * t; p.xz += vec2(0.55, 0.22) * pou; p.y -= pou * pou * 0.30;      // poussé, le brin se couche au lieu de s'étirer
	vec2 q = p.xz - joueur.xz; float lq = length(q); p.xz += q / (lq + 0.01) * smoothstep(1.0, 0.1, lq) * t * 0.6; p.y -= smoothstep(1.0, 0.1, lq) * t * 0.25;
	float ton = COLOR.r + (r - 0.5) * 0.34 + (touffe - 0.5) * 0.9; vec3 ap = ton < 0.34 ? vec3(0.42, 0.46, 0.50) : (ton < 0.70 ? vec3(1.02, 1.02, 0.96) : vec3(1.55, 1.40, 1.12));      // trois aplats, pas un dégradé : encre, herbe, paille
	coul = herbe_couleur(o.xz) * ap * mix(vec3(0.34, 0.34, 0.37) + min(k.r * 1.6, 0.5), vec3(1.40), haut) + L(vec3(0.95, 0.75, 0.35)) * souffle * souffle * haut * 0.12;
	coul *= eclaire(vec2(1.0, max(nuage(o.xz), re.a)), d);
	coul *= pese(textureLod(contact, uv, 0.0).r * (1.0 - 0.22 * haut));
	if (k.a > 0.02) { float ouv; vec3 te = teinte_champ(o.xz, ouv); coul = mix(coul, te * mix(0.35, 0.9, haut), k.a * mix(0.22, 0.42, ouv) * smoothstep(0.2, 1.0, haut)); }      // dans un champ, la pointe des brins prend sa couleur
	vec2 f = feux(vec3(o.x, y, o.z)); mw = L(vec3(1.0, 0.52, 0.18)) * haut * (f.x * 0.9 + f.y * 0.16);
	coul = mix(coul, L(vec3(0.17, 0.12, 0.15)), bk.x * 0.92); mw += mix(L(vec3(0.95, 0.20, 0.06)), L(vec3(1.0, 0.72, 0.28)), haut * bk.y) * bk.y * (0.5 + 1.6 * haut) + mix(L(vec3(0.95, 0.22, 0.05)), L(vec3(1.0, 0.80, 0.36)), fk.y) * fk.y * haut * 5.0; coul = mix(coul, L(vec3(0.17, 0.12, 0.15)), fk.x * 0.5 * (1.0 - fk.y));
	VERTEX = p; NORMAL = n; }
}
void fragment() { ALBEDO = coul * (bord > 0.12 ? vec3(0.68, 0.71, 0.82) : vec3(1.0)); ROUGHNESS = 1.0; BACKLIGHT = coul * 0.7; EMISSION = mw; }
