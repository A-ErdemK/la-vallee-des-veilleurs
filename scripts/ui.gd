class_name Interface extends CanvasLayer
## Tout l'affichage : titre, conseils, compteur des feux, pause. Dessiné par le code, sans image.
signal action(nom: String)
const CREME := Color("fbeedb"); const ORANGE := Color("ffab5e"); const NUIT := Color("131211")
var titre_f: FontFile = load("res://polices/Marcellus-Regular.ttf"); var texte_f: FontFile = load("res://polices/AlegreyaSans-Medium.ttf")
var racine := Control.new(); var titre := Control.new(); var invite := HBoxContainer.new(); var conseil := HBoxContainer.new(); var phrase := Label.new(); var feux := Control.new(); var compte := Label.new(); var bandes: Array[ColorRect] = []; var voile := ColorRect.new(); var pause := Control.new(); var fin := Control.new(); var elans := Control.new()
var allumes := 0; var pulsation := 0.0; var reste := 0.0; var nb_elans := 0; var max_elans := 0; var vol := 0.0; var _tw := {}

static func adoucir(ls: LabelSettings, force := 1.0) -> LabelSettings:                # une ombre qui s'éteint par couches : le texte se lit partout, sans contour
	ls.shadow_size = 0; ls.shadow_color = Color.TRANSPARENT; ls.outline_size = 0; while ls.stacked_shadow_count > 0: ls.remove_stacked_shadow(0)
	var t := ls.font_size / 34.0
	for x: Array in [[30.0, 0.050], [23.0, 0.065], [16.0, 0.085], [10.0, 0.12], [5.0, 0.20]]: ls.add_stacked_shadow(); var i := ls.stacked_shadow_count - 1; ls.set_stacked_shadow_outline_size(i, int(x[0] * minf(t, 2.2))); ls.set_stacked_shadow_color(i, Color(0.02, 0.02, 0.025, minf(0.9, x[1] * force))); ls.set_stacked_shadow_offset(i, Vector2(0, 1.5 * t))
	return ls
func _label(t: String, f: Font, s: int, c := CREME, ombre := true) -> Label:
	var l := Label.new(); l.text = t; var r := LabelSettings.new(); r.font = f; r.font_size = s; r.font_color = c
	if ombre: adoucir(r)
	l.label_settings = r; l.mouse_filter = Control.MOUSE_FILTER_IGNORE; return l
func _plein(c: Control) -> Control: c.set_anchors_preset(Control.PRESET_FULL_RECT); c.mouse_filter = Control.MOUSE_FILTER_IGNORE; return c
static func _t(k: Key) -> String: return OS.get_keycode_string(DisplayServer.keyboard_get_label_from_physical(k))
static func nom(a: String) -> String:
	if a == "sortir" and not Touches.manette: a = "photo"
	if a != "deplacer" and (Touches.choix_m if Touches.manette else Touches.choix).has(a): return Touches.dire(Touches.code(a, Touches.manette))
	if Touches.manette: return Touches.bouton(a)
	if a == "deplacer":
		var s := ""
		for k in ["avance", "gauche", "recule", "droite"]: var n := Touches.dire(Touches.code(k, false)); s += n if n.length() < 2 else " " + n + " "
		return s.strip_edges()
	return {"saute": "Espace", "sprint": "Maj", "roule": "Ctrl", "frappe": "Clic gauche", "forme": "Clic droit", "agir": _t(KEY_E), "vent": _t(KEY_F), "vise": _t(KEY_Q), "boire": _t(KEY_R), "sac": "Tab", "photo": _t(KEY_P), "nuit": _t(KEY_E), "jour": _t(KEY_Q), "cache": _t(KEY_H), "flou": _t(KEY_F), "cadre": _t(KEY_C), "teinte": _t(KEY_G), "heros": _t(KEY_J), "penche_g": _t(KEY_Z), "penche_d": _t(KEY_X), "clic": "Clic", "molette": "Molette", "souris": "Souris", "pause": "Échap", "sortir": _t(KEY_P)}.get(a, a)
var aide_t: Label; const AIDE_T := "Choisis une ligne pour changer sa touche."; const PAS := {"avance": "pour avancer", "gauche": "pour aller à gauche", "recule": "pour reculer", "droite": "pour aller à droite"}
var attente_t: Array = []; var cap_t: PanelContainer; var pris_t: Array = []
func demander_touche(a: String, b: Button) -> void:                       # la touche s'efface et attend la prochaine
	if a == "deplacer" and Touches.manette: aide_t.text = "Le stick gauche sert toujours à marcher."; return
	attente_t = ["avance", "gauche", "recule", "droite"] if a == "deplacer" else [a]; pris_t.clear(); cap_t = b.get_meta("cle"); _inviter_t()
func _inviter_t() -> void: (cap_t.get_child(0) as Label).text = "…"; aide_t.text = "Appuie sur la touche %s. %s pour annuler." % [PAS.get(attente_t[0], "voulue"), nom("pause")]; aide_t.label_settings.font_color = ORANGE
func _fin_t(t := AIDE_T) -> void:
	attente_t.clear(); aide_t.text = t; aide_t.label_settings.font_color = Color(CREME, 0.55); for n in get_tree().get_nodes_in_group("touche"): _habiller(n)
