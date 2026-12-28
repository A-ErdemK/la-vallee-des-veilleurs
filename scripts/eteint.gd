class_name Eteint extends Node3D
## Un ancien veilleur dont la flamme est morte. Il tourne autour de la lumière, arme lentement, frappe fort ; chaque coup de hampe lui rend de la braise.
const PV := 4.0
const FRAPPES := {"e_coup": [0.67, 1.75, 0.95], "e_balaie": [0.65, 1.60, 1.25], "e_souffle": [0.95, 2.10, 0.0]}      # instant du choc, durée, demi-angle touché
var combat: Node; var mo: Monde; var j: Joueur; var sq: Skeleton3D; var ap: AnimationPlayer; var corps: Node3D; var ma: ShaderMaterial; var mb: ShaderMaterial; var mc: ShaderMaterial; var revenu := 0.0; var mk: ShaderMaterial; var masque: MeshInstance3D; var hampe: Node3D; var fumee: GPUParticles3D; var or_: GPUParticles3D; var lueur: MeshInstance3D; var ml: ShaderMaterial
var gros := 0.0; var grand := 1.0; var lent := 1.0; var autres: Array[ShaderMaterial] = []      # une géante frappe de plus loin et plus lentement
var pvm := PV; var maitre := false; var colere := false; var suite := false; var pv := PV; var etat := "loin"; var t := 0.0; var cap := 0.0; var sens := 1.0; var geste := ""; var fait := false; var recul := Vector3.ZERO; var repos := 0.0; var eclair := 0.0; var chaud := 0.0; var y := 0.0; var de := Vector3.ZERO; var gel := 0.0
static var _buste: ArrayMesh
func _sans_jambes(me: ArrayMesh) -> ArrayMesh:                           # la robe touche terre : les cuisses, les mollets et les pieds ne feraient que la traverser
	if _buste: return _buste
	var os := {}; for n in ["thigh_l", "thigh_r", "calf_l", "calf_r", "foot_l", "foot_r", "ball_l", "ball_r"]: os[sq.find_bone(n)] = true
	_buste = ArrayMesh.new(); var sk: Skin = (corps.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D).skin; var lies := {}
	for b in (sk.get_bind_count() if sk else 0): if os.has(sk.get_bind_bone(b) if sk.get_bind_bone(b) >= 0 else sq.find_bone(sk.get_bind_name(b))): lies[b] = true
	for s in me.get_surface_count():
		var a := me.surface_get_arrays(s); var bo: PackedInt32Array = a[Mesh.ARRAY_BONES]; var po: PackedFloat32Array = a[Mesh.ARRAY_WEIGHTS]; var id: PackedInt32Array = a[Mesh.ARRAY_INDEX]; var nv: int = (a[Mesh.ARRAY_VERTEX] as PackedVector3Array).size(); var par := bo.size() / nv
		var j_ := PackedByteArray(); j_.resize(nv); var garde := PackedInt32Array()
		for v in nv:
			var x := 0.0
			for k in par: if lies.has(bo[v * par + k]): x += po[v * par + k]
			j_[v] = 1 if x > 0.55 else 0
		for k in range(0, id.size(), 3): if j_[id[k]] + j_[id[k + 1]] + j_[id[k + 2]] == 0: garde.append_array([id[k], id[k + 1], id[k + 2]])
		if garde.is_empty(): continue
		a[Mesh.ARRAY_INDEX] = garde; _buste.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, me.surface_get_format(s) & Mesh.ARRAY_FLAG_USE_8_BONE_WEIGHTS)
	return _buste
