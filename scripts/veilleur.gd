class_name Veilleur extends Colosse
## Le Premier Veilleur. D'abord il éteint : un vieil homme, un éteignoir, un anneau d'ombre à sauter. Puis il brûle : sept mètres de verre et de cuivre,
## un rayon de phare qui fait le tour de la salle, et une grande phrase où chaque coup est celui d'un des cinq qu'il a formés.
const PALETTE := {"c_peau": Vector3(0.52, 0.41, 0.34), "c_toile_a": Vector3(0.30, 0.285, 0.25), "c_toile_b": Vector3(0.56, 0.53, 0.46), "c_bois_a": Vector3(0.10, 0.07, 0.055), "c_bois_b": Vector3(0.27, 0.19, 0.14), "c_corde_a": Vector3(0.30, 0.42, 0.40), "c_corde_b": Vector3(0.62, 0.78, 0.74), "c_pied": Vector3(0.10, 0.085, 0.075), "c_fer_a": Vector3(0.34, 0.17, 0.09), "c_fer_b": Vector3(0.86, 0.47, 0.26), "noyade": 0.0, "mouille": 0.12, "couleur_feu": Color("ffe0a0")}
const PETIT := 2.29; const VASTE := 4.0; const VITESSE := 9.0
const BLANC := Color("ffe9b8"); const CINQ := {"d_examen": [[0.0, Color("6fd4de")], [1.30, Color("e9d9a6")], [1.95, Color("dfe6b4")], [2.80, Color("8fb4ff")], [3.90, Color("ff8a5a")]]}
var anneaux: Array[Dictionary] = []; var coeur := OmniLight3D.new(); var ray_a := 0.0; var ray_av := 0.0; var ray_s := 1.0; var ray_n := 0; var ray_f := 0.0; var enfle := 0.0
func _init() -> void:
	qui = 5; fichier = "veilleur"; a_plat = true; teinte_lisere = Color(1.0, 0.78, 0.48); lisere = 1.3; cap_adieu = 0.56; K = PETIT; LONG_RAME = 2.05; pv_plein = 96.0; signature = [5, 10]; ouvre_colere = 6; POIDS_POSTURE = 20.0; DUREE_ARRIVEE = 10.0; FLAMME = 99.0; teinte_plateau = Color(0.80, 0.88, 1.0); teinte_lampe = Color("ffd08a"); clarte_heros = 1.4; teinte_sillon = Color("bcd2ea"); recul_vue = 1.9; taille = 1.35; clarte_lampe = 0.5
	GESTES = {
		"c_coiffe": {"dur": 2.70, "verrou": 0.98, "arme": [[1.17, 1.30, 1.5]], "chocs": [[1.24, "sol"]], "avance": [0.45, 1.20, 6.0, 3.3], "suite": 1.95},
		"c_balaie": {"dur": 2.30, "verrou": 0.76, "arme": [[0.93, 1.10, 1.0]], "chocs": [[0.98, "rase"]], "avance": [0.34, 1.02, 5.5, 3.1], "suite": 1.46},
		"c_revers": {"dur": 2.05, "verrou": 0.54, "arme": [[0.69, 0.84, 1.0]], "chocs": [[0.74, "rase"]], "avance": [0.12, 0.76, 5.0, 3.0], "suite": 1.22},
		"c_estoc": {"dur": 2.20, "verrou": 0.80, "arme": [[0.91, 1.10, 1.0]], "chocs": [[0.94, "air"]], "avance": [0.60, 1.04, 10.0, 3.4], "suite": 1.50},
		"c_litanie": {"dur": 4.00, "verrou": 0.70, "verrous": [[0.72, 1.00], [1.28, 1.52], [2.40, 9.0]], "arme": [[0.86, 1.02, 1.0], [1.37, 1.52, 1.0], [2.55, 2.68, 1.5]], "chocs": [[0.92, "rase"], [1.42, "rase"], [2.62, "sol"]], "avance": [0.30, 2.58, 5.5, 3.2], "suite": 3.25},
		"c_souffle": {"dur": 3.50, "verrou": 0.90, "chocs": [[1.10, "eteins"], [2.00, "eteins"]], "suite": 2.80},
		"c_saut": {"dur": 2.80, "verrou": 1.26, "arme": [[1.37, 1.50, 1.5]], "chocs": [[0.70, "pas"], [1.42, "bond"]], "saut": [0.70, 1.42, 3.4, 3.0], "suite": 2.10},
		"c_pied": {"dur": 1.60, "verrou": 0.50, "corps": [0.66, 0.80, 1.0, 1.05], "chocs": [[0.70, "talon_"]], "suite": 1.0},
		"d_croisee": {"arme_loin": [0.10, 1.95, 4.4], "dur": 3.55, "verrou": 0.66, "verrous": [[0.68, 0.94], [1.20, 1.44], [1.98, 9.0]], "arme": [[0.82, 0.97, 1.0], [1.29, 1.44, 1.0]], "gauche": [[2.10, 2.24, 1.5]], "chocs": [[0.87, "rase"], [1.34, "rase"], [2.17, "paume"]], "avance": [0.20, 2.10, 6.0, 4.9], "suite": 2.75},
		"d_fend": {"arme_loin": [0.20, 1.18, 5.6], "dur": 2.90, "verrou": 1.00, "arme": [[1.22, 1.35, 1.5]], "chocs": [[1.29, "fend"]], "avance": [0.45, 1.24, 7.0, 6.2], "suite": 2.10},
		"d_bond": {"dur": 2.95, "verrou": 1.30, "arme": [[1.43, 1.56, 1.5]], "chocs": [[0.72, "pas"], [1.48, "bond_"]], "saut": [0.72, 1.48, 3.3, 5.6], "suite": 2.20},
		"d_phare": {"dur": 5.60, "verrou": 0.30, "signal": [1.80], "chocs": [[0.10, "gronde"], [1.40, "phare"], [4.00, "phare_fin"]], "suite": 4.70},
		"d_tour": {"arme_loin": [0.20, 0.96, 3.8], "dur": 3.00, "verrou": 0.80, "arme": [[1.00, 1.70, 1.5]], "chocs": [[0.34, "tourbillon"], [1.02, "air"], [1.36, "rase"]], "avance": [0.96, 1.66, 5.0, 4.0], "tour": [1.02, 1.74], "suite": 2.20},
		"d_pied": {"dur": 1.60, "verrou": 0.50, "corps": [0.66, 0.80, 1.0, 1.7], "chocs": [[0.70, "pied"]], "suite": 0.98},
		"d_examen": {"arme_loin": [0.10, 4.40, 4.8], "dur": 6.20, "verrou": 0.80, "verrous": [[0.86, 1.20], [1.62, 1.90], [2.12, 2.30], [2.48, 2.72], [3.36, 3.70], [4.32, 9.0]], "arme": [[1.03, 1.16, 1.0], [1.74, 1.90, 1.0], [2.18, 2.33, 1.0], [2.54, 2.70, 1.0], [3.53, 3.66, 1.5], [4.46, 4.62, 1.5]],
			"chocs": [[1.10, "sol"], [1.80, "rase"], [2.24, "rase"], [2.60, "sonne"], [3.60, "braises"], [4.50, "perce"]], "avance": [0.20, 4.46, 7.0, 5.6], "suite": 5.30}}
	PIEDS = [[1.6, ["c_pied", "c_coiffe"], 0, 0.6, 1], [1.6, ["c_pied", "c_balaie"], 0, 0.6, 1], [1.6, ["c_revers", "c_balaie"], 0, 0.5, 1], [1.6, ["d_pied", "d_tour"], 1, 0.6, 1], [1.6, ["d_croisee"], 1, 0.6, 1], [1.6, ["d_pied", "d_fend"], 1, 0.6, 1]]
	PHRASES = [
		[4.5, ["c_coiffe"], 0, 0.35, 3], [4.2, ["c_balaie", "c_revers"], 0, 0.45, 4], [4.5, ["c_litanie"], 0, 0.55, 4], [8.0, ["c_estoc", "c_revers"], 0, 0.45, 3], [10.0, ["c_saut"], 0, 0.45, 3], [8.0, ["c_souffle"], 0, 0.6, 2],
		[7.5, ["d_examen"], 1, 0.8, 3], [6.5, ["d_croisee"], 1, 0.5, 4], [7.5, ["d_fend"], 1, 0.4, 4], [12.0, ["d_bond"], 1, 0.4, 4], [9.0, ["d_phare"], 1, 0.7, 1], [6.0, ["d_tour"], 1, 0.6, 3], [12.0, ["d_bond", "d_croisee"], 1, 0.6, 3]]
