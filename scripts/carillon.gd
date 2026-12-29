class_name Carillon extends Colosse
## La Sonneuse, telle qu'elle est chez elle. Sa robe est une cloche ; chaque volée lance un anneau au ras du sol, toujours dans la même mesure.
## Trois petites cloches attendent dans la fosse : les frapper quand l'anneau arrive, c'est lui répondre, et il se brise.
const PALETTE := {"c_peau": Vector3(0.24, 0.20, 0.165), "c_toile_a": Vector3(0.22, 0.235, 0.265), "c_toile_b": Vector3(0.38, 0.40, 0.43), "c_bois_a": Vector3(0.17, 0.12, 0.08), "c_bois_b": Vector3(0.40, 0.29, 0.20), "c_corde_a": Vector3(0.40, 0.32, 0.19), "c_corde_b": Vector3(0.68, 0.57, 0.36), "c_pied": Vector3(0.13, 0.10, 0.065), "flamme_y": -0.19, "bronze": 1.0, "noyade": 0.0, "mouille": 0.18, "couleur_feu": Color("f4cf86")}
const VITESSE := 9.0                                                       # la mesure : la même pour tous les anneaux, on peut la jouer les yeux fermés
const AVEC_ROBE := [
	[5.0, ["c_balaie", "c_revers"], 0, 0.45, 4], [4.6, ["c_balaie", "c_revers", "c_abat"], 0, 0.4, 3], [5.5, ["c_abat"], 0, 0.25, 3], [11.0, ["c_cloche"], 0, 0.6, 3], [9.0, ["c_estoc"], 0, 0.4, 3], [8.0, ["c_volees"], 0, 0.7, 1],
	[7.0, ["c_volee", "c_estoc"], 0, 0.5, 3], [5.0, ["c_volee", "c_balaie"], 0, 0.4, 3], [5.0, ["c_balaie", "c_tour"], 0, 0.6, 3]]
const SANS_ROBE := [
	[5.0, ["d_danse"], 0, 0.5, 4], [9.0, ["d_eclat", "d_bond"], 0, 0.6, 4], [7.0, ["d_eclat"], 0, 0.3, 3], [12.0, ["d_bond"], 0, 0.4, 3], [12.0, ["d_bond", "d_danse"], 0, 0.6, 3], [8.0, ["d_eclat", "d_eclat", "d_danse"], 0, 0.6, 3],
	[8.0, ["d_glas"], 0, 0.9, 1], [6.0, ["d_danse", "d_eclat"], 0, 0.5, 3], [5.0, ["d_danse"], 0, 0.5, 2]]
