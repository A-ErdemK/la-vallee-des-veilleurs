// La Grève noire : le même ciel pour la voûte, les reflets et la brume. -z = la trouée.
uniform sampler2D bruit : filter_linear_mipmap, repeat_enable;
uniform float humeur = 0.0;
uniform float temps = 0.0;
// brume : la couleur de l'horizon dans cette direction, sans le cœur de la trouée
vec3 brume_teinte(vec3 d) {
	vec2 h = normalize(d.xz + vec2(1e-5)); float face = max(-h.y, 0.0), k = pow(face, 6.0);
	vec3 c = vec3(0.058, 0.082, 0.070) + vec3(0.200, 0.215, 0.140) * k * mix(1.0, 0.45, humeur) + vec3(0.030, 0.038, 0.030) * face;
	c += vec3(0.060, 0.076, 0.062) * (1.0 - smoothstep(-0.3, 0.7, -h.y));      // l'horizon reste clair dans le dos
	return c * mix(1.0, 0.86, humeur);
}
// la lisière basse sur tout le tour : bien plus faible que la trouée, mais elle découpe les épaves dos à la lumière
vec3 lisiere(float el, float az, float n) {
	float e = (el - 0.050 - (n - 0.5) * 0.035) / (el > 0.05 ? 0.040 : 0.026);
	return vec3(0.215, 0.255, 0.200) * exp(-e * e) * smoothstep(0.55, 1.7, abs(az)) * (0.45 + 1.1 * n) * mix(1.0, 0.80, humeur);
}
vec3 ciel(vec3 d, float detail) {
	float el = d.y, az = atan(d.x, -d.z), tour = az / TAU;
	vec2 p = d.xz / (max(el, 0.0) + 0.16);
	vec2 derive = vec2(0.0035, 0.0012) * temps * (1.0 + 3.0 * humeur);
	float n1 = textureLod(bruit, p * 0.055 + derive, 1.0 - detail).r, n2 = textureLod(bruit, p * 0.085 - derive * 1.6 + vec2(n1 * 0.22, 0.3), 1.5 - 1.5 * detail).g;
	float n3 = textureLod(bruit, p * 0.21 + derive * 2.0 + vec2(n2 * 0.12), 2.0 - 2.0 * detail).b;
	float nu = n1 * 0.52 + n2 * 0.33 + n3 * 0.15;
	vec3 c = mix(vec3(0.010, 0.017, 0.016), vec3(0.105, 0.145, 0.122), smoothstep(0.36, 0.70, nu));
	c = mix(c, vec3(0.014, 0.022, 0.022), smoothstep(0.30, 0.95, el) * 0.75);
	// des ventres de nuages roulés, plus noirs
	c *= 1.0 - 0.55 * smoothstep(0.56, 0.74, n2 * 0.6 + n1 * 0.4) * smoothstep(0.05, 0.22, el);
	c = mix(c, brume_teinte(d), 1.0 - smoothstep(0.0, 0.17, el));
	c += lisiere(el, az, textureLod(bruit, vec2(tour * 2.0 + 0.3, el * 7.0), 1.0).g);
	// la trouée : basse, large, déchirée
	float larg = mix(0.52, 0.20, humeur), force = mix(1.0, 0.70, humeur);
	float bas = textureLod(bruit, vec2(tour * 5.0, el * 2.6) + derive * 0.6, 0.0).g, fin = textureLod(bruit, vec2(tour * 14.0, el * 11.0) - derive, 0.0).b;
	float e = el - 0.078 - (bas - 0.5) * 0.085 - (fin - 0.5) * 0.030;
	float ouv = exp(-pow(az / larg, 2.0)) * exp(-pow(e / (e > 0.0 ? mix(0.046, 0.022, humeur) : 0.030), 2.0));
	float coeur = smoothstep(0.10, 0.85, ouv + (fin - 0.5) * 0.35) * smoothstep(0.02, 0.16, ouv);
	float barre = smoothstep(0.54, 0.68, textureLod(bruit, vec2(tour * 3.0 + 0.2, el * 13.0), 0.0).g);
	float halo = exp(-pow(az / (larg * 2.1), 2.0) - pow((el - 0.085) / 0.15, 2.0));
	c += vec3(0.20, 0.215, 0.125) * halo * (0.35 + 1.3 * smoothstep(0.40, 0.68, nu)) * force;      // le ventre des nuages éclairé par dessous
	c = mix(c, vec3(1.45, 1.40, 1.02) * force, coeur * (1.0 - 0.82 * barre));
	c += vec3(0.75, 0.78, 0.55) * exp(-pow(az / (larg * 0.55), 2.0) - pow((el - 0.062) / 0.020, 2.0)) * force * (1.0 - 0.7 * barre);
	return c * mix(vec3(1.0), vec3(0.84, 0.95, 1.06), humeur);
}
// la version courte pour les reflets : une seule lecture
vec3 ciel_reflet(vec3 d) {
	float el = d.y, az = atan(d.x, -d.z);
	vec2 t = textureLod(bruit, d.xz / (el + 0.16) * 0.070 + vec2(0.0035, 0.0012) * temps, 1.5).rg;
	float n = t.g, bas = t.r;
	vec3 c = mix(vec3(0.014, 0.022, 0.020), vec3(0.090, 0.125, 0.106), smoothstep(0.34, 0.68, n));
	c = mix(c, brume_teinte(d), 1.0 - smoothstep(0.0, 0.18, el));
	float larg = mix(0.52, 0.20, humeur), force = mix(1.0, 0.70, humeur);
	float e = el - 0.078 - (bas - 0.5) * 0.085;
	c += lisiere(el, az, bas);
	float a = az / larg, b = e / (e > 0.0 ? mix(0.052, 0.026, humeur) : 0.034);
	c += vec3(0.20, 0.215, 0.125) * exp(-a * a * 0.227 - (el - 0.085) * (el - 0.085) * 44.4) * (0.35 + 1.3 * smoothstep(0.38, 0.66, n)) * force;
	c = mix(c, vec3(1.40, 1.36, 1.00) * force, smoothstep(0.10, 0.85, exp(-a * a - b * b)));
	return c * mix(vec3(1.0), vec3(0.84, 0.95, 1.06), humeur);
}
