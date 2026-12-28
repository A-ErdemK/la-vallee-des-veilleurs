class_name Sac extends Control
## L'équipement du veilleur : une lame en main, deux ou trois artefacts sur lui. Tout se gagne : les gardiens laissent les leurs, la vallée cache les autres.
const ARMES := [
	{"nom": "La Crosse", "dit": "L'outil des veilleurs. Elle n'a jamais été faite pour se battre.", "art": "Garder appuyé, puis lâcher : la grande roue", "vit": 1.0, "force": 1.0, "cout": 1.0, "poids": 1.0},
	{"nom": "Rosée", "dit": "Une lame si fine que l'eau y glisse sans la mouiller.", "art": "Garder appuyé, puis lâcher : traverser l'adversaire d'un trait", "vit": 1.22, "force": 0.85, "cout": 0.70, "poids": 0.7},
	{"nom": "Basalte", "dit": "Taillée dans la pierre noire des sommets. On ne la lève pas pour rien.", "art": "Garder appuyé, puis lâcher : fendre le sol, une onde brise la garde", "vit": 0.86, "force": 1.40, "cout": 1.35, "poids": 1.8},
	{"nom": "Dernière Braise", "dit": "Son tranchant n'a jamais refroidi.", "art": "Cinq coups embrasent l'adversaire. Le coup retenu en vaut trois", "vit": 1.0, "force": 0.92, "cout": 1.0, "poids": 1.0}]
const OBJETS := [
	{"nom": "Anneau d'amarre", "dit": "Il a retenu toutes les barques, sauf la dernière.", "fait": "Endurance : + 35", "ou": 0},
	{"nom": "Dent de faux", "dit": "Un éclat d'acier, encore vert d'herbe.", "fait": "Dégâts : + 15 %", "ou": 0},
	{"nom": "Battant de cloche", "dit": "Il ne sonne plus que pour toi.", "fait": "Contrer rend un demi PV et de l'endurance", "ou": 0},
	{"nom": "Cendre tiède", "dit": "Ce qu'il reste d'un feu. Et ce n'est pas rien.", "fait": "Un soin de plus", "ou": 0},
	{"nom": "Dernière chandelle", "dit": "Elle a tenu jusqu'au bout de la ronde.", "fait": "PV : + 2", "ou": 0},
	{"nom": "Œil de pierre", "dit": "Trois petits veilleurs réveillés te l'ont confié.", "fait": "Esquiver coûte un tiers d'endurance en moins", "ou": 1},
	{"nom": "Sève de crosse", "dit": "Trois arbres rallumés, une goutte chacun.", "fait": "Chaque soin rend moitié plus", "ou": 1},
	{"nom": "Bocal de lucioles", "dit": "Douze lueurs qui refusent de dormir.", "fait": "Le souffle des formes revient plus vite", "ou": 1}]
const DONS := {0: ["a0", "l1"], 1: ["a1", "l2"], 2: ["a2"], 3: ["a3", "l3"], 4: ["a4"]}      # ce que laisse le premier gardien battu, le deuxième...
const CREME := Color("f6ead2"); const OR := Color("ffb45a"); const NUIT := Color("120c1a")
var jeu: Node; var ui: Node; var a_moi: Array = []; var portes: Array = []; var lames: Array = [0]; var arme := 0; var cases: Array[Button] = []; var choisi := "l0"; var veille_t := 1.0
var l_nom: Label; var l_dit: Label; var l_fait: Label; var l_places: Label; var l_geste: Label; var grand: Control; var stats: Control; var don: Control; var don_c := ""
# ---- Ce que ça change
var trempe := 0; const TREMPE := 10; var l_trempe: Label
func tremper() -> bool:                                                   # chaque gardien battu durcit la lame : + 5 % à chaque fois
	if trempe >= TREMPE: return false
	trempe += 1; return true
