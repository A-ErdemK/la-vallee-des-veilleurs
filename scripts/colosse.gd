class_name Colosse extends Gardien
## Un gardien devenu trop grand. Il a son propre corps, sculpté par pièces, ses propres gestes, et une arme jugée sur sa vraie trajectoire :
## si la rame ne touche pas le héros à l'image, elle ne le touche pas.
var K := 2.97                                                           # du squelette (1,75 m) au géant (5,2 m)
var LONG_RAME := 1.75; var GROS_ARME := 1.0
var DUREE_ARRIVEE := 9.3; var fichier := "passeur"; var signature := [5, 10]                 # ses pièces, et la phrase qui montre sa règle en première puis en seconde phase
var FLAMME := 4.3                                                       # à la fin, l'instant où le héros rallume son fanal
# un coup : dur, verrou (il ne corrige plus sa direction), arme [début, fin, blessure], choc [instant, genre], avance [début, fin, vitesse, arrêt], suite (à partir de quand il peut enchaîner)
var GESTES := {
	"c_abat": {"dur": 2.80, "verrou": 1.03, "arme": [[1.27, 1.42, 1.5]], "chocs": [[1.36, "sol"]], "avance": [0.45, 1.30, 5.5, 5.2], "suite": 2.05},
	"c_balaie": {"dur": 2.25, "verrou": 0.72, "arme": [[0.94, 1.12, 1.0]], "chocs": [[1.0, "air"]], "avance": [0.30, 1.02, 5.0, 4.2], "suite": 1.42},
	"c_revers": {"dur": 2.05, "verrou": 0.45, "arme": [[0.66, 0.84, 1.0]], "chocs": [[0.72, "rase"]], "avance": [0.10, 0.74, 4.5, 4.0], "suite": 1.20},
	"c_coque": {"dur": 2.70, "verrou": 0.72, "corps": [1.02, 1.50, 1.5, 1.8], "chocs": [[0.34, "gronde"], [0.95, "charge"], [1.45, "pas"]], "avance": [0.92, 1.45, 17.0, 0.0], "suite": 2.0},
	"c_bond": {"dur": 3.05, "verrou": 1.30, "arme": [[1.46, 1.58, 1.5]], "chocs": [[0.80, "pas"], [1.52, "bond"]], "saut": [0.80, 1.52, 3.4], "suite": 2.3},
	"c_rame": {"dur": 3.55, "verrou": 9.0, "chocs": [[0.95, "vague0"], [1.60, "vague1"], [2.25, "vague2"]], "suite": 3.2},
	"c_tour": {"dur": 3.00, "verrou": 0.76, "arme": [[0.98, 1.60, 1.5]], "chocs": [[0.30, "tourbillon"], [1.0, "air"], [1.3, "rase"]], "avance": [0.95, 1.55, 4.0, 2.6], "tour": [1.0, 1.62], "suite": 2.2},
	"c_pied": {"dur": 1.90, "verrou": 0.60, "chocs": [[0.80, "pied"]], "suite": 1.15},
	"d_pied": {"dur": 1.90, "verrou": 0.60, "chocs": [[0.80, "pied"]], "suite": 1.05},
	"d_quatre": {"arme_loin": [2.36, 2.96, 4.4], "dur": 4.60, "verrou": 0.60, "verrous": [[0.46, 0.80], [1.02, 1.42], [1.74, 2.14], [2.68, 9.0]], "arme": [[0.66, 0.80, 1.0], [1.24, 1.38, 1.0], [2.93, 3.08, 1.5]], "fanal": [[1.96, 2.14, 1.0]], "chocs": [[0.70, "air"], [1.28, "rase"], [2.02, "fanal"], [3.02, "sol"]], "avance": [0.20, 2.95, 4.6, 4.4], "suite": 3.6},
	"d_fanal": {"dur": 2.50, "verrou": 0.72, "fanal": [[0.96, 1.16, 1.5]], "chocs": [[1.04, "braise"]], "avance": [0.30, 0.98, 6.0, 5.6], "suite": 1.55}}
# une phrase : [distance où il la choisit de préférence, coups, phase, ouverture après le dernier coup, poids]
var PIEDS := [[1.5, ["c_pied", "c_balaie"], 0, 0.7, 1], [1.5, ["c_pied"], 0, 0.5, 1], [1.5, ["d_pied", "c_revers"], 1, 0.8, 1], [1.5, ["d_pied", "d_fanal"], 1, 0.8, 1], [1.5, ["c_tour", "c_abat"], 1, 0.7, 1], [1.5, ["c_revers", "c_tour"], 1, 0.7, 1]]      # quand on reste dans ses jambes
var PHRASES := [
	[5.5, ["c_abat"], 0, 0.2, 3], [5.0, ["c_balaie", "c_revers"], 0, 0.45, 4], [4.5, ["c_balaie", "c_revers", "c_abat"], 0, 0.4, 2], [11.0, ["c_coque"], 0, 0.5, 3], [12.0, ["c_bond"], 0, 0.4, 3], [7.0, ["c_rame"], 0, 0.2, 3],
	[5.0, ["d_quatre"], 1, 0.4, 5], [7.0, ["d_fanal"], 1, 0.6, 3], [5.0, ["c_balaie", "c_tour"], 1, 0.6, 4], [13.0, ["c_bond", "c_tour"], 1, 0.6, 4], [7.5, ["c_rame", "c_coque"], 1, 0.5, 3]]
var pieces := {}; var mats: Array[ShaderMaterial] = []; var arme_dirs := {}; var greve: Node3D; var centre := Vector3.ZERO; var rayon := 22.0
var rame := Node3D.new(); var fanal := Node3D.new(); var maillons: Array[MeshInstance3D] = []; var feu: OmniLight3D; var morceaux: Array[Dictionary] = []; var anneau_os := "spine_03"; var anneau_o := Vector3(0, 1.98, 0.62)
var vagues: Array[Dictionary] = []; var touche_deja := {}; var chocs_faits := 0; var ouverture := 0.0; var saut0 := Vector3.ZERO; var saut1 := Vector3.ZERO; var en_scene := false; var vitesse := 1.0
var p_avant := []; var fanal_p := Vector3.ZERO; var fanal_v := Vector3.ZERO; var fanal_avant := Vector3.ZERO; var dans_main := false; var pas_t := 0.0; var brule_vif := 0.0; var debout := 0.0; var eteint_ := 0.0
func preparer(c: Node, i: int) -> void:
	combat = c; mo = c.jeu.m; j = c.jeu.j; physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; visible = false; grand = K; resurgit = true; pr = PROFILS[qui]; gros = 1.25
	corps = load("res://modeles/heros/corps.glb").instantiate(); add_child(corps); sq = corps.find_children("*", "Skeleton3D", true, false)[0]; for x in corps.find_children("*", "MeshInstance3D", true, false): x.visible = false
	corps.scale = Vector3.ONE * K; ap = AnimationPlayer.new(); sq.get_parent().add_child(ap); ap.root_node = NodePath(".."); ap.add_animation_library("", load("res://modeles/gardiens/anims_%s.res" % fichier)); ap.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL; ap.play("c_garde")
	arme_dirs = JSON.parse_string(FileAccess.get_file_as_string("res://modeles/gardiens/armes_%s.json" % fichier))
	var mod := fichier if FileAccess.file_exists("res://modeles/gardiens/%s.json" % fichier) else "passeur"      # corps d'emprunt tant que le sien n'est pas sculpté
	var ou: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://modeles/gardiens/%s.json" % mod))
	for n: String in ou:
		var f := "res://modeles/gardiens/%s_%s.glb" % [mod, n]; if not ResourceLoader.exists(f): continue
		var me := _maille(f); if me == null: continue
		var mat: ShaderMaterial = mo.shader("colosse"); mats.append(mat); var mi := MeshInstance3D.new(); mi.mesh = me; mi.material_override = mat; mi.extra_cull_margin = 2.0
		var o: Array = ou[n].origine; var os: String = ou[n].os
		if n in ["rame", "fanal", "maillon", "demi_d", "demi_g"]: mat.set_shader_parameter("plein", 1.0)
		if n == "rame": mat.set_shader_parameter("arme", 1.0); rame.add_child(mi); mi.position = Vector3(0, -me.get_aabb().position.y if me.get_aabb().position.y < -0.2 else 0.0, 0)      # le pommeau à l'origine : ce qu'on voit est ce qui touche
		elif n == "fanal": fanal.add_child(mi); anneau_os = os if sq.find_bone(os) >= 0 else "spine_03"; anneau_o = Vector3(o[0], o[1], o[2])
		elif n == "maillon":
			for k in 9: var q := MeshInstance3D.new(); q.mesh = me; q.material_override = mat; q.top_level = true; q.visible = false; add_child(q); maillons.append(q)
			mi.free(); continue
		else:
			var b := BoneAttachment3D.new(); sq.add_child(b); b.bone_name = os; b.add_child(mi); mi.transform = sq.get_bone_global_rest(sq.find_bone(os)).affine_inverse() * Transform3D(Basis(), Vector3(o[0], o[1], o[2]))
			if n.begins_with("coque_") or n == "membrures": mi.visible = false
		pieces[n] = mi; mi.layers = 1 | 1 << 10
	for x: Node3D in [rame, fanal]: add_child(x); x.top_level = true
	feu = OmniLight3D.new(); feu.light_color = Color("b4d8d6"); feu.omni_range = 5.0; feu.omni_attenuation = 1.9; feu.light_energy = 0.0; feu.shadow_enabled = false; fanal.add_child(feu); feu.position = Vector3(0, -0.22, 0)
	_sillons(); poids = Poids.new(); add_child(poids); poids.preparer(self)
	var qc := QuadMesh.new(); qc.size = Vector2(5.0, 5.0); qc.orientation = PlaneMesh.FACE_Y; m_cerne = mo.shader("cerne", {"t": 0.0}); cerne = MeshInstance3D.new(); cerne.mesh = qc; cerne.material_override = m_cerne; cerne.cast_shadow = 0; cerne.visible = false; add_child(cerne); cerne.top_level = true
	hampe = Node3D.new(); add_child(hampe); hampe.top_level = true; ma = ShaderMaterial.new(); mb = ma; mc = ma; mk = ma
	masque = MeshInstance3D.new(); add_child(masque); masque.visible = false; fumee = GPUParticles3D.new(); fumee.emitting = false; add_child(fumee); or_ = _nuee(mo.shader("trainee_luret"), 60, 2.6, Vector3(1.0, 1.6, 0.9), Vector2(0.4, 1.7), 0.5, Vector2(0.06, 0.20)); or_.position.y = 2.4
	var q2 := QuadMesh.new(); q2.size = Vector2(1.6, 1.6); ml = mo.shader("lueur", {"teinte": Color("7fe6ef"), "force": 0.0}); lueur = MeshInstance3D.new(); lueur.mesh = q2; lueur.material_override = ml; lueur.cast_shadow = 0; lueur.visible = false; add_child(lueur); lueur.top_level = true
