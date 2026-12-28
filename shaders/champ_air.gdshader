// Poussière de paille dans la lumière : des grains emportés autour de l'œil.
shader_type spatial;
render_mode unshaded, cull_disabled, blend_mix, depth_draw_never, fog_disabled;
#include "res://shaders/champ_commun.gdshaderinc"
varying float al;
void vertex() {
	vec4 g = INSTANCE_CUSTOM;
	vec3 boite = vec3(36.0, 7.0, 36.0), cam = CAMERA_POSITION_WORLD;
	vec3 p = g.xyz * boite + vec3(VENT.x, 0.0, VENT.y) * temps * (2.0 + 5.0 * humeur) * (0.6 + g.w) + vec3(0.0, sin(temps * 1.3 + g.w * 30.0) * 0.4, 0.0);
	p = mod(p - cam + boite * 0.5, boite) + cam - boite * 0.5;
	p.y = origine.y + 0.3 + g.y * 6.0;
	vec3 vers = p - cam; float dist = length(vers); vers /= dist;
	float contre = pow(max(dot(vers, SOLEIL), 0.0), 3.0);
	al = smoothstep(3.6, 1.6, p.y - origine.y) * (0.10 + 0.70 * contre) * smoothstep(3.0, 5.0, dist) * smoothstep(18.0, 9.0, dist);
	float e = 0.010 + 0.022 * g.w * g.w;
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], vec4(p, 1.0));
	VERTEX *= vec3(e * 1.8, e, 1.0);
}
void fragment() {
	ALBEDO = vec3(1.10, 0.86, 0.50) * jour();
	ALPHA = al * smoothstep(1.0, 0.3, length(UV - 0.5) * 2.0);
}
