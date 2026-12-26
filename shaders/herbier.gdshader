shader_type spatial;
render_mode cull_disabled, specular_disabled, world_vertex_coords, vertex_lighting;
#include "commun.gdshaderinc"
// nos petites plantes : chaque point porte sa couleur ; alpha = ce qui s'allume quand un feu voisin brûle, ou quand le veilleur passe
varying vec3 co; varying float lu; varying vec2 f; varying float d; uniform float neuf = 0.0;      // neuf : fleur qui n'existe qu'une fois le feu rallumé
void vertex() {
	vec3 o = MODEL_MATRIX[3].xyz; float ce = cendre(o.xz); vec2 f0 = feux(o); vec3 w = o + (VERTEX - o) * mix(1.0 + 0.55 * f0.x * neuf, mix(0.62, 0.0, neuf), ce); VERTEX = w; float h = max(w.y - o.y, 0.0), id = h21(o.xz); f = feux(w); d = distance(o, CAMERA_POSITION_WORLD);
	float g = sin(TIME * 1.3 + o.x * 0.3 + o.z * 0.2) * 0.5 + 0.5; vec2 v = o.xz - joueur.xz; float pr = smoothstep(1.3, 0.2, length(v)) * step(abs(joueur.y - o.y), 1.5);
	VERTEX.xz += vec2(0.8, 0.3) * h * h * (0.10 + 0.22 * g + 0.06 * sin(TIME * 4.2 + w.x * 5.0 + id * 9.0)) + normalize(v + 0.001) * pr * h * 0.55; VERTEX.y -= pr * h * 0.18;
	co = COLOR.rgb * (0.82 + 0.36 * id) * mix(0.55, 1.12, smoothstep(0.0, 0.30, h)); co = en_cendre(co, ce); lu = COLOR.a * max(clamp(f.y * 1.5, 0.0, 1.0), 0.8 * smoothstep(5.0, 1.5, length(v))) * (0.82 + 0.18 * sin(TIME * 2.3 + id * 40.0));
	NORMAL = normalize(NORMAL + vec3(0.0, 0.8, 0.0));
}
void fragment() { ALBEDO = co; ROUGHNESS = 1.0; BACKLIGHT = co * 0.7; EMISSION = co * L(vec3(1.0, 0.55, 0.2)) * (f.x * 1.2 + f.y * 0.2) + mix(co, L(vec3(1.0, 0.62, 0.25)), 0.5) * lu * 1.9; }
