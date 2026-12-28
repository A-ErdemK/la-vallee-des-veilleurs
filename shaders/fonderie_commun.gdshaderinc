// La fonderie morte : ciel de cendre, la même lumière et la même brume pour tous, et la lueur du gaz.
uniform sampler2D bruit : filter_linear_mipmap, repeat_enable;
uniform float temps = 0.0;
uniform float humeur = 0.0;
uniform vec3 origine = vec3(0.0);
const vec3 SOLEIL = vec3(0.5300, 0.6890, 0.4943);          // soleil bas et chaud de droite : il éclaire les briques de gauche
const vec3 FENTE = vec3(0.0, 2.8, -28.6);                   // la gueule du haut fourneau
const vec3 GAZ = vec3(0.22, 0.43, 1.0);                   // 8fb4ff

vec3 brume_teinte(vec3 v) {
	float s = pow(max(dot(normalize(v.xz), vec2(0.0, -1.0)), 0.0), 4.0);
	vec3 jour = mix(vec3(0.105, 0.130, 0.175), vec3(0.160, 0.200, 0.280), s);
	vec3 nuit = mix(vec3(0.040, 0.022, 0.018), vec3(0.075, 0.042, 0.038), s);
	return mix(jour, nuit, humeur);
}
float brume(vec3 p, vec3 cam) {
	float d = max(length(p - cam) - 20.0, 0.0);
	float loin = 1.0 - exp(-d * mix(0.0100, 0.0135, humeur));
	float bas = exp(-max(p.y, 0.0) * 0.045);
	return min(loin * mix(0.55, 1.0, bas), 0.92);
}
vec3 gaz_sur(vec3 p, vec3 n) {                              // le bleu qui déborde de la fente
	vec3 l = FENTE - p; float d2 = dot(l, l);
	float bat = 0.85 + 0.10 * sin(temps * 7.3) + 0.05 * sin(temps * 17.0 + 1.3);
	return GAZ * bat * max(dot(n, l * inversesqrt(d2)) * 0.8 + 0.2, 0.0) * 7.0 / (5.0 + d2 * 0.30);
}
