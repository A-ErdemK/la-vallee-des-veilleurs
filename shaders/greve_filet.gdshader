// Filets pendus : mailles en losange, déchirés, qui balancent.
shader_type spatial;
render_mode unshaded, cull_disabled, blend_mix, depth_draw_never;
#include "res://shaders/greve_ciel.gdshaderinc"
varying vec3 w;
void vertex() {
	float a = sin(UV.y * PI) ;
	VERTEX.x += sin(temps * (1.1 + 1.6 * humeur) + VERTEX.z * 0.4 + UV.x * 1.3) * (0.10 + 0.35 * humeur) * UV.y;
	VERTEX.z += sin(temps * 0.9 + VERTEX.x * 0.5) * 0.08 * a;
	w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}
void fragment() {
	vec2 m = UV2 * 3.4;                        // UV2 en mètres
	m += (texture(bruit, UV2 * 0.09).rg - 0.5) * 1.1;
	vec2 q = vec2(m.x + m.y, m.x - m.y);
	vec2 d = abs(fract(q) - 0.5), f = fwidth(q);
	vec2 l = clamp((d - (0.5 - 0.075)) / max(f, vec2(0.001)) + 0.5, 0.0, 1.0);
	float maille = mix(max(l.x, l.y), 0.28, smoothstep(0.30, 0.85, max(f.x, f.y)));
	float trou = smoothstep(0.60, 0.56, texture(bruit, UV2 * 0.055 + 0.2).g + UV.y * 0.16 - 0.06);
	float bord = smoothstep(0.075, 0.02, UV.y);                  // la ralingue
	ALPHA = max(maille * trou, bord);
	float dist = distance(CAMERA_POSITION_WORLD, w);
	ALBEDO = vec3(0.012, 0.016, 0.012);
	FOG = vec4(brume_teinte(normalize(w - CAMERA_POSITION_WORLD)), 1.0 - exp(-max(dist - 14.0, 0.0) * 0.0062));
}
