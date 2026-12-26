class_name GrandTitre extends Control
## Le titre en plein jeu : au premier grand vol, sans jamais reprendre la main. Un trait de feu passe, les lettres prennent, puis tout se consume.
var pose := 0.0; var parti := 0.0; var mats: Array[ShaderMaterial] = []; var pts := PackedVector2Array()
static func jouer(jeu: Node) -> void: var t := GrandTitre.new(); jeu.ui.racine.add_child(t); t._lancer(jeu)
func _mot(t: String, f: Font, s: int, y: float, ecart: int, retard: float) -> void:
	var fv := FontVariation.new(); fv.base_font = f; fv.spacing_glyph = ecart; var l := Label.new(); var r := LabelSettings.new(); r.font = fv; r.font_size = s; r.font_color = Interface.CREME; r.shadow_color = Color(0.07, 0.04, 0.10, 0.42); r.shadow_size = int(10.0 + s * 0.13); r.shadow_offset = Vector2(0, s * 0.02); r.outline_size = int(3.0 + s * 0.010); r.outline_color = Color(0.09, 0.05, 0.12, 0.45)
	l.label_settings = r; l.text = t; l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; l.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(l); l.set_anchors_and_offsets_preset(Control.PRESET_CENTER); l.grow_horizontal = Control.GROW_DIRECTION_BOTH; l.offset_left = -900 + ecart * 0.5; l.offset_right = 900 + ecart * 0.5; l.offset_top = y; l.offset_bottom = y + s * 1.3
	var m := ShaderMaterial.new(); m.shader = load("res://shaders/titre.gdshader"); m.set_shader_parameter("retard", retard); m.set_shader_parameter("bords", Vector2(0.14, 0.86)); l.material = m; mats.append(m)
func _trait(w: float) -> void:                                            # une longue vague sous le mot, qui remonte et se referme en crosse
	for i in 90: var u := i / 89.0; pts.append(Vector2(lerpf(-790.0, 700.0, u), 150.0 + 26.0 * sin(u * 5.2 + 0.5) - 20.0 * u))
	var c := Vector2(712.0, 58.0)
	for i in range(1, 110): var u := i / 109.0; var a := PI * 0.5 - u * TAU * 1.32; var ra := lerpf(pts[89].y - c.y, 9.0, pow(u, 0.72)); pts.append(c + Vector2(cos(a) * ra * 1.0, sin(a) * ra))
	var l := Line2D.new(); l.points = pts; l.width = w; l.texture_mode = Line2D.LINE_TEXTURE_STRETCH; l.joint_mode = Line2D.LINE_JOINT_ROUND; var im := Image.create(2, 2, false, Image.FORMAT_RGBA8); im.fill(Color.WHITE); l.texture = ImageTexture.create_from_image(im)
	var cu := Curve.new(); for k in [[0.0, 0.05], [0.16, 0.65], [0.45, 1.0], [0.70, 0.74], [0.90, 0.50], [1.0, 0.30]]: cu.add_point(Vector2(k[0], k[1]))
	l.width_curve = cu; var m := ShaderMaterial.new(); m.shader = load("res://shaders/trait_titre.gdshader"); l.material = m; mats.append(m); var n := Control.new(); n.set_anchors_and_offsets_preset(Control.PRESET_CENTER); n.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(n); n.add_child(l); l.position.y = -202.0
func _lancer(jeu: Node) -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); mouse_filter = Control.MOUSE_FILTER_IGNORE; process_mode = Node.PROCESS_MODE_PAUSABLE; var ui: Interface = jeu.ui
	_trait(40.0); _mot("LA VALLÉE DES", ui.titre_f, 74, -388.0, 34, 0.20); _mot("VEILLEURS", ui.titre_f, 236, -318.0, 30, 0.0)
	for c in [ui.feux, ui.elans, ui.conseil, ui.compte]: c.self_modulate.a = 1.0; ui.fondu(c, 0.0, 0.3)
	ui.cinema(true); jeu.so.jouer("titre", 1.0, 1.0, 0.0); jeu.so.effacer(12.0, 1.2); var t := 0.0; var rendu := false
	while t < 7.4:
		if get_tree().paused: await get_tree().process_frame; continue
		t += get_process_delta_time(); pose = clampf((t - 0.92) / 0.95, 0.0, 1.0); pose = 1.0 - pow(1.0 - pose, 2.2); parti = clampf((t - 5.6) / 1.5, 0.0, 1.0)
		for m in mats: m.set_shader_parameter("pose", pose if t > 0.92 else -0.2); m.set_shader_parameter("parti", parti)
		var z := 1.0 + 0.030 * smoothstep(0.9, 7.4, t); scale = Vector2.ONE * z; pivot_offset = size * 0.5
		if t > 0.95 and t - get_process_delta_time() <= 0.95: jeu.j.secousse = maxf(jeu.j.secousse, 0.35); Touches.vibrer(0.5, 0.6, 0.4)
		if t > 5.9 and not rendu:
			rendu = true
			if jeu.etat != "cine": ui.cinema(false)
		await get_tree().process_frame
	queue_free()
