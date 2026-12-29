// lumière du veilleur : ombre franche mais adoucie au pinceau, et liseré quand le soleil est derrière lui
global uniform float ailleurs;                                                // 1 chez les gardiens : la peinture se fane, l'étoffe est trempée
uniform float traverse = 0.0; uniform float lisere = 1.0;
varying float touche;
void light() {
	float nl = dot(NORMAL, LIGHT), v = LIGHT_IS_DIRECTIONAL ? smoothstep(-0.06, 0.20, nl + (touche - 0.5) * 0.22) * (0.72 + 0.28 * clamp(nl, 0.0, 1.0)) : clamp(nl * 0.7 + 0.3, 0.0, 1.0);
	float dos = clamp(-dot(VIEW, LIGHT) * 0.85 + 0.15, 0.0, 1.0), bord = smoothstep(0.52, 0.86, 1.0 - abs(dot(NORMAL, VIEW)) + (touche - 0.5) * 0.12);
	float lis = LIGHT_IS_DIRECTIONAL ? bord * dos * smoothstep(-0.55, 0.15, nl) * 1.5 * lisere * (1.0 - 0.45 * ailleurs) : 0.0;
	DIFFUSE_LIGHT += LIGHT_COLOR * ATTENUATION / PI * (v + lis + traverse * clamp(-nl, 0.0, 1.0));
	if (ailleurs > 0.0) { vec3 h = normalize(LIGHT + VIEW); SPECULAR_LIGHT += LIGHT_COLOR * ATTENUATION * pow(max(dot(NORMAL, h), 0.0), 34.0) * (0.4 + 0.6 * touche) * 0.022 * ailleurs; }
}
// ombre peinte : le dessous tire vers le violet, le dessus vers l'or
vec3 volume(vec3 c, float haut) { float g = dot(c, vec3(0.30, 0.59, 0.11)); c = mix(c, mix(vec3(g), c, 0.50) * mix(0.44, 0.62, touche), ailleurs); vec3 om = mix(vec3(0.34, 0.35, 0.42), vec3(0.30, 0.33, 0.35), ailleurs); return c * mix(om, vec3(1.16, 1.08, 0.94), smoothstep(0.08, 0.92, haut * 0.5 + 0.5 + (touche - 0.5) * 0.35)); }
