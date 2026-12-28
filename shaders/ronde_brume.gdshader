// La nappe de brume rase devant les murs : un anneau bas, bords fondus par le bruit.
shader_type spatial;
render_mode unshaded, cull_disabled, blend_mix, depth_draw_never, fog_disabled;
#include "res://shaders/ronde_commun.gdshaderinc"
uniform float dense = 1.0;
uniform float hauteur = 2.6;
varying vec3 w;
void vertex() { w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz - origine; }
void fragment() {
	float u = UV.x * 24.0;
	float a = texture(bruit, vec2(u * 0.25 + temps * 0.010, w.y * 0.09)).r;
	float b = texture(bruit, vec2(u * 0.75 - temps * 0.022, w.y * 0.22 + a * 0.2)).g;
	float h = w.y / hauteur;
	float al = smoothstep(1.0, 0.05, h + (b - 0.5) * 0.9 + (a - 0.5) * 0.7) * smoothstep(-0.02, 0.10, h);
	al *= smoothstep(6.0, 13.0, length(w - CAMERA_POSITION_WORLD + origine));
	ALBEDO = brume_teinte(normalize(w)) * 1.15;
	ALPHA = clamp(al * dense * mix(0.55, 0.75, humeur), 0.0, 0.85);
}
