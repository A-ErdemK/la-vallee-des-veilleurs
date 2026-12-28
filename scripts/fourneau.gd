class_name Fourneau extends Colosse
## Le Porte-Cendre. Un four qui n'a jamais cessé de travailler. Chaque coup le chauffe ; quand il déborde, il lâche tout, sa porte s'ouvre,
## et le lit de braises est à nu. On ne le bat pas en l'attaquant : on le bat en l'attendant.
const PALETTE := {"c_peau": Vector3(0.24, 0.195, 0.165), "c_toile_a": Vector3(0.30, 0.185, 0.135), "c_toile_b": Vector3(0.52, 0.345, 0.255), "c_bois_a": Vector3(0.09, 0.075, 0.07), "c_bois_b": Vector3(0.30, 0.24, 0.20), "c_corde_a": Vector3(0.20, 0.16, 0.12), "c_corde_b": Vector3(0.40, 0.33, 0.25), "c_pied": Vector3(0.10, 0.095, 0.095), "c_fer_a": Vector3(0.155, 0.16, 0.175), "c_fer_b": Vector3(0.30, 0.215, 0.165), "flamme_y": -0.19, "noyade": 0.0, "mouille": 0.06, "couleur_feu": Color("8fb4ff")}
var chaleur_ := 0.0; var porte := 0.0; var gonds := {}; var ventre := OmniLight3D.new(); var charbons: Array[Dictionary] = []; var braise_m: ShaderMaterial; var jet: MeshInstance3D; var m_jet: ShaderMaterial; var coulees: Array[Dictionary] = []; var bouffees: MultiMeshInstance3D; var m_bouf: ShaderMaterial; var m_gueule: ShaderMaterial; var touche_foyer := 0.0; var dernier_choc := 0.0; var phrase_dite := false
func _init() -> void:
	qui = 2; fichier = "cendre"; K = 3.43; LONG_RAME = 1.50; GROS_ARME = 1.32; pv_plein = 74.0; signature = [4, 9]; ouvre_colere = 6; POIDS_POSTURE = 21.0; DUREE_ARRIVEE = 10.0; FLAMME = 4.3; teinte_plateau = Color(0.78, 0.84, 1.0); teinte_lampe = Color("8fb4ff"); clarte_heros = 1.5; teinte_sillon = Color("c9cfd8"); recul_vue = 2.8; taille = 2.25; clarte_lampe = 0.5
	GESTES = {
		"c_abat": {"dur": 3.10, "verrou": 1.08, "arme": [[1.33, 1.48, 1.5]], "chocs": [[1.42, "sol"]], "avance": [0.45, 1.34, 5.0, 5.2], "suite": 2.20, "feu": 0.24},
		"c_balaie": {"dur": 2.40, "verrou": 0.78, "arme": [[1.00, 1.18, 1.0]], "chocs": [[1.06, "air"]], "avance": [0.34, 1.08, 4.6, 4.4], "suite": 1.52, "feu": 0.18},
		"c_revers": {"dur": 2.15, "verrou": 0.50, "arme": [[0.72, 0.90, 1.0]], "chocs": [[0.78, "rase"]], "avance": [0.12, 0.80, 4.4, 4.2], "suite": 1.30, "feu": 0.18},
		"c_pelle": {"dur": 2.60, "verrou": 1.00, "chocs": [[0.62, "plante"], [1.26, "jette"]], "suite": 1.95, "feu": 0.20},
		"c_poings": {"dur": 3.00, "verrou": 0.90, "chocs": [[1.16, "coulee"]], "avance": [0.30, 1.05, 3.0, 3.6], "suite": 2.35, "feu": 0.30},
		"c_ventre": {"dur": 2.85, "verrou": 0.80, "corps": [1.06, 1.56, 1.5, 2.0], "chocs": [[0.36, "gronde"], [1.02, "charge"], [1.52, "pas"]], "avance": [1.00, 1.52, 15.0, 0.0], "suite": 2.1, "feu": 0.26},
		"c_tour": {"dur": 3.20, "verrou": 0.82, "arme": [[1.08, 1.74, 1.5]], "chocs": [[0.30, "tourbillon"], [1.1, "air"], [1.42, "rase"]], "avance": [1.05, 1.70, 3.8, 1.9], "tour": [1.08, 1.76], "suite": 2.4, "feu": 0.24},
		"c_pied": {"dur": 1.95, "verrou": 0.60, "chocs": [[0.82, "pied"]], "suite": 1.25, "feu": 0.12},
		"c_souffle": {"dur": 4.90, "verrou": 0.62, "chocs": [[0.20, "titube"], [0.95, "ouvre"], [4.25, "ferme"]], "suite": 4.80},
		"d_souffle": {"dur": 4.90, "verrou": 0.62, "chocs": [[0.20, "titube"], [0.95, "ouvre"], [4.25, "ferme"]], "suite": 4.80},
		"d_pied": {"dur": 1.95, "verrou": 0.60, "chocs": [[0.82, "pied"]], "suite": 1.15, "feu": 0.10},
		"d_marteau": {"dur": 4.00, "verrou": 0.50, "verrous": [[0.52, 0.76], [0.98, 1.22], [1.44, 1.70], [2.28, 9.0]], "chocs": [[0.66, "poing_l"], [1.12, "poing_r"], [1.58, "poing_l"], [2.50, "poings"]], "avance": [0.20, 2.40, 4.2, 3.0], "suite": 3.10, "feu": 0.34},
		"d_jet": {"dur": 3.40, "verrou": 0.80, "chocs": [[0.30, "gronde"], [1.05, "jet"]], "jet": [1.05, 2.25], "suite": 2.80, "feu": 0.30},
		"d_bond": {"dur": 3.05, "verrou": 1.34, "chocs": [[0.82, "pas"], [1.56, "tombe"]], "saut": [0.82, 1.56, 3.6], "suite": 2.25, "feu": 0.26},
		"d_volee": {"dur": 3.10, "verrou": 1.80, "chocs": [[0.78, "jette"], [1.34, "jette"], [1.90, "jette"]], "suite": 2.45, "feu": 0.28}}
	PIEDS = [[2.0, ["c_pied", "c_balaie"], 0, 0.5, 1], [2.0, ["c_pied", "c_tour"], 0, 0.6, 1], [2.0, ["c_ventre"], 0, 0.5, 1], [2.0, ["d_pied", "d_marteau"], 1, 0.7, 1], [2.0, ["d_pied", "d_jet"], 1, 0.7, 1], [2.0, ["c_tour", "c_abat"], 1, 0.6, 1], [2.0, ["d_marteau"], 1, 0.7, 1]]
	PHRASES = [
		[5.5, ["c_abat"], 0, 0.35, 3], [5.0, ["c_balaie", "c_revers"], 0, 0.40, 4], [5.0, ["c_balaie", "c_revers", "c_abat"], 0, 0.5, 3], [9.0, ["c_ventre"], 0, 0.4, 3], [6.5, ["c_poings"], 0, 0.6, 2], [12.0, ["c_pelle"], 0, 0.3, 4],
		[5.0, ["d_marteau"], 1, 0.6, 4], [7.5, ["d_jet"], 1, 0.6, 4], [12.0, ["d_bond", "c_balaie"], 1, 0.5, 4], [7.0, ["c_poings", "c_poings"], 1, 0.7, 2], [13.0, ["d_volee"], 1, 0.4, 4], [9.0, ["c_ventre", "d_jet"], 1, 0.6, 3], [6.0, ["c_balaie", "d_marteau"], 1, 0.6, 3]]