var anneaux: Array[Dictionary] = []; var echos: Array[Dictionary] = []; var main_g := Node3D.new(); var al_l := Vector3(0.1, 0.95, 0.25); var tour_eclat := 0; var jambes: Array = []; var bat_av := false; var cloche_t := 0.0; var robe: Array = []
func _init() -> void:
	qui = 4; fichier = "sonneuse"; K = 2.74; LONG_RAME = 1.30; pv_plein = 66.0; signature = [5, 6]; ouvre_colere = 6; POIDS_POSTURE = 18.0; DUREE_ARRIVEE = 10.0; teinte_plateau = Color(1.0, 0.88, 0.64); teinte_lampe = Color("ffd58a"); clarte_heros = 1.5; teinte_sillon = Color("dfe6b4"); recul_vue = 2.5; clarte_lampe = 0.4; GROS_ARME = 1.15
	GESTES = {
		"c_balaie": {"dur": 2.30, "verrou": 0.70, "arme": [[0.90, 1.10, 1.0]], "chocs": [[0.96, "siffle"]], "avance": [0.30, 1.0, 5.0, 3.7], "suite": 1.45},
		"c_revers": {"dur": 1.95, "verrou": 0.44, "arme": [[0.64, 0.80, 1.0]], "chocs": [[0.70, "siffle"]], "avance": [0.10, 0.72, 4.6, 3.6], "suite": 1.15},
		"c_abat": {"dur": 2.70, "verrou": 0.98, "arme": [[1.17, 1.30, 1.5]], "chocs": [[1.24, "sol"]], "avance": [0.45, 1.20, 5.5, 4.0], "suite": 1.95},
		"c_estoc": {"arme_loin": [0.24, 1.00, 3.7], "dur": 2.30, "verrou": 0.84, "arme": [[1.04, 1.22, 1.5]], "chocs": [[1.08, "siffle"]], "avance": [0.90, 1.14, 13.0, 3.2], "suite": 1.60},
		"c_volee": {"dur": 2.30, "verrou": 0.80, "chocs": [[1.05, "sonne"]], "suite": 1.55},
		"c_volees": {"dur": 5.20, "verrou": 0.80, "chocs": [[1.10, "sonne"], [2.00, "sonne"], [2.90, "sonne"]], "suite": 3.30},
		"c_cloche": {"dur": 3.00, "verrou": 1.20, "corps": [1.46, 1.60, 1.5, 2.3], "chocs": [[0.80, "elan"], [1.52, "tombe"]], "saut": [0.80, 1.50, 3.4], "suite": 2.30},
		"c_tour": {"dur": 3.00, "verrou": 0.70, "arme": [[0.92, 1.62, 1.5]], "chocs": [[0.26, "tourbillon"], [0.92, "siffle"], [1.32, "siffle"]], "avance": [0.90, 1.66, 4.2, 2.6], "tour": [0.90, 1.70], "suite": 2.30},
		"c_pied": {"dur": 1.60, "verrou": 0.42, "corps": [0.58, 0.72, 1.0, 1.5], "chocs": [[0.62, "hanche"]], "suite": 1.05},
		"d_pied": {"dur": 1.50, "verrou": 0.34, "corps": [0.46, 0.60, 1.0, 1.35], "chocs": [[0.50, "gifle"]], "suite": 0.85},
		"d_eclat": {"dur": 1.90, "verrou": 0.60, "chocs": [[0.86, "eclat"]], "suite": 1.25},
		"d_glas": {"dur": 5.30, "verrou": 0.60, "chocs": [[0.90, "eclat"], [1.60, "eclat"], [2.65, "eclat"], [3.10, "eclat"]], "suite": 3.50},
		"d_danse": {"dur": 3.60, "verrou": 0.40, "verrous": [[0.46, 0.68], [0.86, 1.06], [1.28, 1.50], [2.00, 9.0]], "arme": [[0.50, 0.68, 1.0], [0.82, 1.03, 1.0], [1.27, 1.64, 1.0], [2.12, 2.28, 1.5]], "tour": [1.27, 1.66], "chocs": [[0.58, "siffle"], [0.90, "siffle"], [1.32, "siffle"], [2.20, "sol"]], "avance": [0.20, 2.10, 5.0, 3.2], "suite": 2.80},
		"d_bond": {"dur": 2.50, "verrou": 1.00, "arme": [[1.18, 1.32, 1.5]], "chocs": [[0.60, "elan"], [1.26, "sol"]], "saut": [0.60, 1.24, 4.2], "suite": 1.80}}
	PIEDS = [[1.6, ["c_pied", "c_volee"], 0, 0.6, 1], [1.6, ["c_tour"], 0, 0.7, 1], [1.6, ["c_abat", "c_revers"], 0, 0.5, 1], [1.6, ["c_cloche"], 0, 0.7, 1], [1.6, ["c_pied", "c_estoc"], 0, 0.5, 1], [1.6, ["c_revers", "c_volees"], 0, 0.7, 1], [1.6, ["d_bond"], 1, 0.5, 1], [1.6, ["d_pied", "d_eclat"], 1, 0.7, 1], [1.6, ["d_pied", "d_danse"], 1, 0.7, 1]]
	PHRASES = AVEC_ROBE.duplicate()
func preparer(c: Node, i: int) -> void:
	super(c, i)
	for x in mats: for k: String in PALETTE: x.set_shader_parameter(k, PALETTE[k])
	(pieces.rame.material_override as ShaderMaterial).set_shader_parameter("bronze", 0.0); add_child(main_g); main_g.top_level = true
	robe = [pieces.get("coque"), pieces.get("coque_1"), pieces.get("coque_2"), pieces.get("coque_3")].filter(func(x: Variant) -> bool: return x != null)
	if pieces.has("eclat"): var p: MeshInstance3D = pieces.eclat; p.get_parent().remove_child(p); p.transform = Transform3D.IDENTITY; main_g.add_child(p)
	for n: String in pieces: var pa := (pieces[n] as Node).get_parent(); if pa is BoneAttachment3D and ((pa as BoneAttachment3D).bone_name.begins_with("thigh") or (pa as BoneAttachment3D).bone_name.begins_with("calf") or (pa as BoneAttachment3D).bone_name.begins_with("foot") or (pa as BoneAttachment3D).bone_name.begins_with("ball")): jambes.append(pieces[n])
	_voir_coque(true)
