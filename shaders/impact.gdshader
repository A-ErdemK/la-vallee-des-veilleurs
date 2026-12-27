shader_type canvas_item;
// le grand choc : la lumière éclate au point d'impact, l'image est aspirée vers lui et ses bords s'éteignent, pendant quelques centièmes de seconde
uniform sampler2D ecran : hint_screen_texture, filter_linear; uniform vec2 centre = vec2(0.5); uniform float seuil = 0.45; uniform float inverse = 0.0; uniform float graine = 0.0;
void fragment() {
	vec2 r = vec2(1.0 / SCREEN_PIXEL_SIZE.x * SCREEN_PIXEL_SIZE.y, 1.0), v = SCREEN_UV - centre; float dist = length(v * r), f = mix(0.075, 0.030, inverse); vec3 c = vec3(0.0);
	for (int i = 0; i < 6; i++) c += texture(ecran, centre + v * (1.0 - f * float(i) / 5.0)).rgb; c /= 6.0;
	float l = dot(c, vec3(0.30, 0.59, 0.11)); c = mix(vec3(l), c, 0.80) * mix(0.42, 0.72, inverse) * (1.0 - 0.45 * smoothstep(0.35, 1.1, dist));
	c += vec3(1.0, 0.80, 0.50) * (exp(-dist * 5.5) * mix(0.85, 0.35, inverse) + 0.55 * smoothstep(0.45, 0.95, l)); COLOR = vec4(c, 1.0);
}
