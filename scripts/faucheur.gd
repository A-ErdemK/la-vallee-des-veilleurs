class_name Faucheur extends Colosse
## Le Grand Faucheur. Un épouvantail qu'on a laissé finir le champ tout seul. Chacun de ses coups tond le blé, et sa vue en dépend :
## dans l'herbe haute il te cherche et frappe au jugé ; sur le chaume, il te voit, il bondit et il enchaîne.
const PALETTE := {"c_peau": Vector3(0.50, 0.44, 0.32), "c_toile_a": Vector3(0.27, 0.235, 0.18), "c_toile_b": Vector3(0.47, 0.42, 0.33), "c_bois_a": Vector3(0.17, 0.115, 0.08), "c_bois_b": Vector3(0.42, 0.31, 0.22), "c_corde_a": Vector3(0.52, 0.38, 0.17), "c_corde_b": Vector3(0.86, 0.69, 0.38), "c_pied": Vector3(0.12, 0.10, 0.075), "noyade": 0.0, "mouille": 0.12, "flamme_y": -0.19, "couleur_feu": Color("f0c860")}
var vu := 1.0; var perdu := Vector3.ZERO; var cherche := 0.0; var demi_g := Node3D.new(); var al_l := Vector3(0.4, -0.12, -0.9); var vol_t := -1.0; var vol0 := Vector3.ZERO; var vol_d := Vector3.ZERO; var vol_n := 0; var g_avant := []; var ouvert := 0.0
func _init() -> void:
	qui = 1; fichier = "faucheur"; K = 3.2; pv_plein = 58.0; signature = [3, 9]; POIDS_POSTURE = 17.0; LAME = Vector3(0, -0.20, -0.66); DUREE_ARRIVEE = 9.4; teinte_plateau = Color(1.0, 0.86, 0.66); teinte_lampe = Color("ffcf7a"); clarte_heros = 2.0; teinte_sillon = Color("e9d9a6"); recul_vue = 2.75
	GESTES = {
		"c_fauche": {"dur": 2.40, "verrou": 0.74, "arme": [[0.93, 1.12, 1.0]], "chocs": [[0.98, "fauche"]], "avance": [0.40, 1.04, 4.6, 5.0], "suite": 1.40},
		"c_revers": {"dur": 2.05, "verrou": 0.46, "arme": [[0.65, 0.84, 1.0]], "chocs": [[0.72, "fauche"]], "avance": [0.16, 0.76, 4.6, 4.8], "suite": 1.22},
		"c_moisson": {"dur": 4.40, "verrou": 0.70, "verrous": [[0.74, 1.12], [1.69, 2.07], [2.64, 9.0]], "arme": [[0.95, 1.12, 1.0], [1.90, 2.07, 1.0], [2.85, 3.02, 1.5]], "chocs": [[1.0, "fauche"], [1.95, "fauche"], [2.90, "fauche"]], "avance": [0.55, 2.95, 4.2, 4.6], "suite": 3.7},
		"c_pique": {"dur": 3.20, "verrou": 0.98, "arme": [[1.22, 1.36, 1.5]], "chocs": [[1.30, "plante"], [2.62, "arrache"]], "avance": [0.40, 1.24, 5.0, 5.4], "suite": 2.70},
		"c_croc": {"biais": 0.12, "dur": 2.50, "verrou": 0.64, "arme_loin": [0.30, 0.90, 5.2], "arme": [[1.07, 1.26, 1.0]], "chocs": [[0.82, "tend"], [1.20, "croche"]], "avance": [0.30, 0.86, 7.0, 6.0], "suite": 1.62},
		"c_bond": {"dur": 2.80, "verrou": 1.16, "arme": [[1.36, 1.48, 1.5]], "chocs": [[0.72, "elan"], [1.42, "tombe"]], "saut": [0.72, 1.42, 4.2], "suite": 2.0},
		"c_tour": {"dur": 3.10, "verrou": 0.72, "arme": [[0.95, 1.70, 1.5]], "chocs": [[0.28, "tourbillon"], [0.98, "cercle"], [1.36, "fauche"]], "avance": [0.92, 1.66, 4.6, 2.8], "tour": [0.94, 1.72], "suite": 2.35},
		"c_pied": {"dur": 1.55, "verrou": 0.44, "corps": [0.58, 0.74, 1.0, 1.35], "chocs": [[0.62, "talon"]], "suite": 1.0},
		"c_aveugle": {"dur": 3.60, "verrou": 0.80, "arme": [[0.97, 1.16, 1.0]], "chocs": [[1.02, "fauche"], [1.60, "plante"], [2.95, "arrache"]], "avance": [0.40, 1.08, 5.0, 4.6], "suite": 3.0},
		"d_aveugle": {"dur": 3.40, "verrou": 0.50, "arme": [[0.70, 0.90, 1.0]], "gauche": [[0.70, 0.90, 1.0]], "chocs": [[0.76, "fauche"], [1.34, "bute"]], "avance": [0.20, 0.84, 9.0, 3.4], "suite": 2.9},
		"d_pied": {"dur": 1.55, "verrou": 0.44, "corps": [0.58, 0.74, 1.0, 1.35], "chocs": [[0.62, "talon"]], "suite": 0.95},
		"d_ciseaux": {"dur": 1.90, "verrou": 0.50, "arme": [[0.70, 0.90, 1.0]], "gauche": [[0.70, 0.90, 1.0]], "chocs": [[0.76, "fauche"]], "avance": [0.20, 0.80, 8.0, 3.4], "suite": 1.15},
		"d_rafale": {"corps": [2.22, 2.34, 1.5, 1.35], "lent": [0.44, 0.76], "arme_loin": [1.64, 2.18, 3.7], "dur": 3.60, "verrou": 0.40, "verrous": [[0.44, 0.64], [0.78, 0.96], [1.10, 1.28], [1.42, 1.60], [2.00, 9.0]], "arme": [[0.53, 0.64, 1.0], [1.17, 1.28, 1.0], [2.20, 2.34, 1.5]], "gauche": [[0.85, 0.96, 1.0], [1.49, 1.60, 1.0]], "chocs": [[0.56, "fauche"], [0.88, "fauche"], [1.20, "fauche"], [1.52, "fauche"], [2.24, "plante"]], "avance": [0.20, 2.20, 4.4, 3.4], "suite": 2.85},
		"d_lance": {"signal": [0.78], "dur": 2.80, "verrou": 0.62, "chocs": [[0.78, "lance"]], "suite": 2.2}}
	PIEDS = [[1.6, ["c_pied", "c_fauche"], 0, 0.6, 1], [1.6, ["c_pied", "c_tour"], 0, 0.7, 1], [1.6, ["d_pied", "d_rafale"], 1, 0.8, 1], [1.6, ["d_pied", "d_ciseaux"], 1, 0.6, 1], [1.6, ["d_rafale"], 1, 0.8, 1], [1.6, ["c_revers", "c_tour"], 0, 0.6, 1], [1.6, ["c_revers", "c_pique"], 0, 0.5, 1]]
	PHRASES = [
		[5.5, ["c_fauche", "c_revers"], 0, 0.45, 4], [6.0, ["c_pique"], 0, 0.3, 3], [6.5, ["c_croc", "c_fauche"], 0, 0.5, 3], [7.0, ["c_moisson"], 0, 0.5, 3], [11.0, ["c_bond"], 0, 0.4, 2], [11.0, ["c_bond", "c_tour"], 0, 0.5, 2],
		[4.5, ["d_rafale"], 1, 0.6, 5], [6.0, ["d_ciseaux", "d_ciseaux"], 1, 0.5, 4], [12.0, ["c_bond", "d_ciseaux"], 1, 0.5, 4], [9.0, ["d_lance", "d_ciseaux"], 1, 0.6, 4],
		[-99.0, ["c_aveugle"], 0, 0.3, 0], [-99.0, ["d_aveugle"], 1, 0.3, 0]]                      # au jugé : 10 et 11, jamais choisis au hasard
