class_name Rondier extends Colosse
## Le Dernier Rondier. Sa ronde ne s'arrête plus. Il souffle sa propre flamme et ressort d'une autre : la chandelle qui s'embrase dit laquelle.
## Un coup de sabre éteint une chandelle ; le frapper avant qu'il n'en sorte le jette à terre.
const PALETTE := {"c_peau": Vector3(0.165, 0.125, 0.10), "c_toile_a": Vector3(0.095, 0.075, 0.062), "c_toile_b": Vector3(0.275, 0.215, 0.165), "c_bois_a": Vector3(0.075, 0.06, 0.055), "c_bois_b": Vector3(0.20, 0.155, 0.125), "c_corde_a": Vector3(0.56, 0.485, 0.375), "c_corde_b": Vector3(0.90, 0.83, 0.69), "c_pied": Vector3(0.085, 0.07, 0.065), "c_fer_a": Vector3(0.165, 0.17, 0.185), "c_fer_b": Vector3(0.36, 0.33, 0.31), "noyade": 0.0, "mouille": 0.10, "couleur_feu": Color("ff6a3a")}
const ROUGE := Color("ff7a48"); const NB := 8; const DELAI := 0.70
var absent := false; var ici := -1; var cires: Array[float] = []; var clartes: Array[float] = []; var sorti_t := 9.0; var souffle_h := OmniLight3D.new(); var cierge: MeshInstance3D; var m_cierge: ShaderMaterial; var frappe_vue := 0.0; var retour := 0.0; var ronde_t := 0.0; var grace := 0.0
func _init() -> void:
	qui = 3; fichier = "rondier"; K = 2.85; GROS_ARME = 1.42; LONG_RAME = 1.95; pv_plein = 82.0; signature = [4, 9]; ouvre_colere = 6; POIDS_POSTURE = 18.0; DUREE_ARRIVEE = 9.2; FLAMME = 5.0; teinte_plateau = Color(1.0, 0.80, 0.60); teinte_lampe = ROUGE; clarte_heros = 1.35; teinte_sillon = Color("ff8a5a"); recul_vue = 2.35; taille = 1.65; clarte_lampe = 1.5
	GESTES = {
		"c_estoc": {"dur": 2.00, "verrou": 0.74, "arme": [[0.81, 1.00, 1.0]], "chocs": [[0.86, "perce"]], "avance": [0.40, 0.98, 9.0, 4.0], "suite": 1.34},
		"c_taille": {"arme_loin": [0.24, 0.80, 3.5], "dur": 1.95, "verrou": 0.70, "arme": [[0.78, 0.92, 1.0]], "chocs": [[0.84, "sol"]], "avance": [0.36, 0.86, 7.0, 3.4], "suite": 1.24},
		"c_revers": {"dur": 1.85, "verrou": 0.46, "arme": [[0.55, 0.76, 1.0]], "chocs": [[0.62, "rase"]], "avance": [0.10, 0.62, 6.0, 3.6], "suite": 1.10},
		"c_triple": {"arme_loin": [0.24, 0.94, 3.6], "dur": 3.05, "verrou": 0.50, "verrous": [[0.50, 0.70], [0.84, 1.06], [1.72, 9.0]], "arme": [[0.60, 0.74, 1.0], [0.94, 1.08, 1.0], [1.83, 1.97, 1.5]], "chocs": [[0.62, "perce"], [0.96, "perce"], [1.88, "sol"]], "avance": [0.20, 1.84, 7.0, 3.5], "suite": 2.30},
		"c_moulinet": {"dur": 3.00, "verrou": 0.72, "arme": [[0.80, 1.10, 1.0], [1.12, 1.50, 1.0], [1.52, 1.90, 1.0]], "chocs": [[0.80, "air"], [1.16, "air"], [1.54, "rase"]], "avance": [0.74, 1.90, 5.0, 2.6], "suite": 2.30},
		"c_saut": {"dur": 2.60, "verrou": 1.20, "arme": [[1.26, 1.38, 1.5]], "chocs": [[0.62, "pas"], [1.30, "plonge"]], "saut": [0.62, 1.30, 3.8, 2.3], "suite": 2.00},
		"c_ronde": {"dur": 1.90, "verrou": 0.60, "chocs": [[0.05, "inspire"], [DELAI, "souffle"]], "suite": 1.90},
		"c_surgir": {"arme_loin": [0.20, 0.62, 3.3], "dur": 1.85, "verrou": 0.52, "arme": [[0.58, 0.84, 1.0]], "chocs": [[0.62, "rase"]], "avance": [0.20, 0.66, 15.0, 3.1], "suite": 1.16},
		"d_surgir": {"dur": 1.90, "verrou": 0.44, "arme": [[0.50, 0.88, 1.5]], "chocs": [[0.52, "perce"]], "avance": [0.16, 0.86, 17.0, 3.4], "suite": 1.24},
		"c_pied": {"dur": 1.70, "verrou": 0.56, "corps": [0.70, 0.86, 1.0, 1.15], "chocs": [[0.74, "talon_"]], "suite": 1.05},
		"d_pied": {"dur": 1.70, "verrou": 0.56, "corps": [0.70, 0.86, 1.0, 1.15], "chocs": [[0.74, "talon_"]], "suite": 0.98},
		"d_faux": {"dur": 2.60, "verrou": 0.76, "arme": [[0.92, 1.46, 1.5]], "chocs": [[0.34, "tourbillon"], [0.94, "air"], [1.20, "rase"]], "avance": [0.90, 1.44, 6.0, 2.8], "tour": [0.94, 1.48], "suite": 1.90},
		"d_pluie": {"dur": 4.20, "verrou": 0.48, "verrous": [[0.48, 0.70], [0.82, 1.00], [1.12, 1.30], [1.84, 2.08], [2.66, 9.0]], "arme": [[0.59, 0.71, 1.0], [0.85, 1.01, 1.0], [1.15, 1.31, 1.0], [1.96, 2.10, 1.0], [2.84, 3.00, 1.5]], "chocs": [[0.62, "rase"], [0.92, "air"], [1.22, "rase"], [1.98, "perce"], [2.88, "embrase"]], "avance": [0.14, 2.86, 8.0, 3.9], "suite": 3.45}}
	PIEDS = [[1.5, ["c_pied", "c_estoc"], 0, 0.4, 1], [1.5, ["c_revers", "c_taille"], 0, 0.5, 1], [1.5, ["c_moulinet"], 0, 0.4, 1], [1.5, ["d_faux"], 1, 0.4, 1], [1.5, ["d_pied", "d_surgir"], 1, 0.4, 1], [1.5, ["c_revers", "d_faux"], 1, 0.5, 1]]
	PHRASES = [
		[5.0, ["c_estoc"], 0, 0.20, 2], [4.0, ["c_taille", "c_revers"], 0, 0.35, 4], [4.5, ["c_triple"], 0, 0.45, 4], [10.0, ["c_saut"], 0, 0.40, 3], [9.0, ["c_ronde", "c_surgir"], 0, 0.45, 3], [4.0, ["c_taille", "c_revers", "c_moulinet"], 0, 0.6, 2],
		[4.5, ["d_pluie"], 1, 0.55, 4], [5.0, ["d_faux", "c_estoc"], 1, 0.45, 3], [11.0, ["c_saut", "d_faux"], 1, 0.5, 3], [9.0, ["c_ronde", "d_surgir", "c_ronde", "c_surgir"], 1, 0.6, 4], [8.0, ["c_ronde", "d_surgir", "c_triple"], 1, 0.6, 2], [6.0, ["d_surgir", "c_taille", "c_revers"], 1, 0.5, 3]]
