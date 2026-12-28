shader_type canvas_item;
// Une rainure de métal effilée et la matière qui l'emplit. Tout est mesuré en pixels affichés.
// La longueur remplie vaut exactement part * longueur : la flammèche et les cendres ne sont que des effets.
uniform vec2 taille = vec2(600.0, 48.0);
uniform float x0 = 20.0;          // début de la matière, depuis la gauche du rectangle
uniform float longueur = 420.0;
uniform float h0 = 4.6;           // demi-hauteur de la rainure à gauche
uniform float h1 = 3.2;           // et à droite
uniform float bord0 = 3.4;
uniform float bord1 = 2.6;
uniform float pointe = 24.0;      // effilement après la rainure
uniform float viroles = 1.0;
uniform float part = 1.0;
uniform float trainee = 1.0;
uniform float conso = 0.0;        // la part perdue se consume
uniform float braise = 0.0;
uniform float eclat = 0.0;        // un soin
uniform float alerte = 0.0;       // presque mort
uniform float refus = 0.0;
uniform vec3 metal : source_color = vec3(0.61, 0.44, 0.22);
uniform vec3 reflet : source_color = vec3(0.96, 0.83, 0.56);
uniform vec3 fonce : source_color = vec3(0.22, 0.012, 0.028);
uniform vec3 vif : source_color = vec3(0.54, 0.070, 0.048);
uniform vec3 perdu : source_color = vec3(0.93, 0.76, 0.55);
uniform sampler2D patine : filter_linear, repeat_enable;

float hasard(float n) { return fract(sin(n * 91.7) * 4375.85); }

