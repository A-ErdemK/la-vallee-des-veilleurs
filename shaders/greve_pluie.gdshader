// Pluie fine : des traits qui tombent autour de la caméra.
shader_type spatial;
render_mode unshaded, cull_disabled, blend_mix, depth_draw_never;
uniform float temps = 0.0;
uniform float humeur = 0.0;
void vertex() {
	vec3 g = INSTANCE_CUSTOM.xyz;
	vec3 cam = CAMERA_POSITION_WORLD;
	vec3 boite = vec3(34.0, 14.0, 34.0);
	vec3 p = g * boite + vec3(temps * 1.8, -temps * (13.0 + 4.0 * g.x), temps * 0.7);
	p = mod(p - cam + boite * 0.5, boite) + cam - boite * 0.5;
	vec3 chute = normalize(vec3(0.13, -1.0, 0.05));
	vec3 cote = normalize(cross(chute, cam - p));
	// jamais de grand voile : rien près de l'objectif, rien dans l'axe de la chute (la bande n'y a plus de largeur définie)
	float proche = smoothstep(3.0, 6.0, distance(cam, p)) * smoothstep(0.20, 0.45, length(cross(chute, normalize(cam - p))));
	vec3 v = p + cote * VERTEX.x + chute * VERTEX.y;
	UV2 = vec2(proche, g.z);
	POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(v, 1.0);
}
void fragment() {
	ALBEDO = vec3(0.30, 0.38, 0.35);
	ALPHA = (1.0 - abs(UV.y - 0.5) * 2.0) * 0.34 * humeur * UV2.x;
}
