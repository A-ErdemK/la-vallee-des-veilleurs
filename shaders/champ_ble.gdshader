// Le blé. Tout est calculé aux sommets : coupe, vent, pas, couleur. Le fragment ne fait qu'écrire.
// UV2 : pied de la tige dans la touffe ; UV.x : hauteur le long de la tige (0..1) ; UV.y : 0 tige, 1 épi, 2 feuille, 3 pétale, 4 cœur.
shader_type spatial;
render_mode unshaded, cull_disabled;
#include "res://shaders/champ_commun.gdshaderinc"
uniform sampler2D coupe : filter_linear, repeat_disable;
uniform sampler2D coupe_net : filter_nearest, repeat_disable;
uniform sampler2D couche : filter_linear, repeat_disable;
uniform float carte = 46.0;
uniform vec3 heros_p = vec3(0.0, 0.0, 999.0);
uniform vec3 boss_p = vec3(0.0, 0.0, 999.0);
uniform vec4 ondes[4];
varying vec3 teinte;

void vertex() {
	vec3 o = MODEL_MATRIX[3].xyz - origine;
	mat3 m = mat3(MODEL_MATRIX);
	vec3 pied = o + m * vec3(UV2.x, 0.0, UV2.y);
	vec3 d = m * (VERTEX - vec3(UV2.x, 0.0, UV2.y));
	float h = UV.x, partie = UV.y, r1 = COLOR.r, r2 = COLOR.g;
	vec3 cam = CAMERA_POSITION_WORLD - origine;
	vec4 n = textureLod(bruit, pied.xz * 0.031, 0.0), n2 = fract(n.gbar * 7.0 + vec4(r1, r2, r1 * 3.0, r2 * 5.0) * 0.35);
	n2.rg = mix(n2.rg, n.ba, 0.5);
	vec2 cu = (pied.xz + (vec2(r1, r2) - 0.5) * 0.30 + (n2.rg - 0.5) * 0.45) / carte + 0.5;     // bord de coupe irrégulier, sans marches
	float debout = step(0.30 + 0.40 * fract(r1 * 7.3 + r2), textureLod(coupe, cu, 0.0).r);
	float foule = textureLod(couche, cu, 0.0).r;
	// la taille : des touffes hautes, des creux, des plaques versées
	float taille = mix(0.86, 1.08, smoothstep(0.30, 0.70, n.r)) * mix(0.93, 1.05, n2.b);
	float verse = smoothstep(0.66, 0.78, n.g) * 0.55;
	vec2 penche = (vec2(r1, r2) - 0.5) * 0.30 + (n.ba - 0.5) * 0.25 + vec2(0.8, -0.3) * verse;
	float raf = rafale1(pied.xz);
	penche += VENT * (raf * (0.34 + 0.30 * humeur) + 0.06 + 0.22 * humeur);
	penche += VENT.yx * sin(temps * (4.0 + 3.0 * r1) + r2 * 40.0 + pied.x) * (0.025 + 0.04 * humeur);
	// le héros et le géant écartent le blé
	vec2 e = pied.xz - heros_p.xz; float le = length(e);
	float pres = smoothstep(1.5, 0.25, le);
	penche += e / max(le, 0.05) * pres * 1.1; taille *= 1.0 - pres * 0.35;
	e = pied.xz - boss_p.xz; le = length(e);
	float geant = smoothstep(2.8, 0.6, le);
	penche += e / max(le, 0.05) * geant * 1.0; taille *= 1.0 - geant * 0.45;
	for (int i = 0; i < 4; i++) {
		vec4 q = ondes[i]; float age = temps - q.z;
		if (q.w <= 0.0 || age < 0.0 || age > 1.3) continue;
		vec2 v = pied.xz - q.xy; float l = length(v); float f = (l - age * 10.0) / 1.3;
		penche += v / max(l, 0.05) * exp(-f * f) * (1.0 - age / 1.3) * q.w * 1.3;
	}
	// entre l'œil et le héros : le blé se couche et se trame ; près de l'œil : il reste sous le regard
	vec2 ab = heros_p.xz - cam.xz; float t = clamp(dot(pied.xz - cam.xz, ab) / max(dot(ab, ab), 0.01), 0.0, 1.05);
	float couloir = smoothstep(1.45, 0.45, length(pied.xz - cam.xz - ab * t)) * step(heros_p.z, 900.0);
	taille *= mix(1.0, 0.56, couloir);
	if (fract(r2 * 13.7 + r1) < couloir * 0.40) taille *= 0.45;
	taille *= mix(0.62, 1.0, smoothstep(1.2, 4.5, length(pied.xz - cam.xz)));
	float dc = length(pied.xz - cam.xz);
	taille *= min(1.0, mix(max(cam.y - 0.75, 0.22), 2.2, smoothstep(2.5, 8.5, dc)) / 1.55);        // rien ne passe devant l'œil
	taille *= 1.0 - foule * 0.72;
	penche += vec2(cos(n2.a * 14.0), sin(n2.a * 14.0)) * foule * 1.0;
	float l2 = min(dot(penche, penche), 1.0);
	vec3 p = d * vec3(1.0, taille, 1.0);
	if (COLOR.b > 0.0 && partie > 0.5 && partie < 1.5) p.y = d.y + min(1.0, length(m[1])) * COLOR.b * 2.0 * (taille - 1.0);   // l'épi descend sans s'écraser
	p.xz += penche * p.y * (0.25 + 0.75 * h);
	p.y *= 1.0 - l2 * 0.36;
	p += pied;
	float couchee = 0.0;
	if (debout < 0.5) {
		float tas = smoothstep(0.42, 0.66, textureLod(bruit, pied.xz * 0.043 + 0.6, 0.0).g);
		if (fract(r1 * 17.0 + r2 * 3.0) < 0.08 + 0.55 * tas && partie < 2.5) {   // l'andain : des tas de paille couchée, sans ordre de compas
			float a = textureLod(coupe_net, cu, 0.0).g * TAU + (r2 - 0.5) * 1.9 + (n2.r - 0.5);
			vec2 le_long = vec2(sin(a), cos(a)), travers = vec2(le_long.y, -le_long.x);
			vec2 xz = pied.xz + (n2.rg - 0.5) * 0.5 + le_long * (d.y - 0.6) * 0.75 + travers * (dot(d.xz, travers) * 1.3);
			p = vec3(xz.x, 0.03 + tas * r1 * 0.30 + 0.05 * h, xz.y);
			couchee = 1.0;
		} else {                                                        // le chaume de 12 cm
			float haut = 0.07 + 0.08 * r2;
			p = pied + vec3(d.x * 1.7, min(d.y, haut), d.z * 1.7);
			if (partie > 0.5) p = pied;
		}
	}
	if (dc < 1.3) p = pied;
	POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(p + origine, 1.0);
	// la couleur : pieds bruns presque noirs, crêtes claires et chaudes
	vec3 c = mix(vec3(0.007, 0.004, 0.002), vec3(0.078, 0.050, 0.024), smoothstep(0.08, 0.62, h));
	c = mix(c, vec3(0.46, 0.355, 0.195), smoothstep(0.55, 1.0, h));
	if (partie > 0.5 && partie < 1.5) c = vec3(0.60, 0.470, 0.270) * (0.60 + 0.70 * r2) * (partie > 1.15 ? 0.55 : 1.10);
	c = mix(c, c * vec3(0.80, 0.84, 0.95), smoothstep(0.45, 0.70, n.b));
	c *= mix(0.72, 1.18, smoothstep(0.30, 0.72, n2.g)) * (0.84 + 0.32 * r1);
	if (r2 > 0.90) c *= vec3(0.50, 0.40, 0.32);                                    // quelques tiges mortes, brunes
	vec3 vers = normalize(p - cam);
	float contre = pow(max(dot(vers, SOLEIL), 0.0), 5.0);
	c *= 0.84 + 0.70 * raf * h * h + 0.16 * raf;                                                 // sous la rafale les épis se montrent : la vague se voit
	c += c * contre * smoothstep(0.5, 1.0, h) * 0.8;
	if (couchee > 0.5) c = vec3(0.46, 0.375, 0.225) * (0.35 + 1.05 * r2);
	else if (debout < 0.5) c = mix(vec3(0.075, 0.052, 0.027), vec3(0.54, 0.44, 0.27), h * 5.0);
	if (partie > 2.5) c = partie > 3.5 ? vec3(0.004, 0.002, 0.002) : vec3(0.085, 0.002, 0.004) * (0.6 + 0.8 * r1);
	// l'ombre longue et douce du géant, couchée vers nous
	vec2 om = p.xz - boss_p.xz; float al = dot(om, -normalize(SOLEIL.xz)); float la = abs(om.x * SOLEIL.z - om.y * SOLEIL.x);
	float ombre = smoothstep(1.7, 0.5, la) * smoothstep(-0.6, 0.4, al) * smoothstep(13.0, 6.0, al);
	c *= 1.0 - 0.50 * ombre * (1.0 - 0.6 * humeur);
	// le regard : le premier plan reste dans l'ombre, le combat est au clair, le lointain retombe
	c *= mix(0.13, 1.0, smoothstep(2.0, 8.5, dc)) * mix(1.0, 0.62, smoothstep(16.0, 40.0, dc));
	c = c / (1.0 + 0.85 * max(c.r, max(c.g, c.b)));                              // les épis ne brûlent plus au blanc
	teinte = c * lumiere(pied.xz);
}
void fragment() { ALBEDO = teinte; }