func preparer(c: Node, i: int) -> void:
	super(c, i)
	for x in mats: for k: String in PALETTE: x.set_shader_parameter(k, PALETTE[k])
	add_child(demi_g); demi_g.top_level = true
	for n: String in ["demi_d", "demi_g"]:                               # la faux rompue : une moitié dans chaque main
		if not pieces.has(n): continue
		var p: MeshInstance3D = pieces[n]; var pa := p.get_parent(); pa.remove_child(p); p.transform = Transform3D.IDENTITY; p.visible = false; (p.material_override as ShaderMaterial).set_shader_parameter("arme", 1.0); (rame if n == "demi_d" else demi_g).add_child(p)
	for x in maillons: x.visible = false
func lieu_() -> Node3D: return Champ.new()
func devenir(k: int, niv := 0) -> void: super(k, niv); vu = 1.0; aveugle = false; frappe_t = 0.0; retour_dit = false; vol_t = -1.0; ouvert = 0.0
func ranger() -> void: super(); demi_g.visible = false
func _voir_coque(o: bool) -> void:                                       # la gerbe et la faux entières, ou ce qu'il en reste
	LONG_RAME = 1.75 if o else 1.05
	for n: String in pieces:
		if n == "gerbe" or n == "rame": pieces[n].visible = o
		elif n in ["gerbe_defaite", "demi_d", "demi_g"]: pieces[n].visible = not o
		elif n.begins_with("gerbe_"): pieces[n].visible = false
