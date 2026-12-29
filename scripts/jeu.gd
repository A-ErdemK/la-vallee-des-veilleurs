extends Node3D
## Le déroulé : titre, cinq feux, la grande lanterne, puis la vallée illuminée.
const PHRASES := ["« Ici, le premier veilleur attendait les voyageurs. »", "« Les barques rentraient à la lueur de l'îlot. »", "« D'ici, on voyait venir la neige trois jours avant. »", "« Quand le vent tournait, on chantait pour rester éveillé. »", "« On n'a jamais su qui a laissé mourir les feux. »"]
var m := Monde.new(); var j := Joueur.new(); var ui := Interface.new(); var so := Sons.new(); var feux: Array[Feu] = []; var lanterne: Feu; var lucioles: Luciole; var fil := Fil.new(); var cine := Camera3D.new()
var petales := Petales.new(); var etat := "titre"; var haut_t := 0.0; var heure := 0.0; var heure_but := 0.0; var temps := 0.0; var proche: Feu; var vus := {}; var lod0 := -1.0; var mode0 := 0; var opt := {"musique": 0.8, "effets": 0.8, "voix": 0.9, "souris": 0.5, "qualite": 0, "ecran": true, "secousse": 1.0, "vitesse": 1.0, "inverse": false, "eclats": true, "combats": true, "doux": false, "grand": false, "japonais": true}; var air: Air; var oiseau := Oiseau.new(); var souffle := Souffle.new(); var moments := Moments.new(); var petits := Petits.new(); var crosses := Crosses.new(); var epreuves := Epreuves.new(); var faune := Faune.new(); var grotte := Grotte.new(); var luret := Luret.new(); var souvenirs := Souvenirs.new(); var vol := Vol.new(); var echos := Echos.new(); var combat := Combat.new(); var pres_luret := false; var t_vent := 0.0; var mode_photo: Photo; var t_gpu := 0.0; var n_gpu := 0; var echelle := 1.0; var vp: RID; var t_titre := -99.0; var chute: AudioStreamPlayer3D; var eaux: AudioStreamPlayer3D; var test := false; var ph := 0.0; var fini := false; var choc := Vector2.ZERO; var tremble := 0.0; var pret := false
const NIVEAUX := [["automatique", 0.0], ["maximale", 1.0], ["équilibrée", 0.8], ["légère", 0.65]]

func _ready() -> void:
	for f: String in _brouillons(): DirAccess.remove_absolute("user://vulkan/" + f)      # un cache resté à moitié écrit
	OS.set_use_file_access_save_and_swap(true)                              # la partie s'écrit à côté puis remplace l'ancienne : une coupure n'efface rien
	Input.joy_connection_changed.connect(func(_n: int, la: bool) -> void: if not la and Touches.manette and etat == "jeu" and not test: _pauser(true))
	process_mode = Node.PROCESS_MODE_ALWAYS; test = "--test" in OS.get_cmdline_user_args(); get_tree().auto_accept_quit = false; Touches.installer(); Sons.bus(); ui.au_matin = not test and _lire(_ou()).get("lanterne", false) == true; ui.en_visite = visite; add_child(ui); ui.action.connect(_action); _lire_options()
	await get_tree().process_frame; await get_tree().process_frame
	add_child(m); m.process_mode = Node.PROCESS_MODE_PAUSABLE; await m.batir_doux(ui.charge); j.monde = m; j.sac = sac; j.process_mode = Node.PROCESS_MODE_PAUSABLE; add_child(j); add_child(so); ui.so = so; j.bruit.connect(_bruit); j.position = Vector3(8, m.hauteur(8, 125) + 0.1, 125); j.dernier_sur = j.position; j.reset_physics_interpolation()
	for i in range(1, 7):
		var f := Feu.new(); f.numero = i - 1; f.jeu = self; f.process_mode = Node.PROCESS_MODE_PAUSABLE; var l: Array = Monde.LIEUX[i]
		if i == 6: f.e = 1.9; f.plafond = 0.50; f.portee = 20.0
		add_child(f); f.global_position = Vector3(l[0], l[4] + 0.70, l[1]) if i < 6 else m.sommet + Vector3(0, 1.1, 0); f.preparer(m)
		if i < 6: feux.append(f)
		else: lanterne = f; f.appel.visible = false
	petales.name = "Petales"; add_child(petales); petales.preparer(self)
	var ri := Rive.new(); add_child(ri); ri.preparer(m); add_child(fil); lucioles = Luciole.new(); lucioles.jeu = self; add_child(lucioles); lucioles.preparer(m); oiseau.jeu = self; add_child(oiseau); oiseau.preparer(m); var fen := Fenetres.new(); add_child(fen); fen.preparer(self, m.phare.vitres, m.phare.places); var gr := Grand.new(); add_child(gr); gr.preparer(self); var mu := Mue.new(); add_child(mu); mu.preparer(j); mu.mue.connect(_mue); add_child(souffle); souffle.preparer(m); air = Air.new(); add_child(air); air.preparer(m, j); moments.jeu = self; add_child(moments); moments.preparer(m); petits.jeu = self; add_child(petits); petits.preparer(m); crosses.jeu = self; add_child(crosses); crosses.preparer(m); epreuves.jeu = self; add_child(epreuves); epreuves.preparer(m); var re := Renaissance.new(); add_child(re); re.preparer(m); faune.jeu = self; add_child(faune); faune.preparer(m); grotte.jeu = self; add_child(grotte); grotte.preparer(m); luret.jeu = self; add_child(luret); luret.preparer(m); souvenirs.jeu = self; add_child(souvenirs); souvenirs.preparer(m); add_child(vol); vol.preparer(j, m); echos.jeu = self; add_child(echos); echos.preparer(m); add_child(combat); combat.preparer(self)
	add_child(cine); cine.far = 1500.0; cine.fov = 52.0; cine.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; cine.current = true
	chute = AudioStreamPlayer3D.new(); chute.stream = Sons.boucle("l_chute"); chute.unit_size = 14.0; chute.max_distance = 110.0; chute.bus = "Effets"; add_child(chute); chute.position = Vector3(-22, 14, -92); chute.play()
	add_child(gerbe); eaux = AudioStreamPlayer3D.new(); eaux.stream = Sons.boucle("l_eau"); eaux.unit_size = 6.0; eaux.max_distance = 45.0; eaux.bus = "Effets"; add_child(eaux); eaux.play()
	vp = get_viewport().get_viewport_rid(); RenderingServer.viewport_set_measure_render_time(vp, true); sac.preparer(self, ui); _qualite(); _charger(); sac.appliquer(); ui.se_souvenir(_nb(), fini); so.monter(_nb()); pret = true; m.regler(heure); await moments.chauffer(cine); t_gpu = 0.0; n_gpu = 0; _qualite(); t_titre = 0.0; for c_: CanvasItem in ui.voile.get_children(): create_tween().tween_property(c_, "modulate:a", 0.0, 0.3)
	ui.fondu(ui.voile, 0.0, 2.0)
	if visite: ui.titre.visible = false; _commencer(); _rappel()                        # il a déjà choisi : pas de second titre
	if test: Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _nb() -> int: return feux.filter(func(f: Feu) -> bool: return f.allume).size()
func _mue(ou: Vector3) -> void:                                           # esquiver rend un peu de souffle, moins que parer
	so.jouer("tranche", 0.55, 0.72); so.jouer("souffle", 0.5, 1.5); combat._gerbe(ou + Vector3.UP * 1.1, Vector3.UP); Touches.vibrer(0.35, 0.1, 0.10); if combat.lieu >= 0: combat.formes.gagner(0.25)
func _bruit(n: String, f: float) -> void:
	match n:
		"pas":
			so.pas(Sons.sol_ici(j, grotte.dedans > 0.5), f)
			petales.note()
		"serre": so.jouer("charge", 0.45, 1.25)
		"palier": so.jouer("rallume", 0.35 + 0.15 * f, 1.0 + 0.335 * (f - 1.0), 0.0); so.jouer("fouet", 0.4, 1.5); Touches.vibrer(0.15 * f, 0.25 * f, 0.10)
		"sol":
			so.jouer("sol", 0.5 * f + 0.2)
			if f > 0.4: Touches.vibrer(0.2 * f, 0.7 * f, 0.10 + 0.12 * f)
		_:
			so.jouer(n, 0.45 + 0.5 * f)
			if n == "plouf": gerbe.jaillir(Vector3(j.global_position.x, Monde.MER, j.global_position.z) + j.velocity * 0.03 * Vector3(1, 0, 1), clampf(f * 1.15, 0.35, 1.15))
			if n == "elan": Touches.vibrer(0.5, 0.35, 0.16)
			elif n == "roule": Touches.vibrer(0.25, 0.2, 0.22)

func _input(e: InputEvent) -> void:                                      # Alt+Entrée ou F11 : plein écran, et le choix est retenu
	if e is InputEventKey and e.pressed and not e.echo and (e.keycode == KEY_F11 or e.alt_pressed and e.keycode in [KEY_ENTER, KEY_KP_ENTER]): _action("ecran"); get_viewport().set_input_as_handled()