func porte(k: int) -> bool: return portes.has(k)
func places() -> int: return 3 if jeu.combat.rang() >= 3 else 2
func pv_max() -> float: return 7.0 if porte(4) else 5.0
func soins_max() -> int: return 4 if porte(3) else 3
func soin() -> float: return 3.0 if porte(6) else 2.0
func endu_max() -> float: return 135.0 if porte(0) else 100.0
func force() -> float: return float(ARMES[arme].force) * (1.15 if porte(1) else 1.0) * (1.0 + 0.05 * trempe)
func poids() -> float: return float(ARMES[arme].poids)
func vit() -> float: return float(ARMES[arme].vit)
func cout(n: int) -> float: return 26.0 * (0.66 if porte(5) else 1.0) if n == 0 else float({1: 13.0, 2: 13.0, 3: 18.0, 4: 18.0, 5: 25.0, 6: 32.0, 21: 14.0, 22: 13.0, 23: 14.0, 25: 12.0, 26: 15.0, 27: 20.0, 28: 12.0}.get(n, 13.0)) * float(ARMES[arme].cout)
func appliquer() -> void:
	var c: Node = jeu.combat; c.vie_m = pv_max(); c.soins_m = soins_max(); c.vie = minf(c.vie, c.vie_m); c.gorgees = mini(c.gorgees, c.soins_m); jeu.j.endu_m = endu_max(); jeu.j.endu = minf(jeu.j.endu, jeu.j.endu_m); jeu.j.prendre_arme(arme)
func garder() -> Dictionary: return {"a": a_moi, "p": portes, "l": lames, "arme": arme, "t": trempe}
func reprendre(d: Dictionary, battus: int) -> void:
	if d.is_empty():                                                       # une partie d'avant l'équipement : on lui rend ce que ses gardiens auraient laissé
		trempe = battus; for i in battus: for x: String in DONS.get(i, []): _ajouter(x)
	else:
		for x in d.get("a", []): if int(x) >= 0 and int(x) < OBJETS.size() and not a_moi.has(int(x)): a_moi.append(int(x))
		for x in d.get("l", []): if int(x) >= 0 and int(x) < ARMES.size() and not lames.has(int(x)): lames.append(int(x))
		for x in d.get("p", []): if a_moi.has(int(x)) and portes.size() < places() and not portes.has(int(x)): portes.append(int(x))
		trempe = clampi(int(d.get("t", 0)), 0, TREMPE); if lames.has(int(d.get("arme", 0))): arme = int(d.arme)
	appliquer(); jeu.combat.vie = pv_max(); jeu.combat.gorgees = soins_max(); jeu.j.endu = endu_max()
func _ajouter(x: String) -> bool:
	var k := x.substr(1).to_int(); var l := a_moi if x[0] == "a" else lames; if l.has(k): return false
	l.append(k); if x[0] == "a" and portes.size() < places(): portes.append(k)      # une place libre : il le porte tout de suite
	return true
func recevoir(l: Array, attend := 0.0) -> void:
	var neufs := l.filter(func(x: String) -> bool: return _ajouter(x)); if neufs.is_empty(): return
	appliquer(); jeu._sauver(); if attend > 0.0: await get_tree().create_timer(attend, false).timeout
	for x: String in neufs:
		while jeu.etat != "jeu": await get_tree().create_timer(0.3, false).timeout
		await _montrer(x)
	if not jeu.vus.has("sac_dit"): jeu.vus["sac_dit"] = true; ui.conseiller(["#sac", "choisir ta lame et tes artefacts"], 7.0)
func guerrier(n: int, attend := 5.2) -> void: recevoir(DONS.get(n, []), attend)
func _process(dt: float) -> void:
	if don.visible: don.queue_redraw()
	if visible: stats.queue_redraw(); grand.queue_redraw(); for c in cases: c.queue_redraw()
	if not jeu.pret or jeu.etat != "jeu" or jeu.combat.actif(): return
	veille_t -= dt; if veille_t > 0.0: return
	veille_t = 1.0
	if not a_moi.has(5) and jeu.petits.ordre.size() >= 3: recevoir(["a5"], 2.5)
	elif not a_moi.has(6) and jeu.crosses.ordre.size() >= 3: recevoir(["a6"], 2.5)
	elif not a_moi.has(7) and jeu.lucioles.pris() >= 12: recevoir(["a7"], 1.0)
