shader_type spatial;
render_mode unshaded, blend_premul_alpha, cull_disabled, shadows_disabled, depth_draw_never;
// Le souffle du four : une colonne de gaz continue. Blanc-bleu à la gueule, bleu profond au corps, et l'orange du charbon qui brûle au bout.
global uniform sampler2D bruit : filter_linear_mipmap, repeat_enable;
uniform float force = 0.0;
varying float y_; varying float an_;
void vertex() {
	y_ = 0.5 + VERTEX.y / 9.0; an_ = atan(VERTEX.z, VERTEX.x) / TAU;
	float n = textureLod(bruit, vec2(an_ * 2.0, y_ * 0.45 - TIME * 1.6), 0.0).r, p = textureLod(bruit, vec2(an_ * 4.0 + 0.4, y_ * 0.9 - TIME * 2.3), 0.0).g;
	VERTEX.xz *= 0.78 + (0.55 * (n - 0.5) + 0.35 * (p - 0.5)) * smoothstep(0.05, 0.6, y_);
	VERTEX.y += 1.6 * (n - 0.5) * smoothstep(0.6, 1.0, y_);
}
float langues(float a, float y) {                                             // de longs filets étirés dans le sens du souffle, jamais des éclats
	float g = texture(bruit, vec2(a * 2.0, y * 0.38 - TIME * 1.7)).r, m = texture(bruit, vec2(a * 5.0 + 0.3, y * 0.60 - TIME * 2.6)).g, f = texture(bruit, vec2(a * 11.0 + 0.7, y * 0.95 - TIME * 3.7)).r;
	return g * 0.50 + m * 0.32 + f * 0.18;
}
void fragment() {
	float a = atan(sin(an_ * TAU), cos(an_ * TAU)) / TAU, y = clamp(y_, 0.0, 1.0);
	float face = abs(dot(normalize(NORMAL), VIEW)), corps = smoothstep(0.08, 0.80, face);
	float m = langues(a, y) * 0.62 + langues(a + 0.21, y * 0.93 + 0.13) * 0.38;      // deux peaux l'une derrière l'autre : de l'épaisseur
	float mange = mix(0.18, 0.60, smoothstep(0.15, 1.0, y));                      // la flamme se déchire en s'éloignant de la gueule
	float d = smoothstep(mange - 0.16, mange + 0.22, m) * corps * smoothstep(1.0, 0.55, y + 0.5 * (0.5 - m)) * smoothstep(0.99, 0.80, y);
	float chaud = d * (1.0 - y);
	vec3 c = mix(vec3(0.015, 0.05, 0.42), vec3(0.10, 0.34, 1.0), smoothstep(0.15, 0.75, d));
	c = mix(c, vec3(1.0, 0.36, 0.06) * 1.15, smoothstep(0.50, 0.95, y + 0.55 * (m - 0.5)) * 0.92);
	c = mix(c, vec3(0.80, 0.91, 1.0) * 1.5, smoothstep(0.42, 0.92, chaud + 0.35 * (m - 0.5)) * smoothstep(0.55, 0.0, y));
	float fil = abs(dot(normalize((VIEW_MATRIX * MODEL_MATRIX)[1].xyz), VIEW)); d *= smoothstep(0.92, 0.55, fil) * 0.85 * smoothstep(0.58, 0.22, y);      // de face, le cône s'efface : les boules de souffle_four prennent le relais
	ALBEDO = c * d * force * 1.25; ALPHA = clamp(d * mix(0.55, 0.22, y), 0.0, 0.85) * force;
}