func preparer(c: Node, i: int) -> void:
	combat = c; mo = c.jeu.m; j = c.jeu.j; physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; visible = false; sens = 1.0 if i % 2 == 0 else -1.0
	corps = load("res://modeles/heros/corps.glb").instantiate(); add_child(corps); sq = corps.find_children("*", "Skeleton3D", true, false)[0]; var mi: MeshInstance3D = corps.find_children("*", "MeshInstance3D", true, false)[0]; mi.mesh = _sans_jambes(load("res://modeles/heros/corps_colore.res")); ma = mo.shader("eteint", {"graine": i * 7.3}); mb = mo.shader("eteint", {"graine": i * 7.3, "habit": 1.0}); mc = mo.shader("eteint", {"graine": i * 7.3, "habit": 2.0}); mi.material_override = ma; mi.extra_cull_margin = 1.5
	ap = AnimationPlayer.new(); sq.get_parent().add_child(ap); ap.root_node = NodePath(".."); ap.add_animation_library("", load("res://modeles/heros/anims.res")); ap.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL; ap.play("e_garde")
	var chap := j._tour([[0.004, 0.225], [0.05, 0.185], [0.115, 0.115], [0.20, 0.045], [0.32, -0.030], [0.445, -0.105]], 40, 0.010, 5.0, 0.10); var robe := j._tour([[0.165, 0.27], [0.190, 0.12], [0.250, -0.04], [0.300, -0.20], [0.332, -0.46], [0.360, -0.80]], 36, 0.075, 9.0); var poncho := j._tour([[0.085, 0.10], [0.125, 0.075], [0.205, 0.0], [0.262, -0.10], [0.285, -0.24], [0.305, -0.42]], 40, 0.075, 6.0); var col := j._tour([[0.118, 0.165], [0.150, 0.125], [0.158, 0.06], [0.175, 0.01], [0.165, -0.045]], 28, 0.075, 5.0, 0.5)
	for x in [["Head", chap, Vector3(0, 0.40, 0.01), -0.23], ["pelvis", robe, Vector3.ZERO, 0.0], ["neck_01", poncho, Vector3(0, -0.01, 0.01), 0.0], ["neck_01", col, Vector3(0, 0, 0.01), 0.12]]:
		var pi := _pose(x[0], x[1], mb if x[1] != chap else mc, x[2], x[3]); if x[1] == chap: coiffe = pi; coiffe_t = pi.transform
	if not maitre and grand < 1.5:                                          # trois anciens métiers de la veille, trois silhouettes
		chale = _pose("neck_01", j._tour([[0.120, 0.235], [0.185, 0.205], [0.262, 0.110], [0.318, -0.010], [0.330, -0.110], [0.300, -0.185]], 32, 0.10, 7.0, 0.35), mb, Vector3(0, -0.03, 0.0), 0.10)
		etage = _pose("Head", j._tour([[0.004, 0.225], [0.04, 0.165], [0.09, 0.085], [0.165, 0.02], [0.245, -0.045]], 32, 0.012, 5.0, 0.4), mc, Vector3(0, 0.545, -0.025), -0.23)
		chale.visible = false; etage.visible = false
	mk = mo.shader("masque" if not maitre else "masque_premier", {"mort": 1.0, "iris_": Color("8fb8ff"), "eclat": 0.9}); masque = _pose("Head", j._masque(), mk, Vector3(0, 0.195, 0.01), -0.10); if maitre: for x: ShaderMaterial in [ma, mb, mc]: x.set_shader_parameter("lisere", 0.5)      # contre la nuit du sommet, son contour se lit
	hampe = Tenue.hampe(j, mo.shader("etoffe", {"teinte": Color("1b1a20"), "genre": 2})); add_child(hampe); hampe.top_level = true
	fumee = _nuee(mo.shader("suie"), 16, 1.5, Vector3(0.30, 0.10, 0.30), Vector2(0.15, 0.6), 0.35, Vector2(0.45, 0.95)); fumee.position.y = 0.35
	or_ = _nuee(mo.shader("trainee_luret"), 46, 2.4, Vector3(0.28, 0.8, 0.28), Vector2(0.4, 1.7), 0.5, Vector2(0.05, 0.17)); or_.position.y = 0.9
	var q := QuadMesh.new(); q.size = Vector2(1.6, 1.6); ml = mo.shader("lueur", {"teinte": Color("ffb060"), "force": 0.0}); lueur = MeshInstance3D.new(); lueur.mesh = q; lueur.material_override = ml; lueur.cast_shadow = 0; lueur.visible = false; add_child(lueur); lueur.top_level = true
func _pose(os: String, me: Mesh, mat: Material, o: Vector3, inc: float) -> MeshInstance3D:
	var b := BoneAttachment3D.new(); sq.add_child(b); b.bone_name = os; var re := sq.get_bone_global_rest(sq.find_bone(os)); var p := MeshInstance3D.new(); p.mesh = me; p.material_override = mat; p.transform = re.affine_inverse() * Transform3D(Basis(Vector3.RIGHT, inc), re.origin + o); b.add_child(p); return p
func _nuee(mat: Material, n: int, vie: float, boite: Vector3, v: Vector2, g: float, e: Vector2) -> GPUParticles3D:
	var p := GPUParticles3D.new(); var pm := ParticleProcessMaterial.new(); pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX; pm.emission_box_extents = boite; pm.direction = Vector3.UP; pm.spread = 38.0; pm.initial_velocity_min = v.x; pm.initial_velocity_max = v.y; pm.gravity = Vector3(0.2, g, 0.1); pm.scale_min = e.x; pm.scale_max = e.y
	var cu := Curve.new(); cu.add_point(Vector2(0, 0)); cu.add_point(Vector2(0.25, 1)); cu.add_point(Vector2(1, 0)); var ct := CurveTexture.new(); ct.curve = cu; pm.scale_curve = ct; var q := QuadMesh.new(); q.size = Vector2.ONE
	p.process_material = pm; p.draw_pass_1 = q; p.material_override = mat; p.amount = n; p.lifetime = vie; p.emitting = false; p.fixed_fps = 30; p.cast_shadow = 0; p.visibility_aabb = AABB(Vector3(-4, -2, -4), Vector3(8, 8, 8)); add_child(p); return p