func preparer(c: Node, i: int) -> void:
	super(c, i)
	for x in mats: for k: String in PALETTE: x.set_shader_parameter(k, PALETTE[k])
	for n: String in ["porte_l", "porte_r"]: if pieces.has(n): gonds[n] = [pieces[n], (pieces[n] as Node3D).transform]
	for n: String in ["foyer", "membrures"]: if pieces.has(n): (pieces[n].material_override as ShaderMaterial).set_shader_parameter("mouille", 0.0)
	add_child(ventre); ventre.top_level = true; ventre.light_color = Color("9dbcff"); ventre.omni_range = 9.0; ventre.omni_attenuation = 1.5; ventre.light_energy = 0.0; ventre.shadow_enabled = false
	braise_m = mo.shader("charbon"); var cy := CylinderMesh.new(); cy.top_radius = 2.3; cy.bottom_radius = 0.42; cy.height = 9.0; cy.radial_segments = 28; cy.rings = 10; cy.cap_top = false; cy.cap_bottom = false
	m_jet = mo.shader("jet_four", {"force": 0.0}); jet = MeshInstance3D.new(); jet.mesh = cy; jet.material_override = m_jet; jet.cast_shadow = 0; jet.visible = false; jet.extra_cull_margin = 4.0; add_child(jet); jet.top_level = true
	m_bouf = mo.shader("souffle_four", {"force": 0.0, "nombre": 44.0}); var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; var qb := QuadMesh.new(); qb.size = Vector2(2, 2); mm.mesh = qb; mm.instance_count = 44; for k in 44: mm.set_instance_transform(k, Transform3D())
	bouffees = MultiMeshInstance3D.new(); bouffees.multimesh = mm; bouffees.material_override = m_bouf; bouffees.cast_shadow = 0; bouffees.visible = false; add_child(bouffees); bouffees.top_level = true; bouffees.custom_aabb = AABB(Vector3(-12, -4, -12), Vector3(24, 12, 24))
	if pieces.has("foyer"):
		m_gueule = mo.shader("gueule_four", {"ouvre": 0.0}); var qg := QuadMesh.new(); qg.size = Vector2(0.225, 0.185); var gu := MeshInstance3D.new(); gu.mesh = qg; gu.material_override = m_gueule; gu.cast_shadow = 0; gu.layers = 1 | 1 << 10; (pieces.foyer as Node3D).add_child(gu); gu.position = Vector3(0, 1.200, 0.168)
