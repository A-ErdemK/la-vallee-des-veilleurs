shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, shadows_disabled, depth_draw_never;
// Là où le tour va passer : la poussière se soulève en couronne déchirée, jamais un trait. Quelques braises s'y allument juste avant le coup.
global uniform sampler2D bruit : filter_linear_mipmap, repeat_enable;
uniform float t = 0.0; uniform vec3 teinte : source_color = vec3(0.40, 0.33, 0.27);
void fragment() {
	vec2 p = UV * 2.0 - 1.0; float r = length(p), a = atan(p.y, p.x) / TAU;
	float n = texture(bruit, vec2(a * 2.0, r * 0.35 - TIME * 0.12)).r, g = texture(bruit, vec2(a * 9.0, r * 1.3)).g;
	float g2 = texture(bruit, p * 0.55 + vec2(0.0, TIME * 0.05)).b;
	float bord = 0.76 + (n - 0.5) * 0.22 + (g2 - 0.5) * 0.12, ep = mix(0.20, 0.13, t);
	float trait_ = smoothstep(ep, ep * 0.2, abs(r - bord)) * smoothstep(0.38, 0.74, g2 * 0.6 + g * 0.5 + 0.12 * t);
	float dedans = smoothstep(0.25, 0.86, r) * smoothstep(0.92, 0.84, r) * smoothstep(0.40, 0.75, g * 0.6 + n * 0.5);
	float braise = smoothstep(0.60, 0.78, g) * smoothstep(0.35, 0.9, t) * smoothstep(ep, 0.0, abs(r - bord));
	ALBEDO = teinte * mix(0.55, 0.95, t) + vec3(1.0, 0.34, 0.08) * braise * 2.2; ALPHA = clamp(trait_ * (0.40 + 0.50 * t) + dedans * 0.30 * t + braise * 0.85, 0.0, 0.9) * smoothstep(0.0, 0.12, t) * smoothstep(1.0, 0.9, r);
}
