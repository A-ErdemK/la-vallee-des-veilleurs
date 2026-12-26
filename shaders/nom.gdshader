shader_type canvas_item;
// le bandeau d'un nom de forme : un seul coup de pinceau sec, qui se pose puis se retire
uniform float pose = 0.0; uniform float parti = 0.0;
float h(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
float n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
void fragment() {
	float x = UV.x, y = UV.y * 2.0 - 1.0, poil = n2(vec2(x * 3.0, UV.y * 46.0)), gros = n2(vec2(x * 5.0, UV.y * 6.0)); float bout = pose * 1.15 - 0.12 * poil, sec = smoothstep(0.55, 1.0, x) * 0.75;
	float a = step(abs(y) + 0.16 * gros * abs(y) + 0.10 * n2(vec2(x * 11.0, 2.0)), 0.92) * step(x + 0.03 * poil, bout) * step(sec, poil + 0.12) * step(parti * 1.2 - 0.1 * poil, x + 0.001);
	float feu = step(0.70, y + 0.25 * (gros - 0.5)) * step(0.35, poil); COLOR = vec4(mix(vec3(0.085, 0.055, 0.10), vec3(0.93, 0.32, 0.10), feu), a * 0.94);
}
