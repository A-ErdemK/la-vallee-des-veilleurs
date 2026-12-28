// La fosse aux cloches : le soleil fumé, la brume d'or sale et l'éclairage, les mêmes pour tous.
uniform sampler2D bruit : filter_linear_mipmap, repeat_enable;
uniform float temps = 0.0;
uniform float humeur = 0.0;
uniform vec3 origine = vec3(0.0);
const vec3 SOLEIL = vec3(0.1704, 0.1908, -0.9668);      // bas, derrière la cloche-mère, un peu à droite

vec3 brume_teinte(vec3 v) {                                // v : direction de l'œil vers la chose
	float s = pow(max(dot(normalize(v.xz), normalize(SOLEIL.xz)), 0.0), 3.0);
	vec3 jour = mix(vec3(0.150, 0.092, 0.045), vec3(0.72, 0.43, 0.14), s);
	vec3 nuit = mix(vec3(0.105, 0.038, 0.020), vec3(0.34, 0.105, 0.022), s);
	return mix(jour, nuit, humeur);
}
float brume(vec3 p, vec3 cam) {
	float d = max(length(p - cam) - 14.0, 0.0);
	float loin = 1.0 - exp(-d * mix(0.0135, 0.019, humeur));
	float bas = exp(-max(p.y, 0.0) * mix(0.085, 0.20, humeur));      // la nuit, la brume descend
	return min(loin * mix(0.45, 1.0, bas), 0.93);
}
// métal, bois et corde : le soleil rasant, le ciel, le reflet chaud du sol, un liseré à contre-jour
vec3 eclairer(vec3 base, vec3 n, vec3 v, float lisse, float eclat, float occ, float y) {
	float ndl = dot(n, SOLEIL);
	vec3 soleil = mix(vec3(2.3, 1.35, 0.55), vec3(0.45, 0.17, 0.055), humeur);
	vec3 haut = mix(vec3(0.26, 0.25, 0.20), vec3(0.060, 0.064, 0.120), humeur);
	vec3 bas = mix(vec3(0.20, 0.100, 0.035), vec3(0.085, 0.030, 0.008), humeur);
	vec3 c = base * (soleil * max(ndl * 0.75 + 0.25, 0.0) * max(ndl + 0.35, 0.0) + mix(bas, haut, n.y * 0.5 + 0.5));
	float face = max(dot(n, -v), 0.0);
	c += base * mix(vec3(0.20, 0.13, 0.060), vec3(0.070, 0.045, 0.050), humeur) * face;   // jamais noir face à l'œil
	float s = pow(max(dot(reflect(v, n), SOLEIL), 0.0), lisse);
	c += soleil * s * eclat;
	float liser = pow(1.0 - face, 3.5) * clamp(dot(v, SOLEIL) * 0.8 + 0.35, 0.0, 1.0) * clamp(n.y * 0.6 + 0.6, 0.0, 1.0);
	c += soleil * liser * 0.22;
	c += vec3(0.55, 0.13, 0.012) * humeur * clamp(0.35 - n.y, 0.0, 1.0) * exp(-max(y, 0.0) * 1.4) * 0.35;   // les braises d'en bas
	return c * occ;
}
// rien ne bouche l'objectif : en deçà de « proche » mètres, et entre l'œil et le héros, la matière s'ouvre en trame (l'ombre reste)
bool ouvert(vec3 vu, vec3 h, float proche, vec2 pix) {          // vu, h : dans le repère de l'œil
	float tr = fract(52.9829189 * fract(dot(floor(pix), vec2(0.06711056, 0.00583715))));
	if (tr > smoothstep(proche * 0.8, proche, -vu.z)) return true;
	if (h.z > -0.5) return false;
	float k = vu.z / h.z;
	if (k >= 0.93 || k <= 0.0) return false;
	float d = length(vu.xy - h.xy * k) / k, v = (1.0 - smoothstep(0.9, 1.7, d)) * smoothstep(0.93, 0.80, k);
	return tr < v * 0.88;
}
