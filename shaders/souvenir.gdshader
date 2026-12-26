shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_back, shadows_disabled, fog_disabled;
#include "commun.gdshaderinc"
// un ancien veilleur, fait de la lumière du feu : silhouette d'or, contour vif, et de fins traits de chaleur qui montent
uniform float vie = 0.0; uniform float graine = 0.0;
varying vec3 w; varying float bas;
void vertex() { w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; bas = w.y - MODEL_MATRIX[3].y; }
void fragment() {
	float bord = 1.0 - clamp(dot(normalize(NORMAL), VIEW), 0.0, 1.0), t = smoothstep(0.38, 0.86, bord), chaleur = vn(vec2((w.x + w.z) * 44.0, w.y * 9.0 - TIME * 4.0)), grain = vn(vec2((w.x - w.z) * 30.0 + graine, w.y * 30.0 - TIME * 4.0));
	float g = grain * 0.7 + 0.15, seuil = mix(1.0, -0.2, vie), reste = smoothstep(seuil, seuil + 0.14, g), feu = smoothstep(0.12, 0.0, abs(g - seuil - 0.06)) * step(0.02, vie);
	ALBEDO = mix(mix(L(vec3(0.93, 0.36, 0.10)), L(vec3(1.0, 0.66, 0.26)), 0.42 + 0.22 * smoothstep(0.25, 0.75, chaleur)), L(vec3(1.0, 0.93, 0.70)) * 1.7, t) + L(vec3(1.0, 0.8, 0.4)) * feu * 2.0;
	ALPHA = clamp((0.50 + 0.16 * smoothstep(0.4, 0.7, chaleur) + 0.5 * t) * reste + feu, 0.0, 1.0) * smoothstep(0.0, 0.06, vie);
}