func masse() -> float: return super() * 1.06
func preparer(c: Node, i: int) -> void:
	super(c, i)
	for x in mats: for k: String in PALETTE: x.set_shader_parameter(k, PALETTE[k])
	for n: String in ["rame", "fanal", "maillon"]: if pieces.has(n): (pieces[n].material_override as ShaderMaterial).set_shader_parameter("plein", 0.0)      # leurs flammes sont peintes, pas portées
	feu.get_parent().remove_child(feu); rame.add_child(feu); feu.position = Vector3(0, LONG_RAME * 0.76, 0.16); feu.omni_range = 7.5
	add_child(souffle_h); souffle_h.top_level = true; souffle_h.light_color = Color("ff8c50"); souffle_h.omni_range = 7.0; souffle_h.omni_attenuation = 1.6; souffle_h.light_energy = 0.0; souffle_h.shadow_enabled = false
	ml.set_shader_parameter("teinte", Color("cfe6ff")); for x in mats: x.set_shader_parameter("mourante", 1.0)
	m_cierge = mo.shader("colosse"); for k: String in PALETTE: m_cierge.set_shader_parameter(k, PALETTE[k])
	m_cierge.set_shader_parameter("mourante", 1.0)
	cierge = MeshInstance3D.new(); cierge.mesh = _tailler_cierge(); cierge.material_override = m_cierge; cierge.visible = false; add_child(cierge); cierge.top_level = true
	for k in NB: cires.append(1.0); clartes.append(0.0)
