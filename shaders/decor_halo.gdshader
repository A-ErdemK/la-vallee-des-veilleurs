shader_type spatial;
render_mode unshaded, fog_disabled, shadows_disabled, cull_disabled, depth_draw_never;
#include "commun.gdshaderinc"
// la clairière de brume derrière la grande tour : un banc d'air doré qui avale les nuages juste derrière elle, pour que sa silhouette soit la seule chose nette du ciel. Toujours tournée vers l'œil, posée derrière la tour
uniform vec3 halo : source_color = vec3(1.0, 0.86, 0.66); uniform float force = 0.8;
varying float al; varying vec2 p;
void vertex() {
	vec3 o = MODEL_MATRIX[3].xyz, v = o - CAMERA_POSITION_WORLD; float d = length(v.xz); vec2 a = v.xz / max(d, 0.1); al = force * smoothstep(80.0, 240.0, d); p = UV * 2.0 - 1.0; p.y = -p.y;
	float e = 1.0 + 70.0 / max(d, 60.0); vec3 w = o + vec3(a.x, 0.0, a.y) * 70.0 + (vec3(-a.y, 0.0, a.x) * VERTEX.x + vec3(0.0, VERTEX.y, 0.0)) * e; w.y += v.y / max(d, 60.0) * 70.0;      // plus loin derrière, donc plus grande d'autant
	POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(w, 1.0);
}
void fragment() {
	float n = vn(p * vec2(3.0, 9.0) + vec2(TIME * 0.02, 0.0)) * 0.65 + vn(p * vec2(11.0, 30.0) - vec2(TIME * 0.04, 0.0)) * 0.35, g = exp(-(p.x * p.x * 4.2 + p.y * p.y * 4.0)), r = g + (n - 0.5) * 0.42 * (1.0 - g);
	vec2 b = smoothstep(vec2(1.0), vec2(0.55), abs(p)); ALBEDO = halo; ALPHA = al * b.x * b.y * (0.74 * smoothstep(0.02, 0.95, r) + 0.26 * smoothstep(0.24, 0.70, r));      // un lavis très fondu, et un second dont on devine le bord
}
