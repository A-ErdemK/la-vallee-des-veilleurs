// La neige de cendre : des flocons gris et noirs qui tombent lentement ; la nuit, plus drus, quelques braises.
shader_type spatial;
render_mode unshaded, cull_disabled, blend_mix, depth_draw_never, fog_disabled;
#include "res://shaders/fonderie_commun.gdshaderinc"
varying float al; varying flat float braise; varying flat float ton; varying flat float g0;
void vertex() {
	vec4 g = INSTANCE_CUSTOM;
	vec3 boite = vec3(36.0, 14.0, 36.0), cam = CAMERA_POSITION_WORLD;
	float vite = 0.45 + 0.55 * g.w + humeur * 0.45;
	vec3 p = g.xyz * boite + vec3(temps * (0.22 + humeur * 0.5), -temps * vite, temps * 0.10)
			+ vec3(sin(temps * 0.8 + g.w * 30.0), 0.0, cos(temps * 0.6 + g.x * 20.0)) * 0.55;
	p = mod(p - cam + boite * 0.5, boite) + cam - boite * 0.5;
	p.y = origine.y + mod(g.y * boite.y - temps * vite, boite.y);
	float dist = length(p - cam);
	float present = step(fract(g.x * 13.7), mix(0.70, 1.0, humeur));
	braise = humeur * step(fract(g.z * 7.3), 0.10);
	ton = fract(g.w * 5.1); g0 = g.x * 9.0 + g.z;
	al = present * smoothstep(1.8, 3.8, dist) * (1.0 - smoothstep(13.0, 18.0, dist));
	float e = (0.038 + 0.062 * g.w * g.w) * (braise > 0.0 ? 0.6 : 1.0);
	float c = cos(temps * (g.x - 0.5) * 3.0 + g.z * 6.3), s = sin(temps * (g.x - 0.5) * 3.0 + g.z * 6.3);
	vec3 v = VERTEX * vec3(e, e * 0.75, 1.0);
	v.xy = vec2(v.x * c - v.y * s, v.x * s + v.y * c);
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], vec4(p, 1.0));
	VERTEX = v;
}
void fragment() {
	float n = textureLod(bruit, UV * 0.11 + g0, 0.0).b;
	float forme = smoothstep(0.50, 0.18, length(UV - 0.5) + (n - 0.5) * 0.5);
	vec3 c = ton > 0.45 ? vec3(0.42, 0.415, 0.41) : vec3(0.016, 0.016, 0.019);
	c *= mix(1.0, 0.45, humeur);
	if (braise > 0.0) c = vec3(3.0, 0.75, 0.06) * (0.6 + 0.4 * sin(temps * 9.0 + g0 * 5.0));
	ALBEDO = c;
	ALPHA = al * forme * 0.85;
}