func _tailler_cierge() -> ArrayMesh:                                       # le dernier cierge de son manteau, tombé devant lui : c'est celui-là qu'on rallume
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var pr_ := [[0.34, 0.0], [0.30, 0.05], [0.17, 0.10], [0.145, 0.30], [0.15, 0.62], [0.12, 0.66], [0.0, 0.63]]; var fl := [[0.0, 0.66], [0.035, 0.70], [0.055, 0.78], [0.03, 0.90], [0.0, 1.02]]
	for q in [[pr_, Color(0.9, 0.5, 0.0, 1.0)], [fl, Color(1.0, 0.5, 1.0, 1.0)]]:
		var l: Array = q[0]; st.set_color(q[1])
		for a in l.size() - 1:
			for k in 14:
				var p: Array = []; for e: Array in [[a, k], [a + 1, k], [a + 1, k + 1], [a, k + 1]]: var an := float(e[1]) / 14.0 * TAU; var r := float(l[e[0]][0]) * (1.0 + 0.16 * sin(an * 3.0 + float(l[e[0]][1]) * 5.0) * float(q[0] == pr_)); p.append(Vector3(cos(an) * r, float(l[e[0]][1]), sin(an) * r))
				for m: int in [0, 1, 2, 0, 2, 3]: st.add_vertex(p[m])
	st.generate_normals(); return st.commit()
func lieu_() -> Node3D: return load("res://scripts/ronde.gd").new() if ResourceLoader.exists("res://scripts/ronde.gd") else Greve.new()
# ---- Les chandelles
func ou_(i: int) -> Vector3:
	if greve and greve.has_method("chandelle"): return centre + (greve.chandelle(i) as Vector3) * Vector3(1, 0, 1)
	var a := (i + 0.5) * TAU / NB; return centre + Vector3(sin(a), 0, cos(a)) * 13.0
func _vives() -> int: return cires.filter(func(x: float) -> bool: return x > 0.5).size()
func _eteindre(i: int) -> void:
	if i < 0 or cires[i] < 0.5: return
	cires[i] = 0.0; if greve and greve.has_method("souffler"): greve.souffler(i)
	combat.jeu.so.jouer("eteint", 0.9, 1.1); _embrun(ou_(i) + Vector3.UP * 2.6, Vector3.UP, 0.6)
func _rallumer() -> void: for k in NB: cires[k] = 1.0
func _choisir() -> int:
	var l: Array = []
	for i in NB: if cires[i] > 0.5 and i != ici: var d := ((j.global_position - ou_(i)) * Vector3(1, 0, 1)).length(); if d > 3.2: l.append([absf(d - 6.0), i])
	if l.is_empty(): return -1
	l.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0]); return l[randi() % mini(2, l.size())][1]