func _unhandled_input(e: InputEvent) -> void:
	if etat == "titre" and t_titre > 0.8 and (e.is_action_pressed("saute") or e.is_action_pressed("agir") or e is InputEventMouseButton and e.pressed): _commencer(); get_viewport().set_input_as_handled()
	elif etat == "titre" and t_titre > 0.8 and not visite and e.is_action_pressed("vent"): get_viewport().set_input_as_handled(); _visiter(true)
	elif e.is_action_pressed("pause") and etat in ["titre", "reglages"] and t_titre > 0.8: _reglages(etat == "titre"); get_viewport().set_input_as_handled()
	elif etat == "pause" and e is InputEventJoypadButton and (e as InputEventJoypadButton).button_index == JOY_BUTTON_B and not e.is_pressed(): _pauser(false)
	elif e.is_action_pressed("pause") and (etat in ["jeu", "pause"] or filme): _pauser(etat != "pause")
	elif e.is_action_pressed("photo") and etat == "jeu": _photo()
	elif e.is_action_pressed("sac") and etat == "jeu" and j.actif: get_viewport().set_input_as_handled(); _sac(true)
	elif e.is_action_pressed("vent") and etat == "jeu": _vent()
	elif etat == "jeu" and e is InputEventMouseButton and e.pressed and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED and not test: Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
var sac := Sac.new(); var pres_defi := -1
func _sac(o: bool) -> void:                                               # l'équipement : le monde s'arrête le temps de choisir
	combat.relacher(); etat = "sac" if o else "jeu"; get_tree().paused = o; so.jouer("clic", 0.7); ui.ouverte = o; ui.grossir(); sac.ouvrir(o); ui.feux.visible = not o; for c in [ui.conseil, ui.invite, ui.phrase]: c.scale = Vector2.ZERO if o else Vector2.ONE
	combat.barre.visible = not o; Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if o or test else Input.MOUSE_MODE_CAPTURED; if not o: _sauver()
func _photo() -> void:                                                    # seulement quand il a la main : ni film, ni chute, ni entrée de boss
	if etat != "jeu" or not j.actif: return
	combat.relacher(); etat = "photo"; mode_photo = Photo.new(); mode_photo.jeu = self; add_child(mode_photo)
func _vent() -> void:                                                    # le vent file vers le prochain feu, ou vers la tour quand les cinq brûlent
	if t_vent > 0.0: return
	var h := j.global_position; var but := Vector3.INF; var d := 1e9
	for f in feux: if not f.allume and f.global_position.distance_to(h) < d: d = f.global_position.distance_to(h); but = f.global_position
	for i in 5:                                                            # tout près d'un foyer fermé, il montre ce qui manque
		if not feux[i].allume and not epreuves.ouverte(i) and feux[i].global_position == but and d < 45.0 and epreuves.guide(i) != Vector3.INF: but = epreuves.guide(i); break
	if but == Vector3.INF and fini: but = feux[0].global_position if h.distance_to(feux[0].global_position) > 14.0 else lanterne.global_position      # au matin, il mène à celui qui attend
	if but == Vector3.INF: but = lanterne.global_position
	ui.montrer_feux(_nb(), 5.0, fini); t_vent = 3.0; vus["vent"] = true; souffle.lancer(h + Vector3.UP * 1.2, but); so.jouer("souffle", 0.7, 1.0, 0.05)
var grelot := false; var tinte := 2.0
func _tinter(dt: float) -> void:                                          # le grelot de la Sonneuse : plus on approche d'un secret, plus il s'impatiente
	tinte -= dt; if tinte > 0.0 or combat.actif(): return
	var d := 1e9; for i in Petits.LIEUX.size(): if not petits.ordre.has(i): d = minf(d, petits.lieu(i).distance_to(j.global_position))
	for i in crosses.total(): if not crosses.ordre.has(i): d = minf(d, crosses.centre(i).distance_to(j.global_position))
	if d > 34.0: tinte = 0.5; return
	so.jouer("grelot", lerpf(0.55, 0.16, d / 34.0), lerpf(1.12, 0.94, d / 34.0), 0.01); tinte = lerpf(1.1, 4.2, d / 34.0)
func _notification(w: int) -> void:
	if w == NOTIFICATION_WM_WINDOW_FOCUS_OUT and etat == "jeu" and not test: _pauser(true)
	if w == NOTIFICATION_WM_WINDOW_FOCUS_OUT: absent = true
	if w == NOTIFICATION_WM_WINDOW_FOCUS_IN: absent = false
	if w == NOTIFICATION_WM_CLOSE_REQUEST:
		if pret and etat not in ["titre", "reglages"]: _sauver()
		_partir()
func _partir() -> void:                                                    # Godot 4.8 reste parfois figé en se fermant (godotengine/godot#126038) : tout est écrit, on arrête net
	var de := Time.get_ticks_msec()
	while _brouillons().size() > 0 and Time.get_ticks_msec() - de < 1500: OS.delay_msec(20)      # la carte graphique finit d'écrire son cache
	OS.kill(OS.get_process_id())
func _brouillons() -> Array: return Array(DirAccess.get_files_at("user://vulkan")).filter(func(f: String) -> bool: return f.ends_with(".tmp")) if DirAccess.dir_exists_absolute("user://vulkan") else []
func _trouve() -> String:                                                 # la dernière page ne dit que ce qui a été trouvé, jamais ce qui manque
	var l: Array[String] = []
	for x: Array in [[lucioles.pris(), lucioles.total(), "luciole", "lucioles", "Toutes les lucioles"], [petits.ordre.size(), Petits.LIEUX.size(), "petit veilleur réveillé", "petits veilleurs réveillés", "Tous les petits veilleurs"], [crosses.ordre.size(), crosses.total(), "arbre-crosse rallumé", "arbres-crosses rallumés", "Tous les arbres-crosses"]]:
		if x[0] >= x[1]: l.append(x[4])
		elif x[0] > 0: l.append("%d %s" % [x[0], x[2] if x[0] == 1 else x[3]])
	return "\n".join(l)
func _bilan() -> Array:
	return ["%d lucioles sur %d" % [lucioles.pris(), lucioles.total()], "%d petits veilleurs sur %d" % [petits.ordre.size(), Petits.LIEUX.size()], "%d arbres-crosses sur %d" % [crosses.ordre.size(), crosses.total()], "%d min de veille" % int(temps / 60.0)]
func _reglages(o: bool) -> void:                                          # les mêmes réglages, avant même de jouer
	etat = "reglages" if o else "titre"; t_titre = maxf(t_titre, 0.0); ui.but_p.text = ui.le_but(_nb(), fini).replace("\n", " "); ui.allumes = _nb(); ui.ouvrir_pause(o, _bilan() if _nb() > 0 else [], true, _nb() == 0); ui.fondu(ui.titre, 0.0 if o else 1.0, 0.2)
func oeil_() -> Basis: return get_viewport().get_camera_3d().global_basis
func _pauser(o: bool) -> void: combat.relacher(); ui.but_p.text = ui.le_but(_nb(), fini).replace("\n", " "); etat = "pause" if o else ("cine" if filme else "jeu"); get_tree().paused = o; ui.allumes = _nb(); ui.ouvrir_pause(o, _bilan() if o else []); combat.barre.visible = not o; Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if o or test else Input.MOUSE_MODE_CAPTURED; if o: _sauver()

func _commencer() -> void:
	etat = "entree"; so.jouer("clic", 0.8); ui.fondu(ui.titre, 0.0, 0.8); Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if not test else Input.MOUSE_MODE_VISIBLE; j.lacet = 0.0
	await _glisser(j.cam, 2.6); etat = "jeu"; j.actif = true; ui.montrer_feux(_nb(), 14.0, fini)
	if _nb() == 0: ui.dire("« Cinq feux gardaient la vallée. Il n'en reste que ta lanterne. »", 5.0)
	if _nb() == 0: _guider()
func _guider() -> void:                                                  # d'abord le paysage ; on n'explique que ce que le joueur ne trouve pas seul
	var t := 0.0; var fait := 0.0; var couru := false; var dit := [false, false, false]
	while _nb() == 0 and t < 150.0 and not dit[2]:
		await get_tree().process_frame; if etat != "jeu": continue
		var dt := get_process_delta_time(); t += dt; var ve := Vector2(j.velocity.x, j.velocity.z).length(); fait += ve * dt; couru = couru or (ve > 6.5 and j.etat == "sol"); if j.etat == "plane": vus["plane"] = true
		if vus.has("plane"): return
		if ui.conseil.modulate.a > 0.05: continue
		if not dit[0] and t > 4.5 and fait < 2.0: dit[0] = true; ui.conseiller(["#deplacer", "marcher", "#souris", "regarder"], 6.0)
		elif not dit[1] and fait > 14.0 and not couru: dit[1] = true; ui.conseiller(["#sprint", "courir"], 4.5)
		elif not dit[2] and fait > (24.0 if couru else 34.0): dit[2] = true; ui.conseiller(["#saute", "sauter, puis maintenir pour planer"], 8.0)