# ---- Ce que l'arme déchire derrière elle : deux rubans, la pale et le fanal, tendus entre les positions réelles
var rubans: Array[Dictionary] = []; var poids: Poids; var balafres := {}
func _course(pts: Array) -> float:                                       # chemin fait par le bout de l'arme : une traînée qui naît reste discrète
	var l := 0.0
	for i in range(1, pts.size()): l += (pts[i - 1][1] as Vector3).distance_to(pts[i][1])
	return l
func _sillons() -> void:
	for k in 2:
		var im := ImmediateMesh.new(); var mi := MeshInstance3D.new(); mi.mesh = im; mi.cast_shadow = 0; mi.top_level = true; mi.extra_cull_margin = 40.0; var ms: ShaderMaterial = mo.shader("sillon", {"force": 0.0}); mi.material_override = ms
		ms.set_shader_parameter("teinte", Poids.TEINTES.get(fichier, Color("ffb45a"))); ms.set_shader_parameter("chaude", 1.0 if fichier in ["rondier", "veilleur"] else 0.0)
		add_child(mi); mi.global_transform = Transform3D.IDENTITY; rubans.append({"im": im, "ma": ms, "pts": [], "f": 0.0, "n": mi})
var vecu_r := 0.0
func _bout_gauche() -> Array: return [fanal.global_position + Vector3.DOWN * 0.18, fanal.global_position + Vector3.DOWN * 0.62]
func _fer_gauche() -> Array: return _bout_gauche() + [Vector3.UP, 0.0]      # ce qui s'embrase à gauche : pied, pointe, dos, courbure
func _tracer(dt: float) -> void:
	if gel <= 0.0: vecu_r += dt
	var g := _g(); var actifs := [0.0, 0.0]
	if etat == "frappe":
		for a: Array in g.get("arme", []): actifs[0] = maxf(actifs[0], smoothstep(float(a[0]) - 0.16, float(a[0]) - 0.04, t) * (1.0 - smoothstep(float(a[1]), float(a[1]) + 0.18, t)))
		for a: Array in g.get("gauche", []): actifs[1] = maxf(actifs[1], smoothstep(float(a[0]) - 0.16, float(a[0]) - 0.04, t) * (1.0 - smoothstep(float(a[1]), float(a[1]) + 0.18, t)))
		for a: Array in g.get("fanal", []): actifs[1] = maxf(actifs[1], smoothstep(float(a[0]) - 0.5, float(a[0]) - 0.1, t) * (1.0 - smoothstep(float(a[1]), float(a[1]) + 0.2, t)))
	for k in 2:
		var r: Dictionary = rubans[k]; var im: ImmediateMesh = r.im; var pts: Array = r.pts; var ici := [rame.global_transform * Vector3(0, LONG_RAME * CREUX, 0), rame.global_transform * (Vector3(0, LONG_RAME, 0) + LAME)] if k == 0 else _bout_gauche()
		if gel <= 0.0:                                                       # entre deux images, l'arme a tourné : on refait l'arc, pas la corde
			ici.append(vecu_r)
			if k == 0: ici.append(rame.global_position); ici.append(rame.global_basis.get_rotation_quaternion())
			if not pts.is_empty() and ((pts[-1][0] as Vector3).distance_to(ici[0]) > 7.0): pts.clear()      # l'arme a changé de main ou de place : ce n'est pas un coup
			pts.append(ici)
		while pts.size() > 2 and vecu_r - float(pts[0][2]) > (0.25 if k == 0 else 0.22): pts.pop_front()      # la traînée dure un instant, quelle que soit la fluidité
		r.f = maxf(actifs[k], float(r.f) - 5.0 * dt); (r.n as MeshInstance3D).visible = float(r.f) > 0.01 and pts.size() > 3; im.clear_surfaces(); if not (r.n as MeshInstance3D).visible: continue
		(r.ma as ShaderMaterial).set_shader_parameter("force", float(r.f) * (0.95 if k == 0 else 0.80) * smoothstep(0.3, 2.6, _course(pts))); im.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP); var nb := pts.size()
		var sommets: Array[Vector3] = []; var fin_ := clampi(100 / nb, 4, 22) if k == 0 else 4; var ech := rame.global_basis.get_scale().x; var l0 := Vector3(0, LONG_RAME * CREUX, 0) * ech; var l1 := (Vector3(0, LONG_RAME, 0) + LAME) * ech
		for i in (nb - 1) * fin_ + 1:
			var x := i / float(fin_); var q := mini(int(x), nb - 2); var u := x - q; var a0: Array = pts[maxi(q - 1, 0)]; var a1: Array = pts[q]; var a2: Array = pts[q + 1]; var a3: Array = pts[mini(q + 2, nb - 1)]
			if k == 0:                                                       # la position et la rotation de l'arme suivent chacune leur courbe : aucun angle, même quand elle va très vite
				var ou := (a1[3] as Vector3).cubic_interpolate(a2[3], a0[3], a3[3], u); var ro := (a1[4] as Quaternion).spherical_cubic_interpolate(a2[4], a0[4], a3[4], u).normalized()
				sommets.append(ou + ro * l0); sommets.append(ou + ro * l1); continue
			for h in 2: sommets.append((a1[h] as Vector3).cubic_interpolate(a2[h], a0[h], a3[h], u))
		var li := PackedVector3Array(sommets); var ln := li.size() / 2                 # chaque bord est adouci sur la longueur d'une image : le plus vif des moulinets reste une courbe
		var fen := maxi(3, int(fin_ * 0.85)); var cum: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO]      # sommes courantes : la moyenne ne coûte rien, quelle que soit sa longueur
		for q in li.size(): cum.append(cum[q] + li[q])
		for i in ln:
			var w := mini(fen, mini(i, ln - 1 - i))
			for h in 2:
				var som := cum[(i + w + 1) * 2 + h] - cum[(i - w) * 2 + h]
				im.surface_set_uv(Vector2(i / (ln - 1.0), h)); im.surface_add_vertex(som / (2.0 * w + 1.0))
		im.surface_end()
		if k == 0 and etat == "frappe":
			var av_ := g.get("arme", []) as Array; for i in av_.size(): if t >= float(av_[i][1]) - 0.02 and t < float(av_[i][1]) + 0.12 and not balafres.has(i): balafres[i] = true; poids.balafrer(li)
func _maille(f: String) -> Mesh:
	var s: Node = (load(f) as PackedScene).instantiate(); var l := s.find_children("*", "MeshInstance3D", true, false); if s is MeshInstance3D: l.push_front(s)
	var me: Mesh = (l[0] as MeshInstance3D).mesh if not l.is_empty() else null; s.free(); return me