# ---- L'écran
func preparer(jeu_: Node, ui_: Node) -> void:
	jeu = jeu_; ui = ui_; process_mode = Node.PROCESS_MODE_ALWAYS; ui.racine.add_child(self); set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); visible = false
	don = Control.new(); ui.racine.add_child(don); don.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT); don.visible = false; don.mouse_filter = Control.MOUSE_FILTER_IGNORE; don.draw.connect(_dessiner_don)
	var f := ColorRect.new(); f.color = Color(0.055, 0.040, 0.095, 0.93); add_child(f); f.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_mot("Équipement", 88, Vector2(170, 84), true); _mot("Lames", 46, Vector2(170, 236), true); _mot("Artefacts", 46, Vector2(170, 506), true); l_trempe = _mot("", 28, Vector2(330, 252), false, 0.6); l_places = _mot("", 28, Vector2(420, 522), false, 0.6)
	for i in ARMES.size(): _case("l%d" % i, Vector2(170 + i * 176, 312))
	for i in OBJETS.size(): _case("a%d" % i, Vector2(170 + (i % 4) * 176, 582 + (i / 4) * 176))
	grand = Control.new(); add_child(grand); grand.position = Vector2(1130, 250); grand.mouse_filter = Control.MOUSE_FILTER_IGNORE; grand.draw.connect(func() -> void: if _a(choisi): _icone(grand, choisi, Vector2.ZERO, 2.5))
	l_nom = _mot("", 66, Vector2(1010, 378), true); l_dit = _mot("", 34, Vector2(1010, 474), false, 0.72, 740); l_fait = _mot("", 36, Vector2(1010, 574), false, 1.0, 740); l_fait.label_settings.font_color = OR
	l_geste = _mot("", 30, Vector2(1010, 684), false, 0.6, 740)
	stats = Control.new(); add_child(stats); stats.position = Vector2(1010, 770); stats.mouse_filter = Control.MOUSE_FILTER_IGNORE; stats.draw.connect(_dessiner_stats)
func _mot(t: String, s: int, p: Vector2, ti := false, a := 1.0, l := 0.0) -> Label:
	var x: Label = ui._label(t, ui.titre_f if ti else ui.texte_f, s, Color(CREME, a), false); add_child(x); x.position = p; if l > 0.0: x.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; x.custom_minimum_size.x = l; x.size.x = l
	return x
func _case(c: String, p: Vector2) -> void:
	var b := Button.new(); for s in ["normal", "hover", "pressed", "focus"]: b.add_theme_stylebox_override(s, StyleBoxEmpty.new())
	add_child(b); b.position = p; b.size = Vector2(156, 156); b.set_meta("c", c); cases.append(b); b.mouse_entered.connect(b.grab_focus); b.focus_entered.connect(func() -> void: choisi = c; _dire()); b.pressed.connect(func() -> void: _equiper(c)); b.draw.connect(func() -> void: _dessiner_case(b, c))
func _a(c: String) -> bool: return (a_moi if c[0] == "a" else lames).has(c.substr(1).to_int())
func _porte(c: String) -> bool: return portes.has(c.substr(1).to_int()) if c[0] == "a" else arme == c.substr(1).to_int()
func _equiper(c: String) -> void:
	var k := c.substr(1).to_int(); if not _a(c): jeu.so.jouer("eteint", 0.35, 1.7); return
	if c[0] == "l": arme = k
	elif portes.has(k): portes.erase(k)
	elif portes.size() < places(): portes.append(k)
	else: portes.pop_front(); portes.append(k)                              # plus de place : le plus ancien retourne au sac
	jeu.so.jouer("clac" if c[0] == "l" else "luciole", 0.6, 1.0, 0.0); appliquer(); _dire()