func lieu_() -> Node3D: return load("res://scripts/fonderie.gd").new() if ResourceLoader.exists("res://scripts/fonderie.gd") else Greve.new()
func _vider() -> void:
	for c in charbons: (c.n as Node3D).queue_free(); (c.o as Node3D).queue_free()
	charbons.clear(); coulees.clear(); jet.visible = false; bouffees.visible = false; ventre.light_energy = 0.0
func devenir(k: int, niv := 0) -> void: super(k, niv); chaleur_ = 0.0; porte = 0.0; phrase_dite = false; _vider()
func ranger() -> void: super(); _vider()
func _finir() -> void: _vider(); super()
func _rage() -> void: chaleur_ = 0.0; super()
# ---- La chaleur. Elle monte avec ses coups, jamais avec les tiens
func souffle() -> bool: return etat == "frappe" and geste.ends_with("souffle")
func ouvert_() -> bool: return souffle() and t > 0.95 and t < 4.35
func attaquer() -> void:
	var ju: Node = combat.jeu
	if chaleur_ >= 1.0:
		phrase = [6.0, [_nom("souffle")], 0, 0.1, 1]; file = [_nom("souffle")]; ouverture = 0.0; agace = 0; derniere = -1; _prochain(0.25)
		if not ju.vus.has("four_dit"): ju.vus["four_dit"] = true; ju.ui.conseiller(["Il étouffe : sa porte s'ouvre. Écarte-toi de la flamme, puis frappe le foyer."], 6.0)
		return
	if vecu > 5.0 and not ju.vus.has("four_chauffe"): ju.vus["four_chauffe"] = true; ju.ui.conseiller(["Chaque coup qu'il donne le chauffe. Laisse-le s'épuiser."], 6.0)
	super()
func _prochain(fondu: float) -> void:
	super(fondu); chaleur_ = minf(1.0, chaleur_ + float(_g().get("feu", 0.0)) * (1.0 if not colere else 0.85))
	if chaleur_ >= 1.0 and not souffle() and file.size() > 0: file = []                       # il n'a plus de quoi finir sa phrase
func riposter() -> void: if not souffle(): super()
func toucher(n: int, d: Vector3) -> void:
	if ouvert_() and t > 1.7 and _devant() and n in range(1, 8):                   # la lame entre dans le lit de braises : c'est là, et seulement là, qu'il souffre vraiment
		var a := combat.mult as float; combat.mult = a * 2.1; touche_foyer = 1.0; posture += 3.5; combat.jeu.so.jouer("dong", 0.6, 0.55); combat._gerbe(gueule(), Basis(Vector3.UP, cap) * Vector3(0, 0.35, 1).normalized()); super(n, d); combat.mult = a; return
	super(n, d)
