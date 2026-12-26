shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, shadows_disabled, depth_draw_never, fog_disabled;
#include "commun.gdshaderinc"
// rayon de soleil entre les arbres : une bande qui suit la direction du soleil et tourne face à la caméra
uniform vec3 soleil = vec3(0.0, 1.0, 0.0); uniform vec3 teinte : source_color = vec3(1.0, 0.8, 0.5);
varying float al; varying flat float g;
void vertex() {
	vec3 o = MODEL_MATRIX[3].xyz; g = h21(o.xz); vec3 s = normalize(soleil + vec3(0.0, 0.42, 0.0)), v = CAMERA_POSITION_WORLD - o, t = normalize(cross(s, v)); float d = length(v), la = 0.35 + 0.95 * g * g;
	al = smoothstep(9.0, 20.0, d) * smoothstep(85.0, 50.0, d) * smoothstep(0.55, 0.35, heure) * (0.65 + 0.35 * sin(TIME * 0.35 + g * 50.0)) * (0.45 + 0.55 * smoothstep(-0.3, 0.9, dot(-normalize(v), normalize(soleil))));
	vec3 p = o + s * (UV.y * 15.0 - 1.0) + t * VERTEX.x * la * (1.0 + 0.25 * UV.y); POSITION = al < 0.01 ? vec4(0.0, 0.0, -2.0, 1.0) : PROJECTION_MATRIX * VIEW_MATRIX * vec4(p, 1.0);
}
void fragment() { float x = UV.x * 2.0 - 1.0, b = smoothstep(1.0, 0.72, abs(x)) * smoothstep(0.25, 0.62, vn(vec2(x * 2.6 + g * 20.0, TIME * 0.10)) + 0.15); ALBEDO = mix(teinte, L(vec3(1.0, 0.70, 0.34)), 0.55) * b * smoothstep(0.0, 0.16, UV.y) * smoothstep(1.0, 0.35, UV.y) * al * 0.34; }
