// Sable de moulage, huit rigoles en étoile et leurs peignes de moules, la cendre en congères ; la fonte y court.
shader_type spatial;
render_mode cull_back, specular_disabled, ambient_light_disabled, fog_disabled;
#include "res://shaders/fonderie_commun.gdshaderinc"
uniform sampler2D sable : filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec4 coulee[8];              // départ, durée, -, force
uniform vec4 ondes[4];               // x, z, départ, force
uniform vec3 heros = vec3(0.0, 0.0, 999.0);
varying vec3 w;
void vertex() { w = VERTEX; }
void fragment() {
	vec2 p = w.xz;
	vec3 cam = CAMERA_POSITION_WORLD - origine;
	vec3 v = w - cam; float dist = length(v); v /= dist;
	float r = length(p);
	vec4 gros = texture(bruit, p * 0.019);
	vec4 moyen = texture(bruit, p * 0.11 + 0.3);
	vec4 t = texture(sable, p / 5.3 + (gros.rg - 0.5) * 0.3);
	vec4 t2 = texture(sable, vec2(p.x * 0.8 + p.y * 0.6, p.y * 0.8 - p.x * 0.6) / 13.0 + 0.41);
	vec3 c = mix(vec3(0.010, 0.0095, 0.010), vec3(0.028, 0.023, 0.021), t.g);
	c *= 0.20 + 1.6 * t.b;
	// le sable roussi, par plaques, et le grain qui accroche le jour
	c = mix(c, vec3(0.038, 0.022, 0.014) * (0.3 + 1.4 * t.b), smoothstep(0.52, 0.72, gros.g * 0.65 + moyen.a * 0.35) * 0.75);
	c += vec3(0.060, 0.050, 0.042) * smoothstep(0.80, 0.95, t.a) * t.b;
	c *= 0.70 + 0.60 * t2.a;
	c = mix(c, vec3(0.012, 0.011, 0.012), t.r * 0.8);
	// la rigole la plus proche
	float ang = atan(p.x, p.y);
	int i = int(mod(floor(ang / 0.785398 + 0.5), 8.0));
	float a0 = float(i) * 0.785398;
	vec2 d = vec2(sin(a0), cos(a0));
	float le = dot(p, d), tr = p.x * d.y - p.y * d.x;
	// la rigole serpente un peu (0,22 m au plus) : creusée à la pelle, pas à la règle
	vec4 route = texture(bruit, vec2(le * 0.060 + float(i) * 0.137, float(i) * 0.291));
	tr += clamp((route.r - 0.5) * 0.75 + (route.g - 0.5) * 0.35, -0.22, 0.22) * smoothstep(2.0, 4.5, le) * (1.0 - smoothstep(19.0, 21.3, le));
	vec4 motte = texture(bruit, p * 0.47);
	float tremble = (moyen.g - 0.5) * 0.16 + (t.a - 0.5) * 0.09 + (motte.b - 0.5) * 0.14;
	float large = 0.30 + (moyen.b - 0.5) * 0.14 + (route.b - 0.5) * 0.10;
	float at = abs(tr + tremble);
	float aa = fwidth(at) + 0.008;
	float bout = step(1.7, r) * (1.0 - step(21.3, r));
	float creux = (1.0 - smoothstep(large - aa, large + aa, at)) * bout;
	float levre = smoothstep(large, large + 0.07, at) * (1.0 - smoothstep(large + 0.10, large + 0.44, at + (motte.g - 0.5) * 0.55)) * bout;
	levre *= 0.35 + 1.3 * smoothstep(0.35, 0.70, motte.r);                  // les bords éboulés, en mottes
	vec2 cote_jour = vec2(d.y, -d.x);                                  // vers où monte « tr »
	float pente = smoothstep(large * 0.35, large, at) * sign(tr + tremble) * -dot(cote_jour, SOLEIL.xz) * creux;
	// le moyeu
	float rm = r + tremble;
	float moyeu = smoothstep(1.35, 1.42, rm) * (1.0 - smoothstep(1.88, 1.95, rm));
	creux = max(creux, moyeu);
	levre = max(levre, smoothstep(1.95, 2.03, rm) - smoothstep(2.08, 2.32, rm));
	// les peignes : des moules à gueuses, arrondis, d'un côté puis de l'autre
	float cote = mod(float(i), 2.0) * 2.0 - 1.0;
	float u = tr * cote + tremble * 0.5;
	float num = floor(le / 0.92);
	float h = fract(sin(num * 91.7 + float(i) * 37.1) * 43758.5);
	float h2m = fract(h * 57.31), h3m = fract(h * 113.7);
	float present = step(9.0 + mod(float(i), 3.0), le) * (1.0 - step(18.0 - mod(float(i), 4.0) * 0.6, le)) * step(0.34, h);
	vec2 q2 = vec2(u - 0.80 - h3m * 0.34, (fract(le / 0.92) - 0.5) * 0.92 + (h2m - 0.5) * 0.30 + tremble * 0.7);
	q2.y += q2.x * (h3m - 0.5) * 0.34;                                 // coulés de travers
	float sd = length(max(abs(q2) - vec2(0.10 + h2m * 0.44, 0.015 + h3m * 0.05), 0.0)) - 0.10 - h2m * 0.04 + (motte.r - 0.5) * 0.09;
	sd = min(sd, max(abs(q2.y) - 0.05, abs(u - 0.40) - 0.20) + step(0.55, h3m) * 9.0);      // toutes n'ont plus leur saignée
	float ensable = smoothstep(0.50, 0.66, moyen.a * 0.6 + motte.a * 0.4);                 // le sable est revenu dessus
	present *= 1.0 - ensable * 0.92;
	float moule = (1.0 - smoothstep(-aa, aa, sd)) * present * step(large, u);
	float bordm = smoothstep(0.0, 0.05, sd) * (1.0 - smoothstep(0.07, 0.22, sd)) * present * step(large + 0.05, u);
	// des empreintes de moules oubliées dans le sable
	{
		vec2 cel = floor(p / 4.3); vec2 loc = p / 4.3 - cel - 0.5;
		float h1 = fract(sin(dot(cel, vec2(127.1, 311.7))) * 43758.5), h2 = fract(h1 * 57.31);
		float an = h2 * 6.2832; vec2 ax = vec2(cos(an), sin(an));
		vec2 q3 = vec2(dot(loc, ax), loc.x * ax.y - loc.y * ax.x) * 4.3 + (moyen.rg - 0.5) * 0.18;
		float rang = step(h2, 0.5);                            // parfois deux ou trois côte à côte
		if (rang > 0.5) q3.y = q3.y - clamp(floor(q3.y / 0.52 + 0.5), -1.0, 1.0) * 0.52;
		float se = length(max(abs(q3) - vec2(0.45 + h2 * 0.15, 0.05), 0.0)) - 0.11;
		float ici = step(h1, 0.42) * step(3.5, r) * (1.0 - step(20.0, r)) * smoothstep(0.55, 0.9, at);
		float emp = (1.0 - smoothstep(-0.03, 0.03, se)) * ici;
		float rebord = smoothstep(0.0, 0.05, se) * (1.0 - smoothstep(0.06, 0.20, se)) * ici;
		c = mix(c, c * 0.30, emp);
		c = mix(c, c * 2.1 + 0.012, rebord * (0.3 + 0.9 * motte.g));
	}
	// la neige noire : en plaques, et en congères le long des murs
	float mur = smoothstep(16.5, 23.0, r + (gros.r - 0.5) * 7.0 + (moyen.g - 0.5) * 2.0);
	float tas = max(smoothstep(0.56, 0.74, gros.b * 0.6 + moyen.r * 0.4) * 0.7, mur);
	vec3 cendre = vec3(0.034, 0.034, 0.040) * (0.55 + 0.9 * t.a) * (0.7 + 0.6 * motte.a);
	cendre += vec3(0.11, 0.11, 0.12) * smoothstep(0.78, 0.92, t.b) * t.a;    // quelques cristaux de cendre claire
	c = mix(c, cendre, tas * (0.60 + 0.35 * t.a));
	c = mix(c, c * 1.7 + 0.010, max(levre, bordm) * (0.4 + 0.8 * t.a));
	vec3 fond = vec3(0.009, 0.0095, 0.012) * (0.5 + 1.2 * t.b);
	fond = mix(fond, cendre * 0.50, smoothstep(0.45, 0.80, moyen.a * 0.5 + tas * 0.5) * 0.8);
	c = mix(c, fond * (1.0 + pente * 2.2), max(creux, moule));
	c += vec3(0.045, 0.036, 0.030) * max(pente, 0.0);
	// des lingots restés dans leur moule
	float lingot = moule * step(0.80, h) * (1.0 - smoothstep(-0.07, -0.04, sd));
	c = mix(c, vec3(0.048, 0.046, 0.048) * (0.7 + 0.8 * t.a) + vec3(0.03) * smoothstep(0.0, 0.08, q2.y), lingot);
	// le héros reste lisible : le sable s'éclaircit un peu autour de lui
	c *= 1.0;
	float pres = exp(-dot(p - heros.xz, p - heros.xz) * 0.045);
	c = c * (1.0 + (1.3 + 0.6 * humeur) * pres) + vec3(0.012, 0.011, 0.011) * pres;
	if (r > 23.0) c = mix(c, vec3(0.022, 0.019, 0.018) * (0.5 + 1.2 * gros.a) + cendre * 0.6, smoothstep(23.0, 30.0, r));
	// --- la fonte : une croûte sombre qui se fend et dérive, un coeur orange, un fil clair au front et dans les fentes
	vec3 feu = vec3(0.0);
	float lave = 0.0;
	float auMoyeu = step(rm, 2.0);
	vec2 uvf = mix(vec2(tr, le), p * 1.6, auMoyeu);
	// le halo et le moyeu : la rigole la plus proche ET ses deux voisines, sans couture
	float halo = 0.0, halo_vif = 0.0, mw = 0.0, m_age = 0.0, m_dur = 0.0;
	// tout le calcul de la coulée ne se paie que si l'une des trois rigoles coule
	bool vive = false;
	for (int k = -1; k <= 1; k++) {
		vec4 qk = coulee[(i + k + 8) % 8];
		vive = vive || (qk.w > 0.0 && temps >= qk.x && temps < qk.x + qk.y);
	}
	if (vive) for (int k = -1; k <= 1; k++) {
		vec4 qk = coulee[(i + k + 8) % 8];
		float ag = temps - qk.x;
		if (qk.w <= 0.0 || ag < 0.0 || ag >= qk.y) continue;
		float ak = float(i + k) * 0.785398;
		float da = abs(atan(sin(ang - ak), cos(ang - ak))) / 0.785398;
		float poids = 1.0 - smoothstep(0.9, 1.5, da);
		vec2 dk = vec2(sin(ak), cos(ak));
		float lk = dot(p, dk), atk = abs(p.x * dk.y - p.y * dk.x);
		float fr = min(ag / 0.7, 1.0) * 21.3;
		float ec = ag < 1.1 ? 0.0 : exp(-(ag - 1.1) * 4.5);
		float fr_o = ag < 1.1 ? 1.0 : 1.0 - smoothstep(1.3, qk.y, ag);
		float hk = exp(-max(atk - 0.25, 0.0) * 2.6) * poids * step(0.0, lk) * smoothstep(0.8, 2.4, r) * (1.0 - smoothstep(20.3, 22.3, r))
				* (1.0 - smoothstep(fr - 2.0, fr + 0.8, lk));
		halo = max(halo, hk * (0.09 * fr_o + 0.03 * smoothstep(0.75, 1.1, ag)));
		halo_vif = max(halo_vif, hk * ec);
		float pm = 1.0 - smoothstep(0.45, 1.20, da);
		if (pm > mw) { mw = pm; m_age = ag; m_dur = qk.y; }
	}
	// la forme : des bords rongés qui débordent un peu de la rigole
	float bord = large + 0.02 + (motte.r - 0.46) * 0.34 + (t.a - 0.5) * 0.10;
	float canal = (1.0 - smoothstep(bord - aa, bord + aa, at)) * bout;
	vec4 q = coulee[i];
	float age = temps - q.x, duree = q.y, ou = le, actif = 0.0;
	if (q.w > 0.0 && age >= 0.0 && age < q.y) actif = 1.0;
	float dans = max(canal, moule * (1.0 - lingot) * step(le, age / 0.7 * 21.0 - 0.6));
	if (moyeu > 0.001) { actif = step(0.001, mw); age = m_age; duree = m_dur; ou = 1.7; dans = moyeu * mw; }
	// la croûte : les lignes de niveau d'un bruit dessinent des plaques et leurs fentes, qui dérivent avec la coulée
	float n2 = 0.5, fente = 0.0, fil = 0.0;
	vec2 ucr = vec2(uvf.x * 0.36, uvf.y * 0.21) + (motte.gb - 0.5) * 0.030;
	vec2 dx = dFdx(ucr), dy = dFdy(ucr);
	float flou = fwidth(uvf.x) * 0.9;
	if (vive || humeur > 0.01) {
		vec4 cr = textureGrad(bruit, ucr - vec2(0.0, temps * 0.10), dx, dy);
		n2 = cr.b;
		float iso = min(abs(cr.g - 0.5), abs(cr.r - 0.47) * 1.3);
		fente = 1.0 - smoothstep(0.022, 0.085 + flou, iso);
		fil = 1.0 - smoothstep(0.004, 0.026 + flou, iso);
	}
	if (actif > 0.0 && dans > 0.001) {
		float front = min(age / 0.7, 1.0) * 21.3;
		float coule = 1.0 - smoothstep(front - 0.25, front + 0.05, ou + (motte.g - 0.5) * 0.9);
		float court = 1.0 - smoothstep(0.62, 0.90, age);                   // elle court : la croûte n'a pas pris
		float monte = smoothstep(0.75, 1.1, age);
		float eclair = age < 1.1 ? 0.0 : exp(-(age - 1.1) * 4.5);
		float froid = age < 1.1 ? 1.0 : 1.0 - smoothstep(1.3, duree, age);
		float centre = moyeu > 0.001 ? 0.7 : 1.0 - smoothstep(0.02, bord, at);
		float ouvert = smoothstep(0.66, 0.84, n2 + court * 0.24);       // les plaques qui ont sombré
		vec3 m = vec3(0.030, 0.005, 0.002) * (0.3 + 1.6 * n2) * (0.5 + 1.0 * t.b) + vec3(0.040, 0.004, 0.000) * centre;       // la croûte
		m = mix(m, vec3(0.58, 0.085, 0.003), max(fente, ouvert * centre));
		m = mix(m, vec3(0.95, 0.21, 0.006), max(court * ouvert * centre, fente * centre * 0.8));
		float palpite = 1.0 + monte * (0.55 + 0.55 * sin(age * age * 34.0));
		m += vec3(1.7, 0.86, 0.09) * fil * centre * palpite * (0.4 + 0.9 * motte.a);
		m *= 0.45 + 0.55 * smoothstep(0.0, 0.14, bord - at);               // les rives se figent
		if (moyeu <= 0.001 && age < 0.75) {                                // le front : un fil jaune, mince et déchiqueté
			float x = le - front + 0.30 + (motte.g - 0.5) * 0.9 + at * 0.5;
			m += vec3(2.4, 1.30, 0.16) * exp(-x * x * 16.0) * (0.35 + 1.1 * n2);
		}
		m *= froid;
		// l'éblouissement : orange par plaques, clair seulement dans les fentes
		m += (vec3(2.6, 0.56, 0.012) * (0.22 + 0.9 * fente + 0.55 * ouvert * centre) + vec3(2.6, 1.7, 0.30) * fil) * eclair;
		lave = dans * coule;
		feu += m * lave;
	}
	feu += vec3(1.0, 0.24, 0.020) * (halo + halo_vif * 1.1) * (1.0 - lave);
	c *= 1.0 - 0.85 * lave;
	// la nuit, les rigoles gardent une braise sombre et le sable chauffe
	if (humeur > 0.01) {
		feu += vec3(0.20, 0.030, 0.004) * humeur * max(creux, moule * 0.6) * (0.55 + 0.45 * fente) * (0.65 + 0.5 * n2) * (1.0 - lave);
		feu += vec3(0.22, 0.040, 0.004) * humeur * t.r * smoothstep(0.45, 0.70, moyen.g) * (0.7 + 0.3 * sin(temps * 1.7 + gros.r * 30.0));
	}
	for (int k = 0; k < 4; k++) {
		vec4 o = ondes[k]; float ag = temps - o.z;
		if (o.w <= 0.0 || ag < 0.0 || ag > 1.0) continue;
		float dd = (length(p - o.xy) - ag * 10.0) / 0.7;
		c *= 1.0 + exp(-dd * dd) * (1.0 - ag) * o.w * 1.6;
	}
	float f = brume(w, cam);
	vec3 amb = mix(vec3(0.90, 1.00, 1.18), vec3(0.72, 0.50, 0.40), humeur);
	ALBEDO = c * (1.0 - f) * mix(vec3(1.0), vec3(0.46, 0.34, 0.34), humeur);
	ROUGHNESS = 1.0;
	EMISSION = c * (amb + gaz_sur(w, vec3(0.0, 1.0, 0.0)) * 3.0) * (1.0 - f) + brume_teinte(v) * f + feu * (1.0 - f * 0.5);
}
void light() { vec3 l = ATTENUATION * LIGHT_COLOR / PI * 1.25; if (!LIGHT_IS_DIRECTIONAL) l /= 1.0 + 2.2 * max(l.r, max(l.g, l.b)); DIFFUSE_LIGHT += l; }