func devenir(_k: int, niv := 0) -> void:
	niveau = niv; pr = PROFILS[qui]; pvm = pv_plein * (1.0 + 0.20 * niv); pv = pvm; posture = 0.0; colere = false; file = []; derniere = -1; recentes.clear(); a_ouvert = false; pied_t = -99.0; rame_t = 0.0; vecu = 0.0; colle = 0.0; dans_main = false; debout = 0.0; eteint_ = 0.0; chaud = 0.0; brule_vif = 0.0; vagues.clear(); corps.position = Vector3.ZERO; corps.rotation = Vector3.ZERO; tors = 0.0
	for m: Dictionary in morceaux: (m.n as Node3D).queue_free()
	morceaux.clear(); _voir_coque(true); rame.visible = true; fanal.visible = true
func _voir_coque(o: bool) -> void:                                       # la barque entière, ou ce qui reste d'elle sur ses épaules
	if pieces.has("coque"): pieces.coque.visible = o
	if pieces.has("membrures"): pieces.membrures.visible = not o
func milieu() -> Vector3: return sq.global_transform * sq.get_bone_global_pose(sq.find_bone("spine_02")).origin if visible else global_position + Vector3.UP * 2.6
func vivant() -> bool: return etat in ["guette", "va", "frappe", "brise"]
func ou_toucher(o: Vector3) -> Vector3: var v := (o - global_position) * Vector3(1, 0, 1); return global_position + v.normalized() * minf(1.1, v.length()) + Vector3.UP * 1.5      # la lame rencontre ses jambes, pas son cœur
func ranger() -> void: poids.ranger(); etat = "loin"; visible = false; vagues.clear(); lueur.visible = false; or_.emitting = false; for x in maillons: x.visible = false; feu.light_energy = 0.0; j.geant_but = 0.0; combat.rendre(self)
func masse() -> float: return 0.85 if combat.jeu.opt["doux"] else 1.0 + 0.04 * mini(niveau, 5)
# ---- L'arrivée est jouée par « Outre » ; ici, seulement le corps
func eveiller(p: Vector3, c: float) -> void: _poser_(p, c); etat = "arrive"; en_scene = true; ap.stop(); ap.play("c_eveil"); ap.seek(0.0, true); _armer(0.0)
func reprendre(p: Vector3, c: float) -> void: _poser_(p, c); etat = "guette"; en_scene = false; repos = 1.1; ap.stop(); ap.play("c_garde"); ap.seek(0.0, true); _armer(0.0)
func _poser_(p: Vector3, c: float) -> void: global_position = p; y = p.y; cap = c; t = 0.0; visible = true; recul = Vector3.ZERO; gel = 0.0; geste = ""; fait = false; corps.rotation.y = c; fanal_p = p + Vector3.UP * 3.0; fanal_v = Vector3.ZERO; p_avant = []
func commencer() -> void: en_scene = false; etat = "guette"; t = 0.0; repos = 0.35; ap.play("c_garde", 0.9)
# ---- Son lieu et son entrée : trois plans. L'épave respire ; une main prend la rame ; il se soulève
var clarte_heros := 0.9; var clarte_lampe := 1.0; var taille := 1.85; var clarte_boss := 1.0; var teinte_sillon := Color(0, 0, 0, 0); var recul_vue := 2.3; var teinte_lampe := Color("b4d8d6"); var teinte_plateau := Color(0.66, 0.78, 0.80); var pv_plein := 46.0; var POIDS_POSTURE := 15.0; var CREUX := 0.36; var LAME := Vector3.ZERO      # LAME : le fer au bout du manche, s'il en a un (repère de l'arme)
func _cible() -> Vector3: return j.global_position                         # où il croit que tu es
func lieu_() -> Node3D: return Greve.new()
func plans() -> Array:
	return [[0.0, 2.72, Vector3(1.6, 0.70, 26.2), Vector3(1.3, 0.75, 24.6), Vector3(-0.5, 2.5, 0.0), Vector3(-0.4, 2.3, 0.0), 19.0, 17.5],
		[2.72, 5.15, Vector3(1.5, -0.40, 4.5), Vector3(1.05, -0.40, 3.8), Vector3(0.10, 0.02, 0.0), Vector3(0.15, 0.12, 0.0), 40.0, 37.0, "fanal"],
		[5.15, 9.3, Vector3(2.5, 0.35, 6.6), Vector3(1.7, 0.45, 7.8), Vector3(-0.2, 1.7, -0.4), Vector3(-0.3, 3.1, -0.4), 50.0, 60.0]]
func moments() -> Array: return [[0.9, "respire"], [2.3, "respire"], [2.95, "fanal"], [4.62, "main"], [5.5, "leve"], [6.2, "dit"], [8.47, "frappe"]]
func moment(q: String) -> void:
	var so: Node = combat.jeu.so; var p := global_position
	match q:
		"respire": so.jouer("inspire", 0.8, 0.4, 0.0); so.jouer("craque", 0.35, 0.5); _onde(p, 0.5)
		"fanal": so.jouer("rallume", 0.8, 0.5, 0.0); so.jouer("dong", 0.5, 0.6)
		"main": so.jouer("frappe_sol", 0.9, 0.6); so.jouer("craque", 0.7, 0.8); _onde(p + Vector3(-1.4, 0, 1.2), 0.8); j.secousse = 0.3
		"leve": so.jouer("craque", 1.0, 0.45, 0.0); so.jouer("vague", 0.9, 0.6, 0.0); _onde(p, 1.2)
		"dit": combat.jeu.ui.dire(pr.mot, 2.2)
		"frappe": _choc_("sol")
# ---- Il choisit
func attaquer() -> void:
	var d := (j.global_position - global_position).length(); var l: Array = []
	if colere and not a_ouvert: a_ouvert = true; _lancer(ouvre_colere); return           # la seconde phase s'ouvre toujours sur son grand enchaînement
	if vecu - rame_t > (9.0 if rame_t <= 0.0 else 24.0) and (d > 3.0 or colere): rame_t = maxf(vecu, 0.01); _lancer(signature[int(colere)]); return      # ses vagues sont sa règle : on les voit tôt, puis elles reviennent
	if vecu - pied_t > (3.5 if colle > 1.6 else 8.0) and (colle > 1.6 or d < 2.6 and randf() < 0.35): _au_pied(); return
	for i in PHRASES.size():
		var ph: Array = PHRASES[i]; if int(ph[2]) > int(colere) or i in recentes: continue
		var ecart_ := absf(float(ph[0]) - d); var po := int(ph[4]) * (3 if ecart_ < 2.5 else (1 if ecart_ < 6.0 else 0)); for r in po * (2 if colere and int(ph[2]) == 1 else 1): l.append(i)
	if l.is_empty(): l = [0, 1]
	_lancer(l.pick_random())
var recule := 0.0; var a_ouvert := false; var pied_t := -99.0; var ouvre_colere := 6; var recentes: Array[int] = []                                            # les deux dernières phrases ne reviennent pas tout de suite
func _lancer(i: int) -> void:
	recentes.append(i); while recentes.size() > 2: recentes.pop_front()
	derniere = i; phrase = PHRASES[i]; file = (phrase[1] as Array).duplicate(); ouverture = 0.0; etat = "va"; t = 0.0; agace = 0
func _prochain(fondu: float) -> void:
	geste = file.pop_front(); etat = "frappe"; t = 0.0; fait = false; repond = false; fini_ = false; haut_pied = 0.0; if geste == "c_rame": rame_t = maxf(vecu, 0.01)
	touche_deja.clear(); balafres.clear(); chocs_faits = 0; p_avant = []; ap.stop() if fondu <= 0.0 else null; ap.play(geste, fondu); combat.jeu.so.jouer("arme", 1.0, 0.55); combat.jeu.so.jouer("inspire", 0.5, 0.6)
func _g() -> Dictionary: return GESTES.get(geste, {})
func punir() -> void: if (j.global_position - global_position).length() > 7.0 and etat == "guette": combat.jeton = self; _lancer(4 if randf() < 0.6 else 3)
func riposter() -> void:                                                  # il répond à qui l'insulte de trop près : le pied d'abord, sa règle si elle est due, sinon un enchaînement
	combat.jeton = self
	if colle > 1.2 and vecu - pied_t > 6.5: _au_pied()
	elif vecu - rame_t > (9.0 if rame_t <= 0.0 else 24.0): rame_t = maxf(vecu, 0.01); _lancer(signature[int(colere)])
	else: _lancer(([8, ouvre_colere, 7] if colere else [1, 2, 0]).filter(func(i: int) -> bool: return i not in recentes).pick_random())
	_prochain(0.12)