var cloche := 24.0
func _heures(dt: float) -> void:                                          # quelqu'un sonne, au loin, depuis le début. Une fois réchauffée, elle sonne l'heure juste : autant de coups que de feux
	cloche -= dt; if cloche > 0.0: return
	if combat.actif() or fini and not combat.faits.has(6) or j.etat == "plane" and j.rase > 0.5: cloche = 6.0; return
	cloche = randf_range(70.0, 105.0); var n := _nb()
	if not combat.faits.has(6):
		if n < 5: so.effacer(6.0, 3.2); so.jouer("glas", [0.13, 0.19, 0.27, 0.34, 0.34][n], 0.944, 0.0)
		return
	for k in n: so.jouer("dong", 0.20, 1.0 if k < n - 1 else 1.335, 0.0); await get_tree().create_timer(0.86, false).timeout
func _apres(f: Feu, mots: Array) -> void:                                 # une chose à la fois : le combat d'abord, la récompense ensuite
	var n := _nb(); await get_tree().create_timer(1.0, false).timeout
	while _nb() == n and (j.combats and combat.a_faire.has(f.numero) or combat.actif() or etat != "jeu" or ui.phrase.modulate.a > 0.1): await get_tree().create_timer(0.4, false).timeout
	if _nb() == n and f.global_position.distance_to(j.global_position) < 60.0: ui.conseiller(mots, 8.0)
func _glisser(but: Camera3D, d: float, arc := 0.0) -> void:                           # la caméra de cinéma rejoint celle du joueur
	var a := cine.global_transform; var f := cine.fov; var t := 0.0; cine.current = true
	while t < 1.0 and is_inside_tree(): t = minf(1.0, t + get_process_delta_time() / d); var u := t * t * (3.0 - 2.0 * t); cine.global_transform = a.interpolate_with(but.global_transform, u); cine.global_position.y += sin(u * PI) * arc; cine.fov = lerpf(f, but.fov, u); await get_tree().process_frame
	if but == j.cam: but.current = true                                      # sinon l'image reste sur la caméra de cinéma, qui tremble et enchaîne

var sans_feu := 0.0                                                      # depuis combien de temps il cherche
func _allumer(f: Feu) -> void:                                            # préparer longtemps, lancer en une image, tenir la pose
	sans_feu = 0.0; epreuves.forcer(f.numero); if f.numero == 4: epreuves.donner()
	etat = "cine"; j.actif = false; j.arme = 0.0; ui.ne_plus_demander(); ui.cinema(true); var p := f.global_position; var v := p - j.global_position; v.y = 0; var d := v.normalized(); j.regard = d; j.velocity = Vector3.ZERO; j.anim = ""; j.jouer("allumer", 1.0, 0.12); j.geste = 2.2; var cote := d.cross(Vector3.UP)
	var foyer := p + Vector3.UP * 1.5 * f.e; var but := Camera3D.new(); add_child(but); but.fov = 50.0; var mi := j.global_position.lerp(p, 0.5) + Vector3.UP * 1.35
	var oeil := _vue(mi, d, cote, 5.6, 0.15, [58, 66, 74, 50, 84, 42, 94, 34, 106, -58, -70, -46, -84, -100, 24, -30]); cine.global_transform = j.cam.global_transform; cine.fov = j.cam.fov; cine.current = true; but.look_at_from_position(oeil, mi); _glisser(but, 0.62)
	so.jouer("charge", 0.9, 1.0, 0.0); so.effacer(9.0, 1.9); var boule := j.charger(m); await _pose(0.83)                                                  # le feu grossit dans la main
	var b := Basis(Vector3.UP, atan2(d.x, d.z)); var o := j.global_position; var ctr := o + Vector3.UP * 1.15; var main := o + b * Vector3(-0.02, 1.5, 0.92); boule.queue_free(); so.jouer("lance", 1.2, 1.0, 0.0)
	TraitFeu.peindre(self, m, TraitFeu.courbe(o + b * Vector3(-0.7, 0.55, -0.85), o + b * Vector3(-2.1, 0.5, -0.2), o + b * Vector3(-1.5, 2.0, 1.5), main + b * Vector3(0.1, 0.1, 0.25)), ctr, oeil, 0.75, 0.05, 0.12, 0.5)
	var gl := (but.global_basis.inverse() * d); choc = Vector2(gl.x, gl.y) * 0.22; await _pose(0.05)
	TraitFeu.peindre(self, m, TraitFeu.courbe(main, main + d * 0.9 + Vector3.UP * 0.9 - cote * 0.3, foyer + Vector3.UP * 1.5 + cote * 0.4, foyer), Vector3.INF, oeil, 0.55, 0.13, 0.04, 0.35, 0.1); await _pose(0.13)
	RenderingServer.global_shader_parameter_set("eclosion", Vector4(9999, 9999, f.numero + 1, 0)); f.allumer(); so.jouer("allume", 1.3, 1.0, 0.0); await _impact(foyer); f.eclater(m); crosses.gerbe.global_transform = Transform3D(Basis.looking_at(Vector3.UP, Vector3.RIGHT), foyer); crosses.gerbe.restart(); crosses.gerbe.emitting = true; choc = Vector2(gl.x, gl.y + 0.25) * 0.45; tremble = 1.0; j.secousse = 0.6; Touches.vibrer(0.7, 1.0, 0.45)
	var z := create_tween().set_parallel().set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT); z.tween_property(cine, "fov", 68.0, 0.55); z.tween_property(cine, "quaternion", Basis.looking_at(mi + Vector3.UP * 0.95 * f.e - oeil).get_rotation_quaternion(), 0.7)   # le cadre recule sous le souffle : toute la flamme tient dans l'image
	await _pose(0.95)
	var n := _nb(); so.monter(n); j.elans_max = 1 + n; j.elans = j.elans_max; heure_but = [0.0, 0.16, 0.34, 0.52, 0.70, 0.84][n]; ui.montrer_feux(n, 7.0); _courants(); _sauver()
	var bas := cine.global_transform; var bas_f := cine.fov; await _pose(1.0)
	if await _repondre(f.numero): await _eclore(f.numero)
	RenderingServer.global_shader_parameter_set("eclosion", Vector4(0, 0, 0, -1))      # couper sur la vallée, puis revenir au feu
	if n == 5: await _montrer_tour()
	cine.global_transform = bas; cine.fov = bas_f; j.lacet = atan2(-v.x, -v.z); await _glisser(j.cam, 1.4, 0.4); ui.cinema(false); j.actif = true; etat = "jeu"; but.queue_free(); combat.appeler(f.numero)
	if n == 1: _apres(f, ["L'air chaud te porte :", "#saute", "au-dessus du feu, puis maintenir"])
	elif n == 2: _apres(f, ["Nouvel élan :", "#roule", "en plein vol"])
	elif n == 5: ui.conseiller(["Quelqu'un attend en haut de la grande tour"], 8.0)

func _caresser() -> void:                                               # un genou à terre ; c'est l'animal qui vient poser sa tête sous la main
	var neuf := not luret.ami; etat = "cine"; j.actif = false; ui.ne_plus_demander(); ui.cinema(true); var v := luret.pos - j.global_position; v.y = 0; var d := v.normalized(); var cote := d.cross(Vector3.UP); j.regard = d; j.velocity = Vector3.ZERO; j.anim = ""; j.jouer("caresse", 1.0, 0.2); j.geste = 3.9; luret.caresser(true)
	var place := j.global_position + d * 0.88 + cote * 0.06; var de := luret.pos; var c0: float = luret.cap; var c1 := atan2(-d.x, -d.z); var mi := j.global_position + d * 0.55 + Vector3.UP * 0.72; var but := Camera3D.new(); add_child(but); but.fov = 42.0
	var oeil := _vue(mi, d, cote, 2.9, 0.15, [72, 84, 60, 96, 48, 108, -72, -84, -60, -96, 36, -48]); cine.global_transform = j.cam.global_transform; cine.fov = j.cam.fov; cine.current = true; but.look_at_from_position(oeil, mi); _glisser(but, 0.9); so.effacer(6.0, 4.0); var t := 0.0; var paume := j.sq.find_bone("hand_r"); var fait := false
	while t < 3.75:
		var dt := get_process_delta_time(); t += dt; var u := smoothstep(0.05, 0.65, t); luret.pos.x = lerpf(de.x, place.x, u); luret.pos.z = lerpf(de.z, place.z, u); luret.cap = lerp_angle(c0, c1, u); luret.vit = de.distance_to(place) * 1.6 if t < 0.6 else 0.0; luret.regarde = j.global_position + Vector3.UP * 1.2
		luret.main = (j.sq.global_transform * j.sq.get_bone_global_pose(paume)) * Vector3(0, 0.08, 0) if t > 0.72 and t < 3.2 else Vector3.INF
		if t > 2.3 and not fait:
			fait = true
			if neuf: luret.braise_but = 1.0; luret.ami = true; luret._eclat(1.0); Touches.vibrer(0.3, 0.1, 0.3); for k in 4: get_tree().create_timer(k * 0.12, false).timeout.connect(func() -> void: so.jouer("luciole", 0.5, [0.75, 1.0, 1.25, 1.5][k], 0.0))
			else: luret.dire("luret2", 0.5)
		if t > 0.9: but.global_position = oeil + (mi - oeil) * 0.10 * smoothstep(0.9, 3.7, t); cine.global_position = but.global_position
		await get_tree().process_frame
	luret.caresser(false); await _glisser(j.cam, 0.9); ui.cinema(false); j.actif = true; etat = "jeu"; but.queue_free(); _sauver()
	if neuf: ui.noter("Le luret t'accompagne")

