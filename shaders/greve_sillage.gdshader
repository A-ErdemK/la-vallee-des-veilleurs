// Au sol sous la vague : devant, son reflet ; derrière, la vase trempée et des filets d'écume qui restent sur place.
shader_type spatial;
render_mode unshaded, cull_disabled, blend_mix, depth_draw_never;
uniform sampler2D bruit : filter_linear_mipmap, repeat_enable;
uniform float leve = 1.0;
uniform float humeur = 0.0;
uniform float temps = 0.0;
varying vec3 w; varying vec2 lo;
void vertex() { lo = VERTEX.xz; w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	float x = lo.x, z = lo.y;
	vec2 n = texture(bruit, w.xz * 0.21).gb - 0.5;
	float large = smoothstep(2.7, 1.1, abs(x) + n.x * 0.9);
	// le reflet : une bande sombre et, plus loin devant, le trait d'argent de la crête, qui tremble
	float zr = z + n.y * 0.55 - pow(abs(x) / 2.5, 2.0) * 0.6;
	float sombre = smoothstep(-2.5, -1.4, zr) * smoothstep(-0.55, -1.05, zr);
	float trait = exp(-pow((zr + 2.05) / 0.20, 2.0)) * smoothstep(0.35, 0.62, texture(bruit, vec2(x * 0.6, z * 2.2 - temps * 3.0)).b);
	// le sillage
	float trempe = smoothstep(0.9, 2.0, z) * (1.0 - smoothstep(3.0, 6.3, z + n.x * 2.0));
	float a = texture(bruit, w.xz * 0.37 + n * 0.12).g;
	float filets = smoothstep(0.86, 0.98, 1.0 - abs(a - 0.5) * 2.0) * trempe * smoothstep(5.0, 1.8, z);
	float al = max(max(sombre * 0.75, trempe * 0.62), 0.0) * large * leve;
	float clair = (trait * 0.80 + filets * 0.38) * large * leve;
	vec3 argent = vec3(0.34, 0.44, 0.39) * mix(1.0, 0.65, humeur);
	ALBEDO = mix(vec3(0.004, 0.008, 0.007), argent, clamp(clair / max(al + clair, 0.001), 0.0, 1.0));
	ALPHA = clamp(al + clair, 0.0, 0.85);
}
