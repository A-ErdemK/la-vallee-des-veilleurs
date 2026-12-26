shader_type spatial;
render_mode cull_disabled, specular_disabled, shadows_disabled;
#include "commun.gdshaderinc"
// petites bêtes en papier plié : COLOR = teinte, UV.x = poids de l'aile (0 au corps), UV.y = longueur ; données : graine, aile ouverte, force du battement, clarté
uniform float cadence = 11.0; uniform float amplitude = 0.95; uniform float epaule = 0.045; uniform float pliee = -1.35; uniform bool range = false; uniform bool peint = false; uniform float lueur = 0.10;
varying vec3 teinte;
void vertex() {
	float s = sign(VERTEX.x), o = INSTANCE_CUSTOM.y, bat = sin(TIME * cadence * (0.88 + 0.24 * INSTANCE_CUSTOM.x) + INSTANCE_CUSTOM.x * 40.0);
	if (UV.x > 0.0) {
		float a = mix(pliee, bat * amplitude * INSTANCE_CUSTOM.z + 0.16 - 0.22 * UV.x * bat * INSTANCE_CUSTOM.z, o), l = UV.x * UV.y * mix(0.58, 1.0, o);
		vec3 v = vec3(s * (epaule + l * cos(a)), VERTEX.y + l * sin(a), VERTEX.z);
		if (range) v = mix(vec3(s * (0.076 - 0.050 * UV.x), 0.142 - 0.055 * smoothstep(-0.07, 0.07, VERTEX.z), VERTEX.z * 0.8 - 0.17 * UV.x), v, smoothstep(0.0, 0.35, o));   // aile rangée le long du dos
		VERTEX = v;
	}
	teinte = COLOR.rgb * (INSTANCE_CUSTOM.w > 0.0 ? INSTANCE_CUSTOM.w : 1.0);
	if (peint && COLOR.g > 0.95) { float k = floor(INSTANCE_CUSTOM.x * 4.0); teinte = k < 1.0 ? vec3(0.42, 0.72, 0.88) : k < 2.0 ? vec3(1.0, 0.80, 0.34) : k < 3.0 ? vec3(0.96, 0.52, 0.42) : vec3(1.0, 0.95, 0.86); }
}
void fragment() { ALBEDO = L(teinte); ROUGHNESS = 1.0; EMISSION = L(teinte) * lueur; }
