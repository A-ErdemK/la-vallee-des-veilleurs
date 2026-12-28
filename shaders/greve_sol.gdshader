// La vase noire : rides de sable, plaques d'eau, traces, ondes, reflets calculés (aucun écran relu).
shader_type spatial;
render_mode cull_back, specular_disabled, ambient_light_disabled;          // ambiante refaite à la main : ni ciel relu, ni reflet d'environnement
#include "res://shaders/greve_ciel.gdshaderinc"
uniform sampler2D sol : hint_default_transparent, filter_linear_mipmap, repeat_enable;
uniform sampler2D traces : filter_linear_mipmap, repeat_disable;
uniform sampler2D rides : filter_linear_mipmap, repeat_enable;
uniform vec3 heros_p = vec3(0.0, 0.0, 999.0);
uniform vec3 boss_p = vec3(0.0, 0.0, 999.0);
uniform vec4 ondes[8];                       // x, z, instant de départ, force
uniform float rayon = 22.0;
uniform float fin_ondes = -1.0;
uniform float fin_marques = -1.0;
uniform vec4 marques[4];                     // x, z, instant, force : la vase détrempée par une gerbe
uniform vec2 marques_dir[4];
varying vec3 w;                               // repère de la grève, pas du monde
varying vec3 cam;
varying float vfond;                         // le grand relief, calculé aux sommets