var pied_av: Array = []; var appel := 0.0
func _au_pied() -> void: colle = 0.0; pied_t = vecu; derniere = -1; var lp := PIEDS.filter(func(p: Array) -> bool: return int(p[2]) == int(colere) and p != pied_av); phrase = lp.pick_random(); pied_av = phrase; file = (phrase[1] as Array).duplicate(); ouverture = 0.0; etat = "va"; t = 0.0; agace = 0
# ---- Il encaisse
func toucher(n: int, d: Vector3) -> void:
	if etat == "felure" and t < 2.05 and n in range(1, 8): pv = maxf(pvm * 0.42, pv - combat.jeu.sac.force()); eclair = 1.0; return
	if not vivant(): return
	var f: float = {0: 4.0, 1: 1.0, 2: 1.0, 3: 2.0, 4: 2.0, 5: 2.0, 6: 2.0, 7: 2.0, 8: 3.0, 9: 2.5, 10: 3.0, 11: 2.5, 12: 6.0, 13: 9.0}[n]; if n in range(1, 8): f *= combat.jeu.sac.force() * combat.mult
	if etat == "brise": f *= 1.45
	pv -= f; eclair = 1.0; brule_vif = minf(1.0, brule_vif + 0.35); gel = 0.035 if n < 3 else 0.06
	if pv < 0.5: pv = 0.0; _finir(); return                                  # une barre vide est une barre vide
	if not colere and pv <= pvm * 0.5: _rage(); return
	if _plie(n, f, d): return
	if etat == "guette" or etat == "frappe" and fini_: agace += 1; if agace >= (9 if combat.jeu.opt["doux"] else 5 - int(colere)): riposter()
func _plie(n: int, f: float, d: Vector3) -> bool:
	if etat == "brise": return false
	posture += f * (1.5 if n >= 3 else 1.0) * (combat.jeu.sac.poids() * combat.casse if n < 8 else 1.0); if posture < POIDS_POSTURE: return false
	briser(d, 3.0); return true
func briser(_d: Vector3, long := 0.0) -> void:                             # un contre l'ébranle ; seulement la posture entière le met à genoux
	if long <= 0.0:
		posture += 5.0; eclair = 1.0; gel = 0.10; combat._heurt(rame.global_transform * Vector3(0, LONG_RAME * 0.85, 0), 3.4, randf() * TAU); if posture < POIDS_POSTURE: return
	posture = 0.0; combat.jeu.ui.conseiller([], 0.0); combat.rendre(self); etat = "brise"; t = 0.0; file = []; geste = ""; longue = 3.2; ap.stop(); ap.play("c_plie", 0.08); combat.jeu.so.jouer("parade3", 0.9, 0.7, 0.0); combat.jeu.so.jouer("frappe_sol", 1.2, 0.5); _onde(global_position, 1.0); j.secousse = maxf(j.secousse, 0.8)
func _finir() -> void:
	fanal_cote = 1.0 if (Basis(Vector3.UP, cap).inverse() * (j.global_position - global_position)).x > 0.0 else -1.0
	for r in trainees: (r.n as Node3D).queue_free()
	combat.jeu.ui.conseiller([], 0.0); trainees.clear(); combat.rendre(self); etat = "fin"; t = 0.0; fait = false; file = []; geste = ""; vagues.clear(); lueur.visible = false; ap.stop(); ap.play("c_fin", 0.25); combat.apaise(self); combat._geler(0.20)
func _rage() -> void:                                                     # la barque cède sous les coups ; dessous, il est plus grand
	combat.jeu.ui.conseiller([], 0.0); colere = true; combat.rendre(self); combat.jeton = self; etat = "felure"; t = 0.0; fait = false; file = []; geste = ""; vagues.clear(); ap.stop(); ap.play("c_brise", 0.12); var so: Node = combat.jeu.so; so.effacer(14.0, 2.4); so.jouer("craque", 1.1, 0.6, 0.0); combat._geler(0.12); _onde(global_position, 1.4); var vr := (j.global_position - global_position) * Vector3(1, 0, 1); if vr.length() < 5.0: j.velocity += vr.normalized() * 10.0 + Vector3.UP * 1.5
func _eclater() -> void:
	_voir_coque(false); dans_main = true; var so: Node = combat.jeu.so; so.jouer("masque", 1.2, 0.55, 0.0); so.jouer("craque", 1.3, 0.8, 0.0); so.jouer("vague", 1.2, 0.6, 0.0); j.secousse = maxf(j.secousse, 1.1); Touches.vibrer(0.8, 1.0, 0.5); _onde(global_position, 1.6); combat._geler(0.16); j.coup = 1.0
	if greve: greve.humeur(1.0)
	_disperser("coque_")
	var v := (j.global_position - global_position) * Vector3(1, 0, 1); if v.length() < 6.5: j.velocity += v.normalized() * 11.0 + Vector3.UP * 2.0
	pass
func _disperser(prefixe: String) -> void:                                  # la carapace s'en va par morceaux
	var oeil := get_viewport().get_camera_3d(); var vers_oeil := ((oeil.global_position - global_position) * Vector3(1, 0, 1)).normalized() if oeil else Vector3.ZERO
	for i in range(1, 7):
		var q: MeshInstance3D = pieces.get(prefixe + str(i)); if q == null: continue
		var m := MeshInstance3D.new(); m.mesh = q.mesh; m.material_override = q.material_override; m.layers = 1 | 1 << 10; add_child(m); m.top_level = true; var gt := q.global_transform; var ce := q.mesh.get_aabb().get_center(); var w := gt * ce; var dv := (w - milieu()).normalized(); var face := dv.dot(vers_oeil); if face > -0.15: dv = (dv - vers_oeil * (face + 0.55)).normalized()      # aucun ne vole vers l'oeil
		morceaux.append({"r": q.mesh.get_aabb().size.length() * 0.5 * K, "n": m, "x": w, "b": gt.basis, "c": ce, "v": dv * (randf_range(9.0, 12.5) if i <= 3 else randf_range(5.0, 8.0)) + Vector3.UP * randf_range(4.5, 7.5), "w": Vector3(randf() - 0.5, randf() - 0.5, randf() - 0.5).normalized() * randf_range(2.0, 5.0), "sol": false})
