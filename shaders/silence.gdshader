shader_type canvas_item;
// le silence avant le coup : le jour baisse, la vallée refroidit, seul ce qui brûle garde sa force
uniform sampler2D ecran : hint_screen_texture, filter_nearest; uniform float k = 0.0; uniform float clarte = 1.0; uniform float large = 0.0; uniform float vide = 0.0; uniform vec2 centre = vec2(0.5); uniform vec2 point = vec2(0.5, 0.56); uniform float fente = 0.0; uniform float angle = 0.3; uniform vec2 coupure = vec2(0.5);
float h21(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
void fragment() {
	vec2 r = vec2(SCREEN_PIXEL_SIZE.y / SCREEN_PIXEL_SIZE.x, 1.0), ta = vec2(cos(angle), sin(angle)); float bord = dot((SCREEN_UV - coupure) * r, vec2(-ta.y, ta.x));      // l'image tranchée : les deux moitiés glissent le long de la coupe
	vec3 c = texture(ecran, SCREEN_UV + (bord > 0.0 ? 1.0 : -1.0) * ta / r * fente * 0.085).rgb; float g = dot(c, vec3(0.30, 0.59, 0.11)), chaud = smoothstep(0.30, 0.55, c.r - c.b) * smoothstep(0.60, 0.85, c.r); chaud = max(chaud, large * smoothstep(0.95, 0.99, c.r));
	float d = length((SCREEN_UV - centre) * r), v = smoothstep(1.05, 0.16, d); float s = smoothstep(0.03, 0.85, pow(g, 1.0 / clarte));
	vec3 n = mix(vec3(g), c, 0.62) * vec3(0.86, 0.92, 1.08) * mix(0.50, 0.82, v) + 0.03 * s; n = mix(n, c, max(smoothstep(0.12, 0.45, c.r - c.b) * smoothstep(0.35, 0.75, c.r), smoothstep(0.0, 0.05, c.r - c.b) * smoothstep(0.84, 0.94, c.r)));      // le jour baisse d un coup, seul ce qui brûle garde sa force
	vec3 r_ = mix(c, n, k); float e = length((SCREEN_UV - point) * r), ray = step(abs(SCREEN_UV.y - point.y), 0.0016 * smoothstep(0.55, 0.0, e));      // tout s'éteint, sauf un point de feu
	r_ = mix(r_, mix(vec3(0.012, 0.010, 0.028), vec3(1.0, 0.90, 0.62), max(step(e, 0.011), ray)), vide); float la = fente * (0.0075 + 0.0045 * h21(vec2(floor(dot((SCREEN_UV - coupure) * r, ta) * 46.0), 3.0))), ab = abs(bord); r_ += vec3(0.95, 0.50, 0.18) * smoothstep(la * 5.0, 0.0, ab) * step(0.0001, la) * 0.55; r_ = mix(r_, vec3(1.0, 0.93, 0.74), smoothstep(la * 1.1, la * 0.35, ab) * step(0.0001, la)); COLOR = vec4(r_, 1.0);
}
