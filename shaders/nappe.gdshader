shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never;
#include "commun.gdshaderinc"
// brume posée sur le lac : longues traînées peintes qui glissent, surtout quand le soir tombe
varying float al; varying flat float g;
void vertex() {
	vec3 o = MODEL_MATRIX[3].xyz; g = h21(o.xz); o.x += sin(TIME * 0.05 + g * 30.0) * 5.0; o.z += cos(TIME * 0.04 + g * 50.0) * 3.0; float d = distance(o, CAMERA_POSITION_WORLD);
	al = smoothstep(5.0, 16.0, d) * smoothstep(0.12, 0.5, heure) * (0.7 + 0.3 * sin(TIME * 0.2 + g * 40.0)); vec4 v = VIEW_MATRIX * vec4(o, 1.0); v.xy += VERTEX.xy * (0.7 + 0.6 * g); POSITION = PROJECTION_MATRIX * v;
}
void fragment() { vec2 p = UV * 2.0 - 1.0; float n = vn(vec2(p.x * 2.6 + g * 40.0 + TIME * 0.05, p.y * 3.0 + g * 9.0)) * 0.6 + vn(vec2(p.x * 7.0 - TIME * 0.06, p.y * 6.0 + g * 30.0)) * 0.4, f = 1.0 - length(p * vec2(1.0, 1.1)) - n * 0.55; ALBEDO = mix(L(vec3(1.0, 0.78, 0.68)), L(vec3(0.40, 0.50, 0.78)), smoothstep(0.35, 0.8, heure)); ALPHA = (smoothstep(0.0, 0.10, f) * 0.45 + smoothstep(0.16, 0.30, f) * 0.55) * 0.30 * al; }
