// Gerbe : bouffées de terre cuite, tessons et éclats dorés, tout calculé ici.
shader_type spatial;
render_mode unshaded, cull_disabled, blend_mix, depth_draw_never, fog_disabled;
#include "res://shaders/fosse_commun.gdshaderinc"
uniform float t0 = -100.0;
uniform float force = 1.0;
uniform vec2 sens = vec2(0.0);
varying flat float sorte; varying vec4 teinte; varying flat float grainf;
void vertex() {
	vec4 g = INSTANCE_CUSTOM;
	float age = temps - t0;
	vec3 o = MODEL_MATRIX[3].xyz;
	bool jet = dot(sens, sens) > 0.01;
	float a = jet ? atan(sens.x, sens.y) + (g.x - 0.5) * 1.7 : g.x * TAU;
	vec3 d = vec3(sin(a), 0.0, cos(a));
	sorte = g.w; grainf = g.x * 9.0 + g.y;
	float t = max(age - g.z * 0.06, 0.0);
	float frein = (1.0 - exp(-t * 2.8)) / 2.8;
	vec3 p; vec2 taille; vec3 axe;
	if (sorte > 0.5) {
		p = o + d * (0.25 + frein * (1.2 + 3.2 * g.y) * force) + vec3(0.0, 0.20 + g.z * 0.55 + t * 0.30, 0.0);
		taille = vec2(1.0, 0.70) * (0.45 + t * 0.85) * (0.55 + 0.45 * force);
		teinte = vec4(mix(vec3(0.20, 0.085, 0.032), vec3(0.42, 0.24, 0.075), g.z), 0.42 * smoothstep(0.0, 0.08, age) * (1.0 - smoothstep(0.35, 1.5, age)));
		axe = vec3(0.0, 1.0, 0.0);
	} else {
		float vh = (1.5 + 6.0 * g.y) * (jet ? 1.4 : 1.0) * sqrt(force), vy = (2.0 + 6.5 * g.z) * sqrt(force);
		p = o + d * (0.1 + vh * frein) + vec3(0.0, 0.25 + vy * frein - 2.6 * t * t, 0.0);
		p.y = max(p.y, 0.03 + origine.y);
		float r = t * (7.0 + 9.0 * g.y) + g.x * 20.0;
		axe = normalize(vec3(cos(r) * d.x, sin(r), cos(r) * d.z + 0.2));
		bool dore = g.z > 0.55;
		taille = vec2(0.018 + 0.016 * g.y, 0.028 + 0.036 * g.z) * (dore ? 0.75 : 1.0);
		teinte = vec4(dore ? vec3(1.9, 1.05, 0.25) : vec3(0.13, 0.052, 0.018), 1.0 - smoothstep(1.0, 1.6, age));
	}
	vec3 vers = normalize(CAMERA_POSITION_WORLD - p);
	vec3 cote = normalize(cross(axe, vers));
	vec3 haut = sorte > 0.5 ? cross(vers, cote) : axe;
	teinte.a *= smoothstep(1.8, 3.2, distance(CAMERA_POSITION_WORLD, p));
	teinte.rgb *= mix(vec3(1.0), vec3(0.45, 0.35, 0.40), humeur * step(0.5, sorte));
	if (age < 0.0 || age > 1.8 || teinte.a < 0.005) taille = vec2(0.0);
	vec3 v = p + cote * VERTEX.x * taille.x + haut * VERTEX.y * taille.y;
	POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(v, 1.0);
}
void fragment() {
	vec2 q = UV - 0.5;
	float al;
	if (sorte > 0.5) { float n = textureLod(bruit, UV * 0.34 + grainf + vec2(0.0, -temps * 0.05), 0.0).b, m = textureLod(bruit, UV * 0.95 - grainf + vec2(temps * 0.04, 0.0), 0.0).a; float u = n * 0.62 + m * 0.38; float r = length(q) * 2.0; al = smoothstep(0.40, 0.74, u + 0.10 - 0.22 * r) * (1.0 - r * r) * step(r, 1.0) * 0.62; }
	else al = smoothstep(0.50, 0.22, length(q));
	ALBEDO = teinte.rgb;
	ALPHA = clamp(teinte.a * al, 0.0, 1.0);
}