func _prendre(e: InputEvent) -> void:
	if e is InputEventKey and e.physical_keycode == KEY_ESCAPE or e is InputEventJoypadButton and e.button_index == JOY_BUTTON_START: if e.is_pressed(): _fin_t(); return
	var c := Touches.lire(e); if c == "" or (c.left(1) in ["b", "x"]) != Touches.manette or c in pris_t: return
	if e is InputEventKey and e.physical_keycode in [KEY_F11, KEY_META]: return
	Touches.changer(attente_t.pop_front(), c); pris_t.append(c)
	if attente_t.is_empty(): _fin_t("C'est noté.")
	else: _inviter_t()
func _input(e: InputEvent) -> void:                                       # clavier ou manette : toutes les touches affichées suivent aussitôt
	if not attente_t.is_empty():
		if not e is InputEventMouseMotion: _prendre(e); get_viewport().set_input_as_handled()
		return
	if Touches.regarder(e): for n in get_tree().get_nodes_in_group("touche"): _habiller(n)
func _habiller(p: PanelContainer) -> void:
	(p.get_child(0) as Label).text = nom(p.get_meta("a")); (p.get_theme_stylebox("panel") as StyleBoxFlat).set_corner_radius_all(24 if Touches.manette else 3)
func _cle(a: String) -> PanelContainer: var p := _touche(nom(a)); p.set_meta("a", a); p.add_to_group("touche"); _habiller(p); return p
func _touche(t: String) -> PanelContainer:
	var p := PanelContainer.new(); var s := StyleBoxFlat.new(); s.bg_color = Color(0.045, 0.043, 0.042, 0.78); s.set_corner_radius_all(3); s.content_margin_left = 12; s.content_margin_right = 12; s.content_margin_top = 1; s.content_margin_bottom = 3; s.set_border_width_all(2); s.border_color = Color(0.80, 0.70, 0.52, 0.62)
	p.add_theme_stylebox_override("panel", s); p.add_child(_label(t, texte_f, 30, Color("eadcbf"), false)); p.size_flags_vertical = Control.SIZE_SHRINK_CENTER; return p
func _ligne(b: HBoxContainer, morceaux: Array) -> void:                    # « [saute] Texte » : les touches sont entre crochets
	for c in b.get_children(): b.remove_child(c); c.queue_free()
	for m in morceaux: b.add_child(_cle(m.substr(1)) if m.begins_with("#") else _label(m, texte_f, 38))
	if b == conseil and chez_lui:                                          # face à un géant : deux lignes courtes sous les fioles, jamais sur son visage
		for c in b.get_children(): if c is Label and (c as Label).text.length() > 20: var l: Label = c; l.label_settings = l.label_settings.duplicate(); l.label_settings.font_size = 34; l.text = _couper(l.text, 34, 500.0); l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
func _couper(t: String, corps: int, large: float) -> String:                # des lignes de même longueur, coupées aux espaces : jamais un mot seul, jamais « surprends- / le »
	var tout := texte_f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, corps).x; var but := tout / ceilf(tout / large) * 1.10; var r := ""; var li := ""
	for mot in t.replace(" :", "\u00a0:").replace(" !", "\u00a0!").replace(" ?", "\u00a0?").split(" "):
		var es := (li + " " + mot).strip_edges()
		if li != "" and texte_f.get_string_size(es, HORIZONTAL_ALIGNMENT_LEFT, -1, corps).x > but: r += li + "\n"; li = mot
		else: li = es
	return r + li
