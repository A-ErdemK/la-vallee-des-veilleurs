// Le sol : terre paillée sous le blé, chaume clair et andains une fois fauché, fossé, puis les collines de blé au loin.
shader_type spatial;
render_mode cull_back, specular_disabled, ambient_light_disabled;
#include "res://shaders/champ_commun.gdshaderinc"
uniform sampler2D coupe : filter_linear, repeat_disable;
uniform sampler2D coupe_net : filter_nearest, repeat_disable;
uniform float carte = 46.0;
varying vec3 w;
void vertex() { w = VERTEX; }
void fragment() {
	vec2 p = w.xz;
	vec3 cam = CAMERA_POSITION_WORLD - origine;
	float dist = distance(cam, w), bord = COLOR.r, fosse = COLOR.g;       // calculés à la construction
	vec4 gros = texture(bruit, p * 0.013), fin = texture(bruit, p * 0.19);
	vec3 c;
	if (bord < 0.5) {
		vec2 cu = (p + (fin.rg - 0.5) * 0.55) / carte + 0.5;
		float debout = smoothstep(0.35, 0.65, texture(coupe, cu).r);
		// sous le blé debout : presque noir, pour la profondeur ; quelques pailles mortes
		float mort = smoothstep(0.60, 0.80, texture(bruit, vec2(p.x * 0.90 + p.y * 0.25, p.y * 0.17)).a);
		c = vec3(0.012, 0.008, 0.004) * (0.6 + 0.8 * fin.b) + vec3(0.050, 0.032, 0.012) * mort;
		if (debout < 0.999) {
			// le chaume : clair et chaud, les andains en tas irréguliers
			float brin = smoothstep(0.52, 0.74, texture(bruit, p * 0.55).a);
			float tas = smoothstep(0.42, 0.66, textureLod(bruit, p * 0.043 + 0.6, 0.0).g);
			float paille = texture(bruit, vec2(dot(p, VENT) * 0.11, dot(p, vec2(-VENT.y, VENT.x)) * 0.62)).a;
			vec3 chaume = mix(vec3(0.085, 0.060, 0.032), vec3(0.40, 0.325, 0.200), brin) * (0.65 + 0.65 * gros.b);
			chaume *= 0.70 + 0.55 * smoothstep(0.30, 0.70, texture(bruit, vec2(p.x * 0.16 + p.y * 0.05, p.y * 0.045)).g);
			chaume = mix(chaume, vec3(0.52, 0.43, 0.27) * (0.30 + 1.3 * paille), tas * smoothstep(0.30, 0.70, paille + 0.3 * fin.r) * 0.9);
			c = mix(chaume, c, debout);
		}
	} else {
		// au loin : la surface du blé, avec ses vagues et ses parcelles
		float raf = rafale(p);
		float loin = smoothstep(35.0, 100.0, dist);
		// des parcelles, des rangs qui suivent les pentes, les vagues du vent par-dessus
		vec4 parc = textureLod(bruit, p * 0.0031, 0.0);
		vec3 haut = mix(vec3(0.055, 0.037, 0.018), vec3(0.235, 0.172, 0.086), smoothstep(0.32, 0.68, gros.r));
		haut *= mix(1.20, 0.55, smoothstep(0.52, 0.55, parc.g));
		float rang = sin(dot(p, parc.b > 0.5 ? vec2(1.25, 0.42) : vec2(-0.35, 1.30)) + w.y * 2.2 + gros.g * 9.0);
		haut *= 1.0 + 0.34 * rang * (1.0 - smoothstep(110.0, 420.0, dist));
		haut *= 0.74 + 0.62 * raf + (fin.b - 0.5) * 0.7 * (1.0 - loin) + (texture(bruit, p * 0.047).a - 0.5) * 0.5;
		c = mix(vec3(0.050, 0.036, 0.021) * (0.6 + 0.8 * fin.a), haut, smoothstep(34.0, 70.0, dist));
		// les haies noires qui découpent les collines
		float haie = 1.0 - smoothstep(0.004, 0.011, abs(textureLod(bruit, p * 0.0036 + 0.13, 0.0).g - 0.5));
		c = mix(c, vec3(0.006, 0.007, 0.006), haie * smoothstep(70.0, 110.0, dist) * step(0.42, parc.r));
		c = mix(c, mix(vec3(0.060, 0.044, 0.027), vec3(0.19, 0.150, 0.092), smoothstep(0.50, 0.74, texture(bruit, p * 0.55).a)) * (0.55 + 0.7 * gros.b), fosse);                     // le fossé et le talus : terre nue
	}
	ALBEDO = c * lumiere(p);
	ROUGHNESS = 1.0;
	EMISSION = ALBEDO * 0.55;
}
void light() { vec3 l = ATTENUATION * LIGHT_COLOR / PI * 0.45; if (!LIGHT_IS_DIRECTIONAL) l /= 1.0 + 4.0 * max(l.r, max(l.g, l.b)); DIFFUSE_LIGHT += l; }
