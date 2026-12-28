// Grands pavés usés et luisants, la trace ronde creusée à 13 m, la lueur rouge au pied des chandelles.
shader_type spatial;
render_mode cull_back, specular_disabled, ambient_light_disabled, fog_disabled;
#include "res://shaders/ronde_commun.gdshaderinc"
uniform sampler2D pave : filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec4 foyers[8];              // x, z, force 0..2, -
uniform vec4 ondes[4];               // x, z, départ, force
uniform vec3 heros = vec3(0.0, 0.0, 999.0);
varying vec3 w;
void vertex() { w = VERTEX; }
void fragment() {
	vec2 p = w.xz;
	vec3 cam = CAMERA_POSITION_WORLD - origine;
	vec3 v = w - cam; float dist = length(v); v /= dist;
	float r = length(p);
	vec4 gros = texture(bruit, p * 0.021);
	vec4 moyen = texture(bruit, p * 0.13 + 0.3);
	vec4 t = texture(pave, p / 8.0);
	float trace = 1.0 - smoothstep(0.55, 1.05, abs(r - 13.0 + (moyen.r - 0.5) * 0.5));
	vec2 nn = (t.rg - 0.5) * 1.5 * (1.0 - trace * 0.65) + (moyen.gb - 0.5) * 0.18;
	// les bords de la trace : une cuvette
	float ecart = r - 13.0;
	nn += -(p / max(r, 0.1)) * ecart * trace * 0.55 * (1.0 - smoothstep(0.3, 1.0, abs(ecart)));
	vec3 n = normalize(vec3(nn.x, 1.0, nn.y));
	float joint = t.a;
	vec3 c = mix(vec3(0.022, 0.030, 0.050), vec3(0.080, 0.094, 0.130), t.b);
	c = mix(c, vec3(0.048, 0.050, 0.072), smoothstep(0.45, 0.70, gros.g));
	c *= 0.65 + 0.70 * moyen.a;
	c = mix(vec3(0.012, 0.016, 0.028), c, mix(joint, 1.0, trace * 0.6));
	c = mix(c, c * 0.62 + vec3(0.004, 0.006, 0.012), trace * 0.75);
	// coulures de cire ivoire vers le bord
	float cire = smoothstep(0.60, 0.70, gros.r * 0.55 + moyen.b * 0.45) * smoothstep(17.0, 27.0, r);
	c = mix(c, vec3(0.26, 0.20, 0.11) * (0.7 + 0.5 * moyen.g), cire * 0.9);
	// le héros reste lisible
	float pres = exp(-dot(p - heros.xz, p - heros.xz) * 0.040);
	c = c * (1.0 + (0.8 + 0.7 * humeur) * pres);
	float mouille = (0.35 + 0.65 * smoothstep(0.35, 0.65, gros.b)) * (1.0 - cire * 0.6);
	mouille = max(mouille, trace * 0.9);
	// la lune et le ciel dans le pavé mouillé
	vec3 ref = reflect(v, n);
	float fres = pow(1.0 - max(dot(-v, n), 0.0), 4.0);
	vec3 lum = mix(vec3(0.30, 0.46, 0.85), vec3(0.16, 0.26, 0.60), humeur);
	vec3 luit = brume_teinte(ref) * (0.03 + 0.55 * fres) * mouille * (0.4 + 0.6 * joint);
	luit += lum * pow(max(dot(ref, ASTRE), 0.0), 60.0) * mouille * 0.55 * joint;
	// les chandelles
	vec3 feu = vec3(0.0);
	for (int i = 0; i < 8; i++) {
		vec4 q = foyers[i];
		if (q.z <= 0.01) continue;
		vec2 e = p - q.xy; float d = length(e);
		float fort = max(q.z - 1.0, 0.0);
		float portee = mix(4.6, 7.0, fort);
		if (d > portee + 1.5) continue;
		float bat = 0.88 + 0.12 * sin(temps * (9.0 + float(i)) + float(i) * 2.3) * sin(temps * 5.3 + float(i));
		float nap = 1.0 - smoothstep(0.25, portee, d + (moyen.r - 0.5) * 0.7);
		float base = min(q.z, 1.0) * (0.35 + 1.4 * fort) * bat;
		feu += BRAISE * (nap * nap * 0.30 + pow(nap, 6.0)) * base * (0.02 + sobre(c, 0.3) * 13.0 + luit * 3.0);
		float cercle = exp(-pow((d - 2.7 - 0.25 * sin(temps * 8.0)) * 4.0, 2.0));      // l'anneau de l'embrasement
		feu += BRAISE * cercle * fort * 0.5 * (0.6 + 0.8 * moyen.g);
	}
	for (int k = 0; k < 4; k++) {
		vec4 o = ondes[k]; float ag = temps - o.z;
		if (o.w <= 0.0 || ag < 0.0 || ag > 1.0) continue;
		float dd = (length(p - o.xy) - ag * 10.0) / 0.6;
		c *= 1.0 + exp(-dd * dd) * (1.0 - ag) * o.w * 1.8;
	}
	if (r > 24.0) c *= mix(1.0, 0.65, smoothstep(24.0, 31.0, r));
	float f = brume(w, cam);
	c = sobre(c, 0.12) * vec3(1.05, 0.98, 0.90); luit = sobre(luit, 0.30) * mix(1.0, 0.5, humeur);
	vec3 amb = mix(vec3(0.31, 0.34, 0.41), vec3(0.09, 0.10, 0.13), humeur);
	ALBEDO = c * (1.0 - f) * mix(vec3(0.78, 0.82, 0.90), vec3(0.18, 0.20, 0.25), humeur);
	NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
	ROUGHNESS = 1.0;
	EMISSION = (c * amb + luit) * (1.0 - f) + brume_teinte(v) * f + feu * (1.0 - f * 0.5);
}
void light() { if (LIGHT_IS_DIRECTIONAL) DIFFUSE_LIGHT += clamp(dot(NORMAL, LIGHT), 0.0, 1.0) * ATTENUATION * LIGHT_COLOR / PI * 1.5; }