func reprendre(p: Vector3, c: float) -> void:
	super(p, c); if greve: greve.couper_disque(centre, 6.0)                 # la perche est tombée, le premier cercle est fauché
# ---- Il voit, ou il cherche. C'est le champ qui décide
func a_decouvert() -> bool: return greve == null or greve.hauteur(j.global_position) < 0.45
func attaquer() -> void:
	var d := (j.global_position - global_position).length(); var ju: Node = combat.jeu
	if vecu > 9.0 and not ju.vus.has("ble_dit"): ju.vus["ble_dit"] = true; ju.ui.conseiller(["Dans le blé haut, il te perd. Laisse-le frapper à côté, puis surprends-le."], 7.0)
	if aveugle:                                                            # il ne te voit pas : il fauche là où il t'a vu, et s'y plante
		if t < 1.7: combat.rendre(self); return
		var vb := (j.global_position - global_position) * Vector3(1, 0, 1); perdu = global_position + vb.normalized().rotated(Vector3.UP, 2.35 * (1.0 if randf() < 0.5 else -1.0)) * 6.0; _lancer(11 if colere else 10); return      # il croit t'entendre ailleurs : il te tourne le dos
	if vu > 0.9 and ouvert > 2.2 and d > 6.5: ouvert = 0.0; _lancer([4, 5].pick_random() if not colere else 8); return      # à découvert et loin : il bondit
	super()
func avancer(dt: float) -> void:
	if etat == "loin": return
	frappe_t = maxf(0.0, frappe_t - dt); var nu := a_decouvert(); var pres := (j.global_position - global_position).length() < 2.5 or frappe_t > 0.0; vu = move_toward(vu, 1.0 if nu or pres else 0.0, dt * (1.7 if nu or pres else 1.0)); _perdre_ou_voir(); ouvert = ouvert + dt if nu else maxf(0.0, ouvert - dt)
	if not aveugle: perdu = j.global_position
	super(dt)
	if etat == "frappe" and geste == "c_pique" and t < 1.5: j.geant_but = 3.35      # l'œil recule : on doit voir la lame levée
	if aveugle and etat in ["guette", "va"]: tors = sin(vecu * 1.7) * 0.55; corps.rotation.y = cap + tors      # il balaie le champ du regard
	demi_g.visible = visible and colere and pieces.has("demi_g") and pieces.demi_g.visible
	if visible and greve and etat != "arrive": greve.coucher(global_position, 1.5)