func lieu_() -> Node3D: return Fosse.new()
func devenir(k: int, niv := 0) -> void: super(k, niv); anneaux.clear(); echos.clear(); tour_eclat = 0; PHRASES = AVEC_ROBE.duplicate()
func ranger() -> void: super(); main_g.visible = false; anneaux.clear(); echos.clear()
func _voir_coque(o: bool) -> void:
	taille = 2.45 if o else 1.75; clarte_boss = 1.0 if o else 1.6                                       # tant qu'elle porte sa cloche, on ne voit pas qu'il y a quelqu'un dedans
	super(o); for x: Node3D in jambes: x.visible = not o
	if pieces.has("eclat"): pieces.eclat.visible = not o
func _premier() -> float:
	var g := _g(); for a: Array in g.get("chocs", []): if String(a[1]) in ["sonne", "eclat"] and float(a[0]) >= t - 0.02: return float(a[0])
	return super()
# ---- La mesure
func _sonner(p: Vector3, f := 1.0) -> void:
	p.y = centre.y; var so: Node = combat.jeu.so; so.jouer("dong", 1.1 * f, 0.62 if not colere else 0.86, 0.0); so.jouer("glas", 0.5 * f, 0.94 if not colere else 1.12); j.secousse = maxf(j.secousse, 0.35); Touches.vibrer(0.25, 0.5, 0.15); _onde(p, 1.0)
	var ju: Node = combat.jeu; if not ju.vus.has("cloche_dit"): ju.vus["cloche_dit"] = true; ju.ui.conseiller(["Saute l'anneau, ou frappe une petite cloche quand il arrive : il se brise."], 8.0)
	if greve: anneaux.append({"id": greve.anneau(p, VITESSE, rayon + 6.0, 1.0), "p": p, "fait": false, "r": 0.0})
func _suivre_anneaux(dt: float) -> void:
	for e in echos:
		e.t -= dt; if float(e.t) <= 0.0: _sonner(e.p)
	echos = echos.filter(func(e: Dictionary) -> bool: return float(e.t) > 0.0)
	for a in anneaux:
		var r: float = greve.rayon_anneau(a.id); if r < 0.0: a.fait = true; a.r = 99.0; continue
		var d := ((j.global_position - (a.p as Vector3)) * Vector3(1, 0, 1)).length(); var av: float = a.r; a.r = r
		if not a.fait and av < d + 0.45 and r > d - 0.45 and d > 1.3 and j.global_position.y < centre.y + 0.55 and vivant():
			a.fait = true; if j.encaisser(j.global_position - (j.global_position - (a.p as Vector3)).normalized()): combat.meurtrir(1.0)
		elif r > d + 0.6: a.fait = true
	anneaux = anneaux.filter(func(a: Dictionary) -> bool: return float(a.r) < 90.0)
func _repondre(dt: float) -> void:                                         # le héros frappe une petite cloche : si l'anneau arrive sur elle, il se brise
	cloche_t -= dt; var bat: bool = j.etat == "frappe" and j.coup_fait; var neuf := bat and not bat_av; bat_av = bat; if not neuf or cloche_t > 0.0 or greve == null: return
	for i in (greve.petites as Array).size():
		var p: Vector3 = (greve.petites[i] as Node3D).global_position; if ((j.global_position - p) * Vector3(1, 0, 1)).length() > 2.7: continue
		cloche_t = 0.5; greve.frapper(i); combat.jeu.so.jouer("cloche", 1.0, 1.0 + 0.12 * i, 0.0); var brises := 0
		for a in anneaux:
			var r: float = greve.rayon_anneau(a.id); var db := ((p - (a.p as Vector3)) * Vector3(1, 0, 1)).length(); if r > 0.0 and r > db - 6.0 and r < db + 1.0: greve.briser_anneau(a.id, p); a.fait = true; brises += 1
		if brises > 0:
			combat.jeu.so.jouer("parade3", 1.0, 1.2, 0.0); combat._geler(0.12); j.secousse = maxf(j.secousse, 0.6); eclair = 1.0; if vivant(): posture += 10.0 * brises; if posture >= POIDS_POSTURE and etat != "brise": posture = 0.0; briser(Vector3.ZERO, 3.0)
		return