const PLANS := [[Vector3(18, 21, 71), Vector3(12.5, 17.5, 60), Vector3(2, 9, 34), 0.2, 5.4], [Vector3(-62, 14.5, 40), Vector3(-57, 11, 34), Vector3(-38, 4, 8), 0.8, 5.6], [Vector3(73, 38.5, 16), Vector3(71.5, 37, 14), Vector3(73, 32.5, -8), 1.4, 5.0], [Vector3(-68, 31, -28), Vector3(-66, 34, -24), Vector3(-84, 44, -50), 2.2, 5.2], [Vector3(20, 30, 40), Vector3(16, 34, 34), Vector3(10, 95, -120), 0.3, 5.4]]
const CHAMPS := [[Vector2(-25, 77.5), Vector2(-20, 57), 14.0], [Vector2(24, 31), Vector2(16, 8), 15.0], [Vector2(92, -29), Vector2(70, -42), 9.0], [Vector2(-103, -82), Vector2(-76, -91), 10.0], [Vector2(12, -39.5), Vector2(4, -56), 17.0]]      # d'où regarde la caméra, vers où, et de combien le regard se lève
func _eclore(n: int) -> void:                                            # son champ s'ouvre en vague devant la caméra, qui rase les fleurs puis s'élève
	var x: Array = CHAMPS[n]; var a: Vector2 = x[0]; var b: Vector2 = x[1]; var d := (b - a).normalized(); var t := 0.0; so.jouer("eclot", 1.0, 1.0, 0.0); so.effacer(5.0, 2.6)
	while t < 3.7:
		t += get_process_delta_time(); var u := smoothstep(0.0, 1.0, t / 3.7); var p := a + d * 6.5 * u; var h := m.hauteur(p.x, p.y) + lerpf(1.25, 5.2, u * u); var fin := b + d * 9.0
		cine.fov = lerpf(66.0, 58.0, u); cine.look_at_from_position(Vector3(p.x, h, p.y), Vector3(fin.x, m.hauteur(fin.x, fin.y) + lerpf(2.0, x[2] * 0.42, u), fin.y))
		RenderingServer.global_shader_parameter_set("eclosion", Vector4(a.x, a.y, n + 1, 52.0 * pow(clampf((t - 0.35) / 3.0, 0.0, 1.0), 1.35)))
		if t > 0.5 and (Input.is_action_just_pressed("saute") or Input.is_action_just_pressed("agir")): break
		await get_tree().process_frame
	RenderingServer.global_shader_parameter_set("eclosion", Vector4(0, 0, 0, -1))

func _repondre(n: int) -> bool:                                          # la vallée répond au feu : un plan rien que pour elle, qu'on peut passer
	var x: Array = PLANS[n]; moments.jouer(n); await _pose(x[3]); ui.dire(PHRASES[n], x[4] - 1.0); var t := 0.0
	while t < x[4]:
		t += get_process_delta_time(); var u: float = t / x[4]; cine.fov = 60.0; cine.look_at_from_position((x[0] as Vector3).lerp(x[1], u), x[2])
		if t > 0.6 and (Input.is_action_just_pressed("saute") or Input.is_action_just_pressed("agir")): ui.fondu(ui.phrase, 0.0, 0.2); so.se_taire(); return false
		await get_tree().process_frame
	return true

func _pose(d: float) -> void: await get_tree().create_timer(d, false).timeout
func _impact(ou: Vector3) -> void:                                      # deux images d'éclat au moment du choc, une seule fois : jamais de clignotement
	if not opt.get("eclats", true): return
	var c := CanvasLayer.new(); c.layer = 0; add_child(c); var r := ColorRect.new(); r.set_anchors_preset(Control.PRESET_FULL_RECT); r.mouse_filter = Control.MOUSE_FILTER_IGNORE; var e := get_viewport().get_visible_rect().size
	r.material = m.shader("impact", {"centre": cine.unproject_position(ou) / e, "seuil": lerpf(0.5, 0.2, heure), "graine": randf() * 9.0}); c.add_child(r); await _pose(0.05)
	(r.material as ShaderMaterial).set_shader_parameter("inverse", 1.0); await _pose(0.05); c.queue_free()

func _vue(p: Vector3, av: Vector3, cote: Vector3, d: float, h: float, angles: Array = [35, -35, 60, -60, 15, -15, 85, -85, 115, -115]) -> Vector3:   # choisit l'angle où rien ne cache le feu ni le veilleur
	var mieux := Vector3.ZERO; var note := 99.0
	for i in angles.size():
		var a: float = angles[i]; var q := deg_to_rad(a); var o := p - av * cos(q) * d + cote * sin(q) * d + Vector3.UP * h; o.y = maxf(o.y, m.hauteur(o.x, o.z) + 1.0); var n := i * 0.03
		for vise in [p + Vector3.UP * 2.0, p + Vector3.UP * 0.9 + cote * 1.0, p + Vector3.UP * 0.9 - cote * 1.0, j.global_position + Vector3.UP * 1.2, j.global_position + Vector3.UP * 0.6]:
			var r := j._rayon(o, vise); if r and r.position.distance_to(vise) > 1.7: n += 1.0
		var bv := Basis.looking_at(p - o)                                 # rien de gros ne doit boucher un bord de l'image
		for sx in [-0.72, -0.4, 0.0, 0.4, 0.72]:
			for sy in [-0.12, 0.2]: if j._rayon(o, o + bv * Vector3(sx, sy, -1.0) * (o.distance_to(p) * 0.62)): n += 0.55
		if note - n > 0.01: note = n; mieux = o
	return mieux

func _montrer_tour() -> void:
	var b := Camera3D.new(); add_child(b); b.fov = 60.0; b.look_at_from_position(Vector3(34, 62, -58), m.sommet + Vector3(0, -14, 0)); lanterne.appel.visible = true; lanterne.appel.material_override.set_shader_parameter("force", 0.5); so.jouer("allume", 0.6, 0.7); await _glisser(b, 2.4); await get_tree().create_timer(1.6).timeout; b.queue_free()
func _courants() -> void:
	j.courants.clear(); j.foyers.clear(); for f in feux + [lanterne]: if f.allume: j.foyers.append(f.global_position)
	for f in feux: if f.allume: j.courants.append(Vector4(f.global_position.x, f.global_position.y, f.global_position.z, 36.0))
	if _nb() == 5: var l: Array = Monde.LIEUX[6]; var p := Vector3(l[0], l[4], l[1] + 19.0); j.courants.append(Vector4(p.x, p.y, p.z, 46.0)); if not has_node("Souffle"): _souffle(p)
func _souffle(p: Vector3) -> void:
	var c := CylinderMesh.new(); c.top_radius = 4.6; c.bottom_radius = 4.6; c.height = 50.0; c.cap_top = false; c.cap_bottom = false; c.rings = 1; var n := MeshInstance3D.new(); n.name = "Souffle"; n.mesh = c; n.material_override = m.shader("faisceau", {"teinte": Color("ffc98a"), "force": 0.6, "traits": 1.0}); n.position = p + Vector3(0, 25, 0); n.cast_shadow = 0; add_child(n)

