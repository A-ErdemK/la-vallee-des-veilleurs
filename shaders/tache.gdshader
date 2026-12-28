shader_type spatial;
render_mode cull_disabled, shadows_disabled, depth_draw_never;
#include "commun.gdshaderinc"
// la tache au sol : sombre et mouillée, bord encore rouge, puis la terre la boit
uniform float age = 9.0; uniform float graine = 0.0;
void fragment() {
	vec2 p = UV * 2.0 - 1.0; p.y = (p.y + 0.15) * 0.8; float r = length(p), n = fbm(p * 5.0 + graine), f = vn(vec2(atan(p.x, p.y) * 5.0 + graine, graine)), g = vn(p * 15.0 + graine * 3.0);
	float d = 0.46 + 0.34 * (f - 0.5) + 0.40 * (n - 0.5) - r; float gouttes = smoothstep(0.80, 0.86, g) * smoothstep(1.0, 0.5, r) * step(d, 0.0);
	float k = max(smoothstep(0.0, 0.05, d), gouttes) * smoothstep(0.0, 0.06, age) * smoothstep(7.0, 4.0, age); if (k < 0.01) discard;
	float braise = smoothstep(0.16, 0.0, d) * exp(-age * 1.6) * step(0.0, d); ALBEDO = L(vec3(0.135, 0.028, 0.030)); ROUGHNESS = 0.78; SPECULAR = 0.12; EMISSION = L(vec3(0.95, 0.36, 0.12)) * braise * 0.25; ALPHA = k * 0.62;
}
