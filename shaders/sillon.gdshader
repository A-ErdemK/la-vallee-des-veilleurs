shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never;
// l'air et l'eau que l'arme d'un géant déchire derrière elle. UV.x : du plus vieux (0) au plus neuf (1), UV.y : du manche (0) au bout (1)
global uniform sampler2D bruit : filter_linear_mipmap, repeat_enable;
uniform vec3 teinte : source_color = vec3(0.62, 0.68, 0.64); uniform float force = 0.34; uniform float graine = 0.0;
void fragment() {
	float n = textureLod(bruit, vec2(UV.x * 0.05 + graine, UV.y * 0.07), 0.0).r, f = textureLod(bruit, vec2(UV.x * 0.03 - graine, UV.y * 0.16), 0.0).r;
	float bout = smoothstep(0.0, 0.75, UV.y) * smoothstep(1.0, 0.94, UV.y), corps = pow(UV.x, 1.7) * bout * smoothstep(0.36, 0.74, textureLod(bruit, vec2(UV.x * 0.13 + graine, UV.y * 0.31), 0.0).g * 0.55 + f * 0.6) * smoothstep(1.0, 0.86, UV.x), fil = smoothstep(0.90, 0.955, UV.y) * smoothstep(1.0, 0.975, UV.y) * UV.x * UV.x;
	float pres = smoothstep(1.2, 3.2, -VERTEX.z);
	ALBEDO = teinte * (0.55 + 0.9 * fil); ALPHA = clamp((corps + fil * 0.45) * force * pres, 0.0, 0.7);
}
