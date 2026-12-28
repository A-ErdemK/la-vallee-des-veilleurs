// Terre cuite craquelée, gravée par le gabarit du fondeur ; les cercles s'allument au passage des ondes.
shader_type spatial;
render_mode cull_back, specular_disabled, ambient_light_disabled, fog_disabled;
#include "res://shaders/fosse_commun.gdshaderinc"
uniform sampler2D terre : filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec4 anneaux[6];            // centre x, centre z, rayon, force
uniform vec4 ondes[4];              // x, z, départ, force
varying vec3 w;
void vertex() { w = VERTEX; }
void fragment() {
	vec2 p = w.xz;
	vec3 cam = CAMERA_POSITION_WORLD - origine;
	vec3 v = w - cam; float dist = length(v); v /= dist;
	vec4 gros = texture(bruit, p * 0.021);
	vec2 uv = p / 7.3 + (gros.rg - 0.5) * 0.22;
	vec4 t = texture(terre, uv);
	vec4 t2 = texture(terre, vec2(p.x * 0.80 + p.y * 0.60, p.y * 0.80 - p.x * 0.60) / 11.0 + 0.37);
	float fente = max(t.r * smoothstep(0.25, 0.55, gros.b + 0.1), t2.r * 0.55);
	vec3 c = mix(vec3(0.020, 0.0090, 0.0050), vec3(0.062, 0.028, 0.0140), t.g);
	c *= 0.55 + 0.90 * t.a * (0.6 + 0.8 * gros.a);
	c *= 0.75 + 0.55 * t.b;
	c *= 0.70 + 0.60 * texture(bruit, p * 0.83).a;
	c = mix(c, vec3(0.105, 0.064, 0.030) * (0.6 + 0.8 * t.b), smoothstep(0.55, 0.75, gros.g) * 0.75);   // poussière d'or
	c = mix(c, vec3(0.012, 0.007, 0.004), smoothstep(0.60, 0.74, gros.r) * 0.7);                        // coulées brûlées
	c = mix(c, vec3(0.004, 0.0018, 0.001), fente);
	// le gabarit : des cercles gravés, inégaux, usés par endroits
	float r = length(p) + (gros.b - 0.5) * 0.07;
	float k = r / 1.75;
	float ecart = (fract(k + 0.5) - 0.5) * 1.75;
	float large = 0.030 + 0.022 * step(2.0, mod(floor(k + 0.5), 3.0));
	float aa = fwidth(r) * 0.9;
	float use = smoothstep(0.14, 0.28, gros.a + (t.g - 0.5) * 0.3) * (1.0 - step(21.0, r));
	use *= 1.0 - smoothstep(0.05, 0.16, aa) * 0.75;                      // au loin les traits se fondent au lieu de pointiller
	float sillon = (1.0 - smoothstep(large - aa, large + aa, abs(ecart))) * use;
	float levre = (smoothstep(large, large + 0.02, ecart) - smoothstep(large + 0.05, large + 0.08 + aa, ecart)) * use * (1.0 - smoothstep(0.02, 0.09, aa));
	float second = (1.0 - smoothstep(0.012, 0.012 + aa, abs(ecart - 0.26))) * use * step(mod(floor(k + 0.5), 2.0), 0.5);
	c = mix(c, vec3(0.006, 0.0025, 0.0012), max(sillon, second * 0.8));
	c += vec3(0.135, 0.070, 0.026) * levre;
	// les ondes qui passent
	float feu = 0.0, fil = 0.0;
	for (int i = 0; i < 6; i++) {
		vec4 q = anneaux[i];
		if (q.w <= 0.0) continue;
		float d = length(p - q.xy) - q.z;
		float tete = exp(-d * d * 9.0);
		float traine = step(d, 0.0) * smoothstep(-1.4, 0.0, d);
		feu += (tete + traine * traine * 0.35) * q.w;
		fil += (1.0 - smoothstep(0.04, 0.09 + aa, abs(d - 0.20))) * q.w;
	}
	for (int i = 0; i < 4; i++) {
		vec4 q = ondes[i]; float age = temps - q.z;
		if (q.w <= 0.0 || age < 0.0 || age > 1.2) continue;
		float d = (length(p - q.xy) - age * 9.0) / 0.8;
		feu += exp(-d * d) * (1.0 - age / 1.2) * q.w * 0.8;
	}
	vec3 lueur = vec3(2.4, 1.25, 0.30) * feu * (max(sillon, second) + fente * 0.20 + levre * 0.35)
			+ vec3(1.5, 0.85, 0.22) * fil;
	// la nuit : des braises de fonte dans les fentes
	if (humeur > 0.01) {
		float poche = smoothstep(0.55, 0.72, texture(bruit, p * 0.047 + temps * 0.004).g);
		float bat = 0.65 + 0.35 * sin(temps * 2.3 + gros.r * 40.0);
		lueur += vec3(0.95, 0.16, 0.010) * humeur * poche * bat * smoothstep(0.35, 0.95, fente) * (0.3 + 1.1 * texture(bruit, p * 0.31).b);
	}
	if (length(p) > 25.0) c = mix(c, vec3(0.060, 0.028, 0.012) * (0.4 + 1.3 * texture(bruit, p * 0.006).r), smoothstep(25.0, 45.0, length(p)));
	float f = brume(w, cam);
	vec3 lum = mix(vec3(0.85, 0.82, 0.80), vec3(0.34, 0.36, 0.60), humeur);
	ALBEDO = c * (1.0 - f) * mix(vec3(1.0), vec3(0.45, 0.45, 0.75), humeur);
	ROUGHNESS = 1.0;
	EMISSION = c * lum * (1.0 - f) + brume_teinte(v) * f + lueur * (1.0 - f * 0.6);
}
void light() { vec3 l = ATTENUATION * LIGHT_COLOR / PI * 1.3; if (!LIGHT_IS_DIRECTIONAL) l /= 1.0 + 2.4 * max(l.r, max(l.g, l.b)); DIFFUSE_LIGHT += l; }
