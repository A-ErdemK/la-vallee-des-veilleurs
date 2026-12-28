shader_type spatial;
render_mode unshaded, blend_premul_alpha, cull_disabled, shadows_disabled, depth_draw_never;
// Le souffle du four vu de n'importe où, surtout de face : des boules de gaz qui naissent dans la gueule, gonflent, se déchirent et finissent en fumée.
// Le MultiMesh ne porte qu'un numéro par boule ; tout le mouvement est ici.
global uniform sampler2D bruit : filter_linear_mipmap, repeat_enable;
uniform float force = 0.0; uniform vec3 depart = vec3(0.0); uniform vec3 axe = vec3(0.0, 0.0, 1.0); uniform float longueur = 8.6; uniform float nombre = 44.0;
varying float s_; varying float g_; varying float pres;
float h(float n) { return fract(sin(n * 91.345) * 47453.5453); }
void vertex() {
	float i = float(INSTANCE_ID), cyc = TIME * 2.1 + i / nombre + h(i) * 0.35; s_ = fract(cyc); g_ = h(i + floor(cyc) * 17.0);
	vec3 a = normalize(axe), x = normalize(cross(vec3(0.0, 1.0, 0.0), a)), y = cross(a, x); float an = g_ * TAU, ec = sqrt(h(g_ * 53.0)) * mix(0.04, 1.05, s_);
	vec3 c = depart + a * longueur * pow(s_, 0.82) + (x * cos(an) + y * sin(an) * 0.75) * ec + vec3(0.0, 1.1, 0.0) * s_ * s_;
	float t = mix(0.34, 1.75, pow(s_, 0.7)) * mix(0.75, 1.25, h(i + 3.0)), r = an + (g_ - 0.5) * 3.0 * s_; vec2 q = mat2(vec2(cos(r), sin(r)), vec2(-sin(r), cos(r))) * VERTEX.xy * t;
	vec4 v = VIEW_MATRIX * vec4(c, 1.0); pres = smoothstep(1.6, 4.2, -v.z); v.xy += q; POSITION = PROJECTION_MATRIX * v;
}
void fragment() {
	vec2 p = UV * 2.0 - 1.0; float l = length(p);
	vec2 d = (texture(bruit, UV * 0.07 + g_ * 7.0 - TIME * vec2(0.02, 0.08)).rg - 0.5) * 0.9;
	float n = texture(bruit, UV * 0.10 + d * 0.09 + g_ * 3.0).g * 0.6 + texture(bruit, UV * 0.24 + d * 0.15 + g_ * 11.0 - vec2(0.0, TIME * 0.13)).b * 0.4;
	float boule = 1.0 - l - (0.5 - n) * 1.1, a = smoothstep(0.04, 0.62, boule - 0.42 * s_ * s_) * smoothstep(1.0, 0.80, l);      // aucun bord droit : le bruit mange la boule
	float chaud = a * (1.0 - s_) + (n - 0.5) * 0.35;
	vec3 c = mix(vec3(0.02, 0.05, 0.30), vec3(0.09, 0.30, 0.95), smoothstep(0.10, 0.55, chaud)); c = mix(c, vec3(0.75, 0.90, 1.0) * 1.7, smoothstep(0.48, 0.92, chaud));
	c = mix(c, vec3(0.85, 0.27, 0.05) * (0.5 + n), smoothstep(0.50, 0.80, s_ + (n - 0.5) * 0.5) * 0.85);                                 // le charbon entraîné brûle orange au bout
	float feu = a * mix(0.66, 0.30, s_) * force * pres, fumee = a * smoothstep(0.55, 0.95, s_) * 0.30 * smoothstep(1.0, 0.92, s_) * force * pres;
	ALBEDO = c * feu * smoothstep(1.0, 0.86, s_) + vec3(0.018, 0.020, 0.026) * fumee; ALPHA = clamp(feu * 0.40 + fumee, 0.0, 0.9);
}