func naitre(p: Vector3) -> void:
	global_position = p; y = p.y; etat = "nait"; t = 0.0; revenu = 0.0; visible = true; masque.visible = true; hampe.visible = true; fumee.restart(); fumee.emitting = true; or_.emitting = false; cap = atan2(j.global_position.x - p.x, j.global_position.z - p.z); repos = randf_range(0.6, 1.6); recul = Vector3.ZERO; ap.play("e_garde"); _p("parti", 0.0); mk.set_shader_parameter("cache", 0.0); combat.jeu.so.jouer("eteint", 0.6, randf_range(0.9, 1.05))
## Le Frileux se tient loin, voûté sous son châle, et ne donne qu'un coup. Le Faucheur ne connaît que le grand balayage. L'Ancien, haut sous son chapeau double, en enchaîne deux.
const FROIDS := [4.0, 4.0, 6.0, 8.0]; const TAILLES := [1.0, 0.90, 1.0, 1.17]
var genre := 0; var coiffe: MeshInstance3D; var coiffe_t := Transform3D.IDENTITY; var chale: MeshInstance3D; var etage: MeshInstance3D; var voute := 0.0
func habiller(g: int) -> void:
	genre = g; pvm = FROIDS[g]; scale = Vector3.ONE * float(TAILLES[g]); voute = 0.17 if g == 1 else 0.0; chale.visible = g == 1; etage.visible = g == 3
	coiffe.transform = coiffe_t * Transform3D(Basis.from_scale([Vector3.ONE, Vector3(0.86, 0.90, 0.86), Vector3(1.34, 0.62, 1.34), Vector3(1.10, 1.0, 1.10)][g]), Vector3.ZERO)
func ranger() -> void: etat = "loin"; brule = 0; visible = false; fumee.emitting = false; or_.emitting = false; lueur.visible = false; eleve = false; repond = false; montre = 0; vecu = 0.0; lent = 1.0 if grand < 1.5 else lent; combat.rendre(self)
func asseoir(p: Vector3, c: float) -> void:                               # il attend, adossé à la lanterne qu'il a soufflée
	global_position = p; y = p.y; cap = c; etat = "veille"; t = 0.0; revenu = 0.0; visible = true; masque.visible = true; fumee.restart(); fumee.emitting = true; or_.emitting = false; recul = Vector3.ZERO; suite = false; ap.stop(); ap.play("assis"); _p("parti", 0.0); mk.set_shader_parameter("cache", 0.0)
func douter() -> void: etat = "doute"; t = 0.0; geste = ""; patience = combat.veille.patience(); ap.stop(); ap.play("e_coup", 0.15)
func reveiller() -> void:                                                  # réchauffé sans un coup : il redevient quelqu'un, assis
	combat.rendre(self); etat = "fin"; t = 0.0; fait = false; doux = true; fumee.emitting = false; combat.apaise(self)
var doux := false; var siege := Vector3.ZERO; var patience := 0.0
func lever() -> void: etat = "leve"; t = 0.0; ap.stop(); ap.play("e_leve", 0.2); repos = 0.4
func souffler() -> void: geste = "e_souffle"; etat = "frappe"; t = 0.0; fait = false; ap.stop(); ap.play(geste, 0.12); combat.jeu.so.jouer("inspire", 1.0, 1.0, 0.0)
func plier(doux := false) -> void:
	combat.rendre(self); etat = "genoux"; t = 0.4 if doux else 0.0; fait = false; if not doux: ap.stop()
	ap.play("e_fin", 0.6 if doux else 0.05); if doux: ap.seek(0.6)
	# à genoux : on ne le frappe plus
func embraser() -> void: etat = "recoit"; t = 0.0; fait = false; or_.restart(); or_.emitting = true; ap.stop(); ap.play("e_fin", 0.25); ap.seek(1.55, true)
func partir() -> void: etat = "part"; t = 0.0; or_.restart(); or_.emitting = true
func _p(n: String, v: float) -> void: ma.set_shader_parameter(n, v); mb.set_shader_parameter(n, v); mc.set_shader_parameter(n, v); for x in autres: x.set_shader_parameter(n, v)
func vivant() -> bool: return etat not in ["loin", "fin", "nait", "veille", "leve", "tempete", "genoux", "recoit", "debout", "part"]
func ou_toucher(_o: Vector3) -> Vector3: return milieu()
func milieu() -> Vector3: return global_position + Vector3.UP * 1.15
var longue := 0.0                                                         # après trois contres : l'arme tombe, un genou à terre, et tout ce temps pour frapper
func briser(d: Vector3, long := 0.0) -> void:                             # contré : la garde grande ouverte, la braise qui bat à découvert
	longue = long
	combat.rendre(self); etat = "brise"; t = 0.0; suite = false; armure = 0.0; geste = ""; eclair = 1.0; recul = d * 5.0; gel = 0.15; ap.stop(); ap.play("e_touche" if long <= 0.0 else "e_fin", 0.02 if long <= 0.0 else 0.12)
