shader_type canvas_item;
// le trait de feu sous le titre : pinceau sec, un cœur clair, une pointe qui brûle
uniform float pose = 0.0; uniform float parti = 0.0;
float h(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
float n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
void fragment() {
	float x = UV.x, y = UV.y * 2.0 - 1.0, poil = n2(vec2(x * 16.0, UV.y * 13.0)), gros = n2(vec2(x * 24.0 - TIME * 1.6, UV.y * 3.0)), d = pose - x - 0.012 * poil;
	float sec = smoothstep(0.35, 1.0, abs(y)) * 0.6 + smoothstep(0.80, 1.0, x) * 0.35, a = step(0.0, d) * smoothstep(sec - 0.08, sec + 0.04, poil * 0.9 + 0.12) * step(parti * 1.1 - 0.08 * gros, x + 0.0001);
	float coeur = 1.0 - smoothstep(0.10, 0.55, abs(y + 0.35 * (gros - 0.5))), tete = exp(-max(d, 0.0) * 14.0), fin_ = step(0.001, parti) * exp(-max(x - parti * 1.1 + 0.08, 0.0) * 12.0);
	vec3 c = mix(vec3(0.80, 0.17, 0.05), vec3(0.98, 0.45, 0.12), smoothstep(1.0, 0.45, abs(y) + 0.3 * gros)); c = mix(c, vec3(1.0, 0.88, 0.58), max(coeur * 0.85, max(tete, fin_)));
	COLOR = vec4(c, a);
}