func _cible() -> Vector3: return j.global_position if not aveugle else perdu + (Vector3(sin(vecu * 0.9), 0, cos(vecu * 0.7)) * 2.4 if etat != "frappe" else Vector3.ZERO)
# ---- Ce qu'il voit se lit sur lui : ses yeux et sa lampe s'éteignent quand il te perd, flambent quand il te retrouve
var aveugle := false; var frappe_t := 0.0; var retour_dit := false; var flambe := 0.0
func _perdre_ou_voir() -> void:
	var so: Node = combat.jeu.so; if not vivant(): aveugle = false; return
	if not aveugle and vu < 0.12:
		aveugle = true; so.jouer("inspire", 0.9, 0.5, 0.0); so.jouer("craque", 0.6, 0.7)
		if etat == "guette": t = 0.0; repos = 1.0
	elif aveugle and vu > 0.75: aveugle = false; flambe = 1.0; so.jouer("signal", 0.9, 0.55, 0.0); so.jouer("craque", 0.7, 1.2)
func toucher(n: int, d: Vector3) -> void:
	frappe_t = 1.1
	if aveugle and vivant() and n in range(1, 8):                          # par surprise, dans le dos de son regard : il plie d'un coup
		var a := combat.mult as float; combat.mult = a * 2.6; if etat != "brise": briser(d, 3.0)
		combat.jeu.so.jouer("dong", 0.6, 0.8); _embrun(milieu(), Vector3.UP, 1.0); j.coup = maxf(j.coup, 0.7); vu = 1.0; super(n, d); combat.mult = a; return
	super(n, d)
func _peindre_(dt: float) -> void:
	super(dt); flambe = maxf(0.0, flambe - dt * 1.3); var k := (0.0 if aveugle else 1.0) + 1.8 * flambe
	if etat == "fin": k = lerpf(0.04, 1.9, eteint_)
	elif etat == "arrive": return
	for n: String in ["tete", "fanal"]: if pieces.has(n): var mt := pieces[n].material_override as ShaderMaterial; mt.set_shader_parameter("feu", k)
	feu.light_energy *= minf(k, 1.6)
func _ou_lueur(g: Dictionary) -> Vector3:                                  # la lueur est toujours sur ce qui va frapper
	var x := _premier(); var gauche: bool = geste == "d_lance"; for w: Array in g.get("gauche", []): gauche = gauche or geste == "d_rafale" and absf(float(w[0]) - x) < 0.01
	return demi_g.global_transform * Vector3(0, LONG_RAME * 0.9, 0) if gauche else super(g)
func _bout_gauche() -> Array: return [demi_g.global_transform * Vector3(0, LONG_RAME * 0.55, 0), demi_g.global_transform * (Vector3(0, LONG_RAME, 0) + LAME)] if colere else super()
func _fer_gauche() -> Array: return [demi_g.global_transform * Vector3(0, LONG_RAME, 0), demi_g.global_transform * (Vector3(0, LONG_RAME, 0) + LAME * 1.05), demi_g.global_basis.y.normalized(), 0.13 * K] if colere else super()
# ---- L'arme de gauche : la moitié rompue, ou la lame qui vole
func _armer(dt: float) -> void:
	super(dt)
	if etat == "fin" and colere:                                           # sa seconde moitié tombe aussi, à plat dans le chaume
		var b := Basis(Vector3.UP, cap + 2.3); var but := Transform3D(b * Basis(Vector3.RIGHT, PI * 0.5) * Basis(Vector3.UP, PI * 0.5) * Basis.from_scale(Vector3.ONE * K), Vector3(global_position.x, centre.y + 0.16, global_position.z) + Basis(Vector3.UP, cap) * Vector3(-1.5 * fanal_cote, 0, 1.9)); demi_g.global_transform = demi_g.global_transform.interpolate_with(but, 1.0 - exp(-5.0 * dt)) if t > 0.5 else demi_g.global_transform
	if not colere or etat == "fin": return
	var a := String(ap.current_animation); var l: Array = arme_dirs.get(a, []); if l.is_empty(): return
	var p: Array = l[clampi(int(ap.current_animation_position * 60.0), 0, l.size() - 1)]; if p.size() < 7: return
	al_l = al_l.slerp(Vector3(p[4], p[5], p[6]).normalized(), 1.0 - exp(-40.0 * maxf(dt, 0.001))).normalized()
	var ax := (Basis(Vector3.UP, cap + tors) * (poids.tordu * al_l)).normalized(); var haut := Vector3.UP if absf(ax.y) < 0.95 else Vector3.BACK; var bz := ax.cross(haut).normalized(); var bx := ax.cross(bz); var m := _main("hand_l")
	if vol_t >= 0.0: _voler(dt, m); return
	demi_g.global_transform = Transform3D(Basis(bx, ax, bx.cross(ax)) * Basis.from_scale(Vector3(K, K, -K)), m - ax * 0.06 * K)