func preparer(c: Node, i: int) -> void:
	super(c, i)
	for x in mats: for k: String in PALETTE: x.set_shader_parameter(k, PALETTE[k])
	for x in mats: x.set_shader_parameter("verre", 1.0)
	for n: String in ["cuisse_l", "cuisse_r", "mollet_l", "mollet_r"]: if pieces.has(n): (pieces[n].material_override as ShaderMaterial).set_shader_parameter("c_toile_a", Vector3(0.10, 0.095, 0.09)); (pieces[n].material_override as ShaderMaterial).set_shader_parameter("c_toile_b", Vector3(0.23, 0.215, 0.19))
	for n: String in ["bassin", "fanal"]: if pieces.has(n): (pieces[n].material_override as ShaderMaterial).set_shader_parameter("c_corde_a", Vector3(0.05, 0.07, 0.07)); (pieces[n].material_override as ShaderMaterial).set_shader_parameter("c_corde_b", Vector3(0.15, 0.20, 0.19))      # ses lanternes sont mortes depuis longtemps
	for n: String in ["rame", "fanal", "maillon"]: if pieces.has(n): (pieces[n].material_override as ShaderMaterial).set_shader_parameter("plein", 0.0)
	if pieces.has("rame_2"): var p: MeshInstance3D = pieces.rame_2; p.get_parent().remove_child(p); p.transform = (pieces.rame as MeshInstance3D).transform; (p.material_override as ShaderMaterial).set_shader_parameter("arme", 1.0); rame.add_child(p)      # l'éteignoir ouvert, qui brûle
	add_child(coeur); coeur.top_level = true; coeur.light_color = BLANC; coeur.omni_range = 13.0; coeur.omni_attenuation = 1.3; coeur.light_energy = 0.0; coeur.shadow_enabled = false; coeur.light_specular = 0.6
	ml.set_shader_parameter("teinte", Color("ffdf9a")); _voir_coque(true)