var eleve := false; var repond := false; var montre := 0                   # le tout premier de la partie : il montre son coup avant de pouvoir tomber
func attaquer() -> void: suite = false; repond = false; geste = "e_coup" if eleve or genre == 1 or genre != 2 and randf() < 0.55 else "e_balaie"; etat = "va"; t = 0.0; if eleve: lent = 0.75 if not combat.jeu.vus.has("lecon") else 1.0
var li_p := Vector3.ZERO; var li_v := Vector3.ZERO
func lier(p: Vector3, v: Vector3) -> void:                                # les crosses sont prises : il pousse, tenu à la bonne distance
	li_p = p; li_v = v; etat = "lien"; t = 0.0; suite = false; geste = ""; eclair = 0.6; gel = 0.0; recul = Vector3.ZERO; ap.stop(); ap.play("noeud", 0.0)
var brule := 0
func toucher(n: int, d: Vector3) -> void:
	var f: float = {0: 4.0, 1: 1.0, 2: 1.0, 3: 2.0, 4: 2.0, 5: 2.0, 6: 2.0, 7: 2.0, 8: 3.0, 9: 2.5, 10: 3.0, 11: 2.5, 12: 6.0, 13: 9.0}[n]; if n in range(1, 8): f *= combat.jeu.sac.force() * combat.mult
	if etat == "brise" and n < 13: f *= 1.3 if longue <= 0.0 else 1.6
	if geste == "e_souffle" and etat == "frappe" and t < 1.0: eclair = 0.5; return                # la poitrine pleine de vent, rien ne l'ébranle
	if n >= 8 and colere and maitre: combat.duel.raviver()
	if eleve and pv - f <= 0.0 and montre < 1 and vecu < 14.0: f = maxf(0.0, pv - 0.5)
	pv -= f; eclair = 1.0; recul = d * (3.6 if n < 3 else 7.5); gel = 0.07 if n < 3 else 0.11
	if pv <= 0.0:
		if maitre: plier()
		else: _finir()
		return
	if maitre and not colere and pv <= pvm * 0.55: colere = true; combat.rendre(self); combat.jeton = self; etat = "tempete"; t = 0.0; ap.stop(); ap.play("e_souffle", 0.1); combat.colere(); return
	if etat in ["brise", "lien"]: return
	if eleve and montre < 1 and vecu < 14.0:
		recul *= 0.5; if etat == "guette": combat.pause = 0.0; repos = 0.0
		return
	if geste == "e_souffle" and etat == "frappe" or maitre and colere and n < 3 and etat == "frappe": return
	if etat == "frappe" and t > 0.45 and t < 0.75 and n < 3: return                          # le coup déjà parti va au bout : il faut l'esquiver
	if resurgit:                                                           # un gardien ne tressaille pas : il encaisse, jusqu'à ce que sa posture cède
		if _plie(n, f, d): return
		recul *= 0.35; return
	if maitre or pvm > 4.5:
		if armure > 0.0 and n < 3 or etat == "frappe" and n < 3: recul *= 0.4; return      # il encaisse et prépare sa riposte
		if n >= 3: armure = 4.0 if colere else (2.8 if maitre else 1.6)
	if maitre:                                                             # trois coups de suite, pas un de plus : il se raidit et répond
		plie_n += 1; if plie_n >= (1 if colere else 2) and not combat.jeu.opt["doux"]: plie_n = 0; armure = 2.6; repos = 0.0; combat.pause = 0.0
	combat.rendre(self); etat = "touche"; t = 0.0; ap.stop(); ap.play("e_touche", 0.02)
var plie_n := 0; var suite_n := 0
var vecu := 0.0; var armure := 0.0; var traits := 0; var loin_t := 0.0; var vers := Vector3.INF
func rester(p: Vector3, v: Vector3) -> void: asseoir(p, atan2(v.x - p.x, v.z - p.z)); etat = "debout"; vers = v; chaud = 1.0; revenu = 1.0; fumee.emitting = false; ap.play("e_debout"); ap.seek(3.5, true)      # partie reprise : il est encore là
func _mur(d: Vector3) -> bool: return not j._rayon(global_position + Vector3.UP * 0.8, global_position + Vector3.UP * 0.8 + d.normalized() * 0.7, 3).is_empty()
func _finir() -> void:
	combat.rendre(self); etat = "fin"; t = 0.0; fait = false; doux = false; ap.stop(); ap.play("e_fin", 0.05); fumee.emitting = false; combat.apaise(self)