func _dire() -> void:
	var k := choisi.substr(1).to_int(); l_trempe.text = "Trempe %d sur %d" % [trempe, TREMPE] if trempe > 0 else ""; l_places.text = "%d portés sur %d" % [portes.size(), places()]
	if not _a(choisi):
		l_nom.text = "…"; l_dit.text = "Un gardien le garde encore." if choisi[0] == "l" or int(OBJETS[k].ou) == 0 else "Quelque part dans la vallée."; l_fait.text = ""; l_geste.text = ""; return
	var d: Dictionary = ARMES[k] if choisi[0] == "l" else OBJETS[k]; l_nom.text = d.nom; l_dit.text = d.dit; l_fait.text = d.art if choisi[0] == "l" else d.fait
	l_geste.text = ("En main" if choisi[0] == "l" else "Porté. Appuie pour le retirer") if _porte(choisi) else ("Appuie pour la prendre en main" if choisi[0] == "l" else "Appuie pour le porter")
func ouvrir(o: bool) -> void:
	visible = o; if not o: return
	_dire(); for b in cases: if b.get_meta("c") == "l%d" % arme: b.grab_focus()
func _input(e: InputEvent) -> void:
	if not visible: return
	if e.is_action_pressed("sac") or e.is_action_pressed("pause") or e is InputEventJoypadButton and (e as InputEventJoypadButton).button_index == JOY_BUTTON_B and e.is_pressed(): get_viewport().set_input_as_handled(); jeu._sac(false)
func _dessiner_case(b: Button, c: String) -> void:
	var o := Vector2(78, 72); var sur := b.has_focus(); var t := Time.get_ticks_msec() * 0.003; b.draw_circle(o, 66.0, Color(0.16, 0.11, 0.20, 0.55), true, -1.0, true)
	if _porte(c): b.draw_circle(o, 66.0, Color(1.0, 0.55, 0.22, 0.13), true, -1.0, true); b.draw_arc(o, 66.0, 0, TAU, 64, Color(OR, 0.9), 3.0, true)
	if sur: b.draw_arc(o, 73.0 + sin(t) * 1.5, t * 0.4, t * 0.4 + TAU * 0.86, 64, CREME, 2.5, true)
	if _a(c): _icone(b, c, o, 1.12 if sur else 1.0)
	else: b.draw_circle(o, 4.0, Color(CREME, 0.28), true, -1.0, true)
	if _porte(c): ui._flamme(b, o + Vector2(0, 70), 9.0, Color("ff8a3c"), true); ui._flamme(b, o + Vector2(0, 73), 4.0, Color("fff0c0"), true)
func _dessiner_stats() -> void:                                            # ce que tu as, et ce que l'objet choisi changerait
	var av := [pv_max(), float(soins_max()), endu_max(), force() * 100.0, vit() * 100.0, poids() * 100.0]; var ap := av.duplicate(); var k := choisi.substr(1).to_int()
	if _a(choisi):
		var p0 := portes.duplicate(); var a0 := arme
		if choisi[0] == "l": arme = k
		elif not portes.has(k):
			if portes.size() >= places(): portes.pop_front()
			portes.append(k)
		ap = [pv_max(), float(soins_max()), endu_max(), force() * 100.0, vit() * 100.0, poids() * 100.0]; portes = p0; arme = a0
	for i in 6:
		var y := i * 42.0; var plein: float = [8.0, 5.0, 150.0, 175.0, 140.0, 200.0][i] * (1.5 if i == 3 else 1.0); var f: Font = ui.texte_f; stats.draw_string(f, Vector2(0, y + 11), ["PV", "Soins", "Endurance", "Dégâts", "Vitesse", "Poids des coups"][i], HORIZONTAL_ALIGNMENT_LEFT, -1, 30, Color(CREME, 0.8))
		var u: float = av[i]; var v: float = ap[i]; stats.draw_rect(Rect2(220, y - 2, 380, 8), Color(CREME, 0.10)); stats.draw_rect(Rect2(220, y - 2, 380 * minf(u, v) / plein, 8), Color(CREME, 0.75))
		if absf(u - v) > 0.01: stats.draw_rect(Rect2(220 + 380 * minf(u, v) / plein, y - 2, 380 * absf(u - v) / plein, 8), OR if v > u else Color("8c3a3a"))
		stats.draw_string(f, Vector2(622, y + 11), ("%d" % roundi(v)) + (" %" if i > 2 else ""), HORIZONTAL_ALIGNMENT_LEFT, -1, 30, CREME if absf(u - v) < 0.01 else (OR if v > u else Color("d77a6a")))