func lieu_() -> Node3D: return load("res://scripts/grande_lanterne.gd").new() if ResourceLoader.exists("res://scripts/grande_lanterne.gd") else Fosse.new()
func _grandir(k: float) -> void: K = k; grand = k; corps.scale = Vector3.ONE * k; GROS_ARME = remap(k, PETIT, VASTE, 1.0, 1.4); taille = remap(k, PETIT, VASTE, 1.35, 2.1); recul_vue = remap(k, PETIT, VASTE, 2.2, 4.3)      # en homme, l'œil est plus près : il doit remplir l'image autant que les géants
func _voir_coque(o: bool) -> void:
	super(o); for n: String in pieces: if n.begins_with("coque_"): pieces[n].visible = false
	if pieces.has("traine"): pieces.traine.visible = o
	if pieces.has("rame_2"): pieces.rame_2.visible = not o; pieces.rame.visible = o
	for n: String in ["volet", "main_l_2", "jupe", "jambiere_l", "jambiere_r", "canon_l", "canon_r", "brassard_l", "brassard_r"]: if pieces.has(n): pieces[n].visible = not o
	for n: String in ["anneau", "main_l"]: if pieces.has(n) and pieces.has("volet"): pieces[n].visible = o
	if not o and enfle <= 0.0 and etat != "felure": enfle = 1.0; _grandir(VASTE)      # essais : on entre droit en seconde phase