func _montrer(o: bool) -> void:
	absent = not o; corps.visible = o; rame.visible = o; fanal.visible = o; for r: Dictionary in rubans: (r.pts as Array).clear()
	if not o: lueur.visible = false
func _disparaitre() -> void:
	var i := _choisir(); var so: Node = combat.jeu.so; so.jouer("eteint", 1.2, 0.8, 0.0); _embrun(milieu(), Vector3.UP, 0.9); if i < 0: file = []; return
	ici = i; _montrer(false); var c := ou_(i); var v := (j.global_position - c) * Vector3(1, 0, 1); global_position = c + v.normalized() * 1.1; cap = atan2(v.x, v.z); so.jouer("rallume", 1.0, 0.7, 0.0); so.jouer("signal", 0.7, 0.7, 0.0)
	if not combat.jeu.vus.has("ronde_dit"): combat.jeu.vus["ronde_dit"] = true; grace = 0.7; combat.jeu.ui.conseiller(["Il ressort de la chandelle qui s'embrase. Frappe-la avant lui, il tombera."], 7.0)
func _reparaitre() -> void:
	if not absent: return
	_montrer(true); sorti_t = 0.0; var so: Node = combat.jeu.so; so.jouer("allume", 1.0, 0.6, 0.0); so.jouer("fouet", 0.9, 0.7); _onde(global_position, 0.9); _embrun(global_position + Vector3.UP, Vector3.UP, 1.0); j.secousse = maxf(j.secousse, 0.3)
# ---- Le socle, adapté à quelqu'un qui n'est pas toujours là
func _lancer(i: int) -> void:
	if "c_ronde" in (PHRASES[i][1] as Array) and _vives() == 0: i = [2, 1, 5].pick_random() if not colere else [6, 7, 11].pick_random()
	super(i)
func attaquer() -> void:
	if _vives() > 0 and (retour > 0.0 or a_ouvert or not colere) and (retour > 0.0 or vecu - ronde_t > (6.0 if ronde_t <= 0.0 else (15.0 if not colere else 11.0))):
		retour = 0.0; ronde_t = maxf(vecu, 0.01); rame_t = ronde_t; _lancer(signature[int(colere)]); return      # sa ronde : on la voit tôt, elle revient toujours, et de loin il ne marche pas
	super()
func _prochain(fondu: float) -> void:
	if absent: _reparaitre()
	super(fondu)
func toucher(n: int, d: Vector3) -> void:
	if not absent: super(n, d); return
	var i := ici; combat.jeu.ui.conseiller([], 0.0); _reparaitre(); _eteindre(i); combat.jeu._impact(milieu()); j.coup = maxf(j.coup, 0.8); pv = maxf(1.0, pv - 3.0 * combat.jeu.sac.force()); briser(d, 3.0)      # pris au saut de la flamme
	if not colere and pv <= pvm * 0.5: _rage()
