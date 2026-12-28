// Gerbe : bouffées de cendre, grains de scorie et, la nuit, quelques braises ; « disque » : une nappe soulevée de rayon donné.
shader_type spatial;
render_mode unshaded, cull_disabled, blend_mix, depth_draw_never, fog_disabled;
#include "res://shaders/fonderie_commun.gdshaderinc"
uniform float t0 = -100.0;
uniform float force = 1.0;
uniform float disque = 0.0;
uniform vec2 sens = vec2(0.0);
varying flat float sorte; varying vec4 teinte; varying flat float grainf;
void vertex() {
	vec4 g = INSTANCE_CUSTOM;
	float age = temps - t0;
	vec3 o = MODEL_MATRIX[3].xyz;
	bool jet = dot(sens, sens) > 0.01;
	float a = jet ? atan(sens.x, sens.y) + (g.x - 0.5) * 1.7 : g.x * 6.2832;
	vec3 d = vec3(sin(a), 0.0, cos(a));
	sorte = g.w; grainf = g.x * 9.0 + g.y;
	float t = max(age - g.z * 0.08, 0.0);
	float frein = (1.0 - exp(-t * 2.8)) / 2.8;
	vec3 p; vec2 taille; vec3 axe;
	if (sorte > 0.5) {
		float depart = disque > 0.0 ? disque * sqrt(g.y) : 0.25;
		p = o + d * (depart + frein * (0.7 + 2.0 * g.y) * force) + vec3(0.0, 0.15 + g.z * (disque > 0.0 ? 0.85 : 0.35) + t * (disque > 0.0 ? 0.7 : 0.35), 0.0);
		taille = vec2(1.0, 0.65) * (0.60 + t * 1.15) * (0.6 + 0.4 * force) * (disque > 0.0 ? 1.9 : 1.0);
		teinte = vec4(vec3(0.085, 0.080, 0.080) * (0.6 + 0.8 * g.z), (disque > 0.0 ? 0.70 : 0.40) * smoothstep(0.0, 0.08, age) * (1.0 - smoothstep(0.4, 1.6, age)));
		axe = vec3(0.0, 1.0, 0.0);
	} else {
		float depart = disque > 0.0 ? disque * sqrt(g.x * 0.31 + g.y * 0.69) : 0.1;
		float vh = (1.0 + 5.0 * g.y) * (jet ? 1.4 : 1.0) * sqrt(force), vy = (1.6 + 4.5 * g.z) * sqrt(force);
		p = o + d * (depart + vh * frein) + vec3(0.0, 0.2 + vy * frein - 2.6 * t * t, 0.0);
		p.y = max(p.y, 0.03 + origine.y);
		float r = t * (7.0 + 9.0 * g.y) + g.x * 20.0;
		axe = normalize(vec3(cos(r) * d.x, sin(r), cos(r) * d.z + 0.2));
		bool chaud = g.z > mix(0.93, 0.6, humeur);
		taille = vec2(0.020 + 0.018 * g.y, 0.030 + 0.035 * g.z);
		teinte = vec4(chaud ? vec3(2.4, 0.7, 0.07) : vec3(0.030, 0.028, 0.028), 1.0 - smoothstep(0.9, 1.5, age));
	}
	vec3 vers = normalize(CAMERA_POSITION_WORLD - p);
	vec3 cote = normalize(cross(axe, vers));
	vec3 haut = sorte > 0.5 ? cross(vers, cote) : axe;
	teinte.a *= smoothstep(1.8, 3.4, distance(CAMERA_POSITION_WORLD, p));
	teinte.rgb *= mix(vec3(1.0), vec3(0.42, 0.28, 0.27), humeur * step(0.5, sorte));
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
