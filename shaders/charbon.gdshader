shader_type spatial;
// Un bloc de charbon arraché au foyer : facettes noires et lourdes, le feu ne se voit que dans les cassures et par-dessous.
global uniform sampler2D bruit : filter_linear_mipmap, repeat_enable;
varying vec3 o; varying vec3 mo_;
void vertex() {
	o = VERTEX; vec3 d = normalize(VERTEX + 1e-4);
	float k = 1.0; k = min(k, 0.80 / max(0.001, dot(d, normalize(vec3(0.7, 0.5, 0.3))))); k = min(k, 0.74 / max(0.001, dot(d, normalize(vec3(-0.6, 0.2, 0.7)))));     // taillé comme une pierre : on rabote la boule par plans
	k = min(k, 0.78 / max(0.001, dot(d, normalize(vec3(-0.3, -0.8, -0.4))))); k = min(k, 0.72 / max(0.001, dot(d, normalize(vec3(0.4, -0.3, -0.8))))); k = min(k, 0.76 / max(0.001, dot(d, normalize(vec3(-0.5, 0.75, -0.4)))));
	VERTEX *= k * (0.97 + 0.12 * sin(VERTEX.x * 9.0 + VERTEX.z * 7.0)); mo_ = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}
void fragment() {
	vec3 n = normalize(cross(dFdx(VERTEX), dFdy(VERTEX))); NORMAL = dot(n, VIEW) < 0.0 ? -n : n;
	float g = texture(bruit, o.xy * 0.13 + o.z * 0.11).r, m = texture(bruit, o.zy * 0.10 + o.x * 0.12 + 0.4).g, v = 0.8 + 0.2 * sin(TIME * 6.0 + g * 9.0);
	float zone = smoothstep(0.46, 0.66, m), fente = smoothstep(0.050, 0.008, abs(g - 0.5)) * (0.25 + 0.75 * zone), chaud = smoothstep(0.16, 0.0, abs(g - 0.5)) * zone;
	ALBEDO = mix(vec3(0.022, 0.020, 0.020), vec3(0.075, 0.060, 0.052), m); ROUGHNESS = 0.94; SPECULAR = 0.12;
	EMISSION = (vec3(0.85, 0.13, 0.02) * chaud + vec3(2.6, 0.95, 0.20) * fente + vec3(0.035, 0.006, 0.002)) * v;
}