func avancer(dt: float) -> void:
	if etat == "loin": return
	super(dt); if greve and etat not in ["arrive", "loin"]: _suivre_anneaux(dt); _repondre(dt)
	if greve and vivant():                                                   # on ne se bat pas à l'intérieur d'un chevalet
		for pc: Node3D in greve.petites:
			var vc := (j.global_position - pc.global_position) * Vector3(1, 0, 1); if vc.length() < 1.35 and vc.length() > 0.02: j.global_position += vc.normalized() * minf(1.35 - vc.length(), dt * 7.0)
	main_g.visible = visible and (colere and etat != "felure" or etat == "felure" and fait)
	for m in morceaux:                                                     # les morceaux de sa robe restent là où ils tombent, et on ne passe pas au travers
		if not m.sol: continue
		var v := (j.global_position - (m.x as Vector3)) * Vector3(1, 0, 1); if v.length() < 1.25 and v.length() > 0.02: j.global_position += v.normalized() * minf(1.25 - v.length(), dt * 6.0)
func _suivre_morceaux(dt: float) -> void:
	for m in morceaux: m["age"] = 0.0; var c := ((m.x as Vector3) - centre) * Vector3(1, 0, 1); if c.length() > rayon - 4.0: c = c.normalized() * (rayon - 4.0); m.x.x = centre.x + c.x; m.x.z = centre.z + c.z
	super(dt); var oe := get_viewport().get_camera_3d()
	for m in morceaux:                                                     # à demi enfoncés dans la terre cuite ; devant l'objectif, ils s'effacent en entier
		var q: MeshInstance3D = m.n; if m.sol: m["enf"] = minf(1.0, float(m.get("enf", 0.0)) + dt * 1.4); q.global_transform = Transform3D((m.b as Basis) * Basis.from_scale(Vector3.ONE * lerpf(1.0, 0.72, float(m.enf))), (m.x as Vector3) + Vector3.DOWN * 0.45 * float(m.enf) - (m.b as Basis) * (m.c as Vector3) * lerpf(1.0, 0.72, float(m.enf)))
		if oe: var ve := (m.x as Vector3) - oe.global_position; var vh := j.global_position - oe.global_position; var lh := maxf(vh.length(), 0.1); var pr_ := ve.dot(vh / lh); q.visible = ve.length() > 4.5 + 0.6 * float(m.r) and not (pr_ < lh + 0.6 and (ve - vh / lh * pr_).length() < 0.7 * float(m.r) + 0.5)
func _armer(dt: float) -> void:
	super(dt)
	if not colere or etat == "felure":                                      # la robe pèse : elle suit le bassin à moitié, avec sa propre lourdeur
		var ib := sq.find_bone("pelvis"); var pg := sq.get_bone_global_pose(ib); var rg := sq.get_bone_global_rest(ib); var piv := rg.origin; var qr := (pg.basis * rg.basis.inverse()).orthonormalized().get_rotation_quaternion(); var amorti := Basis(Quaternion.IDENTITY.slerp(qr, 0.55)); var veut := Transform3D(amorti, pg.origin - amorti * piv)
		for x: Node3D in robe: x.transform = pg.affine_inverse() * veut
	if not main_g.visible and not colere: return
	var a := String(ap.current_animation); var l: Array = arme_dirs.get(a, []); if l.is_empty(): return
	var p: Array = l[clampi(int(ap.current_animation_position * 60.0), 0, l.size() - 1)]; if p.size() < 7: return
	al_l = al_l.slerp(Vector3(p[4], p[5], p[6]).normalized(), 1.0 - exp(-40.0 * maxf(dt, 0.001))).normalized()
	var ax := (Basis(Vector3.UP, cap + tors) * (poids.tordu * al_l)).normalized(); var av := Basis(Vector3.UP, cap + tors) * Vector3.BACK; var bz := (av - ax * av.dot(ax)).normalized(); main_g.global_transform = Transform3D(Basis(ax.cross(bz), ax, bz) * Basis.from_scale(Vector3.ONE * K), _main("hand_l") - ax * 0.06 * K)
