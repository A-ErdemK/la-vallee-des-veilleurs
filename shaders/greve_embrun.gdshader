// Ce que la crête arrache : gouttes fines étirées (etire > 1) ou voile de brume rongé. Rien à moins de 3 m de l'œil.
shader_type spatial;
render_mode unshaded, cull_disabled, blend_mix, depth_draw_never;
uniform sampler2D bruit : filter_linear_mipmap, repeat_enable;
uniform float etire = 1.0;
varying flat float proche; varying flat float grain;
void vertex() {
	vec3 o = MODEL_MATRIX[3].xyz;
	vec3 axe = normalize(MODEL_MATRIX[1].xyz);
	float e = length(MODEL_MATRIX[0].xyz);
	vec3 vers = normalize(CAMERA_POSITION_WORLD - o);
	vec3 cote = normalize(etire > 1.0 ? cross(axe, vers) : cross(vec3(0.0, 1.0, 0.0), vers));
	vec3 haut = etire > 1.0 ? axe : cross(vers, cote);
	proche = smoothstep(3.0, 4.5, distance(CAMERA_POSITION_WORLD, o) - (etire > 1.0 ? 0.0 : e * 0.4));
	grain = fract(float(INSTANCE_ID) * 0.137);
	vec3 v = o + (cote * VERTEX.x + haut * VERTEX.y * etire) * e * step(0.001, proche);
	POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(v, 1.0);
}
void fragment() {
	float d = length(UV - 0.5) * 2.0;
	float a = smoothstep(1.0, 0.25, d);
	if (etire <= 1.0) a *= a * smoothstep(0.30, 0.68, textureLod(bruit, UV * 0.22 + grain, 1.0).b) * 1.8;
	ALBEDO = etire > 1.0 ? vec3(0.34, 0.46, 0.41) : vec3(0.22, 0.31, 0.27);
	ALPHA = clamp(a * COLOR.a * proche, 0.0, 1.0);
}
