shader_type canvas_item;
// La flamme dans la petite lanterne : elle baisse avec la vie.
uniform vec2 taille = vec2(40.0, 44.0);
uniform float force = 1.0;

void fragment() {
	float fondu = COLOR.a;
	vec2 p = UV * taille - vec2(taille.x * 0.5, taille.y - 8.0);   // origine au pied de la flamme, y vers le bas
	float f = clamp(force, 0.0, 1.0);
	float haut = mix(5.0, 27.0, f);
	float large = mix(2.6, 6.6, f);
	float vac = sin(TIME * 11.0) * 0.6 + sin(TIME * 17.3 + 1.0) * 0.4;
	float nerveux = mix(2.2, 1.0, smoothstep(0.1, 0.45, f));      // elle tremble quand la vie s'en va
	float t = -p.y / (haut * (1.0 + 0.07 * vac * nerveux));
	float dx = p.x - (sin(TIME * 6.0 + t * 4.0) * 1.1 + vac * 0.6) * t * t * 2.2 * nerveux;
	float w = large * sqrt(clamp(t * 2.6 + 0.12, 0.0, 1.0)) * pow(clamp(1.0 - t, 0.0, 1.0), 0.8);
	float corps = smoothstep(-1.0, 0.9, w - abs(dx)) * step(-0.08, t) * step(t, 1.0) * step(0.001, f);
	float coeur = smoothstep(-0.6, 1.6, w * 0.55 - abs(dx)) * (1.0 - smoothstep(0.35, 0.68, t)) * corps;

	vec3 dehors = mix(vec3(0.86, 0.14, 0.03), vec3(1.0, 0.46, 0.06), smoothstep(0.05, 0.55, f));
	vec3 c = mix(dehors, vec3(1.0, 0.72, 0.20), smoothstep(0.0, 4.0, w - abs(dx)) * (1.0 - t));
	c = mix(c, vec3(1.0, 0.96, 0.78), coeur);
	float lueur = exp(-(p.x * p.x / 130.0 + pow(p.y + haut * 0.35, 2.0) / (90.0 + haut * 9.0))) * (0.22 + 0.48 * f);
	lueur *= 1.0 - smoothstep(0.30, 0.5, max(abs(UV.x - 0.5), abs(UV.y - 0.5)));

	float a = max(corps * (0.96 - 0.3 * smoothstep(0.7, 1.0, t)), lueur);
	vec3 col = mix(vec3(1.0, 0.48, 0.10), c, corps);
	// la mèche, et la braise qui reste quand tout s'éteint
	float meche = 1.0 - smoothstep(0.5, 1.3, abs(p.x) + max(abs(p.y - 1.5) - 2.0, 0.0));
	col = mix(col, mix(vec3(0.10, 0.06, 0.05), vec3(1.0, 0.36, 0.08), (0.35 + 0.25 * sin(TIME * 4.0)) * step(f, 0.001) + 0.2), meche * (1.0 - coeur));
	a = max(a, meche);
	COLOR = vec4(col, a * fondu);
}