# ---- La cloche se fend ; dedans, il y avait quelqu'un
func _eclater() -> void:
	_voir_coque(false); PHRASES = SANS_ROBE.duplicate(); recentes.clear(); var so: Node = combat.jeu.so; so.jouer("masque", 1.2, 0.6, 0.0); so.jouer("craque", 1.2, 0.7, 0.0); so.jouer("glas", 1.0, 0.7, 0.0); so.jouer("dong", 1.2, 0.45, 0.0); j.secousse = maxf(j.secousse, 1.1); Touches.vibrer(0.8, 1.0, 0.5); combat._geler(0.16); j.coup = 1.0
	_disperser("coque_"); if greve: greve.humeur(1.0); greve.eclabousser(global_position, Vector3.UP, 1.8); _onde(global_position, 1.6)
	var v := (j.global_position - global_position) * Vector3(1, 0, 1); if v.length() < 6.5: j.velocity += v.normalized() * 11.0 + Vector3.UP * 2.0
func _choc_(g: String) -> void:
	var so: Node = combat.jeu.so; var b := Basis(Vector3.UP, cap); var bout := rame.global_transform * Vector3(0, LONG_RAME * 0.9, 0); bout.y = centre.y + 0.05
	match g:
		"siffle": so.jouer("fouet", 1.1, 0.55); so.jouer("dong", 0.18, 1.5); j.secousse = maxf(j.secousse, 0.2); if bout.distance_to(rame.global_transform * Vector3(0, LONG_RAME * 0.9, 0)) < 1.4: _embrun(bout, b * Vector3.RIGHT, 0.6)
		"sonne": _sonner(global_position)
		"eclat":                                                            # le son part de sa main, un morceau de sa robe lui répond : c'est de là que vient l'anneau
			so.jouer("cloche", 0.9, 0.8, 0.0); var l := morceaux.filter(func(m: Dictionary) -> bool: return m.sol); if l.is_empty(): _sonner(global_position); return
			var m: Dictionary = l[tour_eclat % l.size()]; tour_eclat += 1; _embrun(m.x, Vector3.UP, 1.0); _onde(m.x, 1.4); echos.append({"t": 0.35, "p": m.x})
		"hanche", "gifle": so.jouer("dong", 0.7, 0.9 if g == "hanche" else 1.3); so.jouer("choc", 0.8, 0.7); j.secousse = maxf(j.secousse, 0.4)
		"elan": so.jouer("fouet", 1.0, 0.4); so.jouer("inspire", 0.7, 0.5); _onde(global_position, 0.7)
		"tombe": so.jouer("frappe_sol", 1.3, 0.5); _embrun(global_position, Vector3.UP, 1.8); j.secousse = maxf(j.secousse, 1.1); Touches.vibrer(0.6, 1.0, 0.3); _sonner(global_position, 1.2)
		_: super(g)
# ---- L'arrivée : une cloche parmi les cloches. Puis elle respire
func plans() -> Array:
	return [[0.0, 3.2, Vector3(-5.8, 1.30, 17.6), Vector3(-5.2, 1.35, 16.4), Vector3(1.0, 2.5, 0.0), Vector3(0.8, 2.5, 0.0), 31.0, 28.0],
		[3.2, 5.7, Vector3(1.9, 3.30, 6.2), Vector3(1.3, 3.30, 5.2), Vector3(0.0, 3.1, 0.2), Vector3(0.0, 3.6, 0.2), 42.0, 36.0],
		[5.7, 10.0, Vector3(2.9, 0.9, 8.4), Vector3(2.2, 1.1, 10.6), Vector3(0.0, 2.3, 0.0), Vector3(-0.1, 2.8, 0.0), 47.0, 54.0]]
func moments() -> Array: return [[1.0, "vent"], [3.3, "grince"], [4.3, "grince"], [5.2, "visage"], [6.30, "toll"], [6.9, "dit"], [8.50, "frappe"]]
func moment(q: String) -> void:
	var so: Node = combat.jeu.so
	match q:
		"vent": so.jouer("cloche", 0.25, 0.5, 0.0)
		"grince": so.jouer("craque", 0.7, 0.5); so.jouer("dong", 0.25, 0.5); _onde(global_position, 0.5)
		"visage": so.jouer("inspire", 0.9, 0.7, 0.0)
		"toll", "frappe":
			so.jouer("dong", 1.2, 0.5, 0.0); so.jouer("glas", 0.8, 0.8, 0.0); _onde(global_position, 1.4); j.secousse = 0.3; if greve: greve.anneau(global_position, VITESSE, rayon + 6.0, 1.0)
		"dit": combat.jeu.ui.dire(pr.mot, 2.2)