# ---- Ce qu'on vient de trouver : l'objet, son nom, ce qu'il fait. Rien derrière.
func _montrer(x: String) -> void:
	don_c = x; don.modulate.a = 0.0; don.visible = true; jeu.so.jouer("luciole", 0.9, 0.75, 0.0); jeu.so.jouer("rallume", 0.45, 1.5, 0.0)
	var w := don.create_tween(); w.tween_property(don, "modulate:a", 1.0, 0.4); w.tween_interval(4.2); w.tween_property(don, "modulate:a", 0.0, 0.5); await w.finished; don.visible = false
func _dessiner_don() -> void:
	var k := don_c.substr(1).to_int(); var d: Dictionary = ARMES[k] if don_c[0] == "l" else OBJETS[k]; var large_t: float = maxf(ui.texte_f.get_string_size("Nouvelle lame" if don_c[0] == "l" else d.fait, HORIZONTAL_ALIGNMENT_LEFT, -1, 30).x, ui.titre_f.get_string_size(d.nom, HORIZONTAL_ALIGNMENT_LEFT, -1, 48).x)
	var o := Vector2(-maxf(560.0, 92.0 + large_t + 60.0), 210); _icone(don, don_c, o, 1.35)      # un texte long pousse l'annonce vers la gauche : jamais coupé par le bord
	for l: Array in [[ui.titre_f, d.nom, Vector2(92, 4), 48, CREME], [ui.texte_f, "Nouvelle lame" if don_c[0] == "l" else d.fait, Vector2(92, 44), 30, OR]]: don.draw_string_outline(l[0], o + l[2], l[1], HORIZONTAL_ALIGNMENT_LEFT, -1, l[3], 9, Color(0.03, 0.03, 0.03, 0.75)); don.draw_string(l[0], o + l[2], l[1], HORIZONTAL_ALIGNMENT_LEFT, -1, l[3], l[4])
# ---- Les dessins, à l'encre et au feu
func _pl(ci: CanvasItem, l: Array, c: Color, o: Vector2, k: float) -> void:
	var p := PackedVector2Array(); for v: Vector2 in l: p.append(o + v * k)
	var q := p.duplicate(); q.append(p[0]); ci.draw_polyline(q, NUIT, 5.0 * k, true); ci.draw_colored_polygon(p, c)
func _tr(ci: CanvasItem, l: Array, c: Color, e: float, o: Vector2, k: float) -> void:
	var p := PackedVector2Array(); for v: Vector2 in l: p.append(o + v * k)
	ci.draw_polyline(p, NUIT, (e + 5.0) * k, true); ci.draw_polyline(p, c, e * k, true)
func _rond(ci: CanvasItem, v: Vector2, r: float, c: Color, o: Vector2, k: float, bord := true) -> void:
	if bord: ci.draw_circle(o + v * k, (r + 2.5) * k, NUIT, true, -1.0, true)
	ci.draw_circle(o + v * k, r * k, c, true, -1.0, true)
