shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, shadows_disabled, depth_draw_never;
#include "commun.gdshaderinc"
// goutte d'eau ou brin soulevé : une touche de pinceau étirée dans le sens de sa course
uniform vec3 teinte : source_color = vec3(1.0); uniform vec3 nuit : source_color = vec3(0.6, 0.7, 1.0); uniform float allonge = 1.0;
varying float g; varying float al;
void vertex() {
	vec3 o = MODEL_MATRIX[3].xyz; float e = length(MODEL_MATRIX[0].xyz); g = h21(vec2(float(INSTANCE_ID), 3.1)); vec4 w = VIEW_MATRIX * vec4(o, 1.0); vec2 d = (VIEW_MATRIX * vec4(normalize(MODEL_MATRIX[1].xyz), 0.0)).xy; d = length(d) > 0.05 ? normalize(d) : vec2(0.0, 1.0);
	w.xy += (d * VERTEX.y * allonge + vec2(d.y, -d.x) * VERTEX.x) * e; al = COLOR.a * smoothstep(0.6, 2.2, -w.z); POSITION = PROJECTION_MATRIX * w;
}
void fragment() { vec2 p = UV * 2.0 - 1.0; float r = length(p * vec2(1.0 + 0.5 * p.y, 1.0)) + (vn(UV * 14.0 + g * 60.0) - 0.5) * 0.5; ALBEDO = mix(teinte, nuit, smoothstep(0.4, 0.85, heure)) * (0.82 + 0.36 * g); ALPHA = smoothstep(0.78, 0.62, r) * al; }
