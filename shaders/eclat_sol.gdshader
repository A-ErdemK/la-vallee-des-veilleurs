shader_type spatial;
#include "commun.gdshaderinc"
#include "braise_teinte.gdshaderinc"
// un morceau du sol arraché par le coup : terne, encore chaud d'un côté
uniform vec3 teinte : source_color; uniform float chaud = 0.0; uniform float chaude = 0.0; varying vec3 o;
void vertex() { o = VERTEX; }
void fragment() { float n = vn(o.xy * 9.0 + o.z * 7.0); ALBEDO = mix(vec3(0.030, 0.026, 0.024), vec3(0.10, 0.088, 0.078), n); ROUGHNESS = 0.95; SPECULAR = 0.2; float b_ = smoothstep(0.10, 0.0, abs(n - 0.60)) * chaud; EMISSION = chaleur_de(0.55 * b_, teinte, chaude) * b_ * 0.8; }