var tombee := false
func _tomber() -> void:                                                    # l'armure de verre s'éteint et tombe d'elle-même, pièce par pièce
	tombee = true; var so: Node = combat.jeu.so; so.jouer("masque", 0.9, 0.7, 0.0); so.jouer("craque", 0.7, 0.8); j.secousse = maxf(j.secousse, 0.4); var oeil := get_viewport().get_camera_3d(); var vo := ((oeil.global_position - global_position) * Vector3(1, 0, 1)).normalized() if oeil else Vector3.BACK
	for n: String in ["membrures", "volet", "canon_l", "canon_r", "brassard_l", "brassard_r", "jambiere_l", "jambiere_r", "main_l_2", "jupe"]:
		var q: MeshInstance3D = pieces.get(n); if q == null or not q.visible: continue
		var m := MeshInstance3D.new(); m.mesh = q.mesh; m.material_override = q.material_override; m.layers = 1 | 1 << 10; add_child(m); m.top_level = true; var gt := q.global_transform; var ce := q.mesh.get_aabb().get_center(); var w := gt * ce; var dv := ((w - milieu()) * Vector3(1, 0, 1) - vo * 0.5).normalized(); if dv.dot(vo) > 0.0: dv = (dv - vo * dv.dot(vo) * 1.6).normalized()
		morceaux.append({"r": q.mesh.get_aabb().size.length() * 0.30 * K, "n": m, "x": w, "b": gt.basis, "c": ce, "v": dv * randf_range(1.6, 3.2) + Vector3.UP * randf_range(0.2, 1.4), "w": Vector3(randf() - 0.5, randf() - 0.5, randf() - 0.5).normalized() * randf_range(0.8, 2.2), "sol": false})
	_voir_coque(true); if pieces.has("coque"): pieces.coque.visible = false
	if pieces.has("traine"): pieces.traine.visible = false
	pieces.membrures.visible = false
func devenir(k: int, niv := 0) -> void: tombee = false; enfle = 0.0; _grandir(PETIT); super(k, niv); anneaux.clear(); ray_f = 0.0; ray_n = 0; enfle = 0.0
func ranger() -> void: super(); anneaux.clear(); coeur.light_energy = 0.0; ray_f = 0.0; if greve and greve.has_method("phare"): greve.phare(global_position, 0.0, 0.0)
func masse() -> float: return super() * 1.04
# ---- L'anneau d'ombre : la même mesure, toujours
func _sonner(p: Vector3) -> void:
	p.y = centre.y; j.secousse = maxf(j.secousse, 0.5); Touches.vibrer(0.35, 0.7, 0.2); _onde(p, 1.2)
	var ju: Node = combat.jeu; if not ju.vus.has("ombre_dite"): ju.vus["ombre_dite"] = true; ju.ui.conseiller(["#saute", "sauter l'ombre, comme une vague"], 2.2)      # dit quand l'anneau part, pas avant
	if greve and greve.has_method("anneau"): anneaux.append({"id": greve.anneau(p, VITESSE, rayon + 5.0, 1.0), "p": p, "fait": false, "r": 0.0})
func _suivre_anneaux() -> void:
	for a in anneaux:
		var r: float = greve.rayon_anneau(a.id); if r < 0.0: a.r = 99.0; continue
		var d := ((j.global_position - (a.p as Vector3)) * Vector3(1, 0, 1)).length(); var av: float = a.r; a.r = r
		if not a.fait and av < d + 0.45 and r > d - 0.45 and d > 1.3 and j.global_position.y < centre.y + 0.55 and vivant():
			a.fait = true; if j.encaisser(j.global_position - (j.global_position - (a.p as Vector3)).normalized()): combat.meurtrir(1.0)
		elif r > d + 0.6: a.fait = true
	anneaux = anneaux.filter(func(a: Dictionary) -> bool: return float(a.r) < 90.0)
