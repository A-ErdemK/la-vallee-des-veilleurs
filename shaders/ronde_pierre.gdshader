// Tout ce qui est debout : pierre de taille, ardoise, fer, baies noires, et la cire ivoire.
shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;
#include "res://shaders/ronde_commun.gdshaderinc"
uniform float rond = 0.0;               // 1 : les assises tournent autour de l'axe (tours)
uniform float proche = 0.0;             // > 0 : se dissout en trame près de l'objectif et entre l'oeil et le héros
uniform vec3 devant = vec3(0.0, 0.0, 99999.0);
uniform float efface = 0.0;             // le candélabre entier s'en va quand il passe devant le combat
uniform float chaud = 0.0;              // la flamme du candélabre éclaire son fer et sa cire
uniform vec3 foyer = vec3(0.0, 3.1, 0.0);
varying vec3 w; varying vec3 nw; varying vec3 lo; varying flat float alea;
void vertex() {
	w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	nw = mat3(MODEL_MATRIX) * NORMAL;
	lo = VERTEX * length(MODEL_MATRIX[0].xyz);
	alea = fract(dot(MODEL_MATRIX[3].xyz, vec3(0.173, 0.291, 0.137)) + COLOR.r);
}
void fragment() {
	if (proche > 0.0 && !IN_SHADOW_PASS) {
		vec3 h = (VIEW_MATRIX * vec4(devant, 1.0)).xyz;
		float seuil = fract(52.9829189 * fract(dot(FRAGCOORD.xy, vec2(0.06711056, 0.00583715))));
		float prof = -VERTEX.z;
		float o = 1.0 - smoothstep(proche * 0.6, proche, prof);
		if (h.z < -0.5 && prof < -h.z - 0.3) o = max(o, 1.0 - smoothstep(0.9, 1.6, length(VERTEX.xy * (-h.z / max(prof, 0.1)) - h.xy)));
		o = max(o, efface); if (o * 1.02 > seuil) discard;
	}
	vec3 cam = CAMERA_POSITION_WORLD - origine;
	vec3 q = w - origine;
	vec3 v = q - cam; float dist = length(v); v /= dist;
	vec3 n = normalize(nw);
	if (dot(n, v) > 0.0) n = -n;
	float u = mix(lo.x + lo.z, atan(lo.x, lo.z) * 3.6, rond);
	vec4 large = texture(bruit, vec2(u * 0.050 + alea * 7.0, lo.y * 0.070 + alea * 3.0));
	vec4 fin = texture(bruit, vec2(u * 0.37 + alea, lo.y * 0.37 + lo.z * 0.23));
	float m = COLOR.b;
	vec3 base; float eclat = 0.0, soi = 0.0;
	if (m < 0.12) {                                               // la pierre de taille
		float rang = floor(q.y / 0.68 + (large.b - 0.5) * 0.25);
		vec2 g = vec2(u / 1.45 + fract(rang * 0.618) + (fin.g - 0.5) * 0.12, q.y / 0.68 + (large.b - 0.5) * 0.25 + (fin.r - 0.5) * 0.08);
		vec2 f = fract(g); float h = fract(sin(dot(floor(g), vec2(127.1, 311.7))) * 43758.5);
		float aa = fwidth(g.y);
		float joint = max(1.0 - smoothstep(0.04, 0.08 + aa, min(f.y, 1.0 - f.y)), 1.0 - smoothstep(0.015, 0.035 + aa, min(f.x, 1.0 - f.x)));
		base = mix(vec3(0.050, 0.060, 0.085), vec3(0.105, 0.118, 0.150), mix(h, 0.5, clamp(aa * 1.6, 0.0, 1.0)));
		base = mix(base, vec3(0.030, 0.035, 0.050), joint * (1.0 - clamp(aa - 0.4, 0.0, 1.0)));
		base *= 0.25 + 1.45 * large.g;
		base *= 1.0 - 0.45 * smoothstep(0.50, 0.75, texture(bruit, vec2(u * 0.21, q.y * 0.018)).g);      // les coulures
		base *= 0.80 + 0.40 * fin.a;
		vec4 vaste = texture(bruit, vec2(u * 0.0125 + 0.3, q.y * 0.021)); float age = smoothstep(0.36, 0.64, vaste.r * 0.7 + vaste.g * 0.3);
		base *= mix(0.52, 1.34, age); base = mix(base, base * vec3(1.16, 1.02, 0.84), smoothstep(0.45, 0.65, vaste.b));      // des pans entiers noircis, d'autres lavés : jamais deux travées pareilles
		base *= mix(0.55, 1.0, smoothstep(0.0, 4.5, q.y + (large.r - 0.5) * 3.0));
		base = mix(base, vec3(0.028, 0.040, 0.050), smoothstep(0.52, 0.75, large.r) * smoothstep(5.0, 0.5, q.y));   // mousse au pied
	} else if (m < 0.37) {                                        // l'ardoise
		float rang = fract(lo.y / 0.42);
		base = mix(vec3(0.020, 0.028, 0.048), vec3(0.060, 0.078, 0.115), fin.g) * (0.65 + 0.5 * rang);
		eclat = 0.20;
	} else if (m < 0.62) {                                        // le fer
		base = mix(vec3(0.016, 0.018, 0.024), vec3(0.045, 0.040, 0.040), fin.r);
		eclat = 0.55;
	} else if (m < 0.87) {
		base = vec3(0.004, 0.005, 0.009);
	} else {                                                      // la cire : ivoire, un peu translucide
		base = mix(vec3(0.30, 0.22, 0.12), vec3(0.66, 0.55, 0.34), smoothstep(0.30, 0.70, large.b * 0.5 + fin.g * 0.5));
		eclat = 0.30; soi = 0.14;
	}
	n = normalize(n + (vec3(fin.r, fin.g, fin.b) - 0.5) * (m < 0.12 ? 0.55 : 0.2));
	float occ = COLOR.g * (0.45 + 0.55 * smoothstep(-0.2, 2.5, q.y));
	vec3 haut = mix(vec3(0.20, 0.32, 0.62), vec3(0.075, 0.13, 0.34), humeur);
	vec3 bas = mix(vec3(0.07, 0.09, 0.16), vec3(0.03, 0.045, 0.11), humeur);
	vec3 lum = mix(vec3(0.40, 0.60, 1.05), vec3(0.13, 0.20, 0.45), humeur);
	float ndl = max(dot(n, LUNE), 0.0);
	vec3 c = base * (lum * ndl + mix(bas, haut, n.y * 0.5 + 0.5) + soi) * occ;
	c += lum * pow(max(dot(reflect(v, n), ASTRE), 0.0), 10.0) * eclat * occ * 0.6;
	c += brume_teinte(v) * pow(1.0 - max(dot(n, -v), 0.0), 3.0) * 0.28 * occ;      // le liseré de lune
	c = sobre(c, m > 0.87 ? 0.75 : 0.32) * mix(0.92, 0.50, humeur);
	if (chaud > 0.0) {
		vec3 l = foyer - lo; float d2 = dot(l, l);
		c += (base + 0.02) * BRAISE * chaud * 2.4 / (0.5 + d2) * (0.4 + 0.6 * max(dot(n, normalize(l)), 0.0));
	}
	float f = brume(q, cam);
	ALBEDO = mix(c, brume_teinte(v), f);
}
