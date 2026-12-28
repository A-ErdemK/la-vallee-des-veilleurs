// À l'instant où la fonte éblouit, elle crache le long de la rigole.
shader_type spatial;
render_mode unshaded, cull_disabled, blend_add, depth_draw_never, fog_disabled;
#include "res://shaders/fonderie_commun.gdshaderinc"
uniform vec4 coulee[8];
varying float al;
void vertex() {
	vec4 g = INSTANCE_CUSTOM;
	int i = int(g.x * 7.999);
	vec4 q = coulee[i];
	float t = temps - q.x - 1.1 - g.w * 0.18;
	float a = float(i) * 0.785398;
	vec2 d = vec2(sin(a), cos(a));
	float r = 1.8 + g.y * 19.3;
	float cote = (g.z - 0.5);
	vec3 p = vec3(d.x * r + d.y * cote * 0.4, 0.05, d.y * r - d.x * cote * 0.4);
	vec3 v0 = vec3(d.y * cote * 3.0, 2.0 + 4.5 * fract(g.w * 7.0), -d.x * cote * 3.0);
	float tc = max(t, 0.0);
	p += v0 * tc + vec3(0.0, -7.0 * tc * tc, 0.0);
	p.y = max(p.y, 0.03);
	p += origine;
	vec3 vit = v0 + vec3(0.0, -14.0 * tc, 0.0);
	vec3 axe = normalize(vit + vec3(0.001));
	vec3 vers = normalize(CAMERA_POSITION_WORLD - p);
	vec3 lat = normalize(cross(axe, vers));
	al = (q.w > 0.0 && t >= 0.0 && t < 0.75) ? (1.0 - t / 0.75) : 0.0;
	al *= smoothstep(1.8, 3.4, distance(CAMERA_POSITION_WORLD, p));
	vec3 pos = p + (lat * VERTEX.x * 0.045 + axe * VERTEX.y * (0.09 + length(vit) * 0.030)) * step(0.001, al);
	POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(pos, 1.0);
}
void fragment() {
	ALBEDO = vec3(5.0, 2.0, 0.35);
	ALPHA = al * smoothstep(0.5, 0.1, length((UV - 0.5) * vec2(1.0, 1.0)));
}