# ---- Le phare : un tour et demi. On le saute, comme on saute une corde ; on le voit venir
func _phare(dt: float) -> void:
	var veut := 0.0; var actif := etat == "frappe" and geste == "d_phare"
	if actif and t < 0.45: var v := j.global_position - global_position; ray_s = ray_s if t > 0.05 else (1.0 if randf() < 0.5 else -1.0); ray_a = atan2(v.x, v.z) - ray_s * 2.5; ray_av = ray_a
	if actif and t >= 0.45 and t < 1.40: veut = 0.25
	elif actif and t >= 1.40 and t < 4.00:
		veut = 1.0; ray_av = ray_a; ray_a += ray_s * dt * vitesse * TAU * 1.5 / 2.6 * smoothstep(1.35, 1.75, t); var h := (j.global_position - global_position) * Vector3(1, 0, 1); var an := atan2(h.x, h.z); var a0 := wrapf(ray_av - an, -PI, PI); var a1 := wrapf(ray_a - an, -PI, PI); var large := asin(clampf(0.75 / maxf(h.length(), 0.8), 0.0, 1.0))
		if (a0 * a1 <= 0.0 and absf(a0) < 1.0 or absf(a1) < large) and j.global_position.y < centre.y + 0.62 and not touche_deja.has("r%d" % ray_n): touche_deja["r%d" % ray_n] = true; if j.encaisser(j.global_position - Vector3(cos(ray_a), 0, -sin(ray_a)) * ray_s): combat.meurtrir(1.0)
		if absf(a1) > 2.4: ray_n = int(t * 2.0)
		if absf(a1) < 0.55 and absf(a0) >= 0.55: combat.jeu.so.jouer("fouet", 1.0, 0.7)
	ray_f = move_toward(ray_f, veut, dt * (5.0 if veut > ray_f else 3.0))
	if greve and greve.has_method("phare"): greve.phare(Vector3(global_position.x, centre.y, global_position.z), ray_a, ray_f)
# ---- La main de verre
var g_avant := []
func _bout_gauche() -> Array: var m := _main("hand_l"); return [m + Vector3.UP * 0.5, m + Vector3.DOWN * 0.7]
func _ou_lueur(g: Dictionary) -> Vector3: return _main("hand_l") if geste == "d_croisee" and t > 1.5 else (coeur.global_position if geste == "d_phare" else super(g))
func _juger() -> void:
	super(); var g := _g(); if not g.has("gauche"): return
	var m := _main("hand_l"); if g_avant.is_empty() or t < 0.1: g_avant = [m]
	for i in (g.gauche as Array).size():
		var w: Array = g.gauche[i]; if t < float(w[0]) or t > float(w[1]) or touche_deja.has("g%d" % i): continue
		if _sur_heros(g_avant[0], m, 1.45): touche_deja["g%d" % i] = true; mal = float(w[2]); combat.blesser(self)
	g_avant = [m]
# ---- Il casse la nuit : la lanterne se referme sur lui, et il n'en finit pas de se lever
func _eclater() -> void:
	enfle = 0.001; _voir_coque(false); dans_main = false; var so: Node = combat.jeu.so; so.jouer("masque", 1.2, 0.5, 0.0); so.jouer("allume", 1.3, 0.5, 0.0); so.jouer("dong", 1.0, 0.45, 0.0); so.jouer("rallume", 1.1, 0.6, 0.0); j.secousse = maxf(j.secousse, 1.2); Touches.vibrer(0.9, 1.0, 0.8); _onde(global_position, 1.8); combat._geler(0.18); j.coup = 1.0
	if greve: greve.humeur(1.0); _embrun(milieu(), Vector3.UP, 2.2)
	_disperser("coque_"); var v := (j.global_position - global_position) * Vector3(1, 0, 1); if v.length() < 7.5: j.velocity += v.normalized() * 12.0 + Vector3.UP * 2.0
