// la crosse de feu, motif commun aux foyers et aux formes, et la palette du feu
float crosse(vec2 p, float g) {                                                // profondeur dans une crosse : une tige qui s'enroule en s'affinant
	float s = 0.0, R = 0.30 + 0.07 * g; vec2 c = vec2(-0.02, 0.52 + 0.06 * g), q = p - c; q.x = -q.x; float r = length(q), a = atan(q.y, q.x), u = mod(PI + 0.25 - a, TAU) / (1.62 * PI), e = 0.165 * pow(1.0 - 0.92 * u, 0.85);
	s = u < 1.0 ? e - abs(r - R * exp(-0.80 * u)) : -1.0; s = max(s, 0.05 - length(q - vec2(0.02, -0.10)));
	float h = clamp((p.y + 0.4) / (c.y + 0.4), 0.0, 1.0), xt = R + 0.02 + 0.20 * (1.0 - h) * (1.0 - h); if (p.y < c.y) s = max(s, mix(0.30, 0.150, h) - abs(p.x + c.x - xt));                     // le pied, large, qui sort de la nappe
	return s;
}
// cinq tons d'or et de cuivre qui se fondent, sans contour : le bord est une braise sombre, le coeur seul est clair
const float CADENCE = 24.0;
float fondu(float a, float b, float d) { float k = smoothstep(a, b, d), m = smoothstep(mix(a, b, 0.30), mix(a, b, 0.70), d); return mix(k, m, 0.45); }
vec3 teinte_feu(float d, float encre, float a, float b, float c_, float e) {
	vec3 c = L(vec3(0.42, 0.14, 0.07)); c = mix(c, L(vec3(0.76, 0.30, 0.11)) * 1.25, fondu(encre - 0.012, a, d)); c = mix(c, L(vec3(0.94, 0.55, 0.20)) * 1.45, fondu(a, b, d));
	c = mix(c, L(vec3(0.98, 0.76, 0.40)) * 1.65, fondu(b, c_, d)); return mix(c, L(vec3(1.0, 0.92, 0.70)) * 1.95, fondu(c_, e * 1.25, d));
}