func ou_toucher(o: Vector3) -> Vector3: return super(o) if not absent else ou_(ici) + Vector3.UP * 1.4
func _rage() -> void: _reparaitre(); super()
func _finir() -> void: _reparaitre(); super()
func riposter() -> void: if not absent: super()
func ranger() -> void: super(); _montrer(true); cierge.visible = false; souffle_h.light_energy = 0.0
func devenir(k: int, niv := 0) -> void: super(k, niv); _montrer(true); _rallumer(); ici = -1; cierge.visible = false; retour = 0.0; ronde_t = 0.0
func _voir_coque(o: bool) -> void: super(o); if pieces.has("traine"): pieces.traine.visible = o
func _eclater() -> void: super(); _rallumer(); combat.jeu.so.jouer("allume", 1.2, 0.6, 0.0)
# ---- Chaque image
func avancer(dt: float) -> void:
	if etat == "arrive" and en_scene:                                      # il fait sa ronde, de dos ; il ne sait pas encore qu'il y a quelqu'un
		var u := clampf(t / 3.15, 0.0, 1.0); global_position = centre + Vector3(-3.3, 0, 3.6).lerp(Vector3(0, 0, -1.0), u); cap = lerp_angle(atan2(3.3, -4.6), 0.0, smoothstep(5.0, 6.7, t))
	super(dt); if etat == "loin": return
	sorti_t += dt; frappe_vue = maxf(0.0, frappe_vue - dt)
	if absent and grace > 0.0 and t > 1.0 and geste == "c_ronde": var pr_ := dt * vitesse; t -= minf(pr_, grace); grace -= pr_      # la première fois, il laisse le temps de comprendre
	if absent and (etat != "frappe" or file.is_empty() and geste == "c_ronde" and t > 1.85): _reparaitre()
	if etat == "guette" and (j.global_position - global_position).length() > 11.0: retour += dt
	if vivant() and j.etat == "frappe" and frappe_vue <= 0.0:                 # passer la lame dans une flamme l'éteint
		for k in NB: if cires[k] > 0.5 and not (absent and k == ici) and ((j.global_position - ou_(k)) * Vector3(1, 0, 1)).length() < 1.9: frappe_vue = 0.4; _eteindre(k)
	for k in NB:
		var veut := cires[k]
		if etat == "arrive" and en_scene: veut = (1.0 if t < 0.9 + 0.36 * k else 0.0) if t < 7.6 else 2.0 - smoothstep(8.2, 9.2, t)
		elif etat == "felure": veut = 0.0 if t < 2.05 else 2.0
		elif etat == "fin": veut = 0.0 if t < FLAMME + 0.15 * k else 1.0
		elif k == ici and (absent or sorti_t < 0.35): veut = 2.0
		clartes[k] = lerpf(clartes[k], veut, 1.0 - exp(-(20.0 if veut > clartes[k] else 9.0) * dt)); if greve and greve.has_method("braise"): greve.braise(k, clartes[k])
	var b := Basis(Vector3.UP, cap + tors); souffle_h.global_position = milieu() + b * Vector3(0, 1.0, 1.2); souffle_h.light_energy = (0.0 if absent else (0.55 if not colere else 1.1) + 2.5 * maxf(0.0, 1.0 - sorti_t * 2.5)) * (0.9 + 0.1 * sin(vecu * 11.0)) * (1.0 if etat != "fin" else lerpf(0.1, 1.2, eteint_))
	if etat == "fin": cierge.visible = t > 2.6; cierge.global_transform = Transform3D(Basis.from_scale(Vector3.ONE * 1.25), ou_fanal()); m_cierge.set_shader_parameter("feu", eteint_ * (0.9 + 0.1 * sin(vecu * 13.0))); m_cierge.set_shader_parameter("rendu", 1.0); souffle_h.global_position = ou_fanal() + Vector3.UP * 1.2
func _choc_(g: String) -> void:
	var so: Node = combat.jeu.so; var b := Basis(Vector3.UP, cap); var bout := rame.global_transform * Vector3(0, LONG_RAME * 0.95, 0)
	match g:
		"inspire": so.jouer("inspire", 1.2, 0.8, 0.0)
		"souffle": _disparaitre()
		"perce": so.jouer("fouet", 1.0, 1.05); so.jouer("arme", 0.6, 1.2); _embrun(bout, b * Vector3.BACK, 0.4)
		"plonge": so.jouer("fouet", 0.8, 0.8); super("sol"); if colere: _cracher(bout, 5)
		"embrase": super("sol"); _cracher(bout, 3)
		"talon_": so.jouer("frappe_sol", 0.8, 1.0); so.jouer("choc", 0.5, 0.9)
		_: super(g)