func avancer(dt: float) -> void:
	if etat == "arrive" and en_scene: pass
	super(dt); if etat == "loin": return
	if enfle > 0.0 and enfle < 1.0 and etat != "fin": enfle = minf(1.0, enfle + dt / 1.25); var u := enfle; _grandir(lerpf(PETIT, VASTE, u * u * (3.0 - 2.0 * u) + 0.10 * sin(u * PI)))
	if etat == "fin" and colere:                                            # le verre s'éteint ; dessous, il n'y avait qu'un vieil homme
		var u := smoothstep(0.7, 2.9, t); _grandir(lerpf(VASTE, PETIT, u)); if t > 2.8 and not tombee: _tomber()
		if greve: greve.humeur(1.0 - smoothstep(0.4, 3.2, t)); if greve.has_method("aube"): greve.aube(smoothstep(3.4, 9.0, t))
	_phare(dt); if greve and greve.has_method("rayon_anneau"): _suivre_anneaux()
	var bat := 0.92 + 0.08 * sin(vecu * 7.0) + 0.04 * sin(vecu * 23.0); var f := 0.0
	if etat == "felure": f = 3.4 * smoothstep(1.6, 2.1, t) * (1.0 - 0.45 * smoothstep(2.3, 3.5, t))
	elif etat == "fin": f = 1.8 * (1.0 - smoothstep(0.2, 2.6, t))
	elif colere: f = (1.25 if etat != "brise" else 0.8) + (2.0 * smoothstep(0.3, 1.4, t) * smoothstep(4.4, 4.0, t) if geste == "d_phare" and etat == "frappe" else 0.0)
	coeur.global_position = milieu() + Basis(Vector3.UP, cap) * Vector3(0, 0.1 * K, 0.42 * K); coeur.light_energy = f * bat
func _peindre_(dt: float) -> void:
	super(dt); var pl := 0.55
	if etat == "arrive": pl = lerpf(0.9, 0.12, smoothstep(8.3, 8.6, t))
	elif etat == "felure": pl = lerpf(0.1, 1.5, smoothstep(1.7, 2.15, t))
	elif etat == "fin": pl = 1.2 * (1.0 - smoothstep(0.2, 2.6, t))
	elif colere: pl = (0.72 if etat != "brise" else 0.46) + 0.08 * sin(vecu * 9.0) + 0.9 * ray_f
	else: pl = 0.12
	for x in mats: x.set_shader_parameter("feu", pl); x.set_shader_parameter("rendu", 0.0)
	feu.light_energy = clarte_lampe * pl if not colere else 0.0
	var te := teinte_sillon if not colere else BLANC; if etat == "frappe" and CINQ.has(geste): for q: Array in CINQ[geste]: if t >= float(q[0]): te = q[1]      # chaque coup porte la couleur de celui à qui il l'a appris
	for m_: ShaderMaterial in [rubans[0].ma, rubans[1].ma, poids.fers[0].material_override, poids.fers[1].material_override]: m_.set_shader_parameter("teinte", te); m_.set_shader_parameter("chaude", 1.0 if colere else 0.0)
func _choc_(g: String) -> void:
	var so: Node = combat.jeu.so; var b := Basis(Vector3.UP, cap); var bout := rame.global_transform * Vector3(0, LONG_RAME * 0.95, 0); bout.y = centre.y
	match g:
		"eteins": so.jouer("frappe_sol", 1.2, 0.6); so.jouer("eteint", 1.2, 0.5, 0.0); so.jouer("vague", 0.8, 0.6); _sonner(global_position + b * Vector3(0, 0, 0.4 * K))
		"sonne": super("rase"); so.jouer("dong", 1.1, 0.62, 0.0); _sonner(global_position)
		"perce": so.jouer("fouet", 1.2, 0.8); so.jouer("arme", 0.7, 0.9); _embrun(bout, b * Vector3.BACK, 0.8)
		"fend": super("sol"); _bruler(bout, 3, 0.55)
		"braises": super("bond"); _bruler(bout, 5, 0.50)
		"bond_": super("bond"); _bruler(bout, 6, TAU / 6.0)
		"paume": var m := _main("hand_l"); m.y = centre.y; so.jouer("frappe_sol", 1.3, 0.55); so.jouer("masque", 0.6, 1.3); _onde(m, 1.5); _embrun(m, Vector3.UP, 1.4); j.secousse = maxf(j.secousse, 0.9); Touches.vibrer(0.6, 1.0, 0.3)
		"talon_": so.jouer("frappe_sol", 0.8, 1.0); so.jouer("choc", 0.5, 0.9)
		"phare": so.jouer("allume", 1.2, 0.5, 0.0); so.jouer("dong", 0.8, 0.5, 0.0); j.secousse = maxf(j.secousse, 0.5); if not combat.jeu.vus.has("phare_dit"): combat.jeu.vus["phare_dit"] = true; combat.jeu.ui.conseiller(["#saute", "sauter le rayon quand il passe"], 4.0)
		"phare_fin": so.jouer("eteint", 0.8, 0.7)
		_: super(g)
