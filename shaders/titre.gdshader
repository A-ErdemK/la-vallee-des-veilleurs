shader_type canvas_item;
// les lettres du titre : embrasées au passage du trait, puis encre crème ; à la fin elles se consument
uniform float pose = 0.0; uniform float parti = 0.0; uniform vec2 bords = vec2(0.1, 0.9); uniform float retard = 0.0;
float h(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
float n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
void fragment() {
	vec2 p = SCREEN_UV * vec2(1.78, 1.0); float u = (SCREEN_UV.x - bords.x) / (bords.y - bords.x), g = n2(p * 26.0) * 0.6 + n2(p * 70.0) * 0.4;
	float d = pose * 1.5 - retard - u - g * 0.10, a = smoothstep(0.0, 0.025, d), chaud = exp(-max(d, 0.0) * 5.5);
	float k = g * 0.75 + 0.25 * (1.0 - u), r = k - parti * 1.15 + 0.08; a *= smoothstep(0.0, 0.05, r); chaud = max(chaud, step(0.001, parti) * exp(-max(r, 0.0) * 9.0));
	float clair = step(0.4, COLOR.r); vec3 feu = mix(vec3(0.96, 0.33, 0.08), vec3(1.0, 0.90, 0.62), smoothstep(0.45, 1.0, chaud));
	COLOR = vec4(mix(COLOR.rgb, feu, clair * smoothstep(0.03, 0.5, chaud)), COLOR.a * a);
}