func _onde(p: Vector3, f: float) -> void: if greve: greve.onde(p, f)
# ---- Chaque image
func avancer(dt: float) -> void:
	if etat == "loin": return
	if gel > 0.0: gel -= dt; dt *= 0.06
	vitesse = masse() * (1.14 if colere and etat == "frappe" else 1.0) * (float(_g().lent[1]) if etat == "frappe" and _g().has("lent") and t < float(_g().lent[0]) else 1.0) * poids.tempo(); var dv := dt * (vitesse if etat == "frappe" else 1.0); t += dv; repos -= dt; vecu += dt
	var v := (_cible() - global_position) * Vector3(1, 0, 1); var dist := v.length(); colle = colle + dt if dist < 2.8 else maxf(0.0, colle - dt * 0.6); var dir := v / maxf(dist, 0.01); var va := Vector3.ZERO; var tourne := 0.0; if etat not in ["brise", "felure", "fin"]: posture = maxf(0.0, posture - dt * 0.5)
	corps.position.y = 0.0; tors = 0.0
	match etat:
		"guette":
			var but := 5.6 if not colere else 5.0; va = dir * clampf((dist - but) * 1.2, -1.2, 3.4 if not colere else 4.6) + Vector3(-dir.z, 0, dir.x) * sens * 1.1 * smoothstep(10.0, 6.0, dist); tourne = 2.6; if fmod(t, 3.7) > 3.6 and randf() < 0.15: sens = -sens
		"va":                                                                  # il se met à la bonne distance, mais jamais longtemps
			var d0: float = GESTES[file[0]].avance[3] + 2.8 if GESTES[file[0]].has("avance") and file[0] != "c_coque" else (3.4 if String(file[0]).ends_with("pied") else 14.0); va = dir * (4.4 if not colere else 6.2) if dist > d0 else Vector3.ZERO; tourne = 3.4; if dist <= d0 or t > 1.7: _prochain(0.22)
		"frappe": va = _frapper(dt, dist, dir); tourne = _vise_encore()
		"brise": if t > 3.3: etat = "guette"; t = 0.0; repos = 0.3; ap.play(_nom("garde"), 0.3)
		"felure":
			if t >= 0.25 and t - dv < 0.25: combat.jeu.ui.dire(pr.rage, 1.6)
			if not fait: var fo := smoothstep(0.9, 2.05, t); tors = sin(t * 26.0) * 0.13 * fo; corps.position.x = sin(t * 31.0) * 0.10 * fo; corps.position.z = cos(t * 27.0) * 0.08 * fo; corps.position.y = 0.05 * fo * absf(sin(t * 19.0))
			if not fait and t > 1.2 and int(t / 0.2) != int((t - dv) / 0.2): combat.jeu.so.jouer("craque", 0.35, 1.3 + 0.2 * randf()); _embrun(milieu() + Vector3(randf_range(-1.0, 1.0), randf_range(0.6, 1.8), randf_range(-1.0, 1.0)), Vector3(randf_range(-1, 1), 0.8, randf_range(-1, 1)), 0.35)
			if not fait and t >= 2.05: fait = true; _eclater()
			for q: Array in [[0.60, 0.7], [1.14, 0.9], [1.60, 1.0]]: if t >= float(q[0]) and t - dv < float(q[0]): combat.jeu.so.jouer("craque", float(q[1]), 0.75 - 0.12 * float(q[1]), 0.0); j.secousse = maxf(j.secousse, 0.35 * float(q[1])); _onde(global_position, 0.6)
			tourne = 1.2 if t > 2.6 else 0.0; if t > 3.55: combat.rendre(self); etat = "guette"; t = 0.0; repos = 0.1; combat.pause = 0.1; ap.play("d_garde", 0.3)
		"fin":
			if t > FLAMME and not fait: fait = true; or_.restart(); or_.emitting = true; combat.jeu.so.jouer("rallume", 1.0, 0.7, 0.0)
			if greve and colere and t < FLAMME + 3.4: greve.humeur(1.0 - smoothstep(FLAMME - 0.3, FLAMME + 3.2, t))      # sa flamme revient, le jour avec elle
			eteint_ = smoothstep(FLAMME, FLAMME + 1.4, t); if t > 8.4: or_.emitting = false
	if dist < taille + 0.2 and va.dot(dir) > 0.0 and geste != "c_coque": va -= dir * va.dot(dir)      # il ne lui marche pas dessus : le héros reste devant ses jambes, jamais dessous
	if va.length() > 0.02: global_position += va * dt
	var ce := (global_position - centre) * Vector3(1, 0, 1); if ce.length() > rayon - 2.5: ce = ce.normalized() * (rayon - 2.5); global_position.x = centre.x + ce.x; global_position.z = centre.z + ce.z
	global_position.y = centre.y; if tourne > 0.0: cap = lerp_angle(cap, atan2(dir.x, dir.z) + (float(_g().get("biais", 0.0)) if etat == "frappe" else 0.0), 1.0 - exp(-tourne * dt))
	if etat != "arrive" and corps.position.y < 0.6 and j.global_position.y - global_position.y < 2.0:      # on ne traverse ni son bassin ni ses pieds
		var vh := (j.global_position - global_position) * Vector3(1, 0, 1); var dh := vh.length(); if dh < taille: j.global_position += (vh / dh if dh > 0.05 else Vector3.RIGHT) * minf(taille - dh, dt * 14.0)
		for os: String in ["foot_l", "foot_r"]:
			var fp := _os(os); if fp.y > centre.y + 1.6: continue
			var fv := (j.global_position - fp) * Vector3(1, 0, 1); if fv.length() < 1.0 and fv.length() > 0.02: j.global_position += fv.normalized() * minf(1.0 - fv.length(), dt * 6.0)
	corps.rotation.y = cap + tors
	if etat in ["guette", "va"]: _marcher(va, dt)
	ap.advance(dt * (vitesse if etat == "frappe" else 1.0)); poids.peser(dt); _armer(dt); poids.bruler(dt)
	if etat == "frappe":
		if geste.ends_with("pied") and t < 0.80: for os: String in ["foot_l", "foot_r"]: if _os(os).y > haut_pied: haut_pied = _os(os).y; pied_leve = os
		_juger()
	var gt_ := _g(); var va_tourner: bool = etat == "frappe" and gt_.has("tour") and t < float(gt_.tour[1]); cerne.visible = va_tourner and t > 0.22
	if cerne.visible: cerne.global_position = Vector3(global_position.x, centre.y + 0.09, global_position.z); m_cerne.set_shader_parameter("t", smoothstep(0.22, float(gt_.tour[0]), t) * smoothstep(float(gt_.tour[1]), float(gt_.tour[1]) - 0.25, t))
	_suivre_vagues(dt); _suivre_trainees(dt); _suivre_morceaux(dt); _peindre_(dt)
	var se: Array = _g().get("saut", []) if etat == "frappe" else []; j.envol_but = clampf(float(se[2]) / 4.0, 0.0, 1.0) if not se.is_empty() and t > float(se[0]) - 0.32 and t < float(se[1]) - 0.06 else 0.0
	j.geant_but = recul_vue if vivant() or etat == "felure" else (1.2 if etat == "fin" and t < 6.0 else 0.0)
	if greve and visible: greve.boss_p = global_position; greve.heros_p = j.global_position
func _os(n: String) -> Vector3: return sq.global_transform * sq.get_bone_global_pose(sq.find_bone(n)).origin
func _nom(s: String) -> String: return ("d_" if colere else "c_") + s
func _marcher(va: Vector3, dt: float) -> void:
	var n := _nom("marche" if va.length() > 0.55 else "garde"); if ap.current_animation != n: ap.play(n, 0.35)
	ap.speed_scale = clampf(va.length() / (2.3 if not colere else 3.6), 0.7, 1.7) if n.ends_with("marche") else 1.0
	if n.ends_with("marche"):                                                # chaque pas se sent
		var per := ap.current_animation_length * 0.5; var av := pas_t; pas_t = fmod(ap.current_animation_position, per); if pas_t < av and dt > 0.0: combat.jeu.so.jouer("pas_lourd", 0.9, 0.6); combat.jeu.so.jouer("frappe_sol", 0.25, 0.5); _onde(global_position + Basis(Vector3.UP, cap) * Vector3(0.4 * sens, 0, 0.6), 0.35); j.secousse = maxf(j.secousse, 0.16)
func _vise_encore() -> float:
	var g := _g(); if g.has("verrous"):
		for x: Array in g.verrous: if t >= float(x[0]) and t < float(x[1]): return 0.0
		return 4.2 if t < 2.68 else 0.0
	var ve := float(g.get("verrou", 1.0)); return 3.4 * smoothstep(ve, ve - 0.35, t) if geste != "c_rame" else (3.4 if t < 2.2 else 0.0)      # il se fige avant de frapper : se décaler tôt paie
func _frapper(_dt: float, dist: float, dir: Vector3) -> Vector3:
	ap.speed_scale = 1.0; var g := _g(); var va := Vector3.ZERO; var av := Vector3(sin(cap), 0, cos(cap)); var ch: Array = g.chocs
	while chocs_faits < ch.size() and t >= float(ch[chocs_faits][0]): _choc_(String(ch[chocs_faits][1])); poids.choc(String(ch[chocs_faits][1])); fait = fait or String(ch[chocs_faits][1]) not in ["tourbillon", "gronde"]; chocs_faits += 1
	var pre: float = _premier(); if t >= pre - 0.34 and not touche_deja.has("signal"): touche_deja["signal"] = true; combat.signal_(self)
	if g.has("avance"):
		var a: Array = g.avance; if t > float(a[0]) and t < float(a[1]): va = av * float(a[2]) * clampf((dist - float(a[3])) * 0.8, -0.62, 1.0) if float(a[3]) > 0.0 else av * float(a[2])
	if g.has("arme_loin"): var a: Array = g.arme_loin; if t > float(a[0]) and t < float(a[1]): va = av * 7.0 * clampf((dist - float(a[2])) * 0.8, -1.0, 0.6)      # il se redonne de la place avant le grand coup : rester collé ne protège pas
	if g.has("saut"):
		var s: Array = g.saut; if t < float(s[0]): saut0 = global_position; saut1 = global_position + dir * clampf(dist - (float(s[3]) if s.size() > 3 else 4.6), -3.2, 13.0)
		else:
			if t < 1.20: saut1 = saut0 + dir * clampf((j.global_position - saut0).length() - (float(s[3]) if s.size() > 3 else 4.6), -3.2, 13.0)      # trop près, il saute en arrière : la lame retombe sur toi, pas derrière
			var u := clampf((t - float(s[0])) / (float(s[1]) - float(s[0])), 0.0, 1.0); var q := saut0.lerp(saut1, smoothstep(0.0, 1.0, u)); global_position.x = q.x; global_position.z = q.z; corps.position.y = float(s[2]) * 4.0 * u * (1.0 - u)
	if geste == "c_rame" and t < 0.90:
		if t - _dt * vitesse <= 0.02: recule = clampf(7.0 - dist, 0.0, 4.6)
		if recule > 0.4: var u := clampf((t - 0.12) / 0.70, 0.0, 1.0); va = -dir * recule * 6.0 * u * (1.0 - u) / 0.70 * vitesse; corps.position.y = recule * 0.55 * u * (1.0 - u)
	if g.has("tour"): var w: Array = g.tour; tors = TAU * clampf((t - float(w[0])) / (float(w[1]) - float(w[0])), 0.0, 1.0)
	if not file.is_empty():
		if t >= float(g.suite):
			if dist < 11.0 or geste == "c_ronde": _prochain(0.20)
			else: file = []
	else:
		fini_ = t > float(g.suite)                                            # il se rattrape : c'est là qu'on le punit
		if t >= float(g.dur): ouverture += _dt; if ouverture > float(phrase[3]) * (0.7 if colere else 1.0): combat.rendre(self); etat = "guette"; t = 0.0; repos = randf_range(0.10, 0.45) * (0.6 if colere else 1.0); combat.pause = minf(combat.pause, 0.3); ouverture = 0.0; ap.play(_nom("garde"), 0.3); fini_ = false
		if t >= float(g.dur) and ap.current_animation != _nom("garde"): ap.play(_nom("garde"), 0.3)
	return va