func fondu(n: CanvasItem, a: float, d := 0.5) -> Tween:
	if _tw.has(n): (_tw[n] as Tween).kill()
	if a > 0.0: n.visible = true
	var t := create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS); t.tween_property(n, "modulate:a", a, d); _tw[n] = t
	if a <= 0.0: t.tween_callback(func() -> void: n.visible = false)
	return t

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS; add_child(_plein(racine))
	for i in 2:
		var b := ColorRect.new(); b.color = Color.BLACK; b.mouse_filter = Control.MOUSE_FILTER_IGNORE; racine.add_child(b); b.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE if i == 0 else Control.PRESET_BOTTOM_WIDE); bandes.append(b)
	racine.add_child(_plein(titre)); var v := VBoxContainer.new(); titre.add_child(v); v.set_anchors_and_offsets_preset(Control.PRESET_CENTER_LEFT); v.offset_left = 130; v.offset_top = -330; v.add_theme_constant_override("separation", -6)
	v.add_child(_label("La Vallée", titre_f, 132)); v.add_child(_label("des Veilleurs", titre_f, 132)); var es := Control.new(); es.custom_minimum_size.y = 34; v.add_child(es); accroche = _label("Le soir tombe. Rallume les cinq grands feux.", texte_f, 38); v.add_child(accroche); var e2 := Control.new(); e2.custom_minimum_size.y = 40; v.add_child(e2); var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 14); _ligne(h, ["#saute", "pour commencer"]); v.add_child(h); relance = h; var h2 := HBoxContainer.new(); h2.add_theme_constant_override("separation", 14); h2.modulate.a = 0.72; _ligne(h2, ["#pause", "réglages   ", "#vent", "droit à la tour"]); v.add_child(_espace(26)); v.add_child(h2)
	for x in [[invite, -210.0], [conseil, -120.0]]:
		var b: HBoxContainer = x[0]; racine.add_child(b); b.alignment = BoxContainer.ALIGNMENT_CENTER; b.add_theme_constant_override("separation", 12); b.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE); b.offset_top = x[1]; b.offset_bottom = x[1] + 60.0; b.modulate.a = 0.0; b.visible = false; b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var ls := LabelSettings.new(); ls.font = titre_f; ls.font_size = 42; ls.font_color = CREME; adoucir(ls, 1.5); phrase.label_settings = ls; phrase.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; phrase.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; racine.add_child(phrase); phrase.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE); phrase.offset_left = 110; phrase.offset_right = -110; phrase.offset_top = -290; phrase.offset_bottom = -200; phrase.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM; phrase.grow_vertical = Control.GROW_DIRECTION_BEGIN; phrase.modulate.a = 0.0
	racine.add_child(feux); feux.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP); feux.offset_top = 50; feux.offset_bottom = 50; feux.modulate.a = 0.0; feux.draw.connect(_dessine_feux); but_t = _label("", titre_f, 34); feux.add_child(but_t); but_t.size = Vector2(1500, 60); but_t.position = Vector2(-750, 34); but_t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; but_s = _label("", texte_f, 26, Color(CREME, 0.75)); feux.add_child(but_s); but_s.size = Vector2(1500, 44); but_s.position = Vector2(-750, 84); but_s.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; for x: Label in [but_t, but_s]: adoucir(x.label_settings, 1.5)
	var cs := LabelSettings.new(); cs.font = texte_f; cs.font_size = 34; cs.font_color = Color("ffe2a8"); adoucir(cs); compte.label_settings = cs; racine.add_child(compte); compte.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT); compte.offset_left = -330; compte.offset_right = -60; compte.offset_top = 44; compte.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT; compte.modulate.a = 0.0
	racine.add_child(elans); elans.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM); elans.offset_top = -60; elans.offset_bottom = -60; elans.modulate.a = 0.0; elans.draw.connect(_dessine_elans)
	racine.add_child(_plein(fin)); fin.visible = false; fin.modulate.a = 0.0
	voile.color = Color("0b0a0a"); racine.add_child(_plein(voile)); var ch := _label("Le jour se lève sur la vallée…" if au_matin else "Le soir tombe sur la vallée…", titre_f, 44, Color(CREME, 0.8)); voile.add_child(ch); ch.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); ch.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; ch.vertical_alignment = VERTICAL_ALIGNMENT_CENTER; veil.set_anchors_and_offsets_preset(Control.PRESET_CENTER); veil.position.y = 96.0; veil.mouse_filter = Control.MOUSE_FILTER_IGNORE; voile.add_child(veil); veil.draw.connect(func() -> void: _flamme(veil, Vector2.ZERO, 22.0, Color(CREME, 0.30), false); _flamme(veil, Vector2(0, 22.0 * 0.8 * (1.0 - bati)), 22.0 * bati, ORANGE, true); _flamme(veil, Vector2(0, 22.0 * 0.8 - 9.0 * bati), 10.0 * bati, Color("fff0c0"), true)); _pause()

var veil := Control.new(); var bati := 0.02                               # sous le rideau, une petite flamme prend à mesure que la vallée se construit
func rideau_nu() -> void:
	for c in voile.get_children(): c.visible = false      # le texte du chargement ne revient pas aux chutes
func charge(k: float) -> void: bati = k; veil.queue_redraw()
func _flamme(c: Control, p: Vector2, s: float, col: Color, plein: bool) -> void:
	var pts := PackedVector2Array(); for i in 25: var a := i * TAU / 24; var y := -cos(a); var x := sin(a) * (0.62 if y > 0 else 0.62 * pow(1.0 + y * 0.92, 0.8)); pts.append(p + Vector2(x, y * (1.25 if y < 0 else 0.8)) * s)
	if plein: c.draw_colored_polygon(pts.slice(0, 24), col)
	else: c.draw_polyline(pts, col, 2.5, true)
func _dessine_feux() -> void:
	for i in 5:
		var p := Vector2((i - 2) * 58.0, 0)
		if i < allumes: feux.draw_circle(p, 25, Color(ORANGE, 0.18)); _flamme(feux, p, 15.0 * (1.0 + (pulsation * 0.6 if i == allumes - 1 else 0.0)), ORANGE, true); _flamme(feux, p + Vector2(0, 4), 7.0, Color("fff0c0"), true)
		else: _flamme(feux, p, 13.0, Color(CREME, 0.65), false)
func _dessine_elans() -> void:
	for i in max_elans: var p := Vector2((i - (max_elans - 1) / 2.0) * 30.0, 0); elans.draw_circle(p, 9, Color(0.03, 0.03, 0.03, 0.45)); elans.draw_circle(p, 6.5 if i < nb_elans else 3.0, ORANGE if i < nb_elans else Color(CREME, 0.5))
	if rendu > 0.0 and nb_elans > 0: var q := Vector2((nb_elans - 1 - (max_elans - 1) / 2.0) * 30.0, 0); elans.draw_arc(q, 9.0 + 16.0 * (1.0 - rendu), 0.0, TAU, 28, Color("ffe2a0", rendu), 3.0 * rendu + 0.5, true)