func gueule() -> Vector3: return (pieces.foyer as Node3D).global_transform * Vector3(0, 1.200, 0.20) if pieces.has("foyer") else milieu()
func _devant() -> bool: var v := (j.global_position - global_position) * Vector3(1, 0, 1); return v.length() < 0.1 or v.normalized().dot(Basis(Vector3.UP, cap) * Vector3.BACK) > 0.45
# ---- Chaque image
func avancer(dt: float) -> void:
	super(dt); if etat == "loin": return
	_suivre_charbons(dt); _suivre_coulees(dt)
	var veut := 1.0 if ouvert_() or _jet_u() >= 0.0 or etat == "arrive" and t > 8.1 and t < 9.6 or etat == "felure" and t > 1.0 or colere and etat != "fin" and etat != "frappe" and false else (0.10 * chaleur_ if etat != "fin" else 0.0)
	porte = lerpf(porte, veut, 1.0 - exp(-(16.0 if veut > porte else 7.0) * dt))
	for n: String in gonds: (gonds[n][0] as Node3D).transform = (gonds[n][1] as Transform3D) * Transform3D(Basis(Vector3.UP, porte * 2.05 * (1.0 if n == "porte_l" else -1.0)), Vector3.ZERO)
	var b := Basis(Vector3.UP, cap + tors); var c := milieu() + b * Vector3(0, -0.45, 1.55); var bat := 0.86 + 0.14 * sin(vecu * 9.0) * sin(vecu * 5.3); ventre.global_position = c
	ventre.light_energy = (0.25 + 0.9 * chaleur_ + 5.5 * porte + (1.1 if colere else 0.0)) * bat if visible and etat != "fin" else move_toward(ventre.light_energy, 0.6, dt * 3.0)
	var u := _jet_u(); jet.visible = u >= 0.0 or ouvert_() and t < 1.75; bouffees.visible = jet.visible; touche_foyer = maxf(0.0, touche_foyer - dt * 5.0)
	if m_gueule: m_gueule.set_shader_parameter("ouvre", smoothstep(0.12, 0.7, porte) * (1.0 if etat != "fin" else 0.0) + (0.55 * chaleur_ * chaleur_ if vivant() else 0.0)); m_gueule.set_shader_parameter("coup", touche_foyer)
	ventre.light_color = Color("9dbcff").lerp(Color("ff9a4a"), porte if not jet.visible else 0.0)
	if jet.visible:
		var long := 1.0 if u >= 0.0 else 0.55; var f := smoothstep(0.0, 0.10, u) * smoothstep(1.0, 0.90, u) if u >= 0.0 else smoothstep(0.95, 1.05, t) * smoothstep(1.75, 1.45, t); var av := Basis(Vector3.UP, _jet_cap()) * Vector3(0, -0.16, 1.0).normalized(); var x := Vector3.UP.cross(av).normalized(); var o := gueule()
		jet.global_transform = Transform3D(Basis(x, av, x.cross(av)) * Basis.from_scale(Vector3(0.75 + 0.25 * long, long, 0.75 + 0.25 * long)), o + av * 4.5 * long); m_jet.set_shader_parameter("force", f); bouffees.global_position = o; m_bouf.set_shader_parameter("force", f); m_bouf.set_shader_parameter("depart", o); m_bouf.set_shader_parameter("axe", (av + Vector3.DOWN * 0.10).normalized()); m_bouf.set_shader_parameter("longueur", 8.8 * long); if greve and u >= 0.0 and int(vecu * 12.0) != int((vecu - dt) * 12.0): _embrun(o + av * randf_range(4.0, 8.0) * long + Vector3.DOWN * 1.0, av, 0.35); j.secousse = maxf(j.secousse, 0.25)
		if f > 0.45 and not touche_deja.has("jet"):
			var r := (j.global_position - o) * Vector3(1, 0, 1); var le := r.dot((av * Vector3(1, 0, 1)).normalized()); var la := absf(r.dot(x)); if le > -0.2 and le < 8.6 * long and la < 0.55 + 0.20 * le: touche_deja["jet"] = true; mal = 1.0; combat.blesser(self)
	elif m_jet: m_jet.set_shader_parameter("force", 0.0)
