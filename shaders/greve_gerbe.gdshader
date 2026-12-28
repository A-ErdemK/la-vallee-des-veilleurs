// La collerette d'eau trouble au pied d'un coup de géant : basse, mince, rongée, qui s'efface vite. On voit à travers.
shader_type spatial;
render_mode unshaded, cull_disabled, blend_mix, depth_draw_never, fog_disabled;
#include "res://shaders/greve_ciel.gdshaderinc"
uniform float t0 = -100.0;
uniform float force = 1.0;
uniform vec2 sens = vec2(0.0);               // nul : couronne ; sinon jet couché dans ce sens
uniform float graine = 0.0;
varying vec3 w;
void vertex() {
	float u = UV.x, v = UV.y, couche = UV2.x, age = temps - t0, x = clamp(age / 0.7, 0.0, 1.0);
	float env = sin(PI * pow(x, 0.60));
	float H = mix(1.0, 2.2, clamp((force - 0.6) / 1.2, 0.0, 1.0));
	float n = textureLod(bruit, vec2(u * 3.0 + couche * 0.37 + graine, graine + 0.13), 0.0).b;
	float n2 = textureLod(bruit, vec2(u * 11.0 + couche * 0.11, graine * 3.0 + 0.6), 0.0).b;
	float langue = clamp((n - 0.5) * 1.4 + (n2 - 0.5) * 1.4 + 0.50, 0.08, 1.0);
	vec3 p;
	if (dot(sens, sens) < 0.01) {
		float a = u * TAU, h = H * 0.62 * env * langue * mix(0.6, 1.0, couche);
		float r = (0.35 + 0.40 * force) * mix(1.0, 0.6, couche) + age * (1.5 + force * 0.8) * mix(1.0, 0.5, couche) + v * v * h * 0.55;
		p = vec3(sin(a) * r, h * pow(v, 0.85), cos(a) * r);
	} else {
		float a = atan(sens.x, sens.y) + (u - 0.5) * mix(1.5, 0.8, couche), larg = sin(u * PI);
		float loin = (1.0 - exp(-age * 3.2)) * (1.8 + 1.6 * force) * (0.35 + 0.85 * langue) * larg;
		float r = 0.25 + loin * pow(v, 0.8) * (0.45 + 1.1 * n2);
		p = vec3(sin(a) * r, H * 0.40 * env * sin(v * PI * 0.78) * larg * (0.3 + langue), cos(a) * r);
	}
	VERTEX = p;
	w = (MODEL_MATRIX * vec4(p, 1.0)).xyz;
}
void fragment() {
	float u = UV.x, v = UV.y, age = temps - t0;
	// rongée par un bruit fin : des mailles d'eau, jamais une feuille pleine
	float n = textureLod(bruit, vec2(u * 19.0 + graine, v * 0.9 - age * 1.6 + UV2.x * 0.4), 0.5).b;
	float m = textureLod(bruit, vec2(u * 47.0, v * 1.8 - age * 3.4 + graine), 1.0).b;
	float trame = n * 0.5 + m * 0.5;
	float seuil = 0.13 + v * 0.36 + smoothstep(0.24, 0.65, age) * 0.35;
	float corps = smoothstep(seuil, seuil + 0.16, trame);
	float alpha = 0.30 * corps * (1.0 - smoothstep(0.20, 0.66, age)) * (1.0 - smoothstep(0.25, 0.85, v));      // la pointe s'évanouit : ni dents ni feuille
	alpha *= smoothstep(3.5, 7.0, distance(CAMERA_POSITION_WORLD, w));
	if (alpha < 0.01) discard;
	vec3 vue = normalize(CAMERA_POSITION_WORLD - w);
	float contre = pow(max(dot(-vue, vec3(0.0, 0.0, -1.0)), 0.0), 3.0);
	float bord = smoothstep(0.17, 0.0, trame - seuil) * smoothstep(0.1, 0.6, v);          // seuls les bords prennent la lumière, à contre-jour
	ALBEDO = (mix(vec3(0.020, 0.028, 0.021), vec3(0.115, 0.160, 0.125), smoothstep(0.1, 0.7, v) * contre) + vec3(0.18, 0.23, 0.18) * bord * (0.12 + 0.88 * contre)) * mix(1.0, 0.75, humeur);
	ALPHA = alpha;
}
