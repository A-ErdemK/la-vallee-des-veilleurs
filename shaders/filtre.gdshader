shader_type canvas_item;
// teintes du mode photo : 1 encre, 2 vieux papier, 3 braise, 4 clair de lune
uniform sampler2D ecran : hint_screen_texture, filter_nearest; uniform int genre = 1;
float h21(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
void fragment() {
	vec3 c = texture(ecran, SCREEN_UV).rgb; float g = dot(c, vec3(0.30, 0.59, 0.11)); float s = smoothstep(0.02, 0.95, g), gr = h21(floor(FRAGCOORD.xy * 0.5)) - 0.5; vec2 v = SCREEN_UV - 0.5; float vi = 1.0 - dot(v, v) * 0.7;
	if (genre == 1) c = mix(vec3(0.075, 0.07, 0.10), vec3(0.97, 0.94, 0.87), pow(s, 0.92)) + gr * 0.035;
	if (genre == 2) c = mix(c * c * (3.0 - 2.0 * c), mix(vec3(0.20, 0.12, 0.09), vec3(1.0, 0.92, 0.74), s), 0.62) + gr * 0.03;
	if (genre == 3) c = mix(mix(c, vec3(g), 0.75), mix(vec3(0.16, 0.05, 0.09), vec3(1.0, 0.80, 0.52), s), 0.45) * vec3(1.06, 0.98, 0.94) + max(0.0, c.r - max(c.g, c.b) * 1.25) * vec3(0.8, 0.12, 0.0);
	if (genre == 4) { float k = s * s * (3.0 - 2.0 * s); c = mix(mix(vec3(g), c, 0.55) * vec3(0.55, 0.72, 1.0), mix(vec3(0.01, 0.03, 0.12), vec3(0.74, 0.88, 1.0), k * k), 0.6); }
	COLOR = vec4(clamp(c * vi, 0.0, 1.0), 1.0);
}
