// Les éclats qui sautent le long d'une onde : tessons de terre et paillettes d'or ; à la brisure ils jaillissent.
shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;
#include "res://shaders/fosse_commun.gdshaderinc"
uniform vec3 centre = vec3(0.0);
uniform float rayon = 1.0;
uniform float force = 1.0;
uniform float casse_a = 0.0;
uniform float casse_t = -1.0;
varying vec3 teinte;
void vertex() {
	vec4 g = INSTANCE_CUSTOM;
	float a = g.x * TAU;
	vec3 dir = vec3(cos(a), 0.0, sin(a));
	float bat = abs(sin(temps * (4.0 + 4.0 * g.y) + g.z * 20.0));
	vec3 p = centre + dir * max(rayon - g.y * g.y * 1.3 + 0.15, 0.1) + vec3(0.0, 0.04 + bat * (0.06 + 0.42 * g.w * g.w * g.w) * min(force, 1.0), 0.0);
	float e = (0.010 + 0.016 * g.z * g.z) * smoothstep(0.2, 1.5, rayon) * clamp(force * 1.5, 0.0, 1.0);
	bool dore = g.w > 0.45;
	if (casse_t >= 0.0) {
		float t = casse_t - abs(atan(sin(a - casse_a), cos(a - casse_a))) / 9.0;
		if (t > 0.0) {
			p += dir * t * (1.0 + 5.0 * g.y) + vec3(-dir.z, 0.0, dir.x) * t * (g.z - 0.5) * 6.0 + vec3(0.0, (2.5 + 5.0 * g.w) * t - 6.5 * t * t, 0.0);
			p.y = max(p.y, 0.03);
			e *= 1.7 * (1.0 - smoothstep(0.6, 1.1, t));
			dore = g.y > 0.25;
		}
	}
	float c1 = cos(temps * 9.0 * g.y + g.x * 30.0), s1 = sin(temps * 9.0 * g.y + g.x * 30.0);
	e *= smoothstep(2.0, 5.0, distance(CAMERA_POSITION_WORLD, p + origine));       // jamais un gros éclat devant l'objectif
	vec3 v = VERTEX * e;
	v = vec3(v.x * c1 - v.y * s1, v.x * s1 + v.y * c1, v.z);
	teinte = dore ? vec3(2.6, 1.6, 0.45) * (0.35 + abs(c1)) : vec3(0.11, 0.045, 0.015) * (0.6 + g.z);
	POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(p + v + origine, 1.0);
}
void fragment() { ALBEDO = teinte; }