func _cracher(p: Vector3, nb: int) -> void:                                 # la cire en feu court dans les joints du pavé
	p.y = centre.y; var d := ((p - global_position) * Vector3(1, 0, 1)).normalized(); for k in nb: _trainer(p, d.rotated(Vector3.UP, (k - (nb - 1) * 0.5) * (TAU / nb if nb > 3 else 0.62)), 7.0); (trainees[-1].m as ShaderMaterial).set_shader_parameter("teinte", Color("ff6a3a"))
func _peindre_(dt: float) -> void:
	super(dt); var pl := 1.0
	if etat == "arrive" and en_scene: pl = lerpf(0.16, 1.0, smoothstep(7.5, 7.8, t)) + 1.2 * maxf(0.0, 1.0 - absf(t - 7.75) * 3.0)
	elif etat == "frappe" and geste == "c_ronde": pl = 1.0 - smoothstep(DELAI - 0.12, DELAI, t) if t < DELAI else 0.0
	elif etat == "fin": pl = lerpf(maxf(0.0, 1.0 - t * 0.5), 0.8, eteint_)
	pl += 1.4 * maxf(0.0, 1.0 - sorti_t * 2.5); feu.light_energy = clarte_lampe * pl * (0.9 + 0.1 * sin(vecu * 12.0)) if not absent else 0.0
	for x in mats: x.set_shader_parameter("feu", pl * (1.0 if not colere else 1.2))
# ---- L'arrivée
func plans() -> Array:
	return [[0.0, 3.4, Vector3(2.6, 1.10, 15.2), Vector3(1.7, 1.25, 12.6), Vector3(-1.4, 2.0, 1.0), Vector3(-0.4, 2.2, -1.0), 33.0, 30.0],
		[3.4, 5.9, Vector3(-3.1, 3.3, 1.7), Vector3(-2.5, 3.5, 1.2), Vector3(0.15, 3.75, -1.0), Vector3(0.05, 3.85, -1.0), 37.0, 31.0],
		[5.9, 9.2, Vector3(2.7, 0.55, 6.2), Vector3(1.8, 0.75, 8.8), Vector3(0.0, 2.5, -1.0), Vector3(-0.1, 2.7, -1.0), 48.0, 55.0]]
func moments() -> Array: return [[0.9, "eteint_"], [1.62, "eteint_"], [2.34, "eteint_"], [4.4, "entend"], [6.1, "dit"], [7.6, "frappe_"]]
func moment(q: String) -> void:
	var so: Node = combat.jeu.so; var p := global_position
	match q:
		"eteint_": so.jouer("eteint", 0.7, 0.9 + 0.1 * randf()); so.jouer("pas_lourd", 0.7, 0.8)
		"entend": so.jouer("inspire", 0.8, 0.6, 0.0); so.jouer("craque", 0.4, 0.9)
		"dit": combat.jeu.ui.dire(pr.mot, 2.4)
		"frappe_": so.jouer("frappe_sol", 1.2, 0.8, 0.0); so.jouer("allume", 1.1, 0.6, 0.0); so.jouer("dong", 0.7, 0.8); j.secousse = 0.7; _onde(p, 1.6); _embrun(p + Vector3(0, 0, 0.6), Vector3.UP, 1.0)
func _pendre(_dt: float) -> void:                                          # la corne bat contre sa hanche
	for x in maillons: x.visible = false
	var i := sq.find_bone(anneau_os); var tf := sq.global_transform * (sq.get_bone_global_pose(i) * sq.get_bone_global_rest(i).affine_inverse()); fanal_p = tf * anneau_o; var bas := Vector3.DOWN.lerp(-tf.basis.y.normalized(), 0.35).normalized(); var x := bas.cross(Basis(Vector3.UP, cap + tors) * Vector3.BACK).normalized()
	fanal.global_transform = Transform3D(Basis(x, -bas, x.cross(-bas)).orthonormalized() * Basis.from_scale(Vector3.ONE * K), fanal_p)
