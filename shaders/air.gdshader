shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never;
#include "commun.gdshaderinc"
// feuilles portées par le vent et poussière dorée : tout tourne sur la carte graphique
uniform bool poussiere = false;
varying flat float g; varying float ec; varying float al;
void vertex() {
	vec3 o = MODEL_MATRIX[3].xyz; float e = length(MODEL_MATRIX[0].xyz); g = h21(vec2(float(INSTANCE_ID), 7.7)); float d = distance(o, CAMERA_POSITION_WORLD); al = COLOR.a * smoothstep(1.0, 2.6, d) * smoothstep(26.0, 18.0, d);
	if (poussiere) { o += vec3(sin(TIME * 0.7 + g * 40.0), sin(TIME * 0.5 + g * 90.0), cos(TIME * 0.6 + g * 60.0)) * 0.5; al *= 0.35 + 0.65 * pow(0.5 + 0.5 * sin(TIME * 2.4 + g * 70.0), 3.0); vec4 v = VIEW_MATRIX * vec4(o, 1.0); v.xy += VERTEX.xy * e; POSITION = PROJECTION_MATRIX * v; ec = 1.0; }
	else {
		float a = TIME * (1.6 + 2.2 * g) + g * 60.0, b = TIME * (1.1 + 1.3 * fract(g * 9.0)) + g * 30.0; vec3 p = VERTEX * e; p.z += abs(p.x) * 0.35; p.yz = mat2(vec2(cos(a), sin(a)), vec2(-sin(a), cos(a))) * p.yz; p.xz = mat2(vec2(cos(b), sin(b)), vec2(-sin(b), cos(b))) * p.xz;
		o += vec3(sin(a * 0.45), sin(b * 0.6) * 0.5, cos(a * 0.4)) * 0.55; ec = 0.72 + 0.42 * abs(cos(a)); POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(o + p, 1.0);
	}
}
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	if (poussiere) { ALBEDO = L(vec3(1.0, 0.84, 0.52)) * 1.5; ALPHA = smoothstep(1.0, 0.1, length(p)) * al * smoothstep(0.62, 0.40, heure) * 0.7; }
	else {
		float l = 0.62 * sqrt(max(0.0, 1.0 - p.y * p.y)) * (1.0 - 0.35 * p.y); if (abs(p.x) > l || al < 0.05) discard;
		vec3 c = mix(L(vec3(0.86, 0.27, 0.12)), L(vec3(0.95, 0.62, 0.20)), step(0.45, g)); c = mix(c, L(vec3(0.62, 0.66, 0.26)), step(0.86, g)); c *= abs(p.x) < 0.06 ? 0.72 : 1.0;
		ALBEDO = c * ec * mix(vec3(1.0), vec3(0.26, 0.32, 0.62), smoothstep(0.45, 0.85, heure)); ALPHA = smoothstep(0.0, 0.3, al);
	}
}
