shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, shadows_disabled, fog_disabled, depth_draw_never;
#include "commun.gdshaderinc"
uniform vec3 teinte : source_color = vec3(1.0, 0.8, 0.4); uniform float force = 1.0; uniform bool lampion = false;
varying float g; varying float al;
void vertex() {
	vec3 o = MODEL_MATRIX[3].xyz; float e = length(MODEL_MATRIX[0].xyz); g = h21(o.xz * 0.013 + INSTANCE_CUSTOM.xy); al = smoothstep(0.8, 3.5, distance(o, CAMERA_POSITION_WORLD));
	vec4 v = VIEW_MATRIX * vec4(o, 1.0); v.xy += VERTEX.xy * e; POSITION = PROJECTION_MATRIX * v;
}
void fragment() {
	vec2 u = UV * 2.0 - 1.0; float r = length(u), p = 0.75 + 0.25 * sin(TIME * (3.0 + g * 3.0) + g * 40.0);
	float c = lampion ? smoothstep(0.30, 0.22, abs(u.x) + abs(u.y) * 0.25) * smoothstep(0.42, 0.34, abs(u.y)) * (1.2 - u.y * -1.4) : smoothstep(0.16, 0.08, r) * 1.6;
	ALBEDO = (teinte * pow(max(0.0, 1.0 - r), 2.6) * 0.75 + mix(teinte, vec3(1.0), 0.55) * c) * p * force * al;
}