func _premier() -> float:
	var g := _g(); var x := 99.0; for k: String in ["arme", "fanal", "gauche"]: if g.has(k): for a: Array in g[k]: if float(a[0]) >= t - 0.02: x = minf(x, float(a[0]))
	if g.has("corps"): x = minf(x, float(g.corps[0]))
	if g.has("signal"): for a: float in g.signal: if a >= t - 0.02: x = minf(x, a)
	if geste == "c_rame": for a: Array in g.chocs: if float(a[0]) >= t - 0.02: x = minf(x, float(a[0]))
	return x if x < 90.0 else (0.80 if geste.ends_with("pied") and t < 0.82 else 0.0)
# ---- Sa rame suit la main ; son fanal pend, ou tourne au bout de la chaîne
func _dir_arme() -> Array:
	var a := String(ap.current_animation); var l: Array = arme_dirs.get(a, []); if l.is_empty(): return [Vector3(0, -0.3, -0.9), 0.05]
	var x := clampf(ap.current_animation_position * 60.0, 0.0, l.size() - 1.001); var i := int(x); var u := x - i; var p: Array = l[i]; var q: Array = l[i + 1]; return [Vector3(lerpf(p[0], q[0], u), lerpf(p[1], q[1], u), lerpf(p[2], q[2], u)).normalized(), lerpf(p[3], q[3], u)]
var dir_l := Vector3(0, -0.3, -0.9); var gl_l := 0.05; var clip_a := ""; var clip_t := 9.0
func _main(n: String) -> Vector3: return sq.global_transform * sq.get_bone_global_pose(sq.find_bone(n)) * Vector3(0, 0.07, 0)
func _armer(dt: float) -> void:
	var da := _dir_arme(); if clip_a != String(ap.current_animation): clip_a = String(ap.current_animation); clip_t = 0.0
	clip_t += dt; var k := 1.0 if clip_t > 0.30 else 1.0 - exp(-16.0 * dt); dir_l = dir_l.slerp(da[0], k).normalized() if absf(dir_l.dot(da[0])) < 0.98 else (dir_l.lerp(da[0], k).normalized() if dir_l.dot(da[0]) > 0.0 else da[0]); gl_l = lerpf(gl_l, da[1], k)
	var b := Basis(Vector3.UP, cap + tors); var ax := (b * (poids.tordu * dir_l)).normalized(); var m := _main("hand_r"); var haut := Vector3.UP if absf(ax.y) < 0.95 else b * Vector3.BACK; var bz := ax.cross(haut).normalized(); var bx := ax.cross(bz)
	rame.global_transform = Transform3D(Basis(bx, ax, bx.cross(ax)) * Basis.from_scale(Vector3.ONE * K), m - ax * gl_l * K)
	if etat == "fin" and t > 3.0:                                            # il ne la reprendra pas : elle reste couchée devant lui
		if posee == Transform3D.IDENTITY: posee = rame.global_transform; combat.jeu.so.jouer("frappe_sol", 0.7, 0.8); _onde(rame.global_transform * Vector3(0, 0.8, 0), 0.6)
		var so_ := posee; so_.origin.y = centre.y + 0.16
		if a_plat:                                                               # même lâchée debout, elle bascule et se couche
			var ho := so_.basis.y * Vector3(1, 0, 1); ho = (ho if ho.length() > 0.2 * K else b * Vector3(1, 0, 0.12)).normalized(); var tr_ := Vector3.UP.cross(ho).normalized(); so_.basis = Basis(tr_, ho, tr_.cross(ho)) * Basis.from_scale(Vector3.ONE * K)
		posee = posee.interpolate_with(so_, 1.0 - exp(-7.0 * dt)); rame.global_transform = posee
	elif etat != "fin": posee = Transform3D.IDENTITY
	var bout := rame.global_transform * Vector3(0, LONG_RAME * 0.96, 0); if bout.y < centre.y + 0.05 and etat != "arrive": rame.global_position.y += (centre.y + 0.05 - bout.y) * 0.5
	var g := _g(); var arme := 0.0; if etat == "frappe" and not fait: arme = smoothstep(_premier() - 0.42, _premier() - 0.12, t)
	lueur.visible = arme > 0.02; lueur.global_position = _ou_lueur(g); ml.set_shader_parameter("force", arme * 0.75); lueur.scale = Vector3.ONE * 0.75; hampe.global_transform = rame.global_transform
	_pendre(dt); _tracer(dt)
func _ou_lueur(g: Dictionary) -> Vector3: return _os(pied_leve) if geste.ends_with("pied") else rame.global_transform * Vector3(0, LONG_RAME * 0.9, 0) if not g.has("fanal") or g.has("arme") else fanal.global_position
var posee := Transform3D.IDENTITY; var teinte_lisere := Color(1.0, 0.95, 0.86); var lisere := 1.25; var a_plat := false; var cap_adieu := INF; var fanal_cote := 1.0
func ou_fanal() -> Vector3: return Vector3(global_position.x, centre.y, global_position.z) + Basis(Vector3.UP, cap) * Vector3(0.55 * fanal_cote, 0, 2.35)
func _pendre(dt: float) -> void:
	if etat == "fin":                                                      # il le pose dans la vase, debout, à portée de main
		if pose_fanal <= 0.0:
			for x in fanal.get_children(): if x is MeshInstance3D: pose_fanal = maxf(pose_fanal, -((x as MeshInstance3D).transform * (x as MeshInstance3D).get_aabb()).position.y * K - 0.02)
		fanal_p = fanal_p.lerp(ou_fanal() + Vector3.UP * (pose_fanal if pose_fanal > 0.1 else 0.95), 1.0 - exp(-4.5 * dt)); fanal_avant = fanal.global_position; fanal.global_transform = Transform3D(Basis(Vector3.UP, cap) * Basis.from_scale(Vector3.ONE * K), fanal_p)
		for x in maillons: x.visible = false
		return
	var att := sq.global_transform * (sq.get_bone_global_pose(sq.find_bone(anneau_os)) * (sq.get_bone_global_rest(sq.find_bone(anneau_os)).affine_inverse() * anneau_o)) if not dans_main else _main("hand_l"); var lon := 0.45 if not dans_main else clampf(att.y - centre.y - 0.95, 0.40, 2.5); var gt := att + Vector3.DOWN * lon; var ra := 0.0; var b := Basis(Vector3.UP, cap)
	if etat == "arrive": var cou := smoothstep(6.6, 5.4, t); lon = lerpf(lon, 1.30, cou); gt = att + Vector3.DOWN * lon + b * Vector3(-0.20, 0.0, 1.10) * cou      # couché sous sa coque, le fanal est posé devant les planches, au bout de sa chaîne
	if dans_main and etat == "frappe" and _g().has("fanal"):
		lon = 2.5                                                              # il le fait tourner, puis le jette
		var w: Array = _g().fanal[0]; var t0 := float(w[0])
		if t < t0 and t > t0 - 0.75: var a := t * 11.0; gt = att + (b * Vector3(cos(a) * 0.9, 0.35, sin(a) * 0.9)).normalized() * lon; ra = 26.0
		elif t >= t0 and t < float(w[1]) + 0.25:
			var u := smoothstep(t0, float(w[1]) - 0.04, t); gt = att + ((b * Vector3(-0.5, 0.9, -0.2)).lerp(b * Vector3(0.0, -0.32, 1.0), u) if geste == "d_fanal" else b * Vector3(lerpf(1.0, -0.95, u), -0.18, 0.25 + sin(u * PI))).normalized() * lon * 1.25; ra = 60.0
	if dt > 0.0:
		var pas := mini(6, maxi(1, ceili(dt / 0.008))); var h := dt / pas
		for i in pas:
			var acc := (gt - fanal_p) * (ra * ra * 0.35 if ra > 0.0 else 34.0) - fanal_v * (ra * 0.9 if ra > 0.0 else 3.8); fanal_v += acc * h; fanal_p += fanal_v * h; var d := fanal_p - att; var lm := lon * (1.25 if ra > 0.0 else 1.0); if d.length() > lm: d = d.normalized(); fanal_p = att + d * lm; fanal_v -= d * maxf(0.0, fanal_v.dot(d))
	var bas_ := smoothstep(centre.y + 2.10, centre.y + 1.50, att.y) if ra <= 0.0 else 0.0      # la proue touche presque la vase : il est posé debout devant elle, jamais dessus
	if ra <= 0.0:
		var e := fanal_p - att; var le := e.length(); var an := Vector3.DOWN.angle_to(e) if le > 0.02 else 0.0
		if an > 0.85:
			var axe_ := Vector3.DOWN.cross(e).normalized(); if axe_.length() < 0.5: axe_ = b.x
			e = Vector3.DOWN.rotated(axe_, 0.85) * le; fanal_p = att + e; fanal_v *= 0.6      # il a du poids : il se balance, il ne vole pas
		if bas_ > 0.0: var pose_ := att + b * Vector3(0.80, 0.0, 0.80); pose_.y = centre.y + 0.95; fanal_p = fanal_p.lerp(pose_, bas_)
	if ra <= 0.0 and vivant():
		var ka := get_viewport().get_camera_3d()
		if ka: var hh := j.global_position + Vector3.UP * 1.0; var pc := Geometry3D.get_closest_point_to_segment(fanal_p, hh, ka.global_position); var dc := fanal_p - pc; var ld := dc.length(); if ld < 1.25: fanal_p += ka.global_basis.x * (1.25 - ld) * (1.0 if dc.dot(ka.global_basis.x) >= 0.0 else -1.0) * (1.0 - exp(-14.0 * dt))
	fanal_p.y = maxf(fanal_p.y, centre.y + 0.95); var tire := (fanal_p - att).normalized(); var bas := tire.slerp(Vector3.DOWN, maxf(bas_, smoothstep(centre.y + 1.20, centre.y + 0.97, fanal_p.y))).normalized() if ra <= 0.0 and tire.y < 0.90 else (tire if ra > 0.0 else Vector3.DOWN); var x := bas.cross(b * Vector3.BACK).normalized(); if x.length() < 0.5: x = Vector3.RIGHT
	fanal_avant = fanal.global_position; fanal.global_transform = Transform3D(Basis(x, -bas, x.cross(-bas)).orthonormalized() * Basis.from_scale(Vector3.ONE * K), fanal_p)
	var l := att.distance_to(fanal_p); var mou := clampf(lon * 1.1 - l, 0.0, 0.5) * 0.55 if ra <= 0.0 else 0.0; var nb := mini(maillons.size(), ceili(l / 0.30))
	for i in maillons.size():
		maillons[i].visible = i < nb and visible; if i < nb: maillons[i].global_transform = Transform3D(Basis(tire, i * PI * 0.5) * _debout_(tire) * Basis.from_scale(Vector3.ONE * K * 1.25), att.lerp(fanal_p, (i + 0.5) / nb) + Vector3.DOWN * mou * 4.0 * (i + 0.5) / nb * (1.0 - (i + 0.5) / nb))
