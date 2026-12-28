// L'onde sonore : une crête fine et lumineuse (0,5 m au plus, 0,35 m d'épaisseur) et, derrière, un voile de poussière très léger.
// VERTEX.x : écart au rayon ; VERTEX.y : hauteur ; UV.x : tour (0..1) ; UV.y : 0..1 en travers de la crête, 2..3 dans le voile.
shader_type spatial;
render_mode unshaded, cull_front, blend_mix, depth_draw_never, fog_disabled;
#include "res://shaders/fosse_commun.gdshaderinc"
uniform vec3 centre = vec3(0.0);
uniform float rayon = 1.0;
uniform float force = 1.0;
uniform float casse_a = 0.0;
uniform float casse_t = -1.0;
varying vec3 w; varying float ecart; varying vec2 grain;
void vertex() {
	float a = UV.x * TAU;
	float n1 = textureLod(bruit, vec2(UV.x * 5.0, temps * 0.45), 0.0).r;
	float h = VERTEX.y * clamp(1.0 + 0.9 * (n1 - 0.5), 0.75, 1.22) * smoothstep(0.3, 1.8, rayon) * min(force, 1.0);
	float r = max(rayon + VERTEX.x, 0.05);
	float dif = abs(atan(sin(a - casse_a), cos(a - casse_a)));
	ecart = casse_t < 0.0 ? 1.0 : clamp((dif - casse_t * 9.0) * 1.5, 0.0, 1.0);
	w = centre + vec3(cos(a) * r, h + 0.02, sin(a) * r);
	grain = vec2(UV.x * TAU * floor(max(rayon, 2.0) + 0.5), VERTEX.y * 2.0 - temps * 0.9 + VERTEX.x);
	POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(w + origine, 1.0);
}
void fragment() {
	float n = texture(bruit, grain * vec2(0.11, 0.35)).b;
	float m = texture(bruit, grain * vec2(0.43, 0.90) + 0.4).a;
	float bruite = n * 0.65 + m * 0.35;
	float d = distance(CAMERA_POSITION_WORLD - origine, w);
	vec3 c; float al;
	if (UV.y < 1.5) {                                             // la crête
		float monte = 1.0 - abs(UV.y * 2.0 - 1.0);                  // 0 au pied, 1 au sommet
		float pied = 1.0 - smoothstep(0.06, 0.24, monte);
		al = 0.68 * (1.0 - smoothstep(0.45, 1.0, monte + (bruite - 0.5) * 1.5));
		al = max(al, pied * 0.95);
		c = mix(vec3(1.30, 0.66, 0.10), vec3(0.72, 0.33, 0.045), smoothstep(0.15, 0.75, monte));
		c = mix(c, vec3(2.2, 1.30, 0.32), pied);
		al *= smoothstep(1.0, 2.4, d) * mix(0.75, 1.0, max(pied, smoothstep(3.0, 9.0, d)));
	} else {                                                      // le voile : 1,2 m, jamais plus d'un quart d'opacité
		float u = UV.y - 2.0;
		al = 0.25 * smoothstep(0.30, 0.68, bruite) * smoothstep(0.0, 0.12, u) * (1.0 - smoothstep(0.25, 1.0, u + (m - 0.5) * 0.5)) * (1.0 - smoothstep(0.85, 1.0, u));
		c = vec3(0.62, 0.34, 0.10);
		al *= smoothstep(2.5, 5.0, d);
	}
	c *= mix(1.0, 0.85, humeur);
	ALBEDO = c;
	ALPHA = clamp(al * ecart * clamp(force * 1.6, 0.0, 1.0), 0.0, 0.96);
}
