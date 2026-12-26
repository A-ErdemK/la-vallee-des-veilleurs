shader_type canvas_item;
// image d'impact : deux tons d'encre et des traits de vitesse, pendant quelques centièmes de seconde
uniform sampler2D ecran : hint_screen_texture, filter_linear; uniform vec2 centre = vec2(0.5); uniform float seuil = 0.45; uniform float inverse = 0.0; uniform float graine = 0.0;
float h(float n) { return fract(sin(n * 127.1 + graine) * 43758.5453); }
void fragment() {
	vec2 r = vec2(1.0 / SCREEN_PIXEL_SIZE.x * SCREEN_PIXEL_SIZE.y, 1.0); vec2 d = (SCREEN_UV - centre) * r; float dist = length(d), a = atan(d.y, d.x) / TAU + 0.5;
	vec3 c = texture(ecran, SCREEN_UV).rgb; float l = smoothstep(seuil - 0.02, seuil + 0.02, dot(c, vec3(0.3, 0.59, 0.11)) + 0.16 * (1.0 - smoothstep(0.0, 0.5, dist)));
	float k = floor(a * 150.0), f = abs(fract(a * 150.0) - 0.5) * 2.0, deb = 0.30 + 0.45 * h(k), trait_v = step(0.45, h(k + 9.0)) * step(f, smoothstep(deb, deb + 0.55, dist) * 0.9);
	l = abs(l - inverse); l = mix(l, 1.0 - inverse, trait_v);
	COLOR = vec4(mix(vec3(0.10, 0.05, 0.12), vec3(1.0, 0.93, 0.78), l), 1.0);
}
