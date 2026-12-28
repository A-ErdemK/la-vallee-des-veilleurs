// Dans l'air : poussière d'or le jour, escarbilles qui montent la nuit.
shader_type spatial;
render_mode unshaded, cull_disabled, blend_mix, depth_draw_never, fog_disabled;
#include "res://shaders/fosse_commun.gdshaderinc"
varying float al; varying flat float braise;
void vertex() {
	vec4 g = INSTANCE_CUSTOM;
	vec3 boite = vec3(34.0, 5.0, 34.0), cam = CAMERA_POSITION_WORLD;
	braise = humeur * step(0.6, g.w);
	vec3 p = g.xyz * boite + vec3(temps * 0.35, temps * braise * (0.5 + g.w), temps * 0.15) + vec3(sin(temps * 0.9 + g.w * 30.0), 0.0, cos(temps * 0.7 + g.x * 20.0)) * 0.3;
	p = mod(p - cam + boite * 0.5, boite) + cam - boite * 0.5;
	p.y = origine.y + 0.1 + mod(g.y * 5.0 + temps * braise * (0.4 + g.x), 5.0);
	vec3 vers = p - cam; float dist = length(vers); vers /= dist;
	float contre = pow(max(dot(vers, SOLEIL), 0.0), 3.0);
	al = smoothstep(3.4, 1.8, p.y - origine.y) * (0.12 + 0.65 * contre + braise * 0.8) * smoothstep(3.0, 5.0, dist) * smoothstep(17.0, 9.0, dist);
	float e = 0.008 + 0.018 * g.w * g.w;
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], vec4(p, 1.0));
	VERTEX *= vec3(e, e, 1.0);
}
void fragment() {
	ALBEDO = mix(vec3(1.2, 0.80, 0.30), vec3(3.0, 0.75, 0.08), braise);
	ALPHA = al * smoothstep(1.0, 0.3, length(UV - 0.5) * 2.0);
}
