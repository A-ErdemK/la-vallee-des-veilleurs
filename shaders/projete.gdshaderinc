// une marque posée sur tout ce que la boîte contient (terre, dalles, brins d'herbe) : on retrouve le point vu à partir de la profondeur de l'image
uniform sampler2D prof_ : hint_depth_texture, repeat_disable, filter_nearest;
uniform vec4 elle = vec4(0.0, -999.0, 0.0, 1.0);                          // celle qui frappe, et son rayon : la marque passe sous elle, jamais dessus
vec3 vu_(vec2 ecran, mat4 ip, mat4 iv) { vec4 v = ip * vec4(ecran * 2.0 - 1.0, textureLod(prof_, ecran, 0.0).x, 1.0); return (iv * vec4(v.xyz / v.w, 1.0)).xyz; }
bool corps_(vec3 w, float marge) { return length(w.xz - joueur.xz) < marge && w.y > joueur.y + 0.02 && w.y < joueur.y + 2.4 || length(w.xz - elle.xz) < elle.w && w.y > elle.y + 0.10; }
