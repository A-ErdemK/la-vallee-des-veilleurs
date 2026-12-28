// le feu réel : la chaleur (0 à 1) donne la couleur, du rouge sombre qui meurt au blanc du coeur ; jamais de contour ni d'aplat
vec3 chaleur_feu(float h) {
	vec3 c = mix(vec3(0.075, 0.010, 0.003), vec3(0.62, 0.085, 0.012), smoothstep(0.0, 0.34, h));
	c = mix(c, vec3(1.35, 0.36, 0.045), smoothstep(0.24, 0.60, h));
	return mix(c, vec3(2.10, 1.12, 0.38), smoothstep(0.58, 1.0, h));
}