var gerbe := Gerbe.new(); var pres_premier := false; var vit_h := 0.03
func _rendre() -> void:                                                # le dernier geste du jeu n'est pas un coup : à genoux tous les deux, il lui donne la flamme de sa propre lanterne
	var e: Eteint = combat.premier; etat = "cine"; j.actif = false; j.arme = 0.0; ui.ne_plus_demander(); ui.cinema(true); var w := e.global_position - m.sommet; var an := snappedf(atan2(w.x, w.z), PI / 4.0)
	var d := -Vector3(sin(an), 0, cos(an)); var cote := d.cross(Vector3.UP); e.global_position = Vector3(m.sommet.x, e.global_position.y, m.sommet.z) - d * 4.25      # toujours dans l'intervalle de deux colonnes, dos à la lanterne
	j.etat = "sol"; j.regard = d; j.velocity = Vector3.ZERO; j.anim = ""; j.jouer("offre", 1.0, 0.05); j.geste = 5.3; e.cap = atan2(-d.x, -d.z); var place := e.global_position - d * 1.75; place.y = m.sommet.y + 0.02; j.global_position = place; j.reset_physics_interpolation(); var mi := e.global_position - d * 0.92 + Vector3.UP * 0.86; so.effacer(12.0, 6.0)
	var oeil := _vue(mi, d, cote, 3.4, 0.10, [90, -90, 80, -80, 100, -100, 68, -68, 112, -112]); cine.fov = 40.0; cine.look_at_from_position(oeil, mi); cine.current = true
	var t := 0.0; var pas := 0; var boule: Node3D; var lu := OmniLight3D.new(); lu.light_color = Color("ffa050"); lu.omni_range = 7.0; lu.light_energy = 0.16; add_child(lu); lu.global_position = e.global_position + Vector3.UP * 1.1 - d * 0.5; var sc := signf((oeil - mi).dot(cote)); var o2 := e.global_position - d * 1.75 + cote * sc * 1.45 + Vector3.UP * 1.12; var o3 := _vue(e.global_position - d * 0.3 + Vector3.UP * 1.0, d, cote, 2.9, 0.0, [40, -40, 48, -48, 32, -32, 60, -60, 24, -24])
	while t < 10.2:
		var dt := get_process_delta_time(); t += dt; j.velocity = Vector3.ZERO
		if pas == 0 and t > 0.95: pas = 1; so.jouer("charge", 0.7, 0.85, 0.0); boule = j.charger(m)
		elif pas == 1 and t > 2.62:
			pas = 2; boule.queue_free(); so.jouer("lance", 0.6, 0.8, 0.0); var a := j.global_position + d * 0.62 + Vector3.UP * 0.98; var b := e.global_position - d * 0.10 + Vector3.UP * 1.02; TraitFeu.peindre(self, m, TraitFeu.courbe(a, a + Vector3.UP * 0.32 + d * 0.12, b + Vector3.UP * 0.30 - d * 0.12, b), Vector3.INF, oeil, 0.34, 0.16, 0.05, 0.4, 0.1)
		elif pas == 2 and t > 2.84: pas = 3; e.embraser(); so.jouer("rallume", 1.2, 0.85, 0.0); Touches.vibrer(0.4, 0.2, 0.8)
		elif pas == 3 and t > 3.75: pas = 4; ui.dire("« Elle est chaude. Je l'avais oublié. »", 3.2)
		elif pas == 4 and t > 7.3: pas = 5; ui.dire("« Allume-la. À deux, on tiendra jusqu'au matin. »", 3.4); so.efface_t = 0.0
		if pas >= 3: lu.light_energy = move_toward(lu.light_energy, 1.5, dt * 1.2); lu.global_position = e.global_position + Vector3.UP * lerpf(1.05, 1.5, smoothstep(5.8, 7.6, t)) - d * 0.45
		if t > 0.0:
			if t < 3.35: cine.global_position = oeil + (mi - oeil) * 0.12 * smoothstep(0.0, 3.3, t)
			elif t < 6.05: var k := smoothstep(3.35, 6.0, t); cine.fov = 40.0; cine.look_at_from_position(o2.lerp(o2 + d * 0.30 - cote * sc * 0.12, k), e.global_position + Vector3.UP * lerpf(1.02, 1.12, k) - d * 0.05)
			else: var k := smoothstep(6.05, 10.2, t); cine.fov = 46.0; cine.look_at_from_position(o3.lerp(o3 - d * 0.22 + Vector3.UP * 0.12, k), e.global_position - d * 0.35 + Vector3.UP * lerpf(0.95, 1.35, smoothstep(6.05, 7.8, t)))
		await get_tree().process_frame
	combat.faits[5] = true; e.vers = lanterne.global_position; j.lacet = atan2(-d.x, -d.z) + 0.55 * sc; await _glisser(j.cam, 1.2); ui.cinema(false); j.actif = true; etat = "jeu"; _sauver(); lanterne.appel.visible = true; var tw := create_tween(); tw.tween_property(lu, "light_energy", 0.0, 2.0); tw.tween_callback(lu.queue_free)
func _finale() -> void:
	etat = "cine"; fini = true; j.actif = false; ui.ne_plus_demander(); ui.cinema(true); var p := lanterne.global_position; var v := p - j.global_position; v.y = 0; var e: Eteint = combat.premier; var la: bool = e.etat == "debout"
	if la:                                                                  # côte à côte devant la grande lanterne : on les voit de dos
		var w := e.global_position - p; w.y = 0.0; w = w.normalized(); var q := w.cross(Vector3.UP); var s := m.sommet.y; j.global_position = Vector3(e.global_position.x, s + 0.02, e.global_position.z) + q * 1.35 + w * 0.25; j.reset_physics_interpolation(); v = p - j.global_position; v.y = 0.0; e.cap = atan2(-w.x, -w.z); cine.fov = 58.0; cine.look_at_from_position(p + w * 9.6 + q * 0.7 + Vector3.UP * 0.15, p + Vector3.UP * 2.3 + q * 0.5)
	else: cine.global_transform = j.cam.global_transform; cine.fov = j.cam.fov
	j.regard = v.normalized(); j.velocity = Vector3.ZERO; j.anim = ""; j.jouer("allumer", 1.0, 0.12); j.geste = 2.2; cine.current = true; so.jouer("charge", 0.9, 1.0, 0.0); var boule := j.charger(m); await _pose(0.83); boule.queue_free(); so.jouer("lance", 1.2, 1.0, 0.0)
	var mn := j.global_position + v.normalized() * 0.92 + Vector3.UP * 1.5; TraitFeu.peindre(self, m, TraitFeu.courbe(mn, mn + v.normalized() * 0.7 + Vector3.UP * 0.9, p + Vector3.UP * 2.4, p + Vector3.UP * 1.0), Vector3.INF, cine.global_position, 0.6, 0.13, 0.05, 0.4, 0.1); await _pose(0.16)
	lanterne.allumer(); lanterne.air.visible = false; so.jouer("finale", 1.4, 1.0, 0.0); so.effacer(8.0, 3.5); j.secousse = 0.8; Touches.vibrer(0.8, 1.0, 0.8); await get_tree().create_timer(0.7).timeout
	if la:
		var c0 := cine.global_transform; var th := 0.0; var pt := false
		while th < 5.4:
			var dt := get_process_delta_time(); th += dt; cine.global_position = c0.origin + c0.basis.z * -0.7 * smoothstep(0.0, 5.4, th); if th > 1.3 and th - dt <= 1.3: ui.dire("« Regarde. Elle danse encore. »", 3.0)
			if th > 2.6 and not pt: pt = true; e.partir(); so.jouer("rallume", 0.8, 1.2, 0.0)
			await get_tree().process_frame
	heure_but = 1.0; lucioles.envol(p); var t := 0.0; var a0 := atan2(cine.global_position.x - p.x, cine.global_position.z - p.z); var d0 := Vector2(cine.global_position.x - p.x, cine.global_position.z - p.z).length(); var y0 := cine.global_position.y - p.y; var dit := false; var vague := false
	vit_h = 0.06; _sauver(); var trace := false
	filme = true
	while t < 19.5 and etat in ["cine", "pause"]:                              # on peut la mettre en pause, ou la passer
		if etat == "pause": await get_tree().process_frame; continue
		if t > 1.2 and (Input.is_action_just_pressed("saute") or Input.is_action_just_pressed("agir")): break
		if t > 6.0 and t < 17.0: RenderingServer.global_shader_parameter_set("eclosion", Vector4(p.x, p.z, 99, 235.0 * pow((t - 6.0) / 6.0, 1.1) if t < 16.0 else -1.0)); if not vague: vague = true; so.jouer("eclot", 1.1, 0.75, 0.0); get_tree().create_timer(1.5, false).timeout.connect(func() -> void: so.jouer("eclot", 0.8, 1.0, 0.0))      # la lumière de la tour descend la vallée : les cinq champs s'embrasent l'un après l'autre
		if t > 13.0 and not m.aube: m.aube = true; heure = maxf(heure, 0.98); heure_but = 0.15; vit_h = 0.075      # il avait dit jusqu'au matin : le matin se lève
		var dt := get_process_delta_time(); t += dt; var u := smoothstep(0.0, 11.0, t); var a := lerp_angle(a0, PI - 0.50, smoothstep(0.0, 7.5, t)) + 0.045 * maxf(0.0, t - 3.0) * u; var d := lerpf(d0, 74.0, u); cine.global_position = p + Vector3(sin(a) * d, lerpf(y0, 25.0, u), cos(a) * d); var vise := cine.global_transform.looking_at(p + Vector3(0, lerpf(1.5, -15.0, u), 0)); cine.global_basis = cine.global_basis.slerp(vise.basis, 1.0 - exp(-3.0 * dt)); cine.fov = lerpf(cine.fov, 62.0, 1.0 - exp(-dt))
		if t > 5.0 and not trace: trace = true; fil.tracer(self, 15.0, 14.0)      # ton voyage, refait sous tes yeux
		await get_tree().process_frame
	if not m.aube: m.aube = true; heure = maxf(heure, 0.98); heure_but = 0.15
	RenderingServer.global_shader_parameter_set("eclosion", Vector4(0, 0, 0, -1)); filme = false; vit_h = 0.075; duree = temps; _sauver(); await _glisser(j.cam, 2.6); if not is_inside_tree(): return
	ui.cinema(false); j.actif = true; etat = "jeu"      # la main revient avec le soleil : la dernière descente est la sienne
	await get_tree().create_timer(1.6, false).timeout; ui.dire("« Va. Quelqu'un garde une place, près du premier feu. »", 5.0); souffle.lancer(j.global_position + Vector3.UP * 1.2, feux[0].global_position); so.jouer("souffle", 0.7, 1.0, 0.05)
	await get_tree().create_timer(20.0, false).timeout; vit_h = 0.03