var rendu := 0.0
func elan_rendu() -> void: rendu = 1.0; create_tween().tween_property(self, "rendu", 0.0, 0.6).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)      # un anneau dit que l'élan est revenu
var but_t: Label; var but_s: Label; var but_p: Label
static func le_but(n: int, fini := false) -> String:                      # toujours la même réponse à « je dois faire quoi ? »
	return "La vallée est sauvée. Elle est à toi." if fini else "Monte à la tour et bats le Premier Veilleur." if n >= 5 else "Le Premier Veilleur a soufflé les cinq feux de la vallée.\nRallume-les, bats leurs gardiens, puis monte à la tour." if n == 0 else "Rallume les feux et bats leurs gardiens : %d sur 5." % n
var chez_lui := false
func montrer_feux(n: int, d := 6.0, fini := false) -> void:
	if chez_lui: allumes = n; return                                          # chez un gardien, seul le combat a droit à l'image
	but_t.text = le_but(n, fini); but_s.position.y = 134.0 if "\n" in but_t.text else 84.0; but_s.text = "" if fini else "%s : demander son chemin au vent" % nom("vent"); allumes = n; pulsation = 1.0; feux.visible = true; fondu(feux, 1.0); reste = d
func conseiller(m: Array, d := 7.0) -> void: _ligne(conseil, m); fondu(conseil, 1.0); _cons += 1; var moi := _cons; await get_tree().create_timer(d, false).timeout; if moi == _cons and conseil.modulate.a > 0.5: fondu(conseil, 0.0)
func chez_un_gardien(o: bool) -> void:                                     # face à un géant : sa barre prend le bas, sa voix passe au-dessus, et les conseils se rangent sous nos propres barres
	chez_lui = o; if o and reste > 0.0: reste = 0.0; fondu(feux, 0.0, 0.3)
	phrase.offset_top = -104.0 if o else -290.0; phrase.offset_bottom = -30.0 if o else -200.0
	if o: conseil.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT); conseil.offset_left = 66.0; conseil.offset_top = 150.0; conseil.offset_bottom = 230.0; conseil.alignment = BoxContainer.ALIGNMENT_BEGIN
	else: conseil.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE); conseil.offset_top = -120.0; conseil.offset_bottom = -60.0; conseil.alignment = BoxContainer.ALIGNMENT_CENTER
func demander(m: Array) -> void: _ligne(invite, m); fondu(invite, 1.0, 0.2)
func ne_plus_demander() -> void: fondu(invite, 0.0, 0.2)
var so: Sons
func dire(t: String, d := 5.0) -> void:                                # une phrase dite reste affichée au moins le temps de sa voix
	phrase.text = t
	if so: var dv := so.parler(t) + 0.3; d = maxf(d, dv) if d > 2.0 else minf(maxf(d, dv), 2.4)      # au combat, le texte n'attend pas la fin de la voix
	fondu(phrase, 1.0, 1.0 if d > 2.5 else 0.35); _dit += 1; var moi := _dit; await get_tree().create_timer(d, false).timeout; if moi == _dit: fondu(phrase, 0.0, 1.2 if d > 2.5 else 0.4)