func _voler(dt: float, m: Vector3) -> void:                                # elle part, elle tourne, elle revient en tondant tout
	vol_t += dt; var u := vol_t / 1.32; if u >= 1.0: vol_t = -1.0; combat.jeu.so.jouer("arme", 1.0, 0.7); return
	var b := Basis(Vector3.UP, atan2(vol_d.x, vol_d.z)); var p := vol0 + b * Vector3(sin(u * TAU) * 3.2, 0, sin(u * PI) * 13.0); p = p.lerp(m, smoothstep(0.80, 1.0, u)); p.y = lerpf(centre.y + 0.75, m.y, maxf(smoothstep(0.12, 0.0, u), smoothstep(0.82, 1.0, u)))
	demi_g.global_transform = Transform3D(Basis(Vector3.UP, vol_t * 26.0) * Basis(Vector3.RIGHT, PI * 0.5) * Basis.from_scale(Vector3.ONE * K), p); if greve: greve.couper_disque(p, 1.9)
	if int(vol_t * 26.0 / TAU) != vol_n: vol_n = int(vol_t * 26.0 / TAU); combat.jeu.so.jouer("fouet", 0.7, 1.1 + 0.05 * vol_n)
	if u > 0.5 and not retour_dit: retour_dit = true; combat._heurt(p, 1.0, randf() * TAU); combat.jeu.so.jouer("signal", 0.8, 1.15, 0.0)      # elle revient : on est prévenu
	if u < 0.90 and ((p - global_position) * Vector3(1, 0, 1)).length() > 3.2 and not touche_deja.has("v%d" % int(u > 0.5)) and ((j.global_position - p) * Vector3(1, 0, 1)).length() < 1.75 and j.global_position.y < centre.y + 0.85: touche_deja["v%d" % int(u > 0.5)] = true; mal = 1.0; combat.blesser(self)
func _juger() -> void:
	super(); var g := _g()
	if greve:                                                              # tout ce que la lame traverse tombe
		var tranche := false; for w: Array in (g.get("arme", []) + g.get("gauche", [])): tranche = tranche or t >= float(w[0]) - 0.03 and t <= float(w[1]) + 0.05
		if tranche and geste not in ["c_pique", "c_bond"]:
			for k in 5: var q := rame.global_transform * Vector3(0, LONG_RAME * (0.35 + 0.16 * k), 0); if q.y < centre.y + 2.4: greve.couper_disque(q, 0.95)
			if colere: for k in 3: var q := demi_g.global_transform * Vector3(0, LONG_RAME * (0.45 + 0.27 * k), 0); if q.y < centre.y + 2.4: greve.couper_disque(q, 0.95)
	if not g.has("gauche") or vol_t >= 0.0: return
	var a := demi_g.global_transform * Vector3(0, 0.2, 0); var b := demi_g.global_transform * Vector3(0, LONG_RAME, 0); if g_avant.is_empty() or t < 0.1: g_avant = [a, b]
	for i in (g.gauche as Array).size():
		var w: Array = g.gauche[i]; if t < float(w[0]) or t > float(w[1]) or touche_deja.has("g%d" % i) or touche_deja.has("a%d" % i) and geste != "d_rafale": continue
		for k in 6: if _sur_heros((g_avant[0] as Vector3).lerp(a, k / 5.0), (g_avant[1] as Vector3).lerp(b, k / 5.0), 0.72): touche_deja["g%d" % i] = true; mal = float(w[2]); combat.blesser(self); break
	g_avant = [a, b]