var duree := 0.0; var filme := false; var pres_place := false
## La vraie fin : le voyageur du premier feu a laissé sa place vide. S'y asseoir, comme on l'a fait pour ceux qui avaient froid.
func _s_asseoir() -> void:
	var q: Vector3 = souvenirs.place(); var lui: Vector3 = souvenirs.voisin(); var f := feux[0].global_position; var axe := f - (q + lui) * 0.5; axe.y = 0.0; axe = axe.normalized(); var mi := (q + lui) * 0.5 + Vector3.UP * 0.95
	etat = "cine"; souvenirs.epilogue = true; ui.fondu(ui.phrase, 0.0, 0.3); j.actif = false; ui.ne_plus_demander(); ui.cinema(true); so.effacer(6.0, 4.0); cine.global_transform = j.cam.global_transform; cine.fov = j.cam.fov; cine.current = true
	var p0 := j.global_position; var dq := q - p0; dq.y = 0.0; var t := 0.0; var du := clampf(dq.length() / 1.7, 0.1, 2.4); j.anim = ""; j.velocity = Vector3.ZERO
	while t < du: t += get_process_delta_time(); j.global_position = p0.lerp(q, minf(t / du, 1.0)); j.regard = dq.normalized() if dq.length() > 0.3 else axe; j.jouer("marche", 1.0, 0.2); await get_tree().process_frame
	j.global_position = q; j.reset_physics_interpolation(); j.anim = ""; j.veiller(f - q); var mieux := 0.0; var note := -1.0      # derrière eux deux, là où rien ne bouche la vue
	for a: float in [0.0, 0.22, -0.22, 0.42, -0.42, 0.65, -0.65]:
		var v := -axe.rotated(Vector3.UP, a) * 5.2 + Vector3.UP * 1.0; var s := j._rayon(mi, mi + v, 1); var n: float = ((s.position as Vector3).distance_to(mi) if s else 5.3) - absf(a) * 1.2
		if n > note: note = n; mieux = a
	var ar := -axe.rotated(Vector3.UP, mieux); var c0 := mi + ar * minf(3.1, note - 0.4) + Vector3.UP * 0.35; var c1 := mi + ar * minf(4.9, note - 0.3) + Vector3.UP * 1.15; var g0 := cine.global_transform; var fov0 := cine.fov; t = 0.0; var dit := false; var ecrit := false; var lever_dit := false
	while true:
		await get_tree().process_frame; var dt := get_process_delta_time(); t += dt; var w := smoothstep(0.0, 2.6, t); var u := smoothstep(1.5, 17.0, t); var but := Transform3D(Basis(), c0.lerp(c1, u)).looking_at(mi + axe.rotated(Vector3.UP, 0.34 * u) * 6.0 + Vector3.UP * lerpf(0.15, 1.35, u)); cine.global_transform = g0.interpolate_with(but, w); cine.fov = lerpf(fov0, 50.0, w)
		if t > 2.8 and not dit: dit = true; ui.dire("« Alors, voyageur. Raconte-moi la nuit. »", 4.2)
		if t > 8.2 and not ecrit: ecrit = true; var d := duree if duree > 0.0 else temps; ui.montrer_fin("Une nuit de %d minute%s. Cinq feux." % [maxi(1, int(d / 60.0)), "s" if d >= 120.0 else ""], _trouve()); vus["assis"] = true; _sauver()
		if t > 16.0 and not lever_dit: lever_dit = true; ui.demander(["#saute", "se relever"])
		if t > 4.0 and (Input.get_vector("gauche", "droite", "avance", "recule").length() > 0.5 or Input.is_action_just_pressed("saute") or Input.is_action_just_pressed("agir") or Input.is_action_just_pressed("pause")): break      # il peut rester aussi longtemps qu'il veut
	ui.ne_plus_demander(); ui.fondu(ui.fin, 0.0, 1.0); j.regard = axe; await _glisser(j.cam, 2.0); ui.cinema(false); j.actif = true; j.immobile = 0.0; etat = "jeu"
	if lucioles.pris() < lucioles.total() or petits.ordre.size() < Petits.LIEUX.size() or crosses.ordre.size() < crosses.total(): ui.conseiller(["La vallée est à toi. D'autres lueurs t'y attendent."], 7.0)

var absent := false
func _process(dt: float) -> void:
	choc = choc.lerp(Vector2.ZERO, 1.0 - exp(-7.0 * dt)); tremble = maxf(0.0, tremble - dt * 1.6); t_vent = maxf(0.0, t_vent - dt); var ts: float = tremble * tremble * float(opt["secousse"]); var tt := Time.get_ticks_msec() * 0.04; cine.h_offset = choc.x * float(opt["secousse"]) + sin(tt * 1.7) * ts * 0.06; cine.v_offset = choc.y * float(opt["secousse"]) + cos(tt * 2.3) * ts * 0.06
	if not pret: return
	if etat in ["titre", "reglages"]:
		t_titre += dt; var a := 0.36 + sin(t_titre * 0.09) * 0.22; var p := j.position + Vector3(1.9, 1.5, 0); cine.global_position = p + Vector3(sin(a) * 6.4, 1.0 + 0.25 * sin(t_titre * 0.2), cos(a) * 6.4); cine.global_position.y = maxf(cine.global_position.y, m.hauteur(cine.global_position.x, cine.global_position.z) + 0.9); cine.look_at(p + Vector3(-3.4, 1.2, -6.0)); m.suivre(cine.global_position)
	elif etat in ["cine", "entree", "photo"] and cine.current: m.suivre(cine.global_position)
	if etat not in ["pause", "photo", "sac"]: heure = move_toward(heure, heure_but, dt * vit_h); ph += dt; if absf(heure - heure_but) > 0.0001 or ph < 0.5: m.regler(heure)
	if etat == "jeu" and absent and not get_window().has_focus() and not test: _pauser(true)                 # parti pendant un film : le jeu l'attend dès que le film est fini
	if etat == "jeu" and fmod(temps, 60.0) < dt and temps > 1.0: _sauver()                      # une fois par minute : une coupure de courant ne coûte presque rien
	if etat == "jeu": temps += dt; if not fini: fil.noter(j.global_position, dt)
	if etat == "jeu": _heures(dt); if grelot: _tinter(dt)
	var le := 1.6 * smoothstep(0.25, 0.7, heure); j.nuit = heure; j.lanterne.light_energy = maxf(le * (1.0 + 1.1 * j.leve), 0.16); j.lanterne.omni_range = 7.0 + 5.0 * j.leve; j.lanterne.visible = le > 0.14;   # une lampe presque à zéro noircit les feuilles (défaut du moteur) : on l'éteint franchement
	var hp := j.global_position.y - m.sous(j.global_position); so.ambiance(j.velocity.length(), j.etat == "plane", hp, heure, dt, j.rase, absf(j.penche), -j.velocity.y)
	eaux.position = _eau_proche(j.global_position); ui.nb_elans = j.elans; ui.max_elans = j.elans_max; ui.vol = 1.0 if j.etat in ["plane", "air"] and hp > 2.5 and etat == "jeu" else 0.0
	if j.etat == "plane": vus["plane"] = true
	if not vus.has("titre_vu"):                                              # le titre du jeu attend le premier grand vol, une fois un feu rallumé
		haut_t = haut_t + dt if etat == "jeu" and j.actif and j.etat == "plane" and hp > 15.0 and _nb() >= 1 and _nb() < 5 and not combat.actif() and not so.voix.playing else 0.0
		if haut_t > 0.7: vus["titre_vu"] = true; GrandTitre.jouer(self)
	if etat == "jeu":
		j.interet = _interet(); sans_feu = 0.0 if _nb() >= 5 else sans_feu + (dt if combat.lieu < 0 else 0.0)
		if sans_feu > 75.0 and not vus.has("vent") and not vus.has("vent_dit") and ui.conseil.modulate.a < 0.05: vus["vent_dit"] = true; ui.conseiller(["Perdu ?", "#vent", "demander son chemin au vent"], 7.0)
		var pr: Feu = null
		for f in feux + ([lanterne] if _nb() == 5 and combat.faits.has(5) else []): if not f.allume and not combat.actif() and f.global_position.distance_to(j.global_position) < 2.6 + 1.6 * f.e + (1.3 if f == lanterne else 0.0) and j.etat == "sol": pr = f
		if pr != proche:
			proche = pr
			if pr: ui.demander(["#agir", ("Allumer le feu" if pr.numero != 4 else "Donner la braise") if pr != lanterne else "Allumer la grande lanterne"] if pr == lanterne or epreuves.ouverte(pr.numero) else [Epreuves.REFUS[pr.numero]])
			else: ui.ne_plus_demander()
		var pg: bool = proche == null and combat.premier.etat == "genoux" and combat.premier.t > 1.4 and combat.premier.global_position.distance_to(j.global_position) < 3.2 and j.etat in ["sol", "frappe"]
		if pg != pres_premier:
			pres_premier = pg
			if pg: ui.demander(["#agir", "Lui rendre sa flamme"])
			elif proche == null: ui.ne_plus_demander()
		if pg and Input.is_action_just_pressed("agir"): pres_premier = false; _rendre()
		var pa: bool = fini and proche == null and j.etat == "sol" and souvenirs.libre() and souvenirs.place().distance_to(j.global_position) < 2.8 and j.attente != "assis"
		if pa != pres_place:
			pres_place = pa
			if pa: ui.demander(["#agir", "S'asseoir"])
			elif proche == null: ui.ne_plus_demander()
		if pa and Input.is_action_just_pressed("agir"): pres_place = false; _s_asseoir()
		var pl: bool = not combat.actif() and not pg and not pa and proche == null and j.etat == "sol" and luret.proche_()
		var pi := pl and luret.invite()
		if pi != pres_luret:
			pres_luret = pi
			if pi: ui.demander(["#agir", "Caresser"])
			elif proche == null: ui.ne_plus_demander()
		if pl and Input.is_action_just_pressed("agir"): pres_luret = false; _caresser()
		var df := -1; if proche == null and not pg and not pa and not pl and j.etat == "sol" and combat.lieu < 0:
			for i in 5: if feux[i].allume and feux[i].global_position.distance_to(j.global_position) < 4.4 and (combat.peut_defier(i) or combat.peut_relever(i)): df = i
		if df != pres_defi:
			pres_defi = df
			if df >= 0: ui.demander(["#agir", "Défier encore son gardien" if not combat.peut_relever(df) else "Prendre la relève du gardien"])
			elif proche == null: ui.ne_plus_demander()
		if df >= 0 and Input.is_action_just_pressed("agir"):
			pres_defi = -1; ui.ne_plus_demander()
			if combat.peut_relever(df): combat.relever(df)
			else: combat.defier(df)
		if proche and Input.is_action_just_pressed("agir"):
			var f := proche; proche = null
			if f == lanterne: _finale()
			elif not epreuves.ouverte(f.numero): epreuves.tenter(f)
			else: _allumer(f)
	_image(dt)
