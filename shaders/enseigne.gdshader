shader_type spatial;
render_mode unshaded, cull_back, shadows_disabled, fog_disabled;
// le nom dressé dans le décor : chaque lettre est frappée comme une cloche, tremble, refroidit, puis part en cendre
uniform float age = 0.0; uniform float parti = 0.0; uniform float graine = 0.0; uniform float froid = 0.0; uniform float haut = 1.0; varying vec3 lo; varying vec3 no;
float h(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
float n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
void vertex() {
	lo = VERTEX / haut; no = NORMAL; float a = exp(-age * 3.2) * haut;
	VERTEX.x += a * 0.060 * sin(age * 74.0 + lo.y * 7.0 + graine); VERTEX.y += a * 0.030 * sin(age * 61.0 + lo.x * 5.0); VERTEX.z += a * 0.10 * sin(age * 48.0 + graine * 2.0) * lo.y;
}
void fragment() {
	vec2 p = lo.xy + graine; float g = n2(p * 7.0) * 0.55 + n2(p * 19.0) * 0.45, poil = n2(vec2(p.x * 2.2 + p.y * 1.1, p.y * 34.0 - p.x * 9.0));
	float r = g * 0.7 + 0.3 * clamp(lo.y + 0.4, 0.0, 1.0) - parti * 1.12 + 0.06; if (r < 0.0 || (poil < 0.17 && no.z > 0.5 && g < 0.62)) discard;      // le trait est sec : quelques poils n'ont pas touché
	vec3 braise = mix(vec3(0.95, 0.30, 0.08), vec3(0.30, 0.55, 0.95), froid), vif = mix(vec3(1.0, 0.86, 0.52), vec3(0.88, 0.96, 1.0), froid), encre = vec3(1.0, 0.945, 0.83);
	float chaud = max(exp(-age * 2.6), step(0.001, parti) * exp(-max(r, 0.0) * 8.0)); vec3 c = mix(encre, mix(braise, vif, smoothstep(0.4, 1.0, chaud)), smoothstep(0.05, 0.55, chaud));
	c = mix(c, braise, smoothstep(0.10, -0.32, lo.y + 0.22 * (g - 0.5)) * 0.75); if (no.z < 0.5) c = mix(vec3(0.075, 0.045, 0.095), braise, chaud * 0.8); ALBEDO = c * c;
}
