shader_type spatial;
render_mode unshaded, shadows_disabled, depth_draw_never, cull_disabled;
#include "commun.gdshaderinc"
// ronds dans l'eau : deux anneaux qui s'ouvrent et s'effacent, tracés à la plume
uniform float age = 1.0;
void fragment() {
	vec2 q = UV * 2.0 - 1.0; float r = length(q) * (1.0 + 0.012 * sin(atan(q.y, q.x) * 3.0 + 1.0)), a = 0.0;
	for (int k = 0; k < 2; k++) { float u = clamp(age * 1.25 - float(k) * 0.22, 0.0, 1.0), R = 0.92 * (1.0 - (1.0 - u) * (1.0 - u)), w = mix(0.05, 0.012, u); a = max(a, smoothstep(w, w * 0.5, abs(r - R)) * step(0.001, u) * (1.0 - u)); }
	ALBEDO = L(vec3(1.0, 0.93, 0.82)); ALPHA = a * 0.8;
}