func _debout_(v: Vector3) -> Basis: var x := v.cross(Vector3.BACK); x = x.normalized() if x.length() > 0.1 else Vector3.RIGHT; return Basis(x, -v, x.cross(-v)).orthonormalized()
# ---- Ce qui touche : le manche et la pale, suivis d'une image à l'autre
func _sur_heros(a: Vector3, b: Vector3, r: float) -> bool: var p := j.global_position; var q := Geometry3D.get_closest_points_between_segments(a, b, p + Vector3.UP * 0.25, p + Vector3.UP * 1.55); return q[0].distance_to(q[1]) < r
func _juger() -> void:
	if combat.jeu.test: _mesurer()
	var g := _g(); var a := rame.global_transform * Vector3(0, LONG_RAME * 0.17, 0); var m := rame.global_transform * Vector3(0, LONG_RAME * 0.70, 0); var b := rame.global_transform * Vector3(0, LONG_RAME, 0); var fe := rame.global_transform * (Vector3(0, LONG_RAME, 0) + LAME); var ici := [a, m, b, fe]; if p_avant.is_empty(): p_avant = ici
	if g.has("arme"):
		for i in (g.arme as Array).size():
			var w: Array = g.arme[i]; if t < float(w[0]) or t > float(w[1]) or touche_deja.has("a%d" % i): continue
			for k in 7:
				var u := k / 6.0; var a1: Vector3 = (p_avant[0] as Vector3).lerp(a, u); var m1: Vector3 = (p_avant[1] as Vector3).lerp(m, u); var b1: Vector3 = (p_avant[2] as Vector3).lerp(b, u); var f1: Vector3 = (p_avant[3] as Vector3).lerp(fe, u)
				if _sur_heros(a1, m1, 0.56 * GROS_ARME) or _sur_heros(m1, b1, 0.78 * GROS_ARME) or LAME != Vector3.ZERO and _sur_heros(b1, f1, 0.55): touche_deja["a%d" % i] = true; mal = float(w[2]); combat.blesser(self); break
	if g.has("fanal"):
		for i in (g.fanal as Array).size():
			var w: Array = g.fanal[i]; if t < float(w[0]) or t > float(w[1]) or touche_deja.has("f%d" % i): continue
			if _sur_heros(fanal_avant, fanal.global_position + Vector3.DOWN * 0.5, 1.15): touche_deja["f%d" % i] = true; mal = float(w[2]); combat.blesser(self)
	if g.has("tour"):                                                       # pendant le tour, ses hanches et sa coque balaient aussi le tout près
		var w: Array = g.tour; if t >= float(w[0]) and t <= float(w[1]) and not touche_deja.has("a0") and ((j.global_position - global_position) * Vector3(1, 0, 1)).length() < maxf(2.15, taille * 1.22) and j.global_position.y < centre.y + 2.2: touche_deja["a0"] = true; mal = 1.0; combat.blesser(self)
	if g.has("corps"):
		var w: Array = g.corps; if t >= float(w[0]) and t <= float(w[1]) and not touche_deja.has("c") and _sur_heros(global_position + Vector3.UP, global_position + Vector3(sin(cap), 0, cos(cap)) * 1.6 + Vector3.UP * 1.2, float(w[3])): touche_deja["c"] = true; mal = float(w[2]); combat.blesser(self)
	p_avant = ici
var cerne: MeshInstance3D; var m_cerne: ShaderMaterial; var mal := 1.0; var colle := 0.0; var rame_t := 0.0; var pied_leve := "foot_r"; var haut_pied := 0.0
var _mes := {}
func _mesurer() -> void:                                                  # essais seulement : de combien l'arme manque le héros
	var g := _g(); var b := Basis(Vector3.UP, cap + tors).inverse(); var h := b * (j.global_position - global_position); var n := 0
	for w: Array in g.get("arme", []):
		var bout := b * (rame.global_transform * Vector3(0, LONG_RAME, 0) - global_position); var man := b * (rame.global_transform * Vector3(0, 0.3, 0) - global_position)
		var q := Geometry3D.get_closest_points_between_segments(rame.global_transform * Vector3(0, 0.3, 0), rame.global_transform * Vector3(0, LONG_RAME, 0), j.global_position + Vector3.UP * 0.25, j.global_position + Vector3.UP * 1.55); var d := q[0].distance_to(q[1])
		if t >= float(w[0]) and t <= float(w[1]):
			if d < float(_mes.get(n, [99.0])[0]): _mes[n] = [d, t, h.snappedf(0.1), man.snappedf(0.1), bout.snappedf(0.1)]
		elif t > float(w[1]) and _mes.has(n): print("MESURE %s %d ecart %.2f a %.2f heros %s manche %s bout %s %s" % [geste, n, _mes[n][0], _mes[n][1], _mes[n][2], _mes[n][3], _mes[n][4], "TOUCHE" if touche_deja.has("a%d" % n) else ""]); _mes.erase(n)
		n += 1