func _bruler(p: Vector3, nb: int, pas: float) -> void:                      # la fonte garde la brûlure, puis elle éclate
	p.y = centre.y; var d := ((p - global_position) * Vector3(1, 0, 1)).normalized(); for k in nb: _trainer(p, d.rotated(Vector3.UP, (k - (nb - 1) * 0.5) * pas), 8.0); (trainees[-1].m as ShaderMaterial).set_shader_parameter("teinte", Color("ffd27a"))
# ---- L'arrivée : un vieil homme assis, le dos à sa lanterne
func plans() -> Array:
	return [[0.0, 3.7, Vector3(2.1, 1.25, 21.0), Vector3(1.6, 1.40, 18.2), Vector3(-0.5, 3.0, 0.0), Vector3(-0.3, 2.4, 0.0), 32.0, 27.0],
		[3.7, 5.7, Vector3(1.75, 1.75, 2.9), Vector3(1.35, 1.85, 2.3), Vector3(0.0, 1.72, -0.9), Vector3(0.0, 1.80, -0.9), 38.0, 34.0],
		[5.7, 10.0, Vector3(-2.3, 0.45, 5.0), Vector3(-1.7, 0.60, 7.6), Vector3(0.1, 1.9, -1.0), Vector3(0.1, 2.5, -1.0), 47.0, 55.0]]
func moments() -> Array: return [[0.7, "souffle_"], [1.3, "dit"], [5.6, "leve"], [7.7, "inspire"], [8.4, "frappe_"]]
func moment(q: String) -> void:
	var so: Node = combat.jeu.so
	match q:
		"souffle_": so.jouer("inspire", 0.6, 0.5, 0.0)
		"dit": combat.jeu.ui.dire(pr.mot, 2.8)
		"leve": so.jouer("craque", 0.6, 0.7); so.jouer("pas_lourd", 0.8, 0.7)
		"inspire": so.jouer("inspire", 1.0, 0.6, 0.0)
		"frappe_": so.jouer("frappe_sol", 1.3, 0.6, 0.0); so.jouer("eteint", 1.2, 0.5, 0.0); so.jouer("dong", 0.9, 0.45, 0.0); j.secousse = 0.9; _onde(global_position, 1.8); _embrun(global_position + Vector3(0, 0, 1.0), Vector3.UP, 1.0)
func _pendre(_dt: float) -> void:                                          # ses six lanternes mortes battent contre sa hanche
	for x in maillons: x.visible = false
	var i := sq.find_bone(anneau_os); var tf := sq.global_transform * (sq.get_bone_global_pose(i) * sq.get_bone_global_rest(i).affine_inverse()); fanal_p = tf * anneau_o; var bas := Vector3.DOWN.lerp(-tf.basis.y.normalized(), 0.35).normalized(); var x := bas.cross(Basis(Vector3.UP, cap + tors) * Vector3.BACK).normalized()
	fanal.global_transform = Transform3D(Basis(x, -bas, x.cross(-bas)).orthonormalized() * Basis.from_scale(Vector3.ONE * K), fanal_p)
