// Le phare : une lame de lumière or blanc au ras du sol (0,7 m de haut, 1,1 m de large).
// Le maillage : deux rubans croisés ; x = avancée 0..1, y = travers -0.5..0.5 ; UV2.x : 0 debout, 1 couché.
shader_type spatial;
render_mode unshaded, cull_disabled, blend_add, depth_draw_never, fog_disabled;
#include "res://shaders/lanterne_commun.gdshaderinc"
uniform vec4 rai = vec4(0.0);
uniform float rai_force = 0.0;
varying float le;
void vertex() {
	vec2 dir = vec2(sin(rai.w), cos(rai.w));
	vec2 lat = vec2(dir.y, -dir.x);
	le = VERTEX.x * rai.z;
	vec3 p = vec3(rai.x, 0.36, rai.y) + vec3(dir.x, 0.0, dir.y) * le;
	if (UV2.x < 0.5) p.y += VERTEX.y * 0.70;
	else p += vec3(lat.x, 0.0, lat.y) * VERTEX.y * 1.10;
	POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(p + origine, 1.0);
}
void fragment() {
	float t = abs(UV.y * 2.0 - 1.0);
	float fil = texture(bruit, vec2(le * 0.06 - temps * 0.9, UV.y * 0.7 + UV2.x * 0.3)).b;
	float corps = pow(max(1.0 - t, 0.0), 1.4) * (0.65 + 0.7 * fil);
	float coeur = 1.0 - smoothstep(0.05, 0.30, t);
	float plein = smoothstep(0.3, 0.95, rai_force);
	ALBEDO = OR * corps * 1.3 + vec3(1.6, 1.4, 1.0) * coeur;
	ALPHA = plein * smoothstep(0.0, 0.6, le) * (UV2.x < 0.5 ? 0.95 : 0.60) * smoothstep(0.6, 2.2, -VERTEX.z);
}
