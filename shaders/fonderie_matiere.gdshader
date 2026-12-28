// Tout ce qui est debout : acier rouillé, brique sourde, fer riveté, chaînes, suie ; la cendre claire sur les dessus.
shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;
#include "res://shaders/fonderie_commun.gdshaderinc"
uniform float fendu = 0.0;                   // 1 : le haut fourneau, fendu de haut en bas
uniform float rond = 0.0;                    // 1 : les briques tournent autour de l'axe (cheminées, fourneau)
varying vec3 w; varying vec3 nw; varying vec3 lo; varying flat float alea;
void vertex() {
	w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz - origine;
	nw = mat3(MODEL_MATRIX) * NORMAL;
	lo = VERTEX * length(MODEL_MATRIX[0].xyz);
	alea = fract(dot(MODEL_MATRIX[3].xyz, vec3(0.173, 0.291, 0.137)) + COLOR.r);
}
void fragment() {
	vec3 cam = CAMERA_POSITION_WORLD - origine;
	vec3 v = w - cam; float dist = length(v); v /= dist;
	float levre = 0.0, claveau = 0.0, arc = 9.0;
	if (fendu > 0.5 && lo.z > 0.0 && lo.y < 7.0) {           // la gueule : un arc de briques au pied du four
		float xa = atan(lo.x, lo.z) * 6.4;
		arc = lo.y < 3.2 ? abs(xa) - 1.55 : length(vec2(xa, lo.y - 3.2)) - 1.55;
		if (arc < 0.0 && lo.y > 0.55) discard;
		claveau = step(0.0, arc) * (1.0 - step(0.62, arc));
		float k = lo.y < 3.2 ? lo.y / 0.52 : atan(lo.y - 3.2, xa) * 1.9 / 0.52;
		claveau *= 0.55 + 0.45 * step(0.10, fract(k));
		levre = exp(-max(arc, 0.0) * 1.5);
	}
	vec3 n = normalize(nw);
	bool envers = dot(n, v) > 0.0;
	if (envers) n = -n;
	float u = mix(lo.x + lo.z, atan(lo.x, lo.z) * 4.5, rond);
	vec4 large = texture(bruit, vec2(u * 0.055 + alea * 7.0, lo.y * 0.085 + alea * 3.0));
	vec4 fin = texture(bruit, vec2(u * 0.33 + alea, lo.y * 0.33 + lo.z * 0.21));
	float coule = texture(bruit, vec2(u * 0.30 + alea * 5.0, lo.y * 0.022)).g;
	float m = COLOR.b;
	vec3 base; float eclat = 0.0;
	if (m > 0.12 && m < 0.37) {                                   // la brique
		float rang = floor(lo.y / 0.34);
		vec2 q = vec2(u / 0.78 + mod(rang, 2.0) * 0.5, lo.y / 0.34);
		vec2 f = fract(q); float h = fract(sin(dot(floor(q), vec2(127.1, 311.7))) * 43758.5);
		float aa = fwidth(q.y);
		float joint = max(1.0 - smoothstep(0.06, 0.10 + aa, min(f.y, 1.0 - f.y)), 1.0 - smoothstep(0.025, 0.05 + aa, min(f.x, 1.0 - f.x)));
		base = mix(vec3(0.062, 0.022, 0.012), vec3(0.185, 0.070, 0.036), mix(h, 0.5, clamp(aa * 1.6, 0.0, 1.0)));
		base = mix(base, vec3(0.030, 0.027, 0.026), joint * (1.0 - clamp(aa - 0.4, 0.0, 1.0)));
		base = mix(base, vec3(0.022, 0.018, 0.017), smoothstep(0.45, 0.68, large.g * 0.7 + coule * 0.3));   // suie
		base *= 0.75 + 0.5 * fin.a;
	} else if (m > 0.87) {                                        // dedans : suie
		base = vec3(0.026, 0.019, 0.016) * (0.4 + 1.4 * large.r);
	} else {                                                      // l'acier : tôle noire et rouille en coulures
		float rouille = smoothstep(0.40, 0.64, large.r * 0.45 + coule * 0.35 + fin.b * 0.20);
		base = mix(vec3(0.034, 0.036, 0.040) * (0.7 + 0.7 * fin.r), mix(vec3(0.090, 0.030, 0.008), vec3(0.165, 0.070, 0.028), fin.g), rouille);
		if (m > 0.63) base *= 0.8;
		eclat = 0.09 * (1.0 - rouille) + 0.015;
		if (m > 0.4 && m < 0.6) eclat *= 1.6;
	}
	n = normalize(n + (vec3(fin.r, fin.g, fin.b) - 0.5) * 0.45);
	base = mix(base, base * 1.45 + vec3(0.012, 0.006, 0.004), step(0.01, claveau)) * (claveau > 0.01 ? claveau + 0.25 : 1.0);
	float cendre = smoothstep(0.35, 0.85, n.y + (fin.a - 0.5) * 0.7) * (m > 0.87 ? 0.0 : 1.0);
	base = mix(base, vec3(0.082, 0.082, 0.090) * (0.7 + 0.6 * fin.a), cendre * 0.85);
	float occ = COLOR.g * (0.40 + 0.60 * smoothstep(-0.2, 2.2, w.y)) * (0.80 + 0.4 * large.a);
	vec3 haut = mix(vec3(0.46, 0.58, 0.82), vec3(0.10, 0.075, 0.085), humeur);
	vec3 bas = mix(vec3(0.17, 0.17, 0.20), vec3(0.26, 0.070, 0.018), humeur);       // la nuit, le sol chauffe d'en bas
	float ndl = max(dot(n, SOLEIL), 0.0);
	vec3 soleil = mix(vec3(1.35, 0.92, 0.60), vec3(0.13, 0.08, 0.08), humeur);
	vec3 c = base * (soleil * ndl + mix(bas, haut, n.y * 0.5 + 0.5)) * occ;
	c += soleil * pow(max(dot(reflect(v, n), SOLEIL), 0.0), 14.0) * eclat * occ * (1.0 - cendre);
	c += (base + 0.012) * gaz_sur(w, n) * 1.6;
	c += brume_teinte(v) * pow(1.0 - max(dot(n, -v), 0.0), 4.0) * 0.20 * occ;
	c += GAZ * levre * (0.020 + 0.35 * base.r + 0.030 * fin.a) * (0.92 + 0.08 * sin(temps * 2.3));
	float f = brume(w, cam);
	ALBEDO = mix(c, brume_teinte(v), f);
}