vec4 lis(vec2 p, float e) { return textureLod(bruit, p * e, 0.0); }
// le fond, à grande échelle (aussi utilisé par les sommets)
float fond(vec2 p) {
	float a = lis(p, 0.021).r - 0.5, b = lis(p + 31.0, 0.055).g - 0.5;
	float loin = smoothstep(rayon + 0.5, rayon + 13.0, length(p) + a * 7.0);
	float banc = smoothstep(0.47, 0.57, lis(vec2(p.x * 0.35, p.y), 0.022).r) * smoothstep(34.0, 55.0, length(p));
	return a * 0.030 + b * 0.016 - loin * (0.55 + 0.5 * loin) * (1.0 - banc) + banc * 0.02;
}
// un bourrelet large et bosselé, au rayon déformé (15 % au plus). x : hauteur dans l'eau, y : frémissement, z : lambeaux d'écume
vec3 onde_hauteur(vec2 p) {
	vec3 s = vec3(0.0);
	for (int i = 0; i < 8; i++) {
		vec4 o = ondes[i]; float age = temps - o.z;
		if (o.w <= 0.0 || age < 0.0 || age > 2.4) continue;
		vec2 v = p - o.xy; float l = length(v); vec2 u = v / max(l, 0.001);
		vec4 n = textureLod(bruit, u * 0.22 + o.xy * 0.073 + vec2(age * 0.02), 0.0);
		float R = (age * 4.2 + 0.3) * (1.0 + clamp((n.g - 0.5) * 0.55, -0.15, 0.15));
		float larg = 0.30 + 0.45 * n.r + 0.16 * age, d = (l - R) / larg;
		float vie = (1.0 - age / 2.4) * o.w / (1.0 + age * 0.8);
		s.x += (exp(-d * d) - 0.45 * exp(-(d + 1.5) * (d + 1.5))) * vie * clamp(n.r * 1.9 - 0.35, 0.15, 1.3) * 0.085;
		s.y += exp(-d * d * 0.5) * vie * smoothstep(0.9, 0.15, age);
		s.z += smoothstep(1.5 * o.w, 0.2, l) * smoothstep(0.0, 0.06, age) * smoothstep(0.9, 0.25, age);
	}
	return s;
}
float h21(vec2 p) { p = fract(p * vec2(123.34, 345.45)); p += dot(p, p + 34.345); return fract(p.x * p.y); }
float houle(vec2 p) {
	float a = smoothstep(rayon + 2.0, rayon + 20.0, length(p));
	return a * (lis(p + vec2(temps * 0.9, temps * 0.35), 0.033).g - 0.5) * (0.10 + 0.34 * humeur);
}
void vertex() {
	w = VERTEX;
	cam = CAMERA_POSITION_WORLD - MODEL_MATRIX[3].xyz;
	float h = fond(w.xz), o = onde_hauteur(w.xz).x;
	vfond = h;
	// l'onde ne soulève que les flaques
	float creux = h + (textureLod(rides, w.xz / 17.0, 0.0).b - 0.5) * 0.012;
	float mouille = smoothstep(-0.004, 0.004, -0.0085 + (lis(w.xz, 0.047).g - 0.5) * 0.030 - creux);
	VERTEX.y = max(h, -0.012 + houle(w.xz)) + o * mouille;
}
// le même ciel que ciel_reflet(), écrit au plus court : l'azimut au carré vient de la direction, sans arc tangente
vec3 ciel_au_sol(vec3 d, float n) {
	float el = d.y, face = -d.z * inversesqrt(max(dot(d.xz, d.xz), 1e-5)), az2 = 2.0 - 2.0 * face;
	float f = max(face, 0.0), f2 = f * f;
	vec3 brume = vec3(0.058, 0.082, 0.070) + vec3(0.200, 0.215, 0.140) * f2 * f2 * f2 * mix(1.0, 0.45, humeur) + vec3(0.030, 0.038, 0.030) * f
			+ vec3(0.060, 0.076, 0.062) * (1.0 - smoothstep(-0.3, 0.7, face));
	vec3 c = mix(vec3(0.014, 0.022, 0.020), vec3(0.090, 0.125, 0.106), smoothstep(0.34, 0.68, n));
	c = mix(c, brume * mix(1.0, 0.86, humeur), 1.0 - smoothstep(0.0, 0.18, el));
	if (el < 0.24) {                                       // la lisière et la trouée : basses toutes les deux
		float larg = mix(0.52, 0.20, humeur), force = mix(1.0, 0.70, humeur);
		float e = el - 0.078 - (n - 0.5) * 0.085, l = (el - 0.050 - (n - 0.5) * 0.035) / (el > 0.05 ? 0.040 : 0.026);
		c += vec3(0.215, 0.255, 0.200) * exp(-l * l) * smoothstep(0.30, 2.6, az2) * (0.45 + 1.1 * n) * mix(1.0, 0.80, humeur);
		float a2 = az2 / (larg * larg), b = e / (e > 0.0 ? mix(0.052, 0.026, humeur) : 0.034);
		c += vec3(0.20, 0.215, 0.125) * exp(-a2 * 0.227 - (el - 0.085) * (el - 0.085) * 44.4) * (0.35 + 1.3 * smoothstep(0.38, 0.66, n)) * force;
		c = mix(c, vec3(1.40, 1.36, 1.00) * force, smoothstep(0.10, 0.85, exp(-a2 - b * b)));
	}
	return c * mix(vec3(1.0), vec3(0.84, 0.95, 1.06), humeur);
}
void fragment() {
	vec2 p = w.xz;
	vec3 vue = cam - w; float dist = length(vue); vue /= dist;
	// au loin, plus de grain ni de rides : quelques lectures suffisent
	float det = smoothstep(28.0, 17.0, dist), moyen = smoothstep(140.0, 40.0, dist);
	vec4 gros = texture(bruit, p * 0.047);      // grandes variations
	vec4 tr = vec4(0.5), rd = vec4(0.5, 0.5, 0.5, 0.0), s1 = vec4(0.5, 0.5, 0.5, 0.0);
	vec2 gd = vec2(0.0);
	if (det > 0.0) {
		if (abs(p.x) < 27.9 && abs(p.y) < 27.9) tr = texture(traces, p / 56.0 + 0.5);
		rd = mix(rd, texture(rides, p / 17.0), det);
		s1 = mix(s1, texture(sol, p / 4.6), det);
		gd = (s1.rg - 0.5) * 0.85 * smoothstep(32.0, 9.0, dist);
		if (dist < 10.0) {          // le grain le plus fin, sous les pieds seulement
			mat2 m = mat2(vec2(0.80, 0.60), vec2(-0.60, 0.80));
			vec4 s2 = texture(sol, m * p / 1.9 + 0.37);
			gd += (transpose(m) * (s2.rg - 0.5)) * 0.32 * smoothstep(10.0, 6.0, dist);
		}
	}
	float h = vfond + (rd.b - 0.5) * 0.048 + (tr.b - 0.5) * 0.125;
	vec2 g = (rd.rg - 0.5) * 0.62 + (tr.rg - 0.5) * 0.60;
	float coquille = s1.a * smoothstep(0.42, 0.62, gros.a);
	// l'eau : deux doigts dans les creux, en vraies flaques
	float loin = smoothstep(rayon, rayon + 8.0, length(p));
	float prof = -0.0085 + (tr.a - 0.5) * 0.030 + (gros.g - 0.5) * 0.036 - h + (rd.b - 0.5) * 0.036 + (s1.b - 0.5) * 0.004;      // les rides ne découpent pas les flaques en zébrures
	float eau = smoothstep(-0.0012, 0.0022, prof);
	float ecume = 0.0;
	vec2 og = vec2(0.0), fremit = vec2(0.0);
	if (temps < fin_ondes) {
		vec3 o0 = onde_hauteur(p); ecume = o0.z;
		if (abs(o0.x) > 0.0004) og = vec2(onde_hauteur(p + vec2(0.06, 0.0)).x - o0.x, onde_hauteur(p + vec2(0.0, 0.06)).x - o0.x) / 0.06;
		if (o0.y > 0.002) fremit = (textureLod(bruit, p * 0.55 + temps * vec2(1.3, -0.9), 0.0).ba - 0.5) * min(o0.y, 1.0) * 0.45;
	}
	// l'eau frémit à peine entre les rides ; au large le vent la travaille
	vec2 vent = (texture(bruit, p * vec2(0.085, 0.145) + temps * vec2(0.021, 0.012)).ba - 0.5) * 1.6;
	float agite = (0.008 + 0.075 * humeur + 0.060 * loin) * (0.12 + 0.88 * smoothstep(85.0, 18.0, dist));
	vec2 pluie = vec2(0.0);
	if (humeur > 0.02 && dist < 22.0) {       // les impacts de la pluie fine
		vec2 c = floor(p * 2.6), f = fract(p * 2.6) - 0.5;
		float a = fract(temps * 1.5 + h21(c)); vec2 d = f - (vec2(h21(c + 3.1), h21(c + 7.7)) - 0.5) * 0.45; float l = length(d);
		float an = sin((l - a * 0.45) * 46.0) * smoothstep(0.07, 0.0, abs(l - a * 0.45)) * (1.0 - a) * humeur;
		pluie = d / max(l, 0.01) * an * 0.30 * smoothstep(22.0, 8.0, dist);
	}
	vec2 g_eau = vent * agite + og * 2.0 + pluie;
	vec2 g_vase = g * moyen + gd + fremit;
	vec2 gr = mix(g_vase, g_eau, eau);
	vec3 n = normalize(vec3(-gr.x, 1.0, -gr.y));
	float cv = 1.0 - max(dot(n, vue), 0.04), cv2 = cv * cv;
	float fres = 0.025 + 0.975 * cv2 * cv2;
	// vase mate, lustrée par plaques seulement
	float lustre = smoothstep(0.48, 0.76, gros.r + (s1.b - 0.5) * 0.5);
	vec3 r = reflect(-vue, n); r.y = abs(r.y) + 0.004; r = normalize(r);
	vec3 ref = ciel_au_sol(r, clamp(gros.g + gr.x * 1.6 + vent.y * 0.10, 0.2, 0.8));       // sans lecture de plus
	// les deux reflets sombres sous les combattants
	float ombre = 0.0, contact = 0.0;
	for (int i = 0; i < 2; i++) {
		vec3 o = i == 0 ? heros_p : boss_p; float larg = i == 0 ? 0.36 : 1.40, lon = i == 0 ? 3.0 : 8.5;
		vec2 d = p - o.xz;
		if (dot(d, d) > lon * lon) continue;
		vec2 ax = normalize(cam.xz - o.xz + vec2(1e-4));
		float al = dot(d, ax), ac = dot(d, vec2(-ax.y, ax.x)) + clamp(gr.x * 0.9 + vent.x * 0.12, -0.16, 0.16) * min(max(al, 0.0), 3.0);
		float m = smoothstep(larg, larg * 0.35, abs(ac)) * smoothstep(-larg * 0.7, 0.0, al) * smoothstep(lon, lon * 0.25, al);
		ombre = max(ombre, m * smoothstep(2.5, 0.0, o.y));
		contact = max(contact, smoothstep(larg * 1.5, larg * 0.1, length(d)) * smoothstep(1.5, 0.0, o.y));
	}
	float k_ref = mix(fres * mix(0.05, 0.40, lustre) * (1.0 - 0.35 * loin), min(fres * 1.35 + 0.035, 1.0), eau);
	vec3 refl = ref * k_ref * mix(vec3(0.80, 0.86, 0.82), vec3(0.92, 0.98, 1.0), eau);
	refl *= 1.0 - loin * (0.45 * smoothstep(0.66, 0.38, gros.b) + 0.30 * smoothstep(-0.05, 0.22, vent.x));          // au large, le vent couche des bandes sombres : pas de miroir uniforme
	refl /= 1.0 + 3.0 * dot(refl, vec3(0.3, 0.59, 0.11)); refl *= mix(1.0, 0.86, eau);                     // la trouée se reflète sans percer de trous blancs dans la vase
	refl *= 1.0 - 0.93 * ombre; refl *= 1.0 - 0.6 * contact;
	// écume d'argent sur le front des ondes
	if (ecume > 0.001) refl += vec3(0.15, 0.19, 0.17) * min(ecume, 1.0) * smoothstep(0.60, 0.74, textureLod(bruit, p * 0.55, 1.0).b * 0.65 + s1.b * 0.35) * (0.25 + 0.75 * eau) * mix(1.0, 0.7, humeur);
	// les marques des gerbes : vase sombre, détrempée, qui sèche en 8 s
	float marque = 0.0;
	for (int i = 0; i < 4 && temps < fin_marques; i++) {
		vec4 q = marques[i]; float age = temps - q.z;
		if (q.w <= 0.0 || age < 0.1 || age > 8.0) continue;
		vec2 d = p - q.xy, sd = marques_dir[i]; float R = 0.7 + q.w * 0.95, ell = length(d) / (R * 1.25);
		if (dot(sd, sd) > 0.01) ell = length(vec2((dot(d, sd) - R * 1.3) / (R * 2.3), dot(d, vec2(-sd.y, sd.x)) / (R * 0.75)));
		if (ell > 1.9) continue;
		ell += (textureLod(bruit, p * 0.23 + q.z * 0.1, 1.0).b - 0.5) * 1.1 + (s1.b - 0.5) * 0.7;
		marque = max(marque, smoothstep(1.05, 0.75, ell) * smoothstep(0.1, 0.3, age) * smoothstep(8.0, 5.0, age));
	}
	refl *= 1.0 - 0.86 * marque;
	vec3 vase = mix(vec3(0.0065, 0.0072, 0.0058), vec3(0.022, 0.021, 0.015), smoothstep(0.35, 0.72, gros.b * 0.6 + (rd.b - 0.3) * 0.55));
	vase = mix(vase, vec3(0.115, 0.118, 0.095), coquille * (1.0 - eau));
	ALBEDO = mix(vase, vec3(0.0025, 0.0045, 0.0042), eau) * (1.0 - 0.6 * contact) * (1.0 - 0.45 * ombre) * (1.0 - 0.85 * marque);
	NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
	ROUGHNESS = mix(mix(mix(0.82, 0.38, lustre), 0.07, eau), 0.95, marque);        // sans éclat : la tache reste noire
	METALLIC = 0.0;
	EMISSION = refl + ALBEDO * mix(vec3(0.081, 0.145, 0.118), vec3(0.062, 0.110, 0.090), humeur);      // l'ambiante
	float fg = 1.0 - exp(-max(dist - 12.0, 0.0) * (0.0048 + 0.003 * humeur));
	float face = max(vue.z * inversesqrt(max(dot(vue.xz, vue.xz), 1e-5)), -1.0), av = max(face, 0.0), av2 = av * av;
	FOG = vec4((vec3(0.058, 0.082, 0.070) + vec3(0.200, 0.215, 0.140) * av2 * av2 * av2 * mix(1.0, 0.45, humeur) + vec3(0.030, 0.038, 0.030) * av
			+ vec3(0.060, 0.076, 0.062) * (1.0 - smoothstep(-0.3, 0.7, face))) * mix(1.0, 0.86, humeur), min(fg * 0.96, 0.97));
}
void light() {
	float nl = max(dot(NORMAL, LIGHT), 0.0);
	DIFFUSE_LIGHT += nl * ATTENUATION * LIGHT_COLOR / PI;
	// le scintillement de la trouée sur la vase mouillée, coupé par les ombres
	if (nl > 0.0 && dot(VIEW, LIGHT) < 0.0) {       // seulement face à la trouée
		vec3 h = normalize(VIEW + LIGHT); float nh = max(dot(NORMAL, h), 0.0), a = max(ROUGHNESS * ROUGHNESS, 0.012), d = nh * nh * (a * a - 1.0) + 1.0;
		float c = 1.0 - max(dot(VIEW, h), 0.0), c2 = c * c;
		float spec = a * a * (0.02 + 0.98 * c2 * c2 * c) / (4.0 * PI * d * d * max(dot(NORMAL, VIEW), 0.1));
		SPECULAR_LIGHT += min(spec, LIGHT_IS_DIRECTIONAL ? 0.7 : 0.05) * nl * ATTENUATION * LIGHT_COLOR * 0.55;
	}
}
