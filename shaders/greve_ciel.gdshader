shader_type sky;
render_mode use_half_res_pass;                                             // les nuages : calculés au quart des points
#include "res://shaders/greve_ciel.gdshaderinc"
void sky() {
	if (AT_CUBEMAP_PASS) COLOR = ciel_reflet(normalize(EYEDIR));
	else if (AT_HALF_RES_PASS) COLOR = ciel(normalize(EYEDIR), 1.0);
	else COLOR = HALF_RES_COLOR.rgb;
}
