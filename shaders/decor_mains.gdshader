shader_type spatial;
render_mode specular_disabled, depth_draw_never;
#include "commun.gdshaderinc"
#include "loin.gdshaderinc"
#include "peinture.gdshaderinc"
// la peau peinte du rocher aux mains : deux ocres soufflés, usés par le grain de la pierre. L'image vient de atelier/decor_mains.py
uniform sampler2D mains : filter_linear_mipmap, repeat_disable; uniform vec3 brun : source_color = vec3(0.32, 0.17, 0.16); uniform vec3 rouge : source_color = vec3(0.80, 0.29, 0.11); uniform float use_ = 1.0;
varying vec3 w; varying vec3 lj;
void vertex() { w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; lj = eclaire(jour(w, 1.0), distance(w, CAMERA_POSITION_WORLD)); }
void fragment() {
	vec3 m = texture(mains, UV).rgb; vec2 b = texture(bruit, w.xy * 0.05 + w.zz * 0.03).rg; touche = b.r; float u = smoothstep(0.30, 0.52, b.g + 0.35 * m.b);      // le grain qui a mangé la couleur
	vec3 c = mix(brun, rouge, m.r / max(m.r + m.g, 0.001)); c *= 0.86 + 0.28 * b.r;
	ALBEDO = volume(c * lj, 0.35); ROUGHNESS = 1.0; ALPHA = clamp(max(m.r, m.g) * 1.15, 0.0, 1.0) * mix(0.95 - 0.40 * use_, 0.95, u);
}
