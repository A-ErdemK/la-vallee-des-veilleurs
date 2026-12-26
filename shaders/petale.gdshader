shader_type spatial;
render_mode cull_disabled, specular_disabled, vertex_lighting;
#include "commun.gdshaderinc"
// un pétale qui culbute dans le vent (scripts/petales.gd)
uniform vec4 teinte : source_color = vec4(0.62, 0.42, 0.95, 1.0); varying float cl;
void vertex() {
	float id = float(INSTANCE_ID) * 1.618, a = TIME * (2.2 + 2.5 * fract(id)) + id * 6.28, b = TIME * (1.4 + 1.9 * fract(id * 3.7)) + id * 4.0; vec3 v = VERTEX;
	v.yz = mat2(vec2(cos(a), sin(a)), vec2(-sin(a), cos(a))) * v.yz; v.xz = mat2(vec2(cos(b), sin(b)), vec2(-sin(b), cos(b))) * v.xz; cl = 0.72 + 0.55 * smoothstep(-0.05, 0.07, VERTEX.y) * (0.6 + 0.4 * abs(sin(a))); v *= smoothstep(0.9, 2.4, distance((MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz, CAMERA_POSITION_WORLD)); VERTEX = v; NORMAL = vec3(0.0, 1.0, 0.0);
}
void fragment() { ALBEDO = teinte.rgb * cl; ROUGHNESS = 1.0; BACKLIGHT = teinte.rgb * 0.8; EMISSION = teinte.rgb * cl * (0.06 + 0.75 * heure); }
