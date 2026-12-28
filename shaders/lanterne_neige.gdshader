// La neige que le vent pousse par les vitres manquantes, vers le milieu de la salle.
shader_type spatial;
render_mode unshaded, cull_disabled, blend_mix, depth_draw_never, fog_disabled;
#include "res://shaders/lanterne_commun.gdshaderinc"
varying float al;
void vertex() {
	vec4 g = INSTANCE_CUSTOM;
	vec3 o = MODEL_MATRIX[3].xyz;
	vec3 centre = origine + vec3(0.0, o.y - origine.y, 0.0);
	vec3 axe = normalize(centre - o);
	vec3 lat = vec3(-axe.z, 0.0, axe.x);
	float t = fract(temps * (0.16 + 0.14 * g.z) + g.w);
	float le = t * (14.0 + 10.0 * g.x);
	vec3 p = o + axe * le + lat * ((g.x - 0.5) * (4.0 + le * 0.45) + sin(temps * 1.6 + g.w * 20.0) * 0.5);
	p.y += (g.y - 0.5) * 5.0 - t * t * (3.0 + 3.0 * g.y) + sin(temps * 2.3 + g.z * 9.0) * 0.25;
	p.y = max(p.y, origine.y + 0.05);
	al = (1.0 - smoothstep(0.55, 1.0, t)) * smoothstep(0.0, 0.05, t) * smoothstep(4.0, 9.0, distance(CAMERA_POSITION_WORLD, p));
	vec3 vit = axe * (2.0 + 2.0 * g.z) + vec3(0.0, -0.8, 0.0);
	vec3 vers = normalize(CAMERA_POSITION_WORLD - p);
	vec3 l = normalize(cross(vit, vers));
	float e = 0.040 + 0.060 * g.y * g.y;
	POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(p + l * VERTEX.x * e + normalize(vit) * VERTEX.y * e * 2.6, 1.0);
}
void fragment() {
	ALBEDO = mix(vec3(0.34, 0.40, 0.52), vec3(0.55, 0.30, 0.14), humeur);
	ALPHA = al * smoothstep(0.5, 0.15, length(UV - 0.5)) * 0.85;
}
