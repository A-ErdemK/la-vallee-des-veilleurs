shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_always, cull_back, shadows_disabled, fog_disabled;
uniform float vie = 0.0;                                          // n'écrit que la profondeur : on ne voit pas les faces de derrière à travers le corps
void fragment() { if (vie < 0.35) discard; ALBEDO = vec3(0.0); ALPHA = 0.004; }
