// La fonte bleu-noir : plaques rivetées, anneaux de petits verres ronds, les ondes d'ombre et la flaque du phare.
shader_type spatial;
render_mode cull_back, specular_disabled, ambient_light_disabled, fog_disabled;
#include "res://shaders/lanterne_commun.gdshaderinc"
uniform vec4 anneaux[4];            // x, z, rayon, force
uniform vec4 ondes[4];              // x, z, départ, force
uniform vec4 rai = vec4(0.0);       // départ x, z, longueur, angle
uniform float rai_force = 0.0;
uniform vec3 heros = vec3(0.0, 0.0, 999.0);
varying vec3 w;
void vertex() { w = VERTEX; }
void fragment() {
	vec2 p = w.xz;
	vec3 cam = CAMERA_POSITION_WORLD - origine;
	vec3 v = normalize(w - cam);
	float r = length(p), a = atan(p.x, p.y);
	vec4 gros = texture(bruit, p * 0.027);
	vec4 fin = texture(bruit, p * 0.31 + 0.2);
	// les plaques : des couronnes de secteurs
	float cour = floor(r / 3.0);
	float nb = max(floor((cour + 0.5) * 3.0 * 6.2832 / 3.4), 3.0);
	float sec = a / 6.2832 * nb + mod(cour, 2.0) * 0.5;
	vec2 loc = vec2(fract(r / 3.0) * 3.0, fract(sec) * 6.2832 * r / nb);   // mètres dans la plaque
	vec2 dim = vec2(3.0, 6.2832 * r / nb);
	float bord = min(min(loc.x, dim.x - loc.x), min(loc.y, dim.y - loc.y));
	float aa = fwidth(r) + 0.004;
	float joint = 1.0 - smoothstep(0.018, 0.018 + aa, bord);
	float h = fract(sin(dot(vec2(cour, floor(sec)), vec2(127.1, 311.7))) * 43758.5);
	vec2 riv = vec2(min(loc.x, dim.x - loc.x), min(loc.y, dim.y - loc.y));
	float le_long = riv.x < riv.y ? loc.y : loc.x;
	float dr = length(vec2(min(riv.x, riv.y) - 0.13, (fract(le_long / 0.36) - 0.5) * 0.36));
	float rivet = (1.0 - smoothstep(0.038, 0.038 + aa, dr)) * (1.0 - smoothstep(14.0, 26.0, length(w - cam)));
	vec3 c = mix(vec3(0.0040, 0.0043, 0.0048), vec3(0.0110, 0.0113, 0.0122), h);
	c *= 0.55 + 0.9 * gros.g * (0.6 + 0.8 * fin.a);
	c = mix(c, vec3(0.030, 0.023, 0.019), smoothstep(0.66, 0.80, gros.r * 0.6 + fin.b * 0.4) * 0.6);   // l'usure rousse
	vec2 nn = (fin.rg - 0.5) * 0.14 + (rivet > 0.0 ? vec2(fin.r - 0.5, 0.3) * rivet : vec2(0.0));
	c = mix(c, vec3(0.002, 0.003, 0.006), joint);
	c += vec3(0.022, 0.024, 0.028) * rivet + vec3(0.007, 0.008, 0.010) * (1.0 - smoothstep(0.03, 0.09, bord)) * (1.0 - joint);
	// les pavés de verre épais sertis dans la fonte
	float verre = 0.0, serti = 0.0, rang = 0.0, prof = 0.0;
	for (int i = 0; i < 4; i++) {
		float rr = 4.5 + float(i) * 5.0;
		if (abs(r - rr) > 0.55) continue;
		float nk = floor(rr * 6.2832 / 1.05);
		float tour = a / 6.2832 * nk;
		vec2 q = vec2(r - rr, (fract(tour) - 0.5) * 6.2832 * rr / nk);
		float sd = length(max(abs(q) - vec2(0.17, 0.24), 0.0)) - 0.05;
		verre = 1.0 - smoothstep(0.0, aa, sd);
		serti = smoothstep(0.0, aa, sd) * (1.0 - smoothstep(0.085, 0.085 + aa, sd));
		prof = smoothstep(0.0, 0.16, -sd);
		rang = fract((floor(tour) / nk) + float(i) * 0.27 + 0.5) * 0.92 + 0.04;
		nn = mix(nn, vec2(q.x, q.y) * 1.6, verre);
	}
	vec3 n = normalize(vec3(nn.x, 1.0, nn.y));
	c = mix(c, vec3(0.004, 0.012, 0.012) + vec3(0.006, 0.012, 0.012) * (1.0 - prof), verre);
	c = mix(c, vec3(0.030, 0.031, 0.034), serti);
	float pres = exp(-dot(p - heros.xz, p - heros.xz) * 0.050);
	c = c * (1.0 + 1.3 * pres) + vec3(0.005, 0.0055, 0.0065) * pres;
	c *= 1.0 - 0.60 * smoothstep(13.0, 27.0, r);                                     // l'ombre des coins
	// la neige entrée par les vitres manquantes
	if (r > 12.0) {
		float congere = 0.0;
		for (int i = 0; i < 3; i++) {
			float an = i == 0 ? -2.70 : (i == 1 ? 3.02 : 1.05);
			vec2 o = vec2(sin(an), cos(an)) * 35.0;
			vec2 ax = -o / 35.0;
			vec2 e = p - o;
			float le = dot(e, ax), tr = e.x * ax.y - e.y * ax.x;
			congere = max(congere, smoothstep(0.55, 0.75, gros.a * 0.5 + fin.g * 0.5 + 0.45 - le * 0.045 - abs(tr) * 0.09) * step(0.0, le));
		}
		c = mix(c, vec3(0.17, 0.19, 0.23) * (0.6 + 0.8 * fin.a), congere * 0.9);
	}
	// --- ce qui luit
	float allumage = smoothstep(rang, rang + 0.05, allume);
	vec3 feu = verre * (EAU * 0.006 * (1.0 - allumage) + mix(vec3(0.85, 0.24, 0.03), vec3(1.0, 0.60, 0.20), prof * smoothstep(0.35, 0.65, fin.b)) * allumage * (0.10 + 0.42 * prof * smoothstep(0.25, 0.75, fin.g * 0.6 + gros.b * 0.4)) * (1.0 - 0.55 * smoothstep(6.0, 24.0, r)) * (0.85 + 0.15 * sin(temps * 2.0 + rang * 40.0)));
	feu += OR * serti * allumage * 0.12;
	// les longues taches de lune que la croisée découpe sur la fonte
	if (humeur < 0.99 && aube < 0.99) {
		vec2 l = normalize(ASTRE.xz);
		float b = dot(p, l);
		float t = -b + sqrt(max(b * b - r * r + 35.0 * 35.0, 0.0));
		vec2 m = p + l * t;
		float y = t * 0.40;
		float u = atan(m.x, m.y) * 35.0;
		float ouvert = croisee(u, y, fwidth(y) * 0.30 + 0.012 + t * 0.0004);
		float nappe = smoothstep(0.53, 0.66, texture(bruit, vec2(u * 0.011, 0.37)).r);      // quelques longues taches, pas partout
		feu += vec3(0.070, 0.098, 0.150) * ouvert * nappe * (1.0 - humeur) * (1.0 - aube) * (0.55 + 0.9 * fin.a) * (1.0 - joint) * (1.0 - verre * 0.7);
	}
	vec3 ref = reflect(v, n);
	float fres = pow(1.0 - max(dot(-v, n), 0.0), 3.0);
	feu += horizon_(ref) * (0.04 + 0.45 * fres) * (1.0 - 0.6 * humeur) * (0.35 + 0.65 * gros.b) * (1.0 - joint);
	feu += clarte() * pow(max(dot(ref, ASTRE), 0.0), 40.0) * 0.14 * (1.0 - joint);
	if (humeur > 0.01) {                               // les longs reflets orange des vitrages en feu
		vec3 rl = reflect(v, normalize(vec3(nn.x * 0.22, 1.0, nn.y * 0.22)));     // un miroir presque calme : de longues traînées, pas de l'eau
		vec2 d2 = normalize(rl.xz + vec2(1e-4));
		float b = dot(p, d2);
		float t = -b + sqrt(max(b * b - r * r + 35.0 * 35.0, 0.0));
		vec2 m = p + d2 * t;
		float yh = t * rl.y / max(length(rl.xz), 0.05);          // la hauteur du mur qui se mire là
		float uu = atan(m.x, m.y) * 35.0;
		float trait = smoothstep(0.50, 0.74, texture(bruit, vec2(uu * 0.040, temps * 0.14)).r * 0.6 + texture(bruit, vec2(uu * 0.13, temps * 0.27)).g * 0.4);
		feu += vec3(0.80, 0.23, 0.018) * humeur * trait * exp(-yh * 0.34) * (0.03 + 0.62 * fres) * (0.35 + 1.0 * gros.g) * smoothstep(4.0, 17.0, r) * (1.0 - joint) * (1.0 - verre);
		feu += vec3(0.60, 0.19, 0.020) * humeur * (c * 1.1 + 0.002) * smoothstep(8.0, 30.0, r) * (1.0 - smoothstep(31.0, 36.0, r));
	}
	for (int k = 0; k < 4; k++) {
		vec4 q = anneaux[k];
		if (q.w <= 0.0) continue;
		float d = length(p - q.xy) - q.z;
		c *= 1.0 - 0.6 * exp(-pow(d + 0.6, 2.0) * 3.0) * min(q.w, 1.0);
		feu += vec3(1.0, 0.34, 0.06) * exp(-pow(d * 5.0, 2.0)) * 0.30 * min(q.w, 1.0);
	}
	for (int k = 0; k < 4; k++) {
		vec4 o = ondes[k]; float ag = temps - o.z;
		if (o.w <= 0.0 || ag < 0.0 || ag > 1.0) continue;
		float d = (length(p - o.xy) - ag * 10.0) / 0.55;
		feu += clarte() * exp(-d * d) * (1.0 - ag) * o.w * 0.16;
	}
	if (rai_force > 0.001) {
		vec2 dir = vec2(sin(rai.w), cos(rai.w)), e = p - rai.xy;
		float le = clamp(dot(e, dir), 0.0, rai.z);
		float d = length(e - dir * le);
		float plein = smoothstep(0.3, 0.95, rai_force);
		feu += OR * (1.0 - smoothstep(0.03, 0.09, d)) * min(rai_force * 4.0, 1.0) * (0.7 + 0.3 * sin(le * 3.0 - temps * 14.0));
		feu += OR * plein * (exp(-d * d * 2.2) * 1.2 + exp(-d * 0.8) * 0.14) * (0.8 + 0.4 * fin.g);
	}
	float loin = smoothstep(24.0, 34.0, r);
	float ombre_m = humeur * smoothstep(2.0, 12.0, r) * (1.0 - smoothstep(0.0, 0.5, smoothstep(-0.10, 0.30, cos((a - tourne) * 16.0))));
	c *= 1.0 - 0.50 * ombre_m;
	feu *= 1.0 - 0.42 * ombre_m * (1.0 - verre);
	c *= 1.0 - 0.45 * loin;
	ALBEDO = c * clarte() * mix(1.4, 0.36, humeur);
	NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
	ROUGHNESS = 1.0;
	EMISSION = c * clarte() * mix(0.75, 0.48, humeur) + feu;
}
void light() { if (LIGHT_IS_DIRECTIONAL) DIFFUSE_LIGHT += clamp(dot(NORMAL, LIGHT), 0.0, 1.0) * ATTENUATION * LIGHT_COLOR / PI * 1.4; }
