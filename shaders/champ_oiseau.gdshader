// Les oiseaux noirs qui jaillissent du blé : montée, éventail, battements.
shader_type spatial;
render_mode unshaded, cull_disabled;
#include "res://shaders/champ_commun.gdshaderinc"
uniform float t0 = -100.0;
void vertex() {
	vec4 g = INSTANCE_CUSTOM;
	float age = temps - t0 - g.z * 0.45;
	vec3 o = MODEL_MATRIX[3].xyz;
	float a = g.x * TAU;
	vec2 dir = normalize(vec2(sin(a), cos(a)) + VENT * 0.8);
	float t = max(age, 0.0);
	vec3 p = o + vec3(dir.x, 0.0, dir.y) * (0.3 + g.y * 2.0 + t * (4.0 + 4.0 * g.w) + t * t * 0.6)
		+ vec3(0.0, 0.6 + t * (5.0 + 3.0 * g.y) - t * t * 0.45 + sin(t * 3.0 + g.x * 30.0) * 0.25, 0.0);
	float batt = sin(t * (17.0 + 6.0 * g.y) + g.x * 40.0);
	vec3 v = VERTEX;
	v.y += abs(v.x) * batt * 0.85;
	v.x *= 1.0 - 0.18 * abs(batt);
	vec3 av = vec3(dir.x, 0.0, dir.y), cote = vec3(av.z, 0.0, -av.x);
	v = (cote * v.x + vec3(0.0, v.y, 0.0) - av * v.z) * (1.25 + 0.5 * g.w);
	if (age < 0.0 || age > 6.0) v = vec3(0.0);
	POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(p + v, 1.0);
}
void fragment() { ALBEDO = vec3(0.008, 0.008, 0.010); }