func _jet_u() -> float: var g := _g(); return (t - float(g.jet[0])) / (float(g.jet[1]) - float(g.jet[0])) if etat == "frappe" and g.has("jet") and t >= float(g.jet[0]) and t <= float(g.jet[1]) else -1.0
func _jet_cap() -> float: var u := _jet_u(); return cap + (lerpf(0.78, -0.78, u) if u >= 0.0 else 0.0)
func _peindre_(dt: float) -> void:
	super(dt); var pl := clampf(0.25 + 0.75 * chaleur_, 0.0, 1.0) * (1.0 + 1.2 * porte) * (0.9 + 0.1 * sin(vecu * 7.0)); if etat == "fin": pl = lerpf(0.25, 0.9, eteint_)
	if etat == "arrive": pl = maxf(0.0, 1.0 - absf(t - 1.35) * 4.0) * 0.6 + maxf(0.0, 1.0 - absf(t - 2.55) * 4.0) * 0.8 + smoothstep(3.3, 4.2, t) * 0.7 + smoothstep(8.0, 8.4, t) * smoothstep(9.8, 9.0, t) * 1.6
	var ferme_ := 1.0 - 0.72 * porte * (1.0 if souffle() else 0.0)                  # porte ouverte, les fentes baissent : l'oeil va au foyer
	for n: String in ["foyer", "membrures", "porte_l", "porte_r", "coque"]: if pieces.has(n): (pieces[n].material_override as ShaderMaterial).set_shader_parameter("feu", pl * (ferme_ if n in ["membrures", "coque"] else 1.0))
# ---- Les charbons : lancés en cloche, on voit où ils tombent
func _lancer_charbons(nb: int, large: float) -> void:
	var o := rame.global_transform * Vector3(0, LONG_RAME * 0.92, 0); var v := _cible() - global_position; var cote := Vector3(-v.z, 0, v.x).normalized(); var av := (v * Vector3(1, 0, 1)).normalized()
	for i in nb:
		var but := _cible() * Vector3(1, 0, 1) + j.velocity * Vector3(1, 0, 1) * 0.35 + cote * (i - (nb - 1) * 0.5) * large + av * (randf_range(-0.8, 1.2) + absf(i - (nb - 1) * 0.5) * 0.7); var ec := (but - centre) * Vector3(1, 0, 1); if ec.length() > rayon - 1.0: but = centre + ec.normalized() * (rayon - 1.0)
		but.y = centre.y; var s := SphereMesh.new(); s.radius = 0.40; s.height = 0.68; s.radial_segments = 14; s.rings = 8; var n := MeshInstance3D.new(); n.mesh = s; n.material_override = braise_m; n.layers = 1 | 1 << 10; add_child(n); n.top_level = true; n.global_position = o
		var q := QuadMesh.new(); q.size = Vector2(2.9, 2.9); q.orientation = PlaneMesh.FACE_Y; var mt: ShaderMaterial = mo.shader("cerne", {"t": 0.0, "teinte": Color("c08a62")}); var ombre := MeshInstance3D.new(); ombre.mesh = q; ombre.material_override = mt; ombre.cast_shadow = 0; add_child(ombre); ombre.top_level = true; ombre.global_position = but + Vector3.UP * 0.08
		charbons.append({"n": n, "o": ombre, "m": mt, "a": o, "b": but, "t": -0.045 * i, "d": 1.05, "fait": false})
func _suivre_charbons(dt: float) -> void:
	for c in charbons:
		c.t += dt; var u := clampf(float(c.t) / float(c.d), 0.0, 1.0); var n: MeshInstance3D = c.n; (c.m as ShaderMaterial).set_shader_parameter("t", u if not c.fait else maxf(0.0, 1.0 - (float(c.t) - float(c.d)) * 4.0))
		if not c.fait: n.global_position = (c.a as Vector3).lerp(c.b, u) + Vector3.UP * 4.0 * 3.4 * u * (1.0 - u); n.rotation = Vector3(u * 9.0, u * 6.0, 0)
		if u >= 1.0 and not c.fait:
			c.fait = true; var p: Vector3 = c.b; combat.jeu.so.jouer("frappe_sol", 0.55, 1.2 + 0.2 * randf()); combat.jeu.so.jouer("choc", 0.3, 1.3); _onde(p, 0.6); _embrun(p, Vector3.UP, 0.7); j.secousse = maxf(j.secousse, 0.25); n.global_position.y = centre.y + 0.12
			if ((j.global_position - p) * Vector3(1, 0, 1)).length() < 1.15 and j.global_position.y < centre.y + 1.2: if j.encaisser(p): combat.meurtrir(1.0)
		if c.fait: n.scale = Vector3.ONE * maxf(0.05, 1.0 - (float(c.t) - float(c.d)) * 0.8)
	for c in charbons: if float(c.t) > float(c.d) + 1.1: (c.n as Node3D).queue_free(); (c.o as Node3D).queue_free()
	charbons = charbons.filter(func(c: Dictionary) -> bool: return float(c.t) <= float(c.d) + 1.1)
