// La Ronde : nuit bleue, lune basse derrière la tour de guet, brume rase. Le seul autre ton : le rouge braise des chandelles.
uniform sampler2D bruit : filter_linear_mipmap, repeat_enable;
uniform float temps = 0.0;
uniform float humeur = 0.0;
uniform vec3 origine = vec3(0.0);
const vec3 LUNE = vec3(0.4506, 0.7010, 0.5529);            // la clarté qui modèle, de devant à droite
const vec3 ASTRE = vec3(0.3490, 0.4540, -0.8199);          // le disque, bas, près de la tour de guet
const vec3 BRAISE = vec3(1.0, 0.27, 0.050);               // orange de cire qui brûle
vec3 sobre(vec3 c, float k) { return mix(vec3(dot(c, vec3(0.25, 0.60, 0.15))) * vec3(1.03, 1.0, 0.96), c, k); }

vec3 brume_teinte(vec3 v) {
	float s = pow(max(dot(normalize(v.xz + vec2(1e-5)), normalize(ASTRE.xz)), 0.0), 3.0);
	vec3 clair = mix(vec3(0.040, 0.078, 0.175), vec3(0.095, 0.165, 0.320), s);
	vec3 voile = mix(vec3(0.030, 0.062, 0.165), vec3(0.052, 0.100, 0.235), s);
	return sobre(mix(clair, voile * 0.55, humeur), 0.36) * 0.74;
}
// la brume : un peu avec la distance, beaucoup au ras du sol loin du centre
float brume(vec3 p, vec3 cam) {
	float d = max(length(p - cam) - 16.0, 0.0);
	float loin = 1.0 - exp(-d * 0.0075);
	float rase = exp(-max(p.y, 0.0) * 0.30) * smoothstep(13.0, 31.0, length(p.xz)) * 0.78;
	return min(1.0 - (1.0 - loin) * (1.0 - rase), 0.94);
}