var _bandeau: Control; var _dit := 0; var _cons := 0
func forme(rang: String, nom_: String, titre_ := "") -> void:              # le nom d'une forme : une étincelle passe, les lettres s'allument, puis partent en braises. Aucun fond.
	if _bandeau and is_instance_valid(_bandeau): _bandeau.queue_free()
	var don := titre_ != ""; var corps := 90 if don else 84; var police := FontVariation.new(); police.base_font = titre_f; police.spacing_glyph = 9 if don else 5
	var mot := nom_.to_upper(); var la := police.get_string_size(mot, HORIZONTAL_ALIGNMENT_LEFT, -1, corps).x; var ha := corps * 1.3
	var c := Control.new(); _bandeau = c; racine.add_child(c); c.mouse_filter = Control.MOUSE_FILTER_IGNORE; c.set_anchors_preset(Control.PRESET_BOTTOM_LEFT); c.offset_left = 90; c.offset_top = (-500 if don else -400) if phrase.modulate.a < 0.1 else (-640 if don else -560); c.size = Vector2(la, ha + 90.0); c.rotation = 0.0 if don else -0.04
	var om := TextureRect.new(); var gd := Gradient.new(); gd.set_color(0, Color(0.03, 0.028, 0.026, 0.30)); gd.set_color(1, Color(0.03, 0.028, 0.026, 0.0)); gd.add_point(0.5, Color(0.03, 0.028, 0.026, 0.12)); var g2 := GradientTexture2D.new(); g2.gradient = gd; g2.fill = GradientTexture2D.FILL_RADIAL; g2.fill_from = Vector2(0.5, 0.5); g2.fill_to = Vector2(1.0, 0.5); g2.width = 128; g2.height = 128
	om.texture = g2; om.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; om.stretch_mode = TextureRect.STRETCH_SCALE; om.mouse_filter = Control.MOUSE_FILTER_IGNORE; om.position = Vector2(-la * 0.25, -110); om.size = Vector2(la * 1.5, ha + 270.0); om.modulate.a = 0.0; c.add_child(om)      # une pénombre sans bord : on la sent, on ne la voit pas
	var a := _label(titre_ if don else rang, texte_f, 46 if don else 38, Color("ffdca8")); a.position = Vector2(4, 0); a.modulate.a = 0.0; c.add_child(a)
	var b := _label(mot, police, corps, CREME); b.position = Vector2(0, 44); c.add_child(b)
	var mb := ShaderMaterial.new(); mb.shader = Monde.sh("nom_feu"); mb.set_shader_parameter("large", la); mb.set_shader_parameter("haut", ha); b.material = mb
	var f := ColorRect.new(); f.size = Vector2(la * 1.12, 60); f.position = Vector2(-10, 44.0 + ha - 30.0); f.mouse_filter = Control.MOUSE_FILTER_IGNORE; var mf := ShaderMaterial.new(); mf.shader = Monde.sh("fil_feu"); f.material = mf; c.add_child(f)
	var e := CPUParticles2D.new(); e.amount = 110 if don else 60; e.lifetime = 0.9; e.local_coords = false; e.direction = Vector2(-0.3, -1); e.spread = 50.0; e.gravity = Vector2(30, -70); e.initial_velocity_min = 25.0; e.initial_velocity_max = 130.0; e.texture = _rond(8, Color.WHITE); e.scale_amount_min = 0.15; e.scale_amount_max = 0.5; e.color = Color("ffb050")
	var ec := Curve.new(); ec.add_point(Vector2(0, 1)); ec.add_point(Vector2(1, 0)); e.scale_amount_curve = ec; e.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE; e.emission_rect_extents = Vector2(3, 6); e.position = Vector2(0, 44.0 + ha); c.add_child(e)
	var va := func(x: float) -> void: mb.set_shader_parameter("pose", x); mf.set_shader_parameter("pose", x); e.position.x = la * minf(x, 1.0)
	var vd := func(x: float) -> void: mb.set_shader_parameter("parti", x); mf.set_shader_parameter("parti", x)
	var du := 0.75 if don else 0.20; var d := 3.1 if don else 1.25; var ds := 1.0 if don else 0.5
	var t := c.create_tween().set_parallel(); t.tween_method(va, 0.0, 1.6, du * 1.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT); t.tween_property(om, "modulate:a", 1.0, du); t.tween_property(a, "modulate:a", 1.0, 0.3 if don else 0.1).set_delay(du * 0.5); t.tween_callback(func() -> void: e.emitting = false).set_delay(du)
	t.tween_callback(func() -> void: e.position = Vector2(la * 0.5, 44.0 + ha * 0.6); e.emission_rect_extents = Vector2(la * 0.5, ha * 0.25); e.emitting = true).set_delay(d); t.tween_method(vd, 0.0, 1.0, ds).set_delay(d); t.tween_property(a, "modulate:a", 0.0, ds * 0.6).set_delay(d); t.tween_property(om, "modulate:a", 0.0, ds).set_delay(d); t.tween_callback(func() -> void: e.emitting = false).set_delay(d + ds * 0.8)
	t.chain().tween_interval(0.9); t.chain().tween_callback(c.queue_free)
func encrer(k: float) -> void:                                           # pendant l'image d'encre, le nom est dessiné avec elle
	if _bandeau == null or not is_instance_valid(_bandeau): return
	for x: CanvasItem in _bandeau.get_children():
		var ma := x.material as ShaderMaterial
		if x is Label and ma: ma.set_shader_parameter("encre", k)
		else: x.visible = k < 0.5
func surnom(t: String, d: float) -> void:                                 # sous le nom d'un grand adversaire : une ligne nue, qui respire, sans boîte
	_cons += 1; fondu(conseil, 0.0, 0.15); var l := _label(t, texte_f, 44, CREME); l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; racine.add_child(l); l.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE); l.offset_top = -215; l.offset_bottom = -145; l.modulate.a = 0.0; l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var w := l.create_tween(); w.tween_property(l, "modulate:a", 1.0, 0.35).set_delay(0.45); w.tween_property(l, "modulate:a", 0.0, 0.35).set_delay(d); w.tween_callback(l.queue_free)
func cinema(oui: bool) -> void:
	if oui: fondu(conseil, 0.0, 0.3)
	phrase.offset_top = -80.0 if oui else -325.0; phrase.offset_bottom = -8.0 if oui else -240.0      # au cinéma, la voix se lit dans la bande noire : rien ne passe sur l'image
	for i in 2: create_tween().tween_property(bandes[i], "custom_minimum_size:y" if i == 0 else "offset_top", (88.0 if oui else 0.0) if i == 0 else (-88.0 if oui else 0.0), 0.8).set_trans(Tween.TRANS_SINE)
