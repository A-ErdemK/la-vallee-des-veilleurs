shader_type spatial;
render_mode unshaded, blend_mix, cull_back, shadows_disabled, depth_draw_never;
// Le lit de braises, porte ouverte : ce qu'il faut frapper. Rouge sombre, fentes d'or, coeur presque blanc ; le point le plus clair de l'image.
global uniform sampler2D bruit : filter_linear_mipmap, repeat_enable;
uniform float ouvre = 0.0; uniform float coup = 0.0;
varying vec3 vue_l;
void vertex() { vue_l = (inverse(MODEL_MATRIX) * vec4(CAMERA_POSITION_WORLD, 1.0)).xyz - VERTEX; }
void fragment() {
	vec2 p = UV * 2.0 - 1.0, fond = vue_l.xy / max(vue_l.z, 0.05) * 0.10 * vec2(1.0, -1.0); vec2 q = UV - fond;                        // un peu de profondeur : le lit est au fond du trou
	float g = texture(bruit, q * 0.16).r, m = texture(bruit, q * 0.34 + 0.3).g, f = texture(bruit, q * 0.26 - vec2(0.0, TIME * 0.16)).b;
	float morceau = smoothstep(0.38, 0.62, m), souffle = 0.75 + 0.25 * sin(TIME * 5.0 + g * 14.0) + coup;
	float bas = smoothstep(-0.9, 0.7, p.y + (g - 0.5) * 0.8);                                                                              // les charbons sont en bas, la flamme au-dessus
	vec3 braise = mix(vec3(2.6, 0.95, 0.20), vec3(0.42, 0.055, 0.012), morceau) * souffle + vec3(2.4, 1.7, 0.8) * smoothstep(0.52, 0.30, m) * smoothstep(0.35, 0.7, g) * souffle;
	vec3 flamme = mix(vec3(0.55, 0.12, 0.02), vec3(2.2, 0.95, 0.25), smoothstep(0.40, 0.68, f)) * (0.55 + 0.6 * f);
	float bord = smoothstep(1.0, 0.72, abs(p.x) + (g - 0.5) * 0.16) * smoothstep(1.0, 0.72, abs(p.y) + (g - 0.5) * 0.16);
	ALBEDO = mix(flamme, braise, bas) * ouvre * (1.0 + coup * 1.5); ALPHA = bord * smoothstep(0.02, 0.35, ouvre);
}
