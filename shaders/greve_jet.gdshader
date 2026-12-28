// Embruns fins, petites mottes de vase et brume basse d'une gerbe : 60 points, tout calculé ici.
shader_type spatial;
render_mode unshaded, cull_disabled, blend_mix, depth_draw_never, fog_disabled;
uniform float temps = 0.0;
uniform float humeur = 0.0;
uniform float t0 = -100.0;
uniform float force = 1.0;
uniform vec2 sens = vec2(0.0);
varying vec4 teinte; varying flat float sorte; varying flat float grain;
float h1(float n) { return fract(sin(n * 91.3458) * 47453.5453); }
void vertex() {
	vec4 g = INSTANCE_CUSTOM;
	float age = temps - t0;
	float H = mix(1.0, 2.2, clamp((force - 0.6) / 1.2, 0.0, 1.0));
	bool jet = dot(sens, sens) > 0.01;
	float a = jet ? atan(sens.x, sens.y) + (g.x - 0.5) * 1.3 : g.x * TAU;
	vec3 d = vec3(sin(a), 0.0, cos(a));
	vec3 o = MODEL_MATRIX[3].xyz, p, axe = vec3(0.0, 1.0, 0.0);
	vec2 taille;
	sorte = g.w;
	grain = g.x * 37.0 + g.y * 11.0;
	float contre = pow(max(dot(normalize(o - CAMERA_POSITION_WORLD), vec3(0.0, 0.0, -1.0)), 0.0), 3.0);
	float clair = (0.25 + 0.75 * contre) * mix(1.0, 0.7, humeur);
	if (sorte > 1.5) {                          // la brume qui traîne
		float x = clamp(age / 1.2, 0.0, 1.0);
		p = o + d * (0.5 + force * 0.4 + (1.0 - exp(-age * 2.5)) * (0.7 + g.y * 1.3) * force * (jet ? 1.8 : 1.0)) + vec3(0.0, 0.20 + g.z * 0.45 + x * 0.25, 0.0);
		taille = vec2(2.0, 1.1) * (0.55 + 0.4 * force) * (0.65 + x * 0.8);
		teinte = vec4(mix(vec3(0.045, 0.062, 0.050), vec3(0.19, 0.25, 0.20), contre), 0.45 * smoothstep(0.0, 0.10, age) * (1.0 - x) * (1.0 - x * 0.5));
	} else {
		float G = 24.0, t = max(age - g.z * 0.09, 0.0);
		float vy = sqrt(2.0 * G * H * (0.12 + 0.80 * g.z * g.z)) * (jet ? 0.55 : 1.0);
		float vh = (0.6 + 3.2 * g.y) * sqrt(force) * (jet ? 2.6 : 1.0);
		p = o + d * ((0.3 + 0.35 * force) * (jet ? 0.3 : 1.0) + vh * t) + vec3(0.0, 0.08 + vy * t - 0.5 * G * t * t, 0.0);
		vec3 vit = d * vh + vec3(0.0, vy - G * t, 0.0);
		axe = normalize(vit + vec3(0.0, 0.001, 0.0));
		float visible = smoothstep(-0.05, 0.15, p.y - o.y) * step(0.001, t) * (1.0 - smoothstep(0.35, 0.80, age));
		if (sorte > 0.5) {                      // une motte : 3 à 8 cm, étirée par sa vitesse
			float e = 0.030 + 0.050 * g.y;
			taille = vec2(e, e * (1.0 + length(vit) * 0.10));
			teinte = vec4(0.010, 0.011, 0.008, 0.9 * visible);
		} else {                                // une poignée de gouttes fines
			float e = 0.34 + 0.30 * g.y + age * 0.45;
			taille = vec2(e, e * 2.0) * clamp(distance(CAMERA_POSITION_WORLD, p) / 9.0, 0.40, 1.0);      // près de l'objectif : plus petit, pas de flocons
			teinte = vec4(mix(vec3(0.035, 0.050, 0.040), vec3(0.42, 0.50, 0.41), clair * (0.35 + 0.65 * g.y)), 0.62 * visible);
		}
	}
	teinte.a *= smoothstep(3.0, 4.5, distance(CAMERA_POSITION_WORLD, p) - (sorte > 1.5 ? 0.8 : 0.0));
	vec3 vers = normalize(CAMERA_POSITION_WORLD - p);
	vec3 cote = normalize(cross(sorte > 1.5 ? vec3(0.0, 1.0, 0.0) : axe, vers));
	vec3 haut = sorte > 1.5 ? cross(vers, cote) : axe;
	if (age > 1.25 || age < 0.0 || teinte.a < 0.005) taille = vec2(0.0);
	vec3 v = p + cote * VERTEX.x * taille.x + haut * VERTEX.y * taille.y;
	POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(v, 1.0);
}
void fragment() {
	float alpha = 0.0;
	vec2 q = UV - 0.5;
	if (sorte > 1.5) {
		float d = length(q) * 2.0;
		alpha = smoothstep(1.0, 0.0, d); alpha *= alpha;
	} else if (sorte > 0.5) {
		alpha = smoothstep(0.5, 0.30, length(q));
	} else {
		for (int i = 0; i < 13; i++) {          // treize gouttes, plus longues que larges
			float k = grain + float(i) * 7.31;
			vec2 c = vec2(h1(k), h1(k + 1.7)) * 0.84 - 0.42;
			float r = 0.030 + 0.050 * h1(k + 3.1) * h1(k + 3.1);
			alpha = max(alpha, smoothstep(1.0, 0.45, length((q - c) / vec2(r * 0.75, r * 1.7))));
		}
	}
	ALBEDO = teinte.rgb;
	ALPHA = min(teinte.a * alpha, sorte > 0.5 && sorte < 1.5 ? 0.9 : 0.55);
}
