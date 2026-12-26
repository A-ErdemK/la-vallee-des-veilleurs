// la pierre qui gêne est essuyée au pinceau : ce qui passe entre l'œil et l'un des deux combattants disparaît par touches, le bord de la touche reste en encre. Le pied des colonnes demeure : on sait toujours où l'on ne peut pas passer
uniform vec4 lui = vec4(0.0, 0.0, 0.0, 0.0);                              // position de l'adversaire, et force (0 : pas de duel)
uniform float sol_y = -999.0; uniform bool droit = false;                 // droit : une colonne s'efface sur toute sa hauteur, sinon il en pendrait des morceaux
float ajour_un(vec3 q, vec3 h, float la) {
	if (droit) { q.y = 0.0; h.y = 0.0; }
	float l = max(length(h), 0.01), k = dot(q, h / l); return smoothstep(la + 0.75, la - 0.10, length(q - h / l * k)) * (droit ? smoothstep(l + 0.75, l + 0.10, k) : smoothstep(l - 0.35, l - 0.95, k)); }      // une colonne à sa hauteur s'efface entière, jamais à moitié
float ajour(vec3 p, vec3 cam, vec3 axe) {                                           // positif : effacé ; un peu négatif : bord d'encre
	vec3 q = (droit ? vec3(axe.x, p.y, axe.z) : p) - cam;                    // une colonne se décide d'un bloc, par son axe
	float v = ajour_un(q, joueur + vec3(0.0, 1.0, 0.0) - cam, 0.75 + 1.95 * lui.w);
	if (lui.w > 0.01) v = max(v, ajour_un(q, lui.xyz + vec3(0.0, 1.2, 0.0) - cam, 1.15) * lui.w);
	v = max(v, smoothstep(2.6, 1.4, droit ? length(q.xz) : length(q))); v *= smoothstep(0.22, 0.60, p.y - sol_y);
	float b = vnv(vec2(p.x * 1.3 + p.z * 1.7, p.y * 0.55) * 2.6) * 0.62 + vnv(vec2(p.x + p.z * 1.4, p.y * 0.30) * 9.0) * 0.38; return v - 0.16 - 0.66 * b; }
