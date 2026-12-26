shader_type spatial;
render_mode specular_disabled;
#include "commun.gdshaderinc"
// l'esplanade d'un grand feu : dalles peintes, usées au passage, noircies près du foyer, mangées de mousse et d'herbe au bord, avec les feuilles tombées là
uniform sampler2D peint : source_color, filter_linear_mipmap, repeat_enable; uniform float peint_e = 0.16; uniform vec3 peint_t : source_color = vec3(1.0);
uniform vec3 centre; uniform float rayon = 6.0; uniform float graine = 0.0; uniform float feuilles = 1.0;
varying vec3 w; varying vec3 wn; varying vec2 f;
void vertex() { w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; wn = normalize(mat3(MODEL_MATRIX) * NORMAL); f = feux(w); }
// une feuille par case au plus : une amande un peu pliée, tournée au hasard. Rend (forme, teinte, ombre)
vec3 feuille(vec2 p, float e, float tas) {
	vec2 c = floor(p / e); vec3 o = vec3(0.0);
	for (int i = 0; i < 4; i++) {
		vec2 k = c + vec2(float(i % 2), float(i / 2)) - step(fract(p / e), vec2(0.5)); float a = h21(k * 0.173 + graine), b = h21(k.yx * 0.291 + 7.0 + graine); if (a > tas) continue;
		vec2 q = p - (k + 0.5 + (vec2(b, fract(a * 17.3)) - 0.5) * 0.7) * e; float r = b * 6.283, s = e * mix(0.26, 0.46, fract(b * 31.7)); q = vec2(q.x * cos(r) + q.y * sin(r), q.y * cos(r) - q.x * sin(r)) / s;
		float g = abs(q.y) - 0.42 * (1.0 - q.x * q.x) * (1.0 + 0.35 * q.x); vec2 qo = q + vec2(0.16, 0.20); float go = abs(qo.y) - 0.42 * (1.0 - qo.x * qo.x);
		o.z = max(o.z, smoothstep(0.10, -0.10, go) * step(abs(qo.x), 1.1)); float m = smoothstep(0.05, -0.03, g) * step(abs(q.x), 1.0); if (m > o.x) { o.x = m; o.y = fract(a * 53.1 / max(tas, 0.01)) - 0.35 * smoothstep(0.06, 0.0, abs(q.y)); }
	}
	return o;
}
void fragment() {
	vec3 n = normalize(wn); vec2 p = w.xz - centre.xz; float d = length(p), dessus = smoothstep(0.6, 0.85, n.y), tache = fbm(w.xz * 0.7 + graine), gros = vn(w.xz * 0.9 + graine), fin = vn(w.xz * 9.0);
	vec3 c = trois_faces(peint, w, n, peint_e) * peint_t * (0.84 + tache * 0.34); float lum = dot(c, vec3(0.35, 0.5, 0.15)), creux = smoothstep(0.30, 0.12, lum);
	float bord = smoothstep(rayon * 0.62, rayon * 1.02, d + (gros - 0.5) * 2.4);
	c = mix(c, c * vec3(1.16, 1.10, 1.02) + 0.015, dessus * smoothstep(0.55, 0.35, bord) * smoothstep(0.35, 0.65, gros) * 0.8);                             // le passage polit la pierre
	float suie = smoothstep(3.3, 1.5, d + (fin - 0.5) * 0.7 + (tache - 0.5) * 1.6) * dessus; c = mix(c, c * vec3(0.34, 0.29, 0.30), suie * 0.72);          // la suie des anciens feux
	float mousse = dessus * clamp(creux * (0.25 + 1.1 * bord) + smoothstep(0.50, 0.72, tache * 0.6 + bord * 0.45 + fin * 0.12) * 0.9, 0.0, 1.0) * (1.0 - suie);
	c = mix(c, L(mix(vec3(0.33, 0.42, 0.19), vec3(0.58, 0.60, 0.25), fin * 0.7 + gros * 0.3)) * (0.72 + 0.5 * fin), mousse * 0.88);
	c = mix(c, c * vec3(0.62, 0.55, 0.58), (1.0 - dessus) * smoothstep(0.0, -0.9, w.y - centre.y) * 0.6);                                                    // le flanc s'assombrit vers la terre
	if (dessus > 0.5 && feuilles > 0.0 && distance(w, CAMERA_POSITION_WORLD) < 45.0) {
		float tas = feuilles * (0.05 + 0.62 * smoothstep(0.52, 0.70, vn(w.xz * 0.55 + graine * 3.0) * 0.75 + bord * 0.32)) * smoothstep(1.7, 3.0, d); vec3 a = feuille(w.xz, 0.27, tas), b = feuille(w.xz + 41.3, 0.21, tas * 0.8);
		c *= 1.0 - 0.45 * max(a.z, b.z); vec3 t = b.x > a.x ? b : a; vec3 cf = mix(mix(L(vec3(0.62, 0.16, 0.10)), L(vec3(0.90, 0.38, 0.13)), smoothstep(0.1, 0.5, t.y)), L(vec3(0.95, 0.68, 0.24)), smoothstep(0.6, 0.95, t.y)); c = mix(c, cf * (0.8 + 0.35 * fin), max(a.x, b.x));
	}
	c *= pese(texture(contact, w.xz / 320.0 + 0.5).r * dessus);
	ALBEDO = c; ROUGHNESS = 1.0; EMISSION = c * L(vec3(1.0, 0.55, 0.2)) * (f.x * 1.0 + f.y * 0.22);
}
