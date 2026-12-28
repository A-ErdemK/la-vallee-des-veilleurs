// Le champ sans fin : le soleil voilé, le vent et le ciel, les mêmes pour tous.
uniform sampler2D bruit : filter_linear_mipmap, repeat_enable;
uniform float temps = 0.0;
uniform float humeur = 0.0;
uniform vec3 origine = vec3(0.0);
const vec3 SOLEIL = vec3(-0.2347, 0.2419, -0.9413);          // vers la déchirure du ciel : basse, derrière la moissonneuse
const vec2 VENT = vec2(0.93, 0.37);
// les grandes vagues du vent : 0 au calme, 1 sous la rafale ; elles courent sur le champ
float rafale(vec2 p) {
	float v = 5.0 + 7.0 * humeur;
	vec2 q = vec2(dot(p, VENT), dot(p, vec2(-VENT.y, VENT.x)));
	float a = textureLod(bruit, vec2((q.x - temps * v) * 0.020, q.y * 0.009), 0.0).r;
	float b = textureLod(bruit, vec2((q.x - temps * v * 1.5) * 0.055, q.y * 0.030) + 0.37, 0.0).g;
	return smoothstep(0.40, 0.72, a * 0.70 + b * 0.30);
}
// la même vague en une seule lecture, pour les milliers de brins
float rafale1(vec2 p) {
	float v = 5.0 + 7.0 * humeur;
	vec2 q = vec2(dot(p, VENT), dot(p, vec2(-VENT.y, VENT.x)));
	return smoothstep(0.40, 0.72, textureLod(bruit, vec2((q.x - temps * v) * 0.020, q.y * 0.011), 0.0).r);
}
uniform float eclair = 0.0;
// la lumière des choses dressées : chaude et basse, puis bleu nuit
vec3 jour() { return mix(vec3(0.80, 0.70, 0.56), vec3(0.16, 0.23, 0.44), humeur) + vec3(0.25, 0.32, 0.52) * eclair; }
// la lumière au ras du champ : de grandes ombres de nuages y glissent lentement
vec3 lumiere(vec2 p) {
	vec2 q = (p + vec2(1.9, 0.7) * temps * (1.0 + 2.0 * humeur)) * 0.0085;
	float n = textureLod(bruit, q, 0.0).r;
	float clair = smoothstep(0.42, 0.57, n);
	vec3 beau = mix(vec3(0.17, 0.19, 0.27), vec3(1.40, 1.16, 0.82), clair);
	vec3 nuit = mix(vec3(0.105, 0.160, 0.330), vec3(0.36, 0.52, 0.94), clair);
	return mix(beau, nuit, humeur) + vec3(0.30, 0.38, 0.62) * eclair;
}