void fragment() {
	float fondu = COLOR.a;
	vec2 p = UV * taille;
	float x = p.x - x0;
	float y = p.y - taille.y * 0.5;
	float s = clamp(x / longueur, 0.0, 1.0);
	float hi = mix(h0, h1, s);
	float bord = mix(bord0, bord1, s);
	float ho = hi + bord;
	float bout = clamp((x - longueur - 1.0) / max(pointe, 1.0), 0.0, 1.0);
	if (x > longueur + 1.0) ho = mix(ho, 0.35, pow(bout, 0.75));
	float d_nu = ho - abs(y);
	float vir = 0.0;
	if (viroles > 0.5) {
		vir = step(-7.0, x) * step(x, -1.5) + step(longueur + 0.5, x) * step(x, longueur + 5.0) + step(longueur + 7.5, x) * step(x, longueur + 9.3);
		ho += vir * 1.5;
	}
	float aa = max(fwidth(p.y), 0.001);
	float d = ho - abs(y);
	float dedans_x = smoothstep(-7.6, -6.4, x) * (1.0 - smoothstep(longueur + pointe - 1.0, longueur + pointe + 0.5, x));
	float a_metal = clamp(d / aa + 0.5, 0.0, 1.0) * dedans_x;

	// contour doux, sombre : la barre se lit sur un ciel clair sans aucun panneau
	vec2 hors = vec2(max(max(-7.0 - x, x - longueur - pointe), 0.0), max(-d_nu - 0.8, 0.0));
	float ombre = 0.55 * exp(-length(hors - vec2(0.0, 0.0)) / 3.6);
	ombre *= 1.0 - smoothstep(9.0, 13.0, length(hors));
	vec3 col = vec3(0.045, 0.028, 0.03);
	float a = ombre;

	vec4 pt = texture(patine, vec2(x / 512.0, y / 40.0 + 0.5));
	vec4 gr = texture(patine, vec2(x / 260.0 + 0.37, y / 30.0));

	// presque mort : une lueur rouge bat autour de ce qui reste
	if (alerte > 0.0) {
		float batt = 0.5 + 0.5 * sin(TIME * 6.5);
		float lx = max(max(-x, x - part * longueur), 0.0);
		float lr = exp(-length(vec2(lx, max(-d, 0.0))) / 4.5) * (0.25 + 0.55 * batt) * alerte;
		col = mix(col, vec3(0.95, 0.12, 0.05), clamp(lr * 1.4, 0.0, 1.0));
		a = max(a, lr);
	}

	// ---- le métal
	float r = clamp((abs(y) - hi) / max(ho - hi, 0.5), 0.0, 1.0);
	float lum;
	if (y < 0.0) lum = mix(0.30, 0.92, smoothstep(0.0, 0.45, r)) + 0.55 * smoothstep(0.45, 0.70, r) * (1.0 - smoothstep(0.82, 1.0, r)) - 0.55 * smoothstep(0.82, 1.0, r);
	else lum = 1.30 - 0.66 * smoothstep(0.10, 0.45, r) - 0.34 * smoothstep(0.72, 1.0, r);
	vec3 m = metal * (0.55 + 0.90 * pt.r) * (0.78 + 0.44 * gr.g);
	m = mix(m, vec3(0.16, 0.24, 0.19), smoothstep(0.60, 0.80, pt.b) * 0.55);      // vert-de-gris dans les creux
	m *= lum;
	float use = smoothstep(0.56, 0.86, gr.g * 0.7 + pt.r * 0.45) * smoothstep(0.85, 1.25, lum);
	m = mix(m, reflet, use * 0.85);
	// gravure : un filet incisé dans la lèvre haute, coupé de petits losanges
	float ligne = 1.0 - smoothstep(0.25, 0.75, abs(-y - hi - bord * 0.46));
	float pas = fract(x / 17.0) * 17.0;
	float grave = ligne * step(3.6, pas) * step(0.0, x) * step(x, longueur);
	float los = 1.0 - smoothstep(0.8, 1.7, abs(pas - 1.8) + abs(-y - hi - bord * 0.5) * 0.9);
	m = mix(m, m * 0.30, max(grave * 0.75, los * step(0.0, x) * step(x, longueur)));
	if (vir > 0.5) {
		float v = y / ho;
		m = metal * (1.0 + 1.1 * exp(-pow((v + 0.55) * 3.4, 2.0)) + 0.45 * exp(-pow((v - 0.62) * 5.0, 2.0)) - 0.55 * smoothstep(0.0, 1.0, v)) * (0.8 + 0.4 * gr.g);
	}
	m *= 1.0 - 0.5 * (1.0 - clamp(d / 1.1, 0.0, 1.0));
	m = mix(m, vec3(0.62, 0.11, 0.06) * (0.4 + lum), refus * 0.75);
	col = mix(col, m, a_metal);
	a = mix(a, 1.0, a_metal);

	// ---- la rainure
	float dr = hi - abs(y);
	float a_r = clamp(dr / aa + 0.5, 0.0, 1.0) * clamp(x / aa + 0.5, 0.0, 1.0) * clamp((longueur - x) / aa + 0.5, 0.0, 1.0);
	if (a_r > 0.0) {
		float v = y / hi;                                   // -1 en haut, 1 en bas
		vec3 c = vec3(0.055, 0.030, 0.032) * (0.7 + 0.6 * gr.r) * (0.55 + 0.45 * smoothstep(-1.0, 0.3, v));
		c = mix(c, vec3(0.40, 0.05, 0.03), refus * 0.55);

		// la part perdue : claire, puis son bord brûle et recule
		float front = trainee * longueur + (texture(patine, vec2(y / 26.0 + TIME * 0.35, TIME * 0.21)).g - 0.5) * 9.0 * conso;
		if (trainee > part + 0.0005) {
			float at = clamp((front - x) / aa + 0.5, 0.0, 1.0);
			vec3 pc = perdu * (0.78 + 0.40 * gr.g) * (1.05 - 0.28 * max(v, 0.0));
			float chaud = exp(-max(front - x, 0.0) / 7.0) * conso;
			pc = mix(pc, vec3(1.0, 0.45, 0.08), clamp(chaud * 1.3, 0.0, 1.0));
			pc += vec3(1.0, 0.85, 0.45) * exp(-abs(front - 1.0 - x) / 1.4) * conso;
			c = mix(c, pc, at);
		}

		// la matière : grain, veines lentes, ménisque
		float x_part = part * longueur;
		float am = clamp((x_part - x) / aa + 0.5, 0.0, 1.0) * step(0.0005, part);
		if (am > 0.0) {
			float veine = texture(patine, vec2(x / 330.0 - TIME * 0.022, y / 34.0 + 0.2)).r;
			float veine2 = texture(patine, vec2(x / 150.0 + TIME * 0.040, y / 20.0 + 0.6)).b;
			vec3 l = mix(fonce, vif, smoothstep(0.28, 0.74, veine * 0.6 + veine2 * 0.55));
			float grain = texture(patine, vec2(x / 256.0 - TIME * 0.011, y / 64.0)).g;
			l *= 0.84 + 0.36 * grain;
			l *= 1.14 - 0.42 * smoothstep(-0.2, 1.0, v);
			float menisque = exp(-pow((v + 0.55 + (veine2 - 0.5) * 0.35) * 3.6, 2.0));
			l += vif * menisque * 0.55 + vec3(0.14, 0.09, 0.07) * menisque * smoothstep(0.45, 0.7, veine);
			l *= 1.0 + alerte * (0.30 + 0.45 * sin(TIME * 6.5));
			l += (vif + vec3(0.45, 0.30, 0.10)) * eclat * (0.5 + 0.5 * grain);
			l = mix(l, vec3(0.78, 0.16, 0.08) * (0.6 + 0.6 * grain), refus * 0.8);
			c = mix(c, l, am);
		}
		c *= 0.62 + 0.38 * smoothstep(0.0, 1.5, dr);        // parois de la rainure
		col = mix(col, c, a_r);
	}

	// ---- la flammèche au bout de la matière
	if (braise > 0.0 && part > 0.004) {
		float bx = x - part * longueur;
		float vac = 0.85 + 0.15 * sin(TIME * 17.0) * sin(TIME * 7.3);
		float coeur = exp(-((bx + 1.2) * (bx + 1.2) / 3.0 + y * y / 9.0)) * braise * vac;
		float halo = exp(-(bx * bx / 70.0 + y * y / 42.0)) * 0.55 * braise * vac;
		float et = 0.0;
		for (int i = 0; i < 3; i++) {
			float k = float(i);
			float f = fract(TIME * (0.75 + 0.13 * k) + k * 0.37);
			vec2 q = vec2(bx + 2.0 + f * (7.0 + 5.0 * k) - sin(f * 9.0 + k) * 1.6, y + f * (13.0 + 2.0 * k));
			et += exp(-dot(q, q) / 0.9) * (1.0 - f);
		}
		et = clamp(et * braise, 0.0, 1.0);
		col = mix(col, vec3(1.0, 0.50, 0.12), halo);
		a = max(a, halo);
		col = mix(col, vec3(1.0, 0.90, 0.62), clamp(coeur, 0.0, 1.0));
		col = mix(col, vec3(1.0, 0.70, 0.28), et);
		a = max(a, max(coeur, et));
	}

	// ---- les cendres qui tombent du bord consumé
	if (conso > 0.0) {
		float fx = trainee * longueur;
		for (int i = 0; i < 9; i++) {
			float k = float(i);
			float f = fract(TIME * (0.9 + 0.5 * hasard(k)) + hasard(k + 3.0));
			vec2 q = vec2(x - fx - (hasard(k + 7.0) * 20.0 - 6.0) - sin(f * 6.0 + k) * 2.0, y - 3.0 - f * f * (taille.y * 0.5 - 5.0));
			float g = (1.0 - smoothstep(1.0, 2.6, abs(q.x) + abs(q.y) * 0.8)) * (1.0 - f * f) * conso;
			vec3 cc = mix(vec3(1.0, 0.62, 0.22), vec3(0.62, 0.56, 0.52), smoothstep(0.05, 0.5, f));
			col = mix(col, cc, g);
			a = max(a, g);
		}
	}
	COLOR = vec4(col, a * fondu);
}