# ---- La fonte court dans les rigoles du sol : une sur deux, dont la plus proche du héros
func _couler() -> void:
	if greve == null or not greve.has_method("rigole"): return
	var v := (j.global_position - centre) * Vector3(1, 0, 1); var pres := 0; var mieux := -9.0; for i in 8: var s := v.normalized().dot(greve.rigole(i)); if s > mieux: mieux = s; pres = i
	if not coulees.is_empty(): pres = int(coulees[-1].i) + 1
	var an := PackedFloat32Array(); for k in 4: var d: Vector3 = greve.rigole((pres + k * 2) % 8); an.append(atan2(d.x, d.z))
	greve.couler(an, 1.7); coulees.append({"t": 0.0, "i": pres, "an": an, "fait": false}); combat.jeu.so.jouer("trainee" if false else "vague", 0.8, 0.5)
func _suivre_coulees(dt: float) -> void:
	for c in coulees:
		c.t += dt; if c.fait or float(c.t) < 1.1: continue
		c.fait = true; combat.jeu.so.jouer("choc", 0.8, 0.55); combat.jeu.so.jouer("frappe_sol", 0.9, 0.8); j.secousse = maxf(j.secousse, 0.6); var v := (j.global_position - centre) * Vector3(1, 0, 1); var touche := false
		for a: float in c.an: var d := Vector3(sin(a), 0, cos(a)); var le := v.dot(d); touche = touche or le > 0.4 and (v - d * le).length() < 1.0; for k in 3: _embrun(centre + d * (4.0 + 5.5 * k), Vector3.UP, 0.7)
		if touche and j.global_position.y < centre.y + 0.9: if j.encaisser(j.global_position - v.normalized()): combat.meurtrir(1.0)
	coulees = coulees.filter(func(c: Dictionary) -> bool: return float(c.t) < 2.2)
# ---- Ce que chaque coup fait à la halle
func _poing(p: Vector3, r: float, f: float) -> void:
	p.y = centre.y; var so: Node = combat.jeu.so; so.jouer("frappe_sol", 1.2, 0.62); so.jouer("choc", 0.6, 0.6); _onde(p, 1.0 * f); _embrun(p, Vector3.UP, 1.1 * f); if greve and greve.has_method("cendre"): greve.cendre(p, r)
	j.secousse = maxf(j.secousse, 0.7 * f); Touches.vibrer(0.5, 0.9, 0.22); if ((j.global_position - p) * Vector3(1, 0, 1)).length() < r and j.global_position.y < centre.y + 0.9: mal = 1.0; combat.blesser(self)
func _choc_(g: String) -> void:
	var so: Node = combat.jeu.so; var b := Basis(Vector3.UP, cap)
	match g:
		"plante": so.jouer("craque", 0.8, 0.7); so.jouer("frappe_sol", 0.7, 0.9); _embrun(rame.global_transform * Vector3(0, LONG_RAME, 0) * Vector3(1, 0, 1) + Vector3.UP * (centre.y + 0.1), Vector3.UP, 0.7)
		"jette": so.jouer("fouet", 1.0, 0.6); so.jouer("rallume", 0.5, 0.7); _lancer_charbons(5 if geste == "c_pelle" else 3, 2.4)
		"coulee": _poing(global_position + b * Vector3(0, 0, 2.3), 2.6, 1.3); _couler()
		"poing_l": _poing(_os("hand_l"), 1.9, 0.9)
		"poing_r": _poing(_os("hand_r"), 1.9, 0.9)
		"poings": _poing(global_position + b * Vector3(0, 0, 2.3), 2.9, 1.5); if colere: _couler()
		"tombe":                                                             # des tonnes de fonte qui touchent terre : la cendre se lève tout autour, les braises sautent
			_poing(global_position + b * Vector3(0, 0, 1.6), 3.4, 1.7); _onde(global_position, 1.9); j.secousse = maxf(j.secousse, 1.35); so.jouer("frappe_sol", 1.1, 0.38)
			for q in 4: var dq := b * Vector3(sin(TAU * (q + 0.5) / 4.0), 0, cos(TAU * (q + 0.5) / 4.0)); _embrun(global_position + dq * 2.4 + Vector3.UP * 0.1, (dq + Vector3.UP * 0.8).normalized(), 1.5)
		"jet": so.jouer("rallume", 1.2, 0.45, 0.0); so.jouer("fouet", 1.0, 0.35)
		"titube": so.jouer("craque", 0.9, 0.5); so.jouer("inspire", 1.0, 0.4); appel = 1.0
		"ouvre":
			so.jouer("masque", 1.0, 0.5, 0.0); so.jouer("rallume", 1.2, 0.5, 0.0); so.jouer("dong", 0.8, 0.5); j.secousse = maxf(j.secousse, 0.8); _onde(global_position, 1.0)
		"ferme": so.jouer("parade3", 0.8, 0.5, 0.0); so.jouer("craque", 0.7, 0.8); chaleur_ = 0.0
		_: super(g)