func noter(t: String) -> void: compte.text = t; compte.visible = true; fondu(compte, 1.0, 0.2); await get_tree().create_timer(4.0).timeout; if compte.text == t: fondu(compte, 0.0, 0.8)
func compter(n: int, t: int) -> void: compte.text = "%d / %d lucioles" % [n, t]; compte.visible = true; fondu(compte, 1.0, 0.2); await get_tree().create_timer(3.0).timeout; if compte.text.begins_with(str(n) + " "): fondu(compte, 0.0, 0.8)
var accroche: Label; var relance: HBoxContainer; var au_matin := false
func se_souvenir(n: int, fini: bool) -> void:                            # le titre dit où l'on en est
	if n == 0 and not fini: return
	accroche.text = "Le jour est levé. La vallée est à toi." if fini else ["", "Un feu brûle. Il en reste quatre.", "Deux feux brûlent. Il en reste trois.", "Trois feux brûlent. Il en reste deux.", "Quatre feux brûlent. Il en reste un.", "Les cinq feux brûlent. La tour attend."][n]
	for c in relance.get_children(): c.queue_free()
	_ligne(relance, ["#saute", "pour reprendre"])
func montrer_fin(temps: String, lu: String) -> void:
	for c in fin.get_children(): c.queue_free()
	var om := TextureRect.new(); var gd := Gradient.new(); gd.set_color(0, Color(0.03, 0.028, 0.026, 0.72)); gd.set_color(1, Color(0.03, 0.028, 0.026, 0.0)); var gx := GradientTexture2D.new(); gx.gradient = gd; gx.width = 256; gx.height = 4; om.texture = gx; om.stretch_mode = TextureRect.STRETCH_SCALE; om.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; fin.add_child(om); om.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); om.anchor_right = 0.55      # l'ombre d'un côté : le texte se lit sur n'importe quel matin
	var v := VBoxContainer.new(); fin.add_child(v); v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); v.offset_left = 130; v.alignment = BoxContainer.ALIGNMENT_CENTER; v.add_theme_constant_override("separation", 8)      # à gauche : la tour reste visible
	var fl := Control.new(); fl.custom_minimum_size = Vector2(300, 70); fl.draw.connect(func() -> void: for i in 5: _flamme(fl, Vector2(22 + i * 52, 40), 17.0, Color("ff8a3c"), true); _flamme(fl, Vector2(22 + i * 52, 45), 8.5, Color("ffe2a8"), true)); v.add_child(fl)      # les cinq feux
	for x in [["La vallée\nveille à nouveau", titre_f, 96], [temps, texte_f, 40], [lu, texte_f, 32]]: if x[0] != "": var l := _label(x[0], x[1], x[2]); l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT; v.add_child(l)
	var es := Control.new(); es.custom_minimum_size.y = 18; v.add_child(es); var mer: Array[Label] = []
	for x in [["Merci d'avoir veillé avec nous.", texte_f, 36], ["By Erdem K", titre_f, 30], ["Voix : elevenlabs.io", texte_f, 22]]: var l := _label(x[0], x[1], x[2]); l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT; l.modulate.a = 0.0; v.add_child(l); mer.append(l)
	fondu(fin, 1.0, 2.0); var w := create_tween(); w.tween_interval(4.0); for l in mer: w.tween_property(l, "modulate:a", 1.0 if l != mer[-1] else 0.75, 1.4)

func _bouton(t: String, a: String) -> Button:
	var b := Button.new(); b.text = t; b.alignment = HORIZONTAL_ALIGNMENT_LEFT; b.add_theme_font_override("font", titre_f); b.add_theme_font_size_override("font_size", 44)
	for s in ["normal", "hover", "pressed", "focus"]: b.add_theme_stylebox_override(s, StyleBoxEmpty.new())
	b.add_theme_color_override("font_color", Color(CREME, 0.75)); b.add_theme_color_override("font_hover_color", ORANGE); b.add_theme_color_override("font_focus_color", ORANGE); b.add_theme_color_override("font_pressed_color", CREME); b.pressed.connect(func() -> void: action.emit(a)); b.mouse_entered.connect(b.grab_focus); return b
func _ligne_r(t: String) -> HBoxContainer: var h := HBoxContainer.new(); h.custom_minimum_size.y = 46; h.add_theme_constant_override("separation", 26); var l := _label(t, texte_f, 32, Color(CREME, 0.85), false); l.custom_minimum_size.x = 230; h.add_child(l); return h
func _suivre(c: Control, l: Label) -> void:                              # la ligne choisie s'éclaire
	c.focus_entered.connect(func() -> void: l.label_settings.font_color = ORANGE); c.focus_exited.connect(func() -> void: l.label_settings.font_color = Color(CREME, 0.85)); if not c.mouse_entered.is_connected(c.grab_focus): c.mouse_entered.connect(c.grab_focus)
func _rond(r: int, c: Color) -> ImageTexture:
	var im := Image.create(r * 2, r * 2, false, Image.FORMAT_RGBA8)
	for y in r * 2: for x in r * 2: im.set_pixel(x, y, Color(c, clampf(r - 1.0 - Vector2(x + 0.5 - r, y + 0.5 - r).length(), 0.0, 1.0)))
	return ImageTexture.create_from_image(im)