func _lueur(ci: CanvasItem, v: Vector2, r: float, c: Color, o: Vector2, k: float) -> void: for i in 5: ci.draw_circle(o + v * k, r * k * (1.0 - i * 0.18), Color(c, 0.07), true, -1.0, true)
func _flam(ci: CanvasItem, v: Vector2, s: float, o: Vector2, k: float) -> void: _lueur(ci, v, s * 2.6, OR, o, k); ui._flamme(ci, o + v * k, s * k, Color("ff8a3c"), true); ui._flamme(ci, o + (v + Vector2(0, s * 0.3)) * k, s * 0.5 * k, Color("fff0c0"), true)
func _lame(ci: CanvasItem, larg: float, acier: Color, fil: Color, manche: Color, garde: Color, o: Vector2, k: float) -> void:      # un sabre en biais : le dos, le fil, la garde, la tresse
	var h := []; var b := []; var f := []
	for i in 13:
		var u := i / 12.0; var c := Vector2(-14, 18).lerp(Vector2(46, -44), u) + Vector2(-0.7, -0.7) * 9.0 * sin(u * PI); var n := Vector2(0.72, 0.70); var e := larg * (1.0 if u < 0.86 else (1.0 - u) / 0.14); h.append(c - n * larg * 0.5); b.push_front(c + n * (e - larg * 0.5)); f.append(c + n * (e - larg * 0.5))
	_pl(ci, h + b, acier, o, k); var p := PackedVector2Array(); for v: Vector2 in f: p.append(o + v * k)
	ci.draw_polyline(p, fil, 2.2 * k, true); _tr(ci, [Vector2(-17, 21), Vector2(-46, 47)], manche, 8.0, o, k)
	for i in 5: var c := Vector2(-21, 24.5).lerp(Vector2(-43, 44.5), i / 4.0); ci.draw_line(o + (c + Vector2(-3, -3)) * k, o + (c + Vector2(3, 3)) * k, Color(NUIT, 0.75), 1.8 * k, true)
	_tr(ci, [Vector2(-23, 11), Vector2(-8, 27)], garde, 5.0, o, k)
func _arc(v: Vector2, r: float, a: float, b: float) -> Array:
	var l := []; for i in 25: var x := lerpf(a, b, i / 24.0); l.append(v + Vector2(cos(x), sin(x)) * r)
	return l
