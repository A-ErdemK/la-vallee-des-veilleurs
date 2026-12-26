shader_type spatial;
render_mode cull_disabled, specular_disabled, shadows_disabled;
#include "commun.gdshaderinc"
// pied de la cascade : ronds d'écume dessinés qui s'écartent et se déchirent
void fragment() {
	vec2 p = UV * 2.0 - 1.0; float r = length(p), a = atan(p.y, p.x) * 3.0; float n = vn(p * 7.0 + vec2(TIME * 0.4, 0.0)) * 0.6 + vn(p * 17.0 - p / (r + 0.05) * TIME * 1.6) * 0.4;
	float onde = fract(r * 3.2 - TIME * 0.55 + (n - 0.5) * 0.7), e = step(onde, mix(0.62, 0.10, smoothstep(0.15, 0.95, r))) ; e = max(e, step(r + (n - 0.5) * 0.5, 0.30));
	if (e < 0.5 || r + (n - 0.5) * 0.35 > 0.92) discard;
	vec3 c = L(vec3(0.93, 0.98, 0.97)); ALBEDO = c * mix(0.78, 0.42, heure); EMISSION = c * mix(0.20, 0.08, heure); ROUGHNESS = 1.0;
}