func avancer(dt: float) -> void:
	if etat == "loin": return
	if gel > 0.0: gel -= dt; dt *= 0.05
	if etat == "frappe": dt *= lent
	armure -= dt; t += dt; vecu += dt; var h := j.global_position; var v := h - global_position; v.y = 0.0; var dist := v.length(); var dir := v / maxf(dist, 0.01); var va := Vector3.ZERO; var tourne := 5.0; repos -= dt
	match etat:
		"nait":
			if t > 1.5: etat = "guette"; t = 0.0
		"guette":                                                          # il tourne autour du veilleur, à bonne distance, et attend son tour
			var but := 4.2 + 1.6 * (grand - 1.0) + (1.5 if genre == 1 else 0.0) + 0.5 * sin(t * 0.7 + sens); va = dir * clampf((dist - but) * 1.5, -1.6, 3.4) + Vector3(-dir.z, 0, dir.x) * sens * 1.0 * smoothstep(8.0, 5.0, dist)
			if fmod(t, 4.5) > 4.4 and randf() < 0.1: sens = -sens
		"va":
			if maitre and colere and geste != "e_souffle" and t < dt * 1.5:
				var ha := randf(); if ha < 0.30: souffler(); return
				if ha < 0.68 or traits == 0: traits += 1; geste = "e_trait"; etat = "trait"; t = 0.0; ap.stop(); ap.play("degaine", 0.12); combat.duel.viser(); return
			va = dir * (4.4 if not colere else 5.6); if dist < _depart(): etat = "frappe"; t = 0.0; fait = false; ap.stop(); ap.play(geste, 0.10); combat.jeu.so.jouer("arme", 0.8, randf_range(0.95, 1.05))
			elif t > 3.0: combat.rendre(self); etat = "guette"; t = 0.0; repos = 1.0
		"frappe":
			var t_av := t - dt; if colere and geste != "e_souffle": t += dt * 0.18
			if geste != "e_souffle" and t >= float(FRAPPES[geste][0]) - cue and t_av < float(FRAPPES[geste][0]) - cue: combat.signal_(self)
			var c: Array = FRAPPES[geste]; tourne = 6.0 if t < fige else 0.0; if t > fige + 0.06 and t < float(c[0]) and geste != "e_souffle": va = _elan(dist)
			if not fait and t >= float(c[0]):
				fait = true; montre += 1
				if geste == "e_souffle": combat.souffle_(self)
				else: combat.choc_ennemi(self, geste)
				if _atteint(v, float(c[2])): combat.blesser(self)
			if not resurgit and (colere or genre == 3 or maitre and not combat.jeu.opt["doux"]) and (not suite or maitre and colere and suite_n < 2 and not combat.jeu.opt["doux"]) and geste != "e_souffle" and t > float(c[0]) + 0.42 and dist < 5.0 + 1.5 * (grand - 1.0): suite_n = suite_n + 1 if suite else 1; suite = true; geste = "e_balaie" if geste == "e_coup" else "e_coup"; t = 0.12; fait = false; ap.play(geste, 0.16); ap.seek(0.12); combat.jeu.so.jouer("arme", 0.8, 1.1)
			elif resurgit and fait and t > float(c[0]) + 0.40 and _enchaine(dist): pass
			elif t > float(c[1]): combat.rendre(self); etat = "guette"; t = 0.0; repos = randf_range(1.4, 2.6) * (1.0 if not maitre or combat.jeu.opt["doux"] else (0.25 if colere else 0.45)); ap.play("e_garde", 0.3)
		"vient":                                                           # il approche de celui qui s'est assis, l'arme prête
			va = dir * 2.7; if dist < 3.0: douter(); combat.jeu.so.jouer("arme", 0.8, 0.85)
		"doute":                                                           # l'arme levée, il tremble : frappera-t-il ? Puis elle redescend
			tourne = 4.0 if t < 0.5 else 0.0; if t - dt < 0.5 and t >= 0.5: combat.signal_(self)
			if t > 0.5 + patience and t - dt <= 0.5 + patience: ap.play("e_garde", 0.9); combat.jeu.so.jouer("eteint", 0.45, 0.75)
			if t > 1.5 + patience: etat = "rejoint"; t = 0.0; siege = combat.veille.siege()
		"rejoint":
			var vs := siege - global_position; vs.y = 0.0; va = vs.normalized() * minf(1.5, vs.length() * 4.0); if vs.length() < 0.12 or t > 4.0: etat = "chauffe"; t = 0.0; recul = Vector3.ZERO; ap.play("assis", 0.9); combat.jeu.so.jouer("luciole", 0.4, 0.6, 0.0)
		"chauffe":                                                         # assis en face, il se réchauffe à la lanterne ; s'il se relève, il garde cette chaleur
			tourne = 3.0; if t < 4.6: pv = maxf(1.0, pv - dt * pvm * 0.12)
		"touche":
			tourne = 0.0; if t > 0.55: etat = "guette"; t = 0.0; repos = minf(repos, 0.9) if armure <= 0.0 else 0.0; combat.pause = minf(combat.pause, 0.25) if armure > 0.0 else combat.pause; ap.play("e_garde", 0.2)
		"lien":
			tourne = 0.0; cap = lerp_angle(cap, atan2(-li_v.x, -li_v.z), 1.0 - exp(-30.0 * dt)); if t > 0.75: briser(li_v)
		"brise":
			tourne = 0.0; if t > (longue if longue > 0.0 else 2.2 if maitre else brise_d): etat = "guette"; t = 0.0; repos = 0.6; ap.play("e_garde", 0.3)
		"veille": tourne = 0.0
		"tempete":
			tourne = 0.0; if t > 4.0: etat = "guette"; t = 0.0; repos = 0.5; combat.rendre(self); ap.play("e_garde", 0.3)
		"trait":
			tourne = 0.0; combat.duel.trancher(t); if t > 2.15: combat.rendre(self); etat = "guette"; t = 0.0; repos = randf_range(1.0, 1.8); geste = ""; ap.play("e_garde", 0.3)
		"leve":
			tourne = 2.0; if t > 1.75: etat = "guette"; t = 0.0; ap.play("e_garde", 0.25)
		"genoux": tourne = 3.0 if t < 0.6 else 0.0; hampe.visible = t < 0.35
		"recoit":
			tourne = 0.0; revenu = smoothstep(0.35, 2.4, t); fumee.emitting = false; if t > 2.3: or_.emitting = false
			if t > 2.9: etat = "debout"; t = 0.0; ap.play("e_debout", 0.35)
		"debout":
			tourne = 0.0; if vers != Vector3.INF: cap = lerp_angle(cap, atan2(vers.x - global_position.x, vers.z - global_position.z), 1.0 - exp(-2.2 * dt))
		"part":
			tourne = 0.0; _p("parti", smoothstep(0.3, 2.2, t)); mk.set_shader_parameter("cache", smoothstep(0.3, 1.9, t)); if t > 1.6: or_.emitting = false
			if t > 4.0: ranger(); return
		"fin":
			tourne = 0.0; if t > 0.5 and not fait: fait = true; or_.restart(); or_.emitting = true; combat.jeu.so.jouer("rallume", 0.9, 1.0, 0.0)
			revenu = smoothstep(0.7, 2.3, t); var f := 2.4 if doux else 0.0; mk.set_shader_parameter("cache", smoothstep(3.7 + f, 4.6 + f, t)); _p("parti", smoothstep(3.6 + f, 4.9 + f, t)); if t > 4.1 + f: or_.emitting = false      # celui qu'on n'a pas frappé reste un moment
			if t > 6.2 + f: ranger(); return
	recul = recul.move_toward(Vector3.ZERO, 22.0 * dt); va += recul; if etat in ["veille", "leve", "tempete", "trait", "genoux", "recoit", "debout", "part", "doute", "chauffe", "lien"]: va = Vector3.ZERO
	elif etat not in ["fin", "rejoint"]: va += combat.ecart(self)
	if va.length() > 0.05 and _mur(va):                                    # un mur : il le longe, du côté qui rapproche
		var libre := Vector3.ZERO
		for a in [0.8, -0.8, 1.5, -1.5]: var w := va.rotated(Vector3.UP, a * sens); if not _mur(w): libre = w; break
		va = libre
	loin_t = loin_t + dt if etat in ["guette", "va"] and (dist > 7.0 or absf(h.y - global_position.y) > 1.6) else 0.0
	if loin_t > 2.2: loin_t = 0.0; if not maitre and (grand < 1.5 or resurgit): combat.rapprocher(self); return
	var p := global_position + va * dt; if etat == "lien": p = global_position.lerp(li_p, 1.0 - exp(-38.0 * dt))
	if maitre: var c := mo.sommet; var q := Vector2(p.x - c.x, p.z - c.z); q = q.normalized() * clampf(q.length(), 4.0, 5.8) if q.length() > 0.1 else Vector2(0, 4.0); p.x = c.x + q.x; p.z = c.z + q.y      # il reste sur l'anneau de pierre, jamais sous la vasque
	var s := j._rayon(p + Vector3.UP * 1.3, p + Vector3.DOWN * 2.2, 1); if s and (s.position as Vector3).y > Monde.MER - 0.2: y = lerpf(y, s.position.y, 1.0 - exp(-10.0 * dt)); global_position = Vector3(p.x, y, p.z)
	if tourne > 0.0: cap = lerp_angle(cap, atan2(dir.x, dir.z), 1.0 - exp(-tourne * dt))
	var pose := etat in ["chauffe", "fin", "veille", "genoux", "recoit", "debout", "part"]; var flotte := 0.0 if pose else 0.10 + 0.04 * sin(Time.get_ticks_msec() * 0.0021 + sens); corps.position.y = lerpf(corps.position.y, flotte, 1.0 - exp(-6.0 * dt)); corps.rotation.y = cap + tors; corps.rotation.x = 0.0 if voute <= 0.0 else voute * (1.0 - revenu); var fr := maxf(0.0, gel) if etat in ["touche", "brise"] else 0.0; corps.position.x = 0.055 * sin(Time.get_ticks_msec() * 0.11) * smoothstep(0.0, 0.10, fr)      # la victime tremble pendant l'arrêt
	if etat == "genoux" and t > 1.0: ap.seek(1.15 + 0.30 * sin(t * 1.3), true)
	elif etat == "trait": ap.seek(minf(t * 0.42, 0.42) if t < 1.0 else 0.47 + minf((t - 1.0) * 0.6, 0.5) + 0.5 * smoothstep(1.7, 2.1, t), true)
	elif etat == "doute" and t < 0.5 + patience: ap.seek(minf(t * 0.9, 0.43) + 0.006 * sin(t * 47.0) * smoothstep(0.4, 0.9, t), true)
	elif etat == "brise" and longue > 0.0:
		if t < longue - 0.55: ap.seek(minf(t * 2.0, 1.02) + 0.05 * sin(t * 1.7) * smoothstep(0.5, 1.0, t), true)
		else:
			if ap.current_animation != "e_garde": ap.play("e_garde", 0.5)
			ap.advance(dt)
	elif etat == "brise": ap.advance(dt * (1.0 if t < 0.20 else (0.06 if t < 2.0 else 0.8)))
	else: ap.advance(dt * (1.18 if colere and etat == "frappe" and geste != "e_souffle" else 1.0))
	eclair = maxf(0.0, eclair - dt * 10.0); chaud = lerpf(chaud, 1.0 if etat in ["fin", "recoit", "debout", "part"] else (0.10 if etat == "genoux" else smoothstep(0.0, 4.6, t) if etat == "chauffe" else 0.80 + 0.20 * sin(t * 13.0) if etat == "brise" else (1.0 - pv / pvm) * 0.75), 1.0 - exp(-5.0 * dt))
	var arme := smoothstep(0.10, 0.55, t) * smoothstep(0.80, 0.68, t) if etat == "frappe" else (0.75 * smoothstep(0.1, 0.5, t) * smoothstep(0.8 + patience, 0.4 + patience, t) if etat == "doute" else 0.0)
	_p("pied", global_position.y); _p("nait", smoothstep(0.0, 1.4, t) if etat == "nait" else 1.0); _p("chaleur", chaud); _p("eclair", eclair); _p("base", smoothstep(1.4, 0.3, t) if etat in ["fin", "recoit"] else (0.0 if etat in ["debout", "part"] else (lerpf(1.0, 0.30, smoothstep(0.2, 0.9, t)) if etat == "genoux" else 1.0)))
	if maitre: _masque_cede(dt)
	mk.set_shader_parameter("chaleur", chaud); _p("revenu", revenu); mk.set_shader_parameter("revenu", revenu); mk.set_shader_parameter("eclat", 0.9 + 5.0 * arme); mk.set_shader_parameter("iris_", Color("8fb8ff").lerp(Color("ff6a2a"), clampf(arme * 1.6 + chaud * 0.6, 0.0, 1.0)))
	_hampe(arme)