func _icone(ci: CanvasItem, c: String, o: Vector2, k: float) -> void:
	var acier := Color("cfd5dc"); var bronze := Color("b98a4a"); var arc := _arc
	match c:
		"l0": _tr(ci, [Vector2(-40, 46), Vector2(20, -20)], Color("7a4a2c"), 5.0, o, k); _tr(ci, arc.call(Vector2(27, -31), 14.0, PI * 0.72, PI * 2.25), acier, 5.0, o, k); _flam(ci, Vector2(27, -28), 6.0, o, k)
		"l1": _lame(ci, 7.0, Color("dfe8ee"), Color("ffffff"), Color("3f6d78"), Color("9fc4cc"), o, k)
		"l2": _lame(ci, 15.0, Color("4a4753"), Color("b9b4c4"), Color("5a3a2a"), Color("8c8794"), o, k)
		"l3": _lueur(ci, Vector2(18, -16), 34.0, Color("ff6a24"), o, k); _lame(ci, 9.0, Color("3a2a30"), Color("ff8a3c"), Color("8a2c2a"), bronze, o, k)
		"a0": _tr(ci, arc.call(Vector2(0, -4), 27.0, 0.0, TAU), bronze, 9.0, o, k); _tr(ci, arc.call(Vector2(-1, -5), 29.0, PI * 1.05, PI * 1.6), Color("f0cf86"), 2.0, o, k); _tr(ci, [Vector2(-9, 13), Vector2(8, 32)], Color("d8c49a"), 8.0, o, k); _tr(ci, [Vector2(9, 13), Vector2(-8, 32)], Color("c9b184"), 8.0, o, k); _tr(ci, [Vector2(-8, 32), Vector2(-14, 46)], Color("c9b184"), 6.0, o, k); _tr(ci, [Vector2(8, 32), Vector2(15, 44)], Color("d8c49a"), 6.0, o, k)
		"a1":
			var l: Array = arc.call(Vector2(-6, 14), 44.0, -PI * 0.93, -PI * 0.10); var l2: Array = arc.call(Vector2(-8, 22), 38.0, -PI * 0.12, -PI * 0.90); _pl(ci, l + l2, acier, o, k); _tr(ci, [Vector2(-46, 6), Vector2(-36, 34)], Color("6d6a3c"), 7.0, o, k)
		"a2": _tr(ci, arc.call(Vector2(0, -36), 8.0, 0.0, TAU), bronze, 4.0, o, k); _pl(ci, [Vector2(-4, -27), Vector2(4, -27), Vector2(8, 14), Vector2(-8, 14)], bronze, o, k); _rond(ci, Vector2(0, 26), 17.0, Color("c99a56"), o, k); _rond(ci, Vector2(-5, 20), 5.0, Color("f0cf86"), o, k, false)
		"a3":
			_lueur(ci, Vector2(0, -4), 32.0, Color("ff7a3c"), o, k); _pl(ci, [Vector2(-22, 2), Vector2(-10, -14), Vector2(4, -20), Vector2(16, -8), Vector2(24, 2)], Color("8d8790"), o, k)
			for v: Vector2 in [Vector2(-6, -5), Vector2(7, -9), Vector2(1, 0)]: _rond(ci, v, 3.4, Color("ff9a4a"), o, k, false)
			_pl(ci, [Vector2(-38, 0), Vector2(38, 0), Vector2(28, 22), Vector2(12, 32), Vector2(-12, 32), Vector2(-28, 22)], Color("55505e"), o, k); _tr(ci, [Vector2(-38, 1), Vector2(38, 1)], Color("9a94a4"), 4.0, o, k)
		"a4": _pl(ci, [Vector2(-14, -8), Vector2(-4, -13), Vector2(14, -8), Vector2(15, 36), Vector2(-15, 36)], Color("ead9b8"), o, k); _tr(ci, [Vector2(-8, -8), Vector2(-9, 12)], Color("fff4dc"), 4.0, o, k); _pl(ci, [Vector2(-28, 35), Vector2(28, 35), Vector2(20, 44), Vector2(-20, 44)], bronze, o, k); _tr(ci, [Vector2(0, -10), Vector2(1, -18)], Color("3a2420"), 2.0, o, k); _flam(ci, Vector2(1, -28), 11.0, o, k)
		"a5":
			var l := []; for i in 29: var x := i * TAU / 28.0; l.append(Vector2(cos(x) * 42.0, sin(x) * 24.0 * (0.55 + 0.45 * absf(sin(x)))))
			_pl(ci, l.slice(0, 28), Color("8f8a86"), o, k); _rond(ci, Vector2.ZERO, 14.0, Color("e0a24a"), o, k); _rond(ci, Vector2.ZERO, 6.0, Color("2a1a18"), o, k, false); _rond(ci, Vector2(-5, -6), 3.0, Color("fff4dc"), o, k, false); _tr(ci, [Vector2(-34, -20), Vector2(-12, -30), Vector2(14, -30), Vector2(35, -19)], Color("6f8a4a"), 5.0, o, k)
		"a6":
			var l := []; for i in 28: var x := i * TAU / 28.0; var y := -cos(x); l.append(Vector2(sin(x) * 27.0 * (0.5 + 0.5 * smoothstep(-1.0, 0.45, y)) * (1.0 if y > -0.93 else 0.2), 8.0 + y * (27.0 if y > 0.0 else 50.0)))
			_lueur(ci, Vector2(0, 10), 40.0, OR, o, k); _pl(ci, l, Color("e58a2c"), o, k); _rond(ci, Vector2(3, 15), 14.0, Color("f7b04a"), o, k, false); _rond(ci, Vector2(-8, 4), 4.5, Color("fff0c0"), o, k, false)
		"a7":
			_pl(ci, [Vector2(-18, -24), Vector2(18, -24), Vector2(28, -10), Vector2(28, 34), Vector2(20, 42), Vector2(-20, 42), Vector2(-28, 34), Vector2(-28, -10)], Color("34505a"), o, k); _pl(ci, [Vector2(-19, -37), Vector2(19, -37), Vector2(19, -25), Vector2(-19, -25)], Color("8a5a34"), o, k)
			for i in 5: var v: Vector2 = [Vector2(-12, 20), Vector2(10, 28), Vector2(2, 2), Vector2(15, 8), Vector2(-14, -4)][i]; v += Vector2(sin(Time.get_ticks_msec() * 0.0012 + i * 2.0), cos(Time.get_ticks_msec() * 0.0015 + i)) * 3.0; _lueur(ci, v, 13.0, Color("ffe07a"), o, k); _rond(ci, v, 3.4, Color("fff2b0"), o, k, false)
			_tr(ci, [Vector2(-20, -4), Vector2(-20, 26)], Color("a9ccd2"), 2.5, o, k)
