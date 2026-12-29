#include "braisier.gdshaderinc"
// le même feu réel, dans la couleur du gardien : rouge et or s'il est chaud, sinon sa teinte, sombre au bord, presque blanche au coeur
vec3 chaleur_de(float h, vec3 te, float chaude) {
	vec3 f = mix(te * te * 0.10, te * te * 1.05, smoothstep(0.05, 0.46, h)); f = mix(f, te * 1.55, smoothstep(0.38, 0.72, h)); f = mix(f, te * 0.7 + vec3(1.45), smoothstep(0.70, 1.0, h));
	return mix(f, chaleur_feu(h), chaude);
}