func _reglage(t: String, a: String, v: float) -> HBoxContainer:
	var h := _ligne_r(t); var s := HSlider.new(); s.min_value = 0.0; s.max_value = 1.0; s.step = 0.05; s.value = v; s.custom_minimum_size = Vector2(300, 40); s.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	for x in [["slider", Color(CREME, 0.22)], ["grabber_area", ORANGE], ["grabber_area_highlight", ORANGE]]: var b := StyleBoxFlat.new(); b.bg_color = x[1]; b.set_corner_radius_all(4); b.content_margin_top = 4; b.content_margin_bottom = 4; s.add_theme_stylebox_override(x[0], b)
	s.add_theme_stylebox_override("focus", StyleBoxEmpty.new()); s.add_theme_icon_override("grabber", _rond(11, CREME)); s.add_theme_icon_override("grabber_highlight", _rond(14, Color("fff3d8")))
	var pc := _label("", texte_f, 28, Color(CREME, 0.6), false); pc.custom_minimum_size.x = 70; var dit := func(x: float) -> void: pc.text = "%d %%" % roundi(x * 100.0)
	dit.call(v); s.value_changed.connect(func(x: float) -> void: dit.call(x); action.emit("%s:%f" % [a, x])); s.name = a; s.set_meta("dit", dit); h.add_child(s); h.add_child(pc); _suivre(s, h.get_child(0)); return h
func _choix(t: String, a: String) -> HBoxContainer:
	var h := _ligne_r(t); var b := _bouton("", a); b.add_theme_font_override("font", texte_f); b.add_theme_font_size_override("font_size", 32); b.custom_minimum_size.x = 300; b.size_flags_vertical = Control.SIZE_SHRINK_CENTER; h.add_child(b); regl[a] = b; _suivre(b, h.get_child(0)); return h
func _espace(h: float) -> Control: var c := Control.new(); c.custom_minimum_size.y = h; return c
var en_visite := false
func _refaire() -> String: return "Quitter la visite" if en_visite else "Tout recommencer"
var regl := {}; var bilan := VBoxContainer.new(); var veilles := Control.new(); var braise := Control.new(); var braise_p := Vector2.ZERO; var sur := 0.0; var recom: Button
func _pause() -> void:                                                   # à gauche ce qu'on peut faire, à droite où on en est
	racine.add_child(pause); pause.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); pause.visible = false; var f := TextureRect.new(); var g := Gradient.new(); g.set_color(0, Color(0.032, 0.030, 0.029, 0.95)); g.set_color(1, Color(0.032, 0.030, 0.029, 0.90)); g.add_point(0.5, Color(0.035, 0.033, 0.031, 0.80)); var gt := GradientTexture2D.new(); gt.gradient = g; gt.width = 256; gt.height = 4; f.texture = gt; f.stretch_mode = TextureRect.STRETCH_SCALE; f.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; pause.add_child(f); f.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var v := VBoxContainer.new(); pause.add_child(v); v.set_anchors_and_offsets_preset(Control.PRESET_LEFT_WIDE); v.offset_left = 170; v.offset_right = 900; v.alignment = BoxContainer.ALIGNMENT_CENTER; v.add_theme_constant_override("separation", 4)
	entete = _label("Pause", titre_f, 92, CREME, false); v.add_child(entete); v.add_child(_espace(16)); regl["reprendre"] = _bouton("Reprendre", "reprendre"); v.add_child(regl["reprendre"]); bphoto = _bouton("Mode photo", "photo"); v.add_child(bphoto); bsac = _bouton("Équipement", "sac"); v.add_child(bsac); v.move_child(bsac, bphoto.get_index()); v.add_child(_espace(10))
	for x in [["Musique", "musique", 0.8], ["Bruitages", "effets", 0.8], ["Voix", "voix", 0.9], ["Regard", "souris", 0.5], ["Secousses", "secousse", 1.0], ["Effets de vitesse", "vitesse", 1.0]]: regl[x[1]] = _reglage(x[0], x[1], x[2]); v.add_child(regl[x[1]])
	for x in [["Regard inversé", "inverse"], ["Image", "qualite"], ["Plein écran", "ecran"], ["Éclairs", "eclats"], ["Combats", "combats"], ["Textes", "grand"], ["Langue des voix", "japonais"]]: v.add_child(_choix(x[0], x[1]))
	v.add_child(_espace(10)); recom = _bouton(_refaire(), "recommencer?"); v.add_child(recom); v.add_child(_bouton("Quitter", "quitter"))
	for c in recom.pressed.get_connections(): recom.pressed.disconnect(c.callable)
	recom.pressed.connect(func() -> void:                                # deux appuis : on n'efface pas une partie par accident
		if sur > 0.0 or en_visite: action.emit("recommencer")
		else: sur = 4.0; recom.text = "Tout effacer ? Appuie encore")
	var d := VBoxContainer.new(); pause.add_child(d); d.set_anchors_and_offsets_preset(Control.PRESET_RIGHT_WIDE); d.offset_left = -800; d.offset_right = -150; d.alignment = BoxContainer.ALIGNMENT_CENTER; d.add_theme_constant_override("separation", 10)
	d.add_child(_label("Ton but", titre_f, 52, CREME, false)); but_p = _label("", texte_f, 34, CREME, false); but_p.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; but_p.custom_minimum_size.x = 640; d.add_child(but_p); veilles.custom_minimum_size.y = 84; veilles.draw.connect(func() -> void: for i in 5: _flamme(veilles, Vector2(20 + i * 56.0, 42), 17.0, ORANGE if i < allumes else Color(CREME, 0.5), i < allumes); if i < allumes: _flamme(veilles, Vector2(20 + i * 56.0, 47), 8.0, Color("fff0c0"), true)); d.add_child(veilles); bilan.add_theme_constant_override("separation", 2); d.add_child(bilan); d.add_child(_espace(34)); d.add_child(_label("Commandes", titre_f, 52, CREME, false)); d.add_child(_espace(4))
	aide_t = _label(AIDE_T, texte_f, 26, Color(CREME, 0.55), false); d.add_child(aide_t)
	for x in [["deplacer", "marcher"], ["saute", "sauter, maintenir pour planer"], ["sprint", "courir"], ["roule", "rouler, élan en plein vol"], ["frappe", "frapper : enchaîner, tenir, ou en sautant"], ["forme", "lancer une forme de feu"], ["vise", "fixer un adversaire"], ["boire", "te soigner en combat"], ["sac", "ouvrir ton équipement"], ["agir", "allumer un feu"], ["vent", "demander son chemin au vent"], ["photo", "photo"]]:
		var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 20); var z := HBoxContainer.new(); z.custom_minimum_size.x = 176; var to := _cle(x[0]); (to.get_child(0) as Label).label_settings.font_size = 26; z.add_child(to); h.add_child(z)
		var b := _bouton(x[1], "touche:" + x[0]); b.add_theme_font_override("font", texte_f); b.add_theme_font_size_override("font_size", 32); b.add_theme_color_override("font_color", Color(CREME, 0.85)); h.add_child(b); d.add_child(h); b.set_meta("cle", to)
	var orig := _bouton("Touches d'origine", "touches"); orig.add_theme_font_override("font", texte_f); orig.add_theme_font_size_override("font_size", 28); d.add_child(_espace(2)); d.add_child(orig)
	colonnes = [v, d]
	pause.add_child(braise); braise.mouse_filter = Control.MOUSE_FILTER_IGNORE; braise.draw.connect(func() -> void: var s := 13.0 + sin(Time.get_ticks_msec() * 0.011) * 1.2; _flamme(braise, Vector2.ZERO, s, ORANGE, true); _flamme(braise, Vector2(0, 4), s * 0.45, Color("fff0c0"), true))
