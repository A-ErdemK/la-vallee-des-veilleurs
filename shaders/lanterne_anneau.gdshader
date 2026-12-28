// L'anneau d'ombre : une lame bleu nuit, bordée d'or au pied et à la crête, qu'on saute.
// VERTEX.x : écart au rayon ; VERTEX.y : hauteur ; UV.x : tour ; UV.y : 0..1 en travers de la crête, 2..3 dans le voile.
shader_type spatial;
render_mode unshaded, cull_front, blend_mix, depth_draw_never, fog_disabled;
#include "res://shaders/lanterne_commun.gdshaderinc"
uniform vec3 centre = vec3(0.0);
uniform float rayon = 1.0;
uniform float force = 1.0;
uniform float casse_a = 0.0;
uniform float casse_t = -1.0;
varying vec3 w; varying float ecart; varying vec2 grain;
void vertex() {
	float a = UV.x * TAU;
	float n1 = textureLod(bruit, vec2(UV.x * 7.0, temps * 0.5), 0.0).r;
	float h = VERTEX.y * clamp(1.0 + 0.9 * (n1 - 0.5), 0.75, 1.25) * smoothstep(0.3, 1.8, rayon) * min(force, 1.0);
	float r = max(rayon + VERTEX.x, 0.05);
	float dif = abs(atan(sin(a - casse_a), cos(a - casse_a)));
	ecart = casse_t < 0.0 ? 1.0 : clamp((dif - casse_t * 9.0) * 1.5, 0.0, 1.0);
	w = centre + vec3(cos(a) * r, h + 0.02, sin(a) * r);
	grain = vec2(UV.x * TAU * floor(max(rayon, 2.0) + 0.5), VERTEX.y * 2.0 - temps * 1.1 + VERTEX.x);
	POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(w + origine, 1.0);
}
void fragment() {
	float n = texture(bruit, grain * vec2(0.11, 0.35)).b * 0.65 + texture(bruit, grain * vec2(0.43, 0.9) + 0.4).a * 0.35;
	float d = distance(CAMERA_POSITION_WORLD - origine, w);
	vec3 c; float al;
	if (UV.y < 1.5) {
		float monte = 1.0 - abs(UV.y * 2.0 - 1.0);
		float pied = (1.0 - smoothstep(0.03, 0.10, monte + (n - 0.5) * 0.10)) * smoothstep(0.30, 0.62, n);
		float cime = smoothstep(0.74, 0.86, monte + (n - 0.5) * 1.1) * (1.0 - smoothstep(0.88, 1.02, monte + (n - 0.5) * 1.1));
		al = 0.90 * (1.0 - smoothstep(0.80, 1.05, monte + (n - 0.5) * 0.7));
		c = mix(vec3(0.002, 0.003, 0.007), vec3(0.012, 0.020, 0.046), n * monte);
		c = mix(c, mix(vec3(0.60, 0.13, 0.015), vec3(1.15, 0.46, 0.09), smoothstep(0.45, 0.70, n)), max(pied * 0.75, cime));
		al = max(al, max(pied * 0.7, cime) * 0.9);
		al *= smoothstep(0.9, 2.2, d);
	} else {
		float u = UV.y - 2.0;
		al = 0.45 * smoothstep(0.30, 0.70, n) * smoothstep(0.0, 0.12, u) * (1.0 - smoothstep(0.2, 1.0, u));
		c = vec3(0.004, 0.006, 0.014);
		al *= smoothstep(2.5, 5.0, d);
	}
	ALBEDO = c;
	ALPHA = clamp(al * ecart * clamp(force * 1.6, 0.0, 1.0), 0.0, 0.97);
}
