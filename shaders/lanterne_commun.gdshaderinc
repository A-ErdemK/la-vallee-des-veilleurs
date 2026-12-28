// La Grande Lanterne : la nuit au sommet du monde, puis l'or blanc, puis l'aube.
uniform sampler2D bruit : filter_linear_mipmap, repeat_enable;
uniform float temps = 0.0;
uniform float humeur = 0.0;
uniform float aube = 0.0;
uniform vec3 origine = vec3(0.0);
const vec3 LUNE = vec3(0.4650, 0.6670, 0.5820);       // la clarté qui modèle, de devant à droite
const vec3 ASTRE = vec3(-0.5100, 0.2700, -0.8166);    // le disque, au nord-ouest, derrière les vitres
const vec3 OR = vec3(1.0, 0.74, 0.36);
const vec3 EAU = vec3(0.16, 0.45, 0.38);

vec3 horizon_(vec3 d) {                               // la teinte de l'horizon dehors
	float s = pow(max(dot(normalize(d.xz + vec2(1e-5)), normalize(ASTRE.xz)), 0.0), 3.0);
	vec3 nuit = mix(vec3(0.0045, 0.0062, 0.0115), vec3(0.030, 0.046, 0.082), s * s);
	float e = pow(max(dot(normalize(d.xz + vec2(1e-5)), vec2(0.55, -0.835)), 0.0), 2.0);
	vec3 jour = mix(vec3(0.42, 0.20, 0.24), vec3(1.25, 0.66, 0.30), e);
	return mix(nuit, jour, aube);
}
uniform float allume = 0.0;           // les pavés de verre s'allument un par un derrière l'humeur
uniform float tourne = 0.0;           // l'angle du dernier rayon du phare : les ombres des montants le suivent
// ce que laisse passer la croisée au point (u mètres le long du mur, y) : losanges, montants, traverses
float croisee(float u, float y, float flou) {
	vec2 q = vec2(u + y, u - y) / 3.2;
	vec2 f = abs(fract(q) - 0.5);
	float ouvert = smoothstep(0.035, 0.035 + flou, 0.5 - max(f.x, f.y));
	ouvert *= smoothstep(0.14, 0.14 + flou * 3.0, abs(fract(y / 7.0 + 0.5) - 0.5) * 7.0);
	float montant = abs(fract(u / (6.28318 * 35.0) * 16.0) - 0.5) * 13.74;          // les seize montants de cuivre
	ouvert *= smoothstep(0.55, 0.55 + flou * 3.0, 6.87 - montant);
	return ouvert * smoothstep(0.7, 1.2, y) * (1.0 - smoothstep(19.0, 20.0, y));
}
float trame(vec2 p) { return fract(52.9829189 * fract(dot(p, vec2(0.06711056, 0.00583715)))); }
vec3 clarte() { return mix(mix(vec3(0.34, 0.39, 0.50), vec3(1.05, 0.82, 0.50), humeur), vec3(1.15, 0.70, 0.50), aube); }