func _eclater() -> void: super(); chaleur_ = 0.35; if greve and greve.has_method("cendre"): greve.cendre(global_position, 6.0)
# ---- L'arrivée : un four éteint au milieu des autres. Quelque chose cogne au-dedans
func plans() -> Array:
	return [[0.0, 3.0, Vector3(-3.6, 1.35, 21.0), Vector3(-3.1, 1.40, 19.6), Vector3(0.6, 2.2, 0.0), Vector3(0.5, 2.2, 0.0), 28.0, 25.0],
		[3.0, 4.9, Vector3(1.3, 1.5, 6.4), Vector3(0.7, 1.7, 5.2), Vector3(0.0, 2.3, 0.0), Vector3(0.0, 2.7, 0.0), 40.0, 34.0],
		[4.9, 10.0, Vector3(3.4, 0.9, 8.4), Vector3(2.5, 1.0, 10.6), Vector3(0.0, 2.3, 0.0), Vector3(-0.2, 3.2, 0.0), 48.0, 56.0]]
func moments() -> Array: return [[1.24, "cogne"], [2.44, "cogne"], [3.4, "rougeoie"], [5.3, "leve"], [6.4, "dit"], [8.2, "vide"]]
func moment(q: String) -> void:
	var so: Node = combat.jeu.so; var p := global_position
	match q:
		"cogne": so.jouer("frappe_sol", 0.9, 0.5, 0.0); so.jouer("dong", 0.5, 0.4); j.secousse = 0.2; _onde(p, 0.6)
		"rougeoie": so.jouer("rallume", 0.8, 0.4, 0.0)
		"leve": so.jouer("craque", 1.0, 0.5, 0.0); so.jouer("inspire", 0.9, 0.4); _onde(p, 1.0)
		"dit": combat.jeu.ui.dire(pr.mot, 2.4)
		"vide": so.jouer("masque", 0.9, 0.5, 0.0); so.jouer("rallume", 1.2, 0.5, 0.0); j.secousse = 0.8; _onde(p, 1.6); _embrun(p + Vector3(0, 0, 3), Vector3.BACK, 1.6)
func _pendre(dt: float) -> void:                                           # son seau à braises, court, à la ceinture ; il le pose à la fin
	for x in maillons: x.visible = false
	if etat == "fin": fanal_p = fanal_p.lerp(ou_fanal() + Vector3.UP * 0.95, 1.0 - exp(-4.5 * dt)); fanal.global_transform = Transform3D(Basis(Vector3.UP, cap) * Basis.from_scale(Vector3.ONE * K), fanal_p); return
	var i := sq.find_bone(anneau_os); var att := sq.global_transform * (sq.get_bone_global_pose(i) * (sq.get_bone_global_rest(i).affine_inverse() * anneau_o)); var gt := att + Vector3.DOWN * 0.9
	if fanal_p.distance_to(gt) > 3.0: fanal_p = gt; fanal_v = Vector3.ZERO
	if dt > 0.0: var pas := clampi(ceili(dt / 0.008), 1, 6); var h := dt / pas; for k in pas: fanal_v += ((gt - fanal_p) * 60.0 - fanal_v * 6.0) * h; fanal_p += fanal_v * h
	var bas := (fanal_p - att).normalized(); if bas.y > -0.6: bas = Vector3.DOWN
	var x := bas.cross(Basis(Vector3.UP, cap) * Vector3.BACK).normalized(); fanal.global_transform = Transform3D(Basis(x, -bas, x.cross(-bas)).orthonormalized() * Basis.from_scale(Vector3.ONE * K), att)
