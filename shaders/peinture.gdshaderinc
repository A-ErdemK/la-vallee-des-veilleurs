// lumière du veilleur : ombre franche mais adoucie au pinceau, et liseré quand le soleil est derrière lui
uniform float traverse = 0.0; uniform float lisere = 1.0;
varying float touche;
void light() {
	float nl = dot(NORMAL, LIGHT), v = LIGHT_IS_DIRECTIONAL ? smoothstep(-0.06, 0.20, nl + (touche - 0.5) * 0.22) * (0.72 + 0.28 * clamp(nl, 0.0, 1.0)) : clamp(nl * 0.7 + 0.3, 0.0, 1.0);
	float dos = clamp(-dot(VIEW, LIGHT) * 0.85 + 0.15, 0.0, 1.0), bord = smoothstep(0.52, 0.86, 1.0 - abs(dot(NORMAL, VIEW)) + (touche - 0.5) * 0.12);
	float lis = LIGHT_IS_DIRECTIONAL ? bord * dos * smoothstep(-0.55, 0.15, nl) * 1.5 * lisere : 0.0;
	DIFFUSE_LIGHT += LIGHT_COLOR * ATTENUATION / PI * (v + lis + traverse * clamp(-nl, 0.0, 1.0));
}
// ombre peinte : le dessous tire vers le violet, le dessus vers l'or
vec3 volume(vec3 c, float haut) { return c * mix(vec3(0.42, 0.36, 0.60), vec3(1.16, 1.08, 0.94), smoothstep(0.08, 0.92, haut * 0.5 + 0.5 + (touche - 0.5) * 0.35)); }