# ---- Le masque du Premier : quatre fentes, une par palier de chaleur ; la dernière laisse voir ce qu'il cachait
const PALIERS := [0.80, 0.55, 0.30, 0.12]
var fente := 0.0; var fente_n := 0; var sursaut := 0.0; var tombe: MeshInstance3D; var tombe_t := 9.0; var tombe_v := Vector3.ZERO; var halo: MeshInstance3D
func _masque_cede(dt: float) -> void:
	var n := 0; for s in PALIERS: if pv <= pvm * s: n += 1
	var fini := etat in ["genoux", "recoit", "debout", "part"]; if fini: n = 4
	if n < fente_n or etat == "debout" and fente_n < 4: fente_n = n; fente = n      # le combat recommence, ou la partie est reprise après lui
	elif n > fente_n and fente >= fente_n: fente_n += 1; sursaut = 1.0; _casse(fente_n)
	fente = move_toward(fente, fente_n, dt * 3.2); sursaut = move_toward(sursaut, 0.0, dt * 1.7); mk.set_shader_parameter("fente", fente); mk.set_shader_parameter("sursaut", sursaut)
	if halo == null: halo = MeshInstance3D.new(); halo.mesh = lueur.mesh; halo.material_override = mo.shader("lueur", {"teinte": Color("ff9a48"), "force": 0.0}); halo.cast_shadow = 0; halo.top_level = true; add_child(halo)
	var o := masque.global_transform * Vector3(0, -0.10, 0.16); var f: float = (0.0 if fente_n < 1 else [0.0, 0.0, 0.0, 0.06, 0.34][fente_n]) * (1.0 - revenu) + sursaut * 0.55; halo.visible = f > 0.01 and visible; halo.global_position = o + masque.global_basis.z.normalized() * 0.16; halo.scale = Vector3.ONE * (0.42 + 0.10 * fente_n + 0.7 * sursaut); (halo.material_override as ShaderMaterial).set_shader_parameter("force", f)
	if tombe and tombe.visible:                                            # l'éclat de bois tombe en tournant, touche la pierre, et s'efface
		tombe_t += dt; tombe_v.y -= 9.0 * dt; var p := tombe.global_position + tombe_v * dt; if p.y < global_position.y + 0.12: p.y = global_position.y + 0.12; tombe_v = Vector3(tombe_v.x * 0.4, absf(tombe_v.y) * 0.28, tombe_v.z * 0.4)
		tombe.global_position = p; tombe.rotate_object_local(Vector3(0.7, 0.2, 0.6).normalized(), dt * 7.0 * clampf(tombe_v.length() * 0.5, 0.0, 1.0)); (tombe.material_override as ShaderMaterial).set_shader_parameter("cache", smoothstep(1.6, 2.6, tombe_t)); tombe.visible = tombe_t < 2.6