# ---- Il casse son manche : la gerbe se défait et s'envole
func _eclater() -> void:
	_voir_coque(false); dans_main = true; var so: Node = combat.jeu.so; so.jouer("masque", 1.2, 0.7, 0.0); so.jouer("craque", 1.4, 1.1, 0.0); so.jouer("fouet", 1.0, 0.35, 0.0); j.secousse = maxf(j.secousse, 1.0); Touches.vibrer(0.8, 1.0, 0.5); combat._geler(0.16); j.coup = 1.0
	_disperser("gerbe_")
	if greve: greve.tombe_la_nuit(); greve.eclabousser(milieu(), Vector3.UP, 2.4); greve.couper_disque(global_position, 7.0)
	var v := (j.global_position - global_position) * Vector3(1, 0, 1); if v.length() < 6.5: j.velocity += v.normalized() * 11.0 + Vector3.UP * 2.0
# ---- Ce que chaque coup fait au champ
func _choc_(g: String) -> void:
	var so: Node = combat.jeu.so; var b := Basis(Vector3.UP, cap); var bout := rame.global_transform * Vector3(0, LONG_RAME * 0.9, 0); bout.y = centre.y + 0.05
	match g:
		"fauche": so.jouer("fouet", 1.2, 0.62); so.jouer("herbe_fauche", 1.0, 0.6); _embrun(global_position + b * Vector3(1.6, 1.0, 3.4), b * Vector3(1.0, 0.45, 0.2), 1.0); j.secousse = maxf(j.secousse, 0.25)
		"cercle": so.jouer("fouet", 1.3, 0.45); so.jouer("herbe_fauche", 1.2, 0.5); _embrun(global_position + Vector3.UP, Vector3.UP, 1.6)
		"tend": so.jouer("fouet", 0.9, 0.9)
		"croche":
			so.jouer("fouet", 1.1, 0.7); if touche_deja.has("a0"): j.velocity += (global_position - j.global_position).normalized() * 9.0
		"talon": so.jouer("frappe_sol", 0.7, 1.1); j.secousse = maxf(j.secousse, 0.3)
		"elan": so.jouer("herbe_fauche", 1.1, 0.7); _onde(global_position, 0.8); if greve: greve.couper_disque(global_position, 1.6)
		"plante", "tombe":
			var gros_ := g == "tombe"; so.jouer("frappe_sol", 1.2, 0.6); so.jouer("choc", 0.7, 0.7); _onde(bout, 1.2 if not gros_ else 1.7); _embrun(bout, Vector3.UP, 1.1 if not gros_ else 1.8); j.secousse = maxf(j.secousse, 0.85 if not gros_ else 1.15); Touches.vibrer(0.6, 1.0, 0.3); if greve: greve.couper_disque(bout, 1.6 if not gros_ else 4.2)
			var d := (j.global_position - bout) * Vector3(1, 0, 1); if d.length() < (1.4 if not gros_ else 2.5) and j.global_position.y < centre.y + 0.9 and not touche_deja.has("a0"): touche_deja["a0"] = true; mal = 1.0; combat.blesser(self)
		"arrache": so.jouer("craque", 0.8, 1.0); so.jouer("herbe_fauche", 0.8, 0.9); _embrun(bout, Vector3.UP, 0.6)
		"bute": so.jouer("frappe_sol", 0.9, 0.8); so.jouer("craque", 0.8, 0.8); _onde(global_position, 0.9); _embrun(global_position + b * Vector3(0, 0.3, 2.0), Vector3.UP, 0.8); j.secousse = maxf(j.secousse, 0.35)
		"lance": retour_dit = false; vol_t = 0.0; vol_n = 0; vol0 = Vector3(global_position.x, centre.y, global_position.z); vol_d = (_cible() - global_position) * Vector3(1, 0, 1); so.jouer("fouet", 1.3, 0.8)
		_: super(g)