func degats() -> float: return mal
# ---- Ce que chaque coup fait au monde
func _choc_(g: String) -> void:
	var so: Node = combat.jeu.so; var b := Basis(Vector3.UP, cap); var bout := rame.global_transform * Vector3(0, LONG_RAME * 0.85, 0); bout.y = centre.y + 0.02
	match g:
		"air": so.jouer("fouet", 1.1, 0.5); _onde(global_position + b * Vector3(0, 0, 3.5), 0.4)
		"rase": so.jouer("fouet", 1.1, 0.6); so.jouer("vague", 0.5, 1.2); _onde(bout, 0.7); _embrun(bout, b * Vector3.RIGHT, 0.7)
		"tourbillon":                                                       # le sol se soulève en cercle là où le tour va passer
			so.jouer("vague", 0.7, 1.3); so.jouer("craque", 0.5, 0.7); _onde(global_position, 1.0)
		"pied":
			var p := _os(pied_leve); p.y = centre.y; so.jouer("frappe_sol", 1.2, 0.6); so.jouer("vague", 0.7, 1.1); _onde(p, 1.2); _embrun(p, Vector3.UP, 0.9); j.secousse = maxf(j.secousse, 0.8); Touches.vibrer(0.5, 0.9, 0.25)
			if ((j.global_position - p) * Vector3(1, 0, 1)).length() < 2.4 and j.global_position.y < centre.y + 0.7: mal = 1.0; combat.blesser(self)
		"pas": so.jouer("frappe_sol", 0.8, 0.55); _onde(global_position, 0.8); j.secousse = maxf(j.secousse, 0.4)
		"gronde": so.jouer("inspire", 1.2, 0.45, 0.0); so.jouer("craque", 0.9, 0.6); _onde(global_position, 0.9); _embrun(global_position - b * Vector3(0, 0, 0.8), Vector3.UP, 0.9); appel = 1.0; j.secousse = maxf(j.secousse, 0.25)
		"charge": so.jouer("fouet", 1.0, 0.4); so.jouer("vague", 0.7, 0.8); _onde(global_position, 0.8); _embrun(global_position - b * Vector3(0, 0, 1.0), -(b * Vector3.BACK), 0.8)
		"sol", "bond":
			var gros_ := g == "bond"; so.jouer("frappe_sol", 1.3, 0.5); so.jouer("choc", 0.7, 0.5); so.jouer("vague", 0.9, 0.8 if gros_ else 1.0); _onde(bout, 1.3 if not gros_ else 1.7); _embrun(bout, Vector3.UP, 1.3 if not gros_ else 1.8); j.secousse = maxf(j.secousse, 0.9 if not gros_ else 1.2); Touches.vibrer(0.6, 1.0, 0.3)
			if gros_: _onde(global_position, 1.4)
			var d := (j.global_position - bout) * Vector3(1, 0, 1); if d.length() < (1.7 if not gros_ else 2.6) and j.global_position.y < centre.y + 0.9 and not touche_deja.has("a0"): touche_deja["a0"] = true; mal = 1.0; combat.blesser(self)
		"fanal": so.jouer("fouet", 1.0, 0.8); so.jouer("dong", 0.5, 1.4)
		"braise":
			var p := fanal.global_position; p.y = centre.y; so.jouer("frappe_sol", 1.2, 0.7); so.jouer("dong", 1.0, 0.9); so.jouer("vague", 0.8, 1.1); _onde(p, 1.5); _embrun(p, Vector3.UP, 1.4); j.secousse = maxf(j.secousse, 0.9)
			var dd := ((p - global_position) * Vector3(1, 0, 1)).normalized(); for k in 3: _trainer(p, dd.rotated(Vector3.UP, (k - 1) * 0.62), 7.5)
		"vague0", "vague1", "vague2":
			var i := int(g.right(1)); so.jouer("vague", 1.1, 0.75 + 0.08 * i, 0.0); so.jouer("frappe_sol", 0.8, 0.6); j.secousse = maxf(j.secousse, 0.5); var v := (j.global_position - global_position) * Vector3(1, 0, 1); var d := v.normalized().rotated(Vector3.UP, [0.0, 0.34, -0.12][i] * (1.0 if randf() < 0.5 or i != 1 else -1.0)); var o := global_position + d * 2.6; _onde(o, 0.8)
			if greve: vagues.append({"n": greve.vague(o, d, 30.0), "d": d, "t": 0.0, "x": o, "fait": false})
func _embrun(p: Vector3, d: Vector3, f: float) -> void: if greve and greve.has_method("eclabousser"): greve.eclabousser(p, d, f)
func _suivre_vagues(dt: float) -> void:
	for w in vagues:
		w.t += dt; var x: Vector3 = (w.x as Vector3) + (w.d as Vector3) * 11.0 * float(w.t); if is_instance_valid(w.n): x = (w.n as Node3D).global_position
		var r := (j.global_position - x) * Vector3(1, 0, 1); var le := r.dot(w.d); var la := (r - (w.d as Vector3) * le).length()
		if not w.fait and float(w.t) > 0.30 and le > -0.30 and le < 0.80 and la < 1.75 and j.global_position.y < centre.y + 0.75: w.fait = true; if j.encaisser(x - (w.d as Vector3) * 2.0): combat.meurtrir(1.0)
	vagues = vagues.filter(func(w: Dictionary) -> bool: return float(w.t) < 2.8)
# ---- La lumière du fanal se répand dans la vase, couve une seconde, puis éclate. On se tient entre les branches
var trainees: Array[Dictionary] = []
func _trainer(o: Vector3, d: Vector3, l: float) -> void:
	var mi := MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2(1.9, l); q.orientation = PlaneMesh.FACE_Y; mi.mesh = q; mi.cast_shadow = 0; var mt: ShaderMaterial = mo.shader("trainee_froide", {"graine": randf() * 9.0, "longueur": l}); mi.material_override = mt; add_child(mi); mi.top_level = true
	mi.global_transform = Transform3D(Basis(d.cross(Vector3.UP) * -1.0, Vector3.UP, -d).orthonormalized(), o + d * l * 0.5 + Vector3.UP * 0.07); trainees.append({"n": mi, "m": mt, "o": o, "d": d, "l": l, "t": 0.0, "fait": false})
func _suivre_trainees(dt: float) -> void:
	for r in trainees:
		r.t += dt; (r.m as ShaderMaterial).set_shader_parameter("t", r.t); if r.fait or float(r.t) < 1.05: continue
		r.fait = true; combat.jeu.so.jouer("vague", 0.8, 1.5); combat.jeu.so.jouer("frappe_sol", 0.7, 1.0); j.secousse = maxf(j.secousse, 0.45); _onde((r.o as Vector3) + (r.d as Vector3) * 5.0, 0.8); _embrun((r.o as Vector3) + (r.d as Vector3) * 3.5, Vector3.UP, 0.9)
		var v := (j.global_position - (r.o as Vector3)) * Vector3(1, 0, 1); var le := v.dot(r.d); if le > -0.3 and le < float(r.l) and (v - (r.d as Vector3) * le).length() < 0.80 and j.global_position.y < centre.y + 0.8: if j.encaisser(j.global_position - (r.d as Vector3)): combat.meurtrir(1.0)
	for r in trainees: if float(r.t) > 1.9: (r.n as Node3D).queue_free()
	trainees = trainees.filter(func(r: Dictionary) -> bool: return float(r.t) <= 1.9)
func _suivre_morceaux(dt: float) -> void:
	for m in morceaux:
		if not m.sol:
			m.v += Vector3.DOWN * 14.0 * dt; m.x += (m.v as Vector3) * dt; var w: Vector3 = m.w; m.b = Basis(w.normalized(), w.length() * dt) * (m.b as Basis); if (m.x as Vector3).y < centre.y + 0.12: m.x.y = centre.y + 0.12; m.sol = true; _onde(m.x, 0.8); _embrun(m.x, Vector3.UP, 0.6); combat.jeu.so.jouer("frappe_sol", 0.4, 0.9)
		else:                                                                 # la vase les reprend
			m["age"] = float(m.get("age", 0.0)) + dt; if m.age > 2.5 and etat != "fin": m.x.y -= dt * 0.55
		var oe := get_viewport().get_camera_3d(); if oe: (m.n as Node3D).visible = (etat == "fin" or float(m.get("age", 0.0)) < 6.0) and oe.global_position.distance_to(m.x) > (5.5 + 0.7 * float(m.get("r", 2.0)) if etat != "fin" else 1.6)
		(m.n as Node3D).global_transform = Transform3D(m.b, (m.x as Vector3) - (m.b as Basis) * (m.c as Vector3))
var pose_fanal := 0.0; var voile_ := 0.0                                                          # 1 : il est entre l'œil et le héros, tout son corps s'allège
func _peindre_(dt: float) -> void:
	eclair = maxf(0.0, eclair - dt * 9.0); brule_vif = maxf(0.0, brule_vif - dt * 0.35); chaud = lerpf(chaud, (1.0 - clampf(pv / pvm, 0.0, 1.0)) * 0.8, 1.0 - exp(-3.0 * dt)); var bat := 0.85 + 0.15 * sin(Time.get_ticks_msec() * 0.006)
	var fo := 1.0; if etat == "arrive": fo = smoothstep(2.6, 3.4, t) * (1.0 + 1.6 * smoothstep(3.6, 3.0, t) * smoothstep(2.6, 3.0, t))
	if etat == "fin": fo = lerpf(1.0, 1.3, eteint_)
	appel = maxf(0.0, appel - dt * 1.6); fo += 1.8 * appel
	feu.light_energy = clarte_lampe * (0.55 if not colere else 1.0) * fo * bat; feu.light_color = teinte_lampe.lerp(Color("ffb060"), eteint_)
	var oeil := get_viewport().get_camera_3d(); var gene := 0.0
	if oeil and (vivant() or etat == "felure"):
		var vh := (j.global_position - oeil.global_position) * Vector3(1, 0, 1); var vb := (global_position - oeil.global_position) * Vector3(1, 0, 1); var lh := maxf(vh.length(), 0.1); var pr_ := vb.dot(vh / lh); var ec := (vb - vh / lh * pr_).length()
		if pr_ > -taille and pr_ < lh and ec < taille * 1.25: gene = 1.0
	voile_ = move_toward(voile_, gene, dt * 6.0)
	var li_ := Vector3(teinte_lisere.r, teinte_lisere.g, teinte_lisere.b) * lisere
	for x in mats: x.set_shader_parameter("lisere", li_); x.set_shader_parameter("rage", poids.rage); x.set_shader_parameter("eclair", eclair); x.set_shader_parameter("chaleur", clampf(chaud + 0.5 * brule_vif, 0.0, 1.0)); x.set_shader_parameter("feu", fo * bat * (1.0 if not colere else 1.15)); x.set_shader_parameter("rendu", eteint_); x.set_shader_parameter("devant", Vector4(j.global_position.x, j.global_position.y + 0.95, j.global_position.z, 1.0 + voile_ if vivant() or etat == "felure" else 0.0))