func _casse(n: int) -> void:
	combat.masque_casse(self, masque.global_transform * Vector3(0, -0.10, 0.16), n)
	if n < 4: return
	if tombe == null: tombe = MeshInstance3D.new(); tombe.mesh = masque.mesh; tombe.material_override = mo.shader("masque_premier", {"mort": 1.0, "eclat": 0.0, "eclat_seul": 1.0}); tombe.cast_shadow = 0; tombe.top_level = true; add_child(tombe)
	tombe.global_transform = masque.global_transform; tombe.visible = true; tombe_t = 0.0; tombe_v = Vector3(sin(cap), 0, cos(cap)) * 1.5 + Vector3(cos(cap), 0, -sin(cap)) * 0.9 + Vector3.UP * 1.6
var cue := 0.42; var resurgit := false; var brise_d := 2.8      # l'éclat qui prévient ; un gardien choisit le sien
func _depart() -> float: return 3.1 + 1.7 * (grand - 1.0)
func _enchaine(_dist: float) -> bool: return false
func degats() -> float: return 1.0 if not maitre else (2.0 if colere else 1.5)
func _plie(_n: int, _f: float, _d: Vector3) -> bool: return false
var tors := 0.0; var fige := 0.46                                                          # à partir de là, il ne corrige plus son coup
func _elan(dist: float) -> Vector3: return Vector3(sin(cap), 0, cos(cap)) * minf(9.0, maxf(0.0, dist - 1.5 * grand) / 0.12)
func _atteint(v: Vector3, demi: float) -> bool: return v.length() < 2.75 + 1.9 * (grand - 1.0) and absf(wrapf(atan2(v.x, v.z) - cap, -PI, PI)) < demi and absf(j.global_position.y - global_position.y) < 1.3
func _hampe(arme: float) -> void:
	var gs := sq.global_transform; var md := gs * sq.get_bone_global_pose(sq.find_bone("hand_r")) * Vector3(0, 0.09, 0); var mg := gs * sq.get_bone_global_pose(sq.find_bone("hand_l")) * Vector3(0, 0.09, 0); if etat in ["fin", "recoit", "debout", "part"]: hampe.visible = false; return
	if etat == "chauffe":                                                  # son arme repose dans l'herbe, à côté de lui
		var ba := Basis(Vector3.UP, cap); hampe.global_transform = hampe.global_transform.interpolate_with(Transform3D(ba * Basis(Vector3.RIGHT, PI * 0.5), global_position + ba * Vector3(-0.62, 0.05, -1.0)), 0.12); lueur.visible = false; return
	var ax := (mg - md).normalized(); var haut := Vector3.UP if absf(ax.y) < 0.92 else Vector3(sin(cap), 0, cos(cap)); var bx := (haut - ax * haut.dot(ax)).normalized(); var k := 0.62; if etat not in ["frappe", "touche", "brise"]: k = clampf((md.y - global_position.y) / (maxf(0.2, ax.y) * grand), 0.5, 0.95)
	hampe.global_transform = Transform3D(Basis(bx, ax, bx.cross(ax)) * Basis.from_scale(Vector3.ONE * (grand if grand > 1.5 else 1.0)), md - ax * k * grand); hampe.visible = (etat != "nait" or t > 0.9) and (etat != "genoux" or t < 0.35)
	if etat == "brise" and longue > 0.0:                                     # la hampe lui échappe, roule à côté, et revient dans sa main quand il se relève
		var w := smoothstep(0.05, 0.42, t) * smoothstep(longue, longue - 0.45, t); var de := Vector3(sin(cap), 0, cos(cap)); var ct := Vector3(cos(cap), 0, -sin(cap)); var g := grand if grand > 1.5 else 1.0
		var ay := (ct * 0.75 + de * 0.66).normalized(); var so := Basis(Vector3.UP, ay, Vector3.UP.cross(ay)).orthonormalized(); var h := hampe.global_transform; var o2 := global_position + (de * 0.75 - ct * 0.55) * g + Vector3.UP * (0.07 * g + 1.1 * g * sin(PI * minf(t / 0.42, 1.0)) * (1.0 - smoothstep(0.42, 0.5, t)))
		hampe.global_transform = Transform3D(Basis(h.basis.orthonormalized().get_rotation_quaternion().slerp(so.get_rotation_quaternion(), w)) * Basis.from_scale(Vector3.ONE * g), h.origin.lerp(o2, w))
	lueur.visible = arme > 0.02; lueur.global_position = md + ax * (Tenue.LONG - k - 0.1) * grand; ml.set_shader_parameter("force", arme * 1.5)