var entete: Label; var bphoto: Button; var bsac: Button; var grand := false; var ouverte := false
func grossir() -> void: get_window().content_scale_factor = 1.25 if grand and not ouverte else 1.0      # « Textes : grands » : tout ce qu'on lit en jouant, le menu garde sa taille
var colonnes: Array[VBoxContainer] = []
func _tenir_dans() -> void:                                               # le menu tient toujours en entier dans l'écran, quel que soit le nombre de lignes
	var ec := pause.get_viewport_rect().size.y
	for c in colonnes: var h := c.get_combined_minimum_size().y; var k := minf(1.0, (ec - 70.0) / h); c.scale = Vector2.ONE * k; c.size.y = maxf(h, ec); c.position.y = (ec - c.size.y * k) * 0.5
func ouvrir_pause(o: bool, lignes: Array = [], au_titre := false, vide := false) -> void:
	if o: entete.text = "Réglages" if au_titre else "Pause"; (regl["reprendre"] as Button).text = "Retour" if au_titre else "Reprendre"; bphoto.visible = not au_titre; bsac.visible = not au_titre; recom.visible = not vide
	feux.visible = not o; for c in [conseil, invite, phrase]: c.scale = Vector2.ZERO if o else Vector2.ONE            # rien derrière le menu
	sur = 0.0; recom.text = _refaire(); if not attente_t.is_empty() or o: _fin_t()
	ouverte = o; grossir()
	if not o: fondu(pause, 0.0, 0.15); return
	for c in bilan.get_children(): bilan.remove_child(c); c.queue_free()
	for l in lignes: bilan.add_child(_label(l, texte_f, 34, Color(CREME, 0.85), false))
	_tenir_dans(); pause.modulate.a = 0.0; fondu(pause, 1.0, 0.18); veilles.queue_redraw(); for c in [feux, elans, conseil, invite, compte]: c.self_modulate.a = 1.0
	(regl["reprendre"] as Button).grab_focus(); braise_p = Vector2.ZERO
func _process(dt: float) -> void:
	if pause.visible:
		if sur > 0.0: sur -= dt; if sur <= 0.0: recom.text = _refaire()
		var c := get_viewport().gui_get_focus_owner()
		if c and pause.is_ancestor_of(c): var li: Control = c.get_parent() if c.get_parent() is HBoxContainer else c; var p := li.global_position + Vector2(-34, li.size.y * 0.5); braise_p = p if braise_p == Vector2.ZERO else braise_p.lerp(p, 1.0 - exp(-22.0 * dt)); braise.global_position = braise_p; braise.queue_redraw()
	pulsation = maxf(0.0, pulsation - dt); feux.queue_redraw(); elans.queue_redraw(); elans.modulate.a = move_toward(elans.modulate.a, vol, dt * 4.0)
	if reste > 0.0: reste -= dt; if reste <= 0.0: fondu(feux, 0.0, 1.0)
	if titre.visible: titre.modulate.a = minf(titre.modulate.a, 1.0)