func _interet() -> Vector3:                                              # ce que le veilleur regarde de lui-même : l'oiseau, un feu à allumer, une luciole
	var h := j.global_position + Vector3.UP * 1.6
	if souvenirs.actif >= 0 and souvenirs.vie > 0.3: return souvenirs.ancre[souvenirs.actif].origin + Vector3.UP * 1.4
	if luret.corps.visible and luret.pos.distance_to(j.global_position) < (12.0 if luret.etat != "suit" else 3.0): return luret.pos + Vector3.UP * 0.6
	if oiseau.etat != "loin" and oiseau.global_position.distance_to(h) < 16.0: return oiseau.global_position
	for f in feux: if not f.allume and f.global_position.distance_to(h) < 9.0: return f.global_position + Vector3.UP * 1.4
	for i in petits.corps.size(): if petits.eveil[i] < 0.0 and petits.corps[i].global_position.distance_to(h) < 8.0: return petits.corps[i].global_position + Vector3.UP * 0.5
	var d := 9.0; var b := Vector3.INF
	for i in lucioles.lieu.size(): if lucioles.pris_[i] == 0 and lucioles.pos[i].distance_to(h) < d: d = lucioles.pos[i].distance_to(h); b = lucioles.pos[i]
	return b
func _eau_proche(p: Vector3) -> Vector3:
	var b := Vector3(-40, Monde.MER, 12) + (Vector3(p.x + 40, 0, p.z - 12)).limit_length(17.0); var r: PackedVector2Array = m._ruisseau; for i in r.size() - 1: var q := Geometry2D.get_closest_point_to_segment(Vector2(p.x, p.z), r[i], r[i + 1]); if Vector2(p.x, p.z).distance_to(q) < Vector2(p.x - b.x, p.z - b.z).length(): b = Vector3(q.x, Monde.MER, q.y)
	return b

# --- réglages, image, sauvegarde -------------------------------------------------
func _image(dt: float) -> void:                                          # résolution intérieure ajustée pour rester fluide
	if opt["qualite"] != 0 or etat == "pause": return
	t_gpu += RenderingServer.viewport_get_measured_render_time_gpu(vp); n_gpu += 1
	if n_gpu >= 50 or n_gpu >= 12 and t_gpu / n_gpu > 15.0 and etat == "jeu" and combat.actif():                      # en combat, un pic n'attend pas : on allège tout de suite, on ne remonte que sans se presser
		var g := t_gpu / n_gpu; var long := n_gpu >= 50; t_gpu = 0.0; n_gpu = 0; var e := echelle
		var pe := minf(1.0, 1080.0 / maxf(1.0, float(get_window().size.y)))      # sur un très grand écran, la même finesse demande une part plus petite
		if g > 14.2: e = minf(echelle, maxf((0.7 if g < 15.4 else (0.6 if g < 17.5 else 0.5)) * pe, echelle - (0.15 if g > 16.0 else 0.05)))
		elif g < 11.8: e = minf(1.0, echelle + 0.05)
		if not long: pass
		elif echelle <= 0.51 * pe and g > 14.2: peine += 1
		elif g < 7.5 or (echelle >= 0.9 * pe and g < 12.0): peine -= 1
		else: peine = 0
		if peine >= 3 and allege < 2: _alleger(allege + 1)
		elif peine <= -12 and allege > 0: _alleger(allege - 1)
		if absf(e - echelle) > 0.01: echelle = e; get_viewport().scaling_3d_scale = e * (0.84 if allege == 2 else 1.0)
var peine := 0; var allege := 0
func _alleger(n: int) -> void:                                          # portable sur batterie : la puce tourne au ralenti, on enlève ce qui se voit le moins
	Feu.OMBRES = n < 1
	allege = n; peine = 0; var v := get_viewport(); v.mesh_lod_threshold = [lod0, 4.0, 5.0][n]; v.scaling_3d_mode = mode0 if n == 0 else Viewport.SCALING_3D_MODE_BILINEAR; v.scaling_3d_scale = echelle * (0.84 if n == 2 else 1.0)
	RenderingServer.directional_shadow_atlas_set_size(2048 if n == 0 else 1024, true); m.soleil.directional_shadow_max_distance = 52.0 if n == 0 else 34.0
func _qualite() -> void:
	if lod0 < 0.0: lod0 = get_viewport().mesh_lod_threshold; mode0 = get_viewport().scaling_3d_mode
	if allege > 0: _alleger(0)
	var n: Array = NIVEAUX[opt["qualite"]]; if n[1] > 0.0: echelle = n[1]
	else: echelle = 0.85
	get_viewport().scaling_3d_scale = echelle; ui.regl["qualite"].text = String(n[0]).capitalize()
var clos := false                                                         # la scène va être refaite : une attente qui se réveille encore n'a plus le droit d'écrire
func _relancer() -> void:
	clos = true
	for k in 2: RenderingServer.global_shader_parameter_set("fauche%d" % k, Vector4(0, 0, 0, 99))
	etat = "titre"; get_tree().paused = false
	for i in 6: RenderingServer.global_shader_parameter_set("feu%d" % i, Vector4(0, -999, 0, 0))
	RenderingServer.global_shader_parameter_set("brulure", Vector4(0, 0, 0, 99)); RenderingServer.global_shader_parameter_set("eclosion", Vector4(0, 0, 0, -1)); Engine.time_scale = 1.0; if allege > 0: _alleger(0)
	get_tree().reload_current_scene()
