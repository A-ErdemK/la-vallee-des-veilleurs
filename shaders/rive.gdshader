shader_type spatial;
render_mode cull_disabled, specular_disabled, world_vertex_coords, vertex_lighting;
#include "commun.gdshaderinc"
// roseaux et nénuphars : la couleur vient des sommets, le vent plie les hauts, l'eau berce les feuilles rondes, le veilleur écarte tout sur son passage
uniform bool flotte = false; uniform float portee = 60.0;
varying vec3 c; varying vec3 mw;
void vertex() {
	vec3 o = MODEL_MATRIX[3].xyz; float d = distance(o.xz, CAMERA_POSITION_WORLD.xz), r = h21(o.xz * 0.71), s = smoothstep(portee, portee * 0.8, d + r * 6.0) * (flotte ? 1.0 : smoothstep(0.9, 2.2, distance(o + vec3(0.0, 1.0, 0.0), CAMERA_POSITION_WORLD))), t = UV.y; vec3 v = (VERTEX - o) * s; vec2 q = o.xz - joueur.xz; float lq = length(q) + 0.01, pres = smoothstep(2.6, 0.0, abs(joueur.y - o.y));
	if (flotte) { v.y += sin(TIME * 1.1 + o.x * 0.7 + r * 6.0 + v.x * 2.0) * 0.018 + t * 0.0; v.xz += q / lq * smoothstep(1.7, 0.2, lq) * pres * 0.75; }
	else { float f = vnv(o.xz * 0.055 - vec2(TIME * 0.9, TIME * 0.35)); v.xz += vec2(0.62, 0.25) * (f * 1.2 - 0.3 + 0.10 * sin(TIME * 2.3 + r * 20.0)) * t * t; v.xz += q / lq * smoothstep(1.1, 0.1, lq) * pres * t * 0.8; v.y -= smoothstep(0.9, 0.1, lq) * pres * t * 0.35; }
	VERTEX = o + v; c = COLOR.rgb * COLOR.rgb * (0.82 + 0.36 * r); vec2 f2 = feux(o); mw = L(vec3(1.0, 0.52, 0.18)) * (f2.x * 0.7 + f2.y * 0.14) * (0.3 + 0.7 * t); NORMAL = normalize(vec3(0.0, 1.0, 0.0) + NORMAL * 0.25);
}
void fragment() { ALBEDO = c; ROUGHNESS = 1.0; BACKLIGHT = c * 0.6; EMISSION = mw; }
