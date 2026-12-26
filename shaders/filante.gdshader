shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, shadows_disabled, fog_disabled, depth_draw_never;
// étoile filante : tête vive, traîne effilée
uniform float force = 0.0;
void fragment() { float x = UV.x, v = abs(UV.y * 2.0 - 1.0), l = mix(0.05, 0.9, x * x); float a = smoothstep(l, 0.0, v) * pow(x, 2.2) * smoothstep(1.0, 0.985, x); ALBEDO = mix(vec3(0.55, 0.70, 1.0), vec3(1.0, 0.96, 0.85), x) * a * force * 3.2; }