func _action(a: String) -> void:
	var p := a.split(":")
	match p[0]:
		"reprendre":
			if etat == "reglages": _reglages(false)
			else: _pauser(false)
		"musique", "effets", "voix", "souris", "secousse", "vitesse": opt[p[0]] = float(p[1]); _appliquer()
		"qualite": opt["qualite"] = (int(opt["qualite"]) + 1) % NIVEAUX.size(); _qualite()
		"ecran": opt["ecran"] = not opt["ecran"]; _appliquer()
		"inverse": opt["inverse"] = not opt["inverse"]; _appliquer()
		"eclats": opt["eclats"] = not opt["eclats"]; _appliquer()
		"grand": opt["grand"] = not opt["grand"]; _appliquer()
		"japonais": opt["japonais"] = not opt["japonais"]; _appliquer(); so.parler("Ici, le premier veilleur attendait les voyageurs.")
		"touche": ui.demander_touche(p[1], get_viewport().gui_get_focus_owner() as Button); return
		"touches": Touches.d_origine(); ui._fin_t("Les touches d'origine sont revenues.")
		"combats":                                                           # normaux, doux (parade plus large, blessures moitié moins fortes), aucun
			var c := 2 if not opt["combats"] else (1 if opt["doux"] else 0); c = (c + 1) % 3; opt["combats"] = c != 2; opt["doux"] = c == 1; _appliquer()
		"photo": _pauser(false); _photo()
		"sac": _pauser(false); _sac(true)
		"recommencer":
			if visite: _visiter(false)
			else: DirAccess.remove_absolute(ProjectSettings.globalize_path("user://partie.json")); _relancer()
		"quitter":
			if etat != "reglages": _sauver()
			_ecrire("user://options.json", opt); _partir()
	_ecrire("user://options.json", opt)
func _appliquer() -> void:
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Musique"), linear_to_db(maxf(0.001, float(opt["musique"]) * 0.9))); so.fort_effets = linear_to_db(maxf(0.001, float(opt["effets"]))); AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Voix"), linear_to_db(maxf(0.001, float(opt["voix"])))); j.sensi = lerpf(0.0006, 0.0050, float(opt["souris"])); j.secoue = float(opt["secousse"]); j.sensations = float(opt["vitesse"]); vol.force = float(opt["vitesse"]); Touches.force = minf(1.0, float(opt["secousse"])); j.sens_y = -1.0 if opt["inverse"] else 1.0; ui.regl["inverse"].text = "Oui" if opt["inverse"] else "Non"; j.combats = bool(opt["combats"]); ui.regl["combats"].text = "Aucun" if not opt["combats"] else ("Doux" if opt["doux"] else "Normaux"); ui.regl["eclats"].text = "Oui" if opt["eclats"] else "Non"
	if not test: _fenetre(DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN if opt["ecran"] else DisplayServer.WINDOW_MODE_WINDOWED)
	ui.regl["ecran"].text = "Oui" if opt["ecran"] else "Non"; ui.regl["grand"].text = "Grands" if opt["grand"] else "Normaux"; ui.regl["japonais"].text = "Japonais" if opt["japonais"] else "Français"; so.japonais = opt["japonais"]; ui.grand = opt["grand"]; ui.grossir()
func _fenetre(mode: DisplayServer.WindowMode) -> void:                    # une fenêtre aussi grande que l'écran ressemble au plein écran : elle prend les quatre cinquièmes
	if mode == DisplayServer.window_get_mode() and mode != DisplayServer.WINDOW_MODE_WINDOWED: return
	var deja := mode == DisplayServer.window_get_mode(); DisplayServer.window_set_mode(mode); if mode != DisplayServer.WINDOW_MODE_WINDOWED: return
	var u := DisplayServer.screen_get_usable_rect(DisplayServer.window_get_current_screen()); var t := DisplayServer.window_get_size(); if deja and t.x < u.size.x and t.y < u.size.y: return
	t = Vector2i(roundi(u.size.y * 0.8 * 16.0 / 9.0), roundi(u.size.y * 0.8)); DisplayServer.window_set_size(t); DisplayServer.window_set_position(u.position + (u.size - t) / 2)
func _ecrire(ch: String, d: Dictionary) -> void: var f := FileAccess.open(ch, FileAccess.WRITE); if f: f.store_string(JSON.stringify(d))
func _lire(ch: String) -> Dictionary:
	if not FileAccess.file_exists(ch): return {}
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(ch)); return d if d is Dictionary else {}
func _lire_options() -> void:
	var d := _lire("user://options.json")
	for k in opt: if d.has(k) and typeof(d[k]) in [TYPE_FLOAT, TYPE_BOOL]: opt[k] = d[k]
	opt["qualite"] = clampi(int(opt["qualite"]), 0, 3)
	for k in ["musique", "effets", "voix", "souris", "secousse", "vitesse"]: var sl := ui.regl[k].get_node(k) as HSlider; sl.set_value_no_signal(float(opt[k])); sl.get_meta("dit").call(float(opt[k]))
	_appliquer()
func _sauver() -> void:
	if test or clos: return
	var q := j.dernier_sur; _ecrire(_ou(), {"feux": feux.map(func(f: Feu) -> bool: return f.allume), "lanterne": lanterne.allume, "lucioles": lucioles.liste(), "petits": petits.ordre, "crosses": crosses.ordre, "epreuves": epreuves.faite, "fresque": grotte.revele, "luret": luret.ami, "apaises": combat.faits.keys(), "sac": sac.garder(), "gardiens": combat.gardiens(), "temps": temps, "duree": duree, "fil": fil.liste(), "vus": vus.keys(), "p": [q.x, q.y, q.z]})
## La visite : du titre, droit au sommet de la tour, pour qui n'a que cinq minutes. Elle s'écrit dans un autre fichier : la vraie partie n'est ni lue ni touchée.
static var visite := false
const VISITE := {"feux": [true, true, true, true, true], "apaises": [0, 1, 2, 3, 4, 6], "epreuves": [true, true, true, true, true], "luret": true, "temps": 1.0, "duree": 1.0, "vus": ["titre_vu", "frappe_dit", "plane", "vent_dit", "lecon"]}
func _rappel() -> void:                                                   # il n'a pas eu la leçon : les trois gestes utiles, l'un après l'autre
	while combat.lieu < 0 or etat != "jeu" or combat.outre.occupe: await get_tree().create_timer(0.3, false).timeout
	for l in [["#frappe", "frapper, ou contrer pile quand son arme brille"], ["#roule", "esquiver", "#saute", "sauter par-dessus l'ombre"], ["#forme", "lancer une forme de feu"]]:
		while ui.phrase.modulate.a > 0.1: await get_tree().create_timer(0.3, false).timeout      # sa voix d'abord
		ui.conseiller(l, 5.0); await get_tree().create_timer(6.0, false).timeout
func _ou() -> String: return "user://visite.json" if visite else "user://partie.json"
func _visiter(o: bool) -> void:
	clos = true; visite = o; DirAccess.remove_absolute(ProjectSettings.globalize_path("user://visite.json")); _relancer()
func _charger() -> void:
	if test: return
	var d := _lire(_ou()); if visite and d.is_empty(): d = VISITE.duplicate(true); d["p"] = [m.sommet.x + 1.2, m.sommet.y + 0.1, m.sommet.z + 6.0]
	if d.is_empty(): return
	var l: Array = d.get("feux", []); for i in mini(5, l.size()): if l[i]: feux[i].allumer(true); moments.jouer(i, true)
	for k: Variant in d.get("vus", []): vus[str(k)] = true                    # conseils et titre déjà vus
	var n := _nb(); j.elans_max = 1 + n; temps = float(d.get("temps", 0.0)); duree = float(d.get("duree", 0.0)); fil.reprendre(d.get("fil", [])); lucioles.reprendre(d.get("lucioles", [])); petits.reprendre(d.get("petits", [])); crosses.reprendre(d.get("crosses", [])); var ep: Array = d.get("epreuves", [true, false, false, false, false]); for i in mini(5, l.size()): if l[i] and i < ep.size(): ep[i] = true
	epreuves.reprendre(ep); grotte.reprendre(d.get("fresque", false)); luret.reprendre(d.get("luret", false)); heure = [0.0, 0.16, 0.34, 0.52, 0.70, 0.84][n]
	if d.get("lanterne", false): lanterne.allumer(true); lanterne.air.visible = false; m.aube = true; heure = 0.15; fini = true
	var ap: Array = d.get("apaises", range(5)); for i in 5: if feux[i].allume: if i in ap.map(func(x: Variant) -> int: return int(x)): combat.faits[i] = true
	for i in 5: if feux[i].allume: combat.appeler(i, true)
	for k: Variant in ap: if int(k) == 6: combat.faits[6] = true; grelot = true
	if fini or ap.any(func(x: Variant) -> bool: return int(x) == 5): combat.faits[5] = true
	sac.reprendre(d.get("sac", {}), range(5).filter(func(i: int) -> bool: return combat.faits.has(i)).size())
	combat.rendre_gardiens(d.get("gardiens", []))
	if n == 5 and not fini: lanterne.appel.visible = true; lanterne.appel.material_override.set_shader_parameter("force", 0.5)      # le phare de la tour appelle encore
	heure_but = heure; _courants(); var p: Array = d.get("p", []); if p.size() == 3 and n > 0: j.position = Vector3(p[0], p[1] + 0.2, p[2]); j.dernier_sur = j.position; j.reset_physics_interpolation()