# ---- L'arrivée : on ne voit d'abord qu'un épouvantail
func plans() -> Array:
	return [[0.0, 3.3, Vector3(2.2, 1.55, 25.0), Vector3(1.8, 1.60, 23.2), Vector3(-0.5, 3.5, 0.0), Vector3(-0.4, 3.8, 0.0), 24.0, 21.0],
		[3.3, 5.35, Vector3(1.5, 4.9, 3.6), Vector3(1.0, 5.1, 2.9), Vector3(0.0, 5.75, 0.1), Vector3(0.0, 5.75, 0.1), 40.0, 34.0],
		[5.35, 9.4, Vector3(2.9, 1.2, 7.4), Vector3(2.3, 1.4, 9.2), Vector3(0.0, 2.0, 0.0), Vector3(-0.2, 2.9, 0.0), 48.0, 56.0]]
func moments() -> Array: return [[0.8, "vent"], [2.2, "vent"], [3.55, "yeux"], [4.70, "decroche"], [5.45, "chute"], [6.6, "dit"], [8.3, "frappe"]]
func moment(q: String) -> void:
	var so: Node = combat.jeu.so; var p := global_position
	match q:
		"vent": so.jouer("herbe_fauche", 0.7, 0.5, 0.0); so.jouer("craque", 0.25, 0.7)
		"yeux": so.jouer("craque", 0.9, 1.2, 0.0); so.jouer("dong", 0.4, 0.5); if greve: greve.envol(p)
		"decroche": so.jouer("craque", 1.0, 0.9); j.secousse = 0.2
		"chute": so.jouer("frappe_sol", 1.1, 0.6); so.jouer("herbe_fauche", 1.0, 0.6); _onde(p, 1.4); _embrun(p, Vector3.UP, 1.2)
		"dit": combat.jeu.ui.dire(pr.mot, 2.2)
		"frappe": _choc_("cercle"); if greve: greve.couper_disque(p, 6.0)
func _pendre(dt: float) -> void:                                           # pas de fanal au bout d'une chaîne : une lampe de moisson, qu'il pose à la fin
	for x in maillons: x.visible = false
	if etat != "fin":                                                      # elle pend a sa perche d'epaule et suit ses gestes avec un temps de retard
		var att := sq.global_transform * (sq.get_bone_global_pose(sq.find_bone(anneau_os)) * (sq.get_bone_global_rest(sq.find_bone(anneau_os)).affine_inverse() * anneau_o)); var gt := att + Vector3.DOWN * 0.30 * K
		if fanal_p.distance_to(gt) > 3.0: fanal_p = gt; fanal_v = Vector3.ZERO
		if dt > 0.0: var pas := clampi(ceili(dt / 0.008), 1, 6); var h := dt / pas; for i in pas: fanal_v += ((gt - fanal_p) * 60.0 - fanal_v * 5.0) * h; fanal_p += fanal_v * h
		var bas := (fanal_p - att).normalized(); if Vector3.DOWN.angle_to(bas) > 0.9: bas = Vector3.DOWN.slerp(bas, 0.9 / Vector3.DOWN.angle_to(bas)).normalized() if bas.y < 0.95 else Vector3.DOWN; fanal_p = att + bas * 0.30 * K
		var x := bas.cross(Basis(Vector3.UP, cap) * Vector3.BACK).normalized(); if x.length() < 0.5: x = Vector3.RIGHT
		fanal.global_transform = Transform3D(Basis(x, -bas, x.cross(-bas)).orthonormalized() * Basis.from_scale(Vector3.ONE * K), att); fanal_p = att + bas * 0.30 * K; return
	fanal_p = fanal_p.lerp(ou_fanal() + Vector3.UP * 0.62, 1.0 - exp(-4.5 * dt)); fanal.global_transform = Transform3D(Basis(Vector3.UP, cap) * Basis.from_scale(Vector3.ONE * K), fanal_p)
