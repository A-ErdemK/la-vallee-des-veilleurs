class_name Sonneuse extends Eteint
## Elle sonnait les heures pour ceux qui étaient dehors. Personne n'est rentré, elle n'a pas arrêté. Une géante qui porte sa cloche et se bat avec le battant : chaque coup de glas court au sol, et l'on passe par-dessus en mesure.
const PERIODE := 0.86                                                    # le temps d'un coup de glas à l'autre : on le saute comme on marche
var robe: MeshInstance3D; var bronze: ShaderMaterial; var petites: Array[Node3D] = []; var ondes: Array[MeshInstance3D] = []; var ages: Array[float] = [9.0, 9.0, 9.0]; var vues: Array[bool] = [true, true, true]; var io := 0; var coups := 0; var prochain := 0.0; var leve_ := false; var fil := 0; var fele := 0.0; var fele_but := 0.0; var chant := 0.0; var venue := false; var bal := 0.0; var tic := false; var juste := 0; var cible := Vector3.INF; var portee := 4.0; const ZONE := 1.45
func preparer(c: Node, i: int) -> void:
	grand = 2.3; lent = 0.80; pvm = 26.0; pv = pvm; super(c, i); scale = Vector3.ONE * grand
	bronze = mo.shader("bronze"); var b2 := mo.shader("bronze", {"frise": 0.0, "graine": 4.0}); var fer := mo.shader("bronze", {"frise": 0.0, "graine": 9.0}); autres = [bronze, b2, fer]
	for n in ["Head", "pelvis", "neck_01"]:                                # ni chapeau de paille ni robe de laine : elle est vêtue de sa cloche
		for at in sq.get_children(): if at is BoneAttachment3D and at.bone_name == n: for p in at.get_children(): if p != masque and (n != "neck_01" or p.get_index() == 1): p.visible = false
	var cloche := j._tour([[0.060, 0.42], [0.150, 0.412], [0.212, 0.380], [0.246, 0.310], [0.262, 0.200], [0.274, 0.080], [0.290, -0.060], [0.312, -0.220], [0.350, -0.380], [0.418, -0.520], [0.522, -0.640], [0.640, -0.720], [0.700, -0.775], [0.694, -0.830], [0.640, -0.835], [0.560, -0.750], [0.430, -0.600]], 56)
	var casque := j._tour([[0.020, 0.330], [0.062, 0.325], [0.096, 0.295], [0.114, 0.235], [0.124, 0.160], [0.142, 0.085], [0.178, 0.015], [0.238, -0.045], [0.300, -0.082], [0.312, -0.104], [0.296, -0.108], [0.220, -0.060], [0.150, 0.020]], 40)
	robe = _pose("pelvis", cloche, bronze, Vector3(0, 0.02, 0.0), 0.0); _pose("Head", casque, b2, Vector3(0, 0.235, 0.0), -0.12)
	_pose("Head", _voile(1.86, 0.20, 0.40, -0.80, 0.030), mb, Vector3(0, 0.20, 0.0), -0.26); _pose("Head", _voile(1.25, 0.215, 0.47, -1.12, 0.045), mb, Vector3(0, 0.20, -0.02), -0.34)      # un voile de deuil, ouvert sur le masque
	for c_: String in ["l", "r"]: _manche("upperarm_" + c_, "lowerarm_" + c_, 0.085, 0.125, 1.05); _manche("lowerarm_" + c_, "hand_" + c_, 0.095, 0.205, 1.12)
	var anse := PackedVector3Array(); var ra := PackedFloat32Array(); for k in 25: var u := k / 24.0; var a := lerpf(-PI * 0.5, PI * 1.35, u); var r := lerpf(0.105, 0.045, u); anse.append(Vector3(cos(a) * r, 0.085 + sin(a) * r, 0)); ra.append(0.022 * (1.0 - 0.75 * u))
	_pose("Head", Tenue.tube(anse, ra, 1.0, 8), b2, Vector3(0.0, 0.565, -0.04), -0.12)      # l'anse de la cloche est une crosse
	var joug := PackedVector3Array(); var rj := PackedFloat32Array(); for k in 21: var u := k / 10.0 - 1.0; joug.append(Vector3(u * 0.66, 0.075 * u * u + 0.05 * absf(u), 0)); rj.append(0.040 - 0.018 * absf(u))
	_pose("neck_01", Tenue.tube(joug, rj, 0.8, 8), fer, Vector3(0, 0.035, -0.12), 0.0)      # le joug où pendait la grande cloche
	var pc := j._tour([[0.012, 0.0], [0.030, -0.004], [0.044, -0.030], [0.050, -0.080], [0.062, -0.125], [0.086, -0.160], [0.082, -0.168], [0.052, -0.130]], 20)
	for s in [-1.0, 1.0]:
		for k in 2: var p := _pose("neck_01", pc, b2, Vector3(s * (0.60 - 0.20 * k), 0.10 - 0.055 * k, -0.12), 0.0); p.scale = Vector3.ONE * (1.0 - 0.25 * k); petites.append(p); p.set_meta("t", p.transform)
	for x in hampe.get_children(): x.visible = false
	var ch := func(me: Mesh, ma_: Material, o := Vector3.ZERO) -> void: var p := MeshInstance3D.new(); p.mesh = me; p.material_override = ma_; p.position = o; hampe.add_child(p)
	ch.call(j._tour([[0.032, Tenue.LONG - 0.30], [0.022, 1.20], [0.019, 0.60], [0.022, 0.05], [0.034, 0.0], [0.030, -0.08], [0.0, -0.10]], 12), fer)      # le battant : la tige, puis la masse qui faisait chanter le bronze
	ch.call(j._tour([[0.0, 0.275], [0.030, 0.27], [0.056, 0.23], [0.052, 0.17], [0.080, 0.145], [0.130, 0.09], [0.158, 0.0], [0.156, -0.10], [0.124, -0.21], [0.070, -0.30], [0.032, -0.36]], 26), b2, Vector3(0, Tenue.LONG, 0))
	for y in [0.55, 0.95, 1.35]: ch.call(j._tour([[0.022, 0.05], [0.036, 0.03], [0.036, -0.03], [0.022, -0.05]], 12), b2, Vector3(0, y, 0))
	for k in 3: var o := MeshInstance3D.new(); o.mesh = combat.vague.mesh; o.material_override = mo.shader("vague", {"graine": k * 3.0}); o.cast_shadow = 0; o.visible = false; o.top_level = true; add_child(o); ondes.append(o)
	_p("taille", grand); mb.set_shader_parameter("lisere", 0.55)
func _voile(ouv: float, r0: float, r1: float, bas: float, pli: float) -> ArrayMesh:      # un pan de tissu en arc derrière la tête, plis qui s'ouvrent vers le bas, ourlet déchiré
	return Tenue._grille(44, 12, func(u: float, v: float) -> Vector3:
		var a := PI - (u * 2.0 - 1.0) * ouv; var r := lerpf(r0, r1, pow(v, 0.8)) * (1.0 + pli * 3.0 * v * sin(a * 13.0 + 0.8 * sin(a * 5.0))); var y := bas * v * (1.0 + 0.10 * sin(a * 7.0) * v + 0.05 * sin(a * 23.0) * v) * (0.72 + 0.28 * cos((u * 2.0 - 1.0) * 1.4))
		return Vector3(sin(a) * r, y, cos(a) * r - 0.05 * v))
func _manche(os: String, bout: String, r0: float, r1: float, k: float) -> void:
	var a := sq.get_bone_global_rest(sq.find_bone(os)); var d := sq.get_bone_global_rest(sq.find_bone(bout)).origin - a.origin; var l := d.length() * k; var h := -d.normalized(); var x := h.cross(Vector3.FORWARD if absf(h.z) < 0.9 else Vector3.RIGHT).normalized()
	var b := BoneAttachment3D.new(); sq.add_child(b); b.bone_name = os; var p := MeshInstance3D.new(); p.mesh = j._tour([[r0 * 0.8, 0.05], [r0, 0.0], [lerpf(r0, r1, 0.35), -l * 0.45], [r1, -l], [r1 * 0.96, -l - 0.01], [r0 * 0.7, -l * 0.4]], 22, 0.06, 5.0); p.material_override = mb; p.transform = a.affine_inverse() * Transform3D(Basis(x, h, x.cross(h)), a.origin); b.add_child(p)
func _pendre() -> void:                                                   # une cloche pend droit, même quand celle qui la porte se penche
	var o := sq.global_transform * sq.get_bone_global_pose(sq.find_bone("pelvis")); var q := o.basis.get_rotation_quaternion() * (sq.get_bone_global_rest(sq.find_bone("pelvis")).basis.inverse() * Basis(Vector3.RIGHT, 0.0)).get_rotation_quaternion()
	var droit := Quaternion(Vector3.UP, cap); var s := 0.45 + 0.35 * bal * sin(Time.get_ticks_msec() * 0.006); robe.global_transform = Transform3D(Basis(droit.slerp(q, clampf(s * 0.6, 0.05, 0.6))) * Basis.from_scale(Vector3.ONE * grand), o.origin + Vector3.UP * 0.02 * grand)
func milieu() -> Vector3: return global_position + Vector3.UP * 2.3
func vivant() -> bool: return super() and etat not in ["felure", "arrive"]
func ranger() -> void:
	super(); coups = 0; j.geant_but = 0.0; for k in ondes.size(): ages[k] = 9.0; ondes[k].visible = false
func attaquer() -> void:
	fil += 1; suite = false
	if fil % 3 == 1 or randf() < 0.18: _glas((3 if fil > 3 else 2) if colere else (1 if fil < 3 else 2)); return
	super()
func _glas(n: int) -> void:                                               # l'heure sonne : autant de vagues que de coups
	etat = "glas"; t = 0.0; tic = true; juste = 0; coups = n; prochain = 0.95; leve_ = true; geste = "e_souffle"; ap.stop(); ap.play("e_souffle", 0.14); combat.jeu.so.jouer("inspire", 0.8, 0.7, 0.0)
	if not combat.jeu.vus.has("glas_dit"): combat.jeu.vus["glas_dit"] = true; combat.jeu.ui.conseiller(["#saute", "sauter chaque coup de glas, en mesure"], 5.0)
func toucher(n: int, d: Vector3) -> void:
	if etat in ["felure", "arrive"]: return
	combat.jeu.so.jouer("dong", 0.55 if n < 3 else 0.9, [1.0, 0.89, 1.19][randi() % 3] * (0.94 if colere else 1.0), 0.0); bal = 1.0; chant = maxf(chant, 0.5); super(n, d); recul *= 0.22
	if not colere and vivant() and pv <= pvm * 0.5: _feler()
func _feler() -> void:                                                    # le bronze cède : sa voix se casse, et l'on voit qu'il y avait du feu dedans
	colere = true; combat.rendre(self); combat.jeton = self; etat = "felure"; t = 0.0; leve_ = true; fele_but = 1.0; geste = ""; ap.stop(); ap.play("e_souffle", 0.2); fil = 0; var s: Sons = combat.jeu.so
	s.taire(0.2); s.jouer("felure", 1.4, 1.0, 0.0); s.effacer(14.0, 2.4); combat.jeu._impact(milieu()); combat._geler(0.16); j.secousse = maxf(j.secousse, 1.0); Touches.vibrer(0.8, 1.0, 0.7); combat._gerbe(milieu(), Vector3.UP)
	if combat.jeu.opt.get("eclats", true): var v := (j.global_position - global_position) * Vector3(1, 0, 1); v = v.normalized() if v.length() > 0.1 else Vector3.BACK; combat.duel.plan(global_position + v * 4.6 + v.cross(Vector3.UP) * 1.3 + Vector3.UP * 0.7, global_position + Vector3.UP * 2.5, 52.0, 2.3)
	get_tree().create_timer(1.5, false).timeout.connect(func() -> void: if etat != "loin": combat.jeu.ui.dire("« Écoute. C'est l'heure où l'on oublie. »", 3.4))
func _onde() -> void:
	var o := ondes[io]; ages[io] = 0.0; vues[io] = false; io = (io + 1) % 3; o.global_position = global_position + Vector3.UP * 0.42; o.visible = true; chant = 1.0; bal = 1.0
	combat._ronde(global_position, 5.5); combat.jeu.so.jouer("glas", 1.15, 1.0 if not colere else 0.944, 0.0); combat.jeu.so.jouer("frappe_sol", 0.8, 0.7); j.secousse = maxf(j.secousse, 0.55); Touches.vibrer(0.4, 1.0, 0.22)
# ---- Le coup vertical : l'ombre du battant dit où il tombe, et il tombe là
func _elan(dist: float) -> Vector3:
	if geste != "e_coup" or cible == Vector3.INF: return super(dist)
	var d := cible - Vector3(sin(cap), 0, cos(cap)) * portee - global_position; d.y = 0.0; return (d / maxf(0.02, 0.655 - t)).limit_length(15.0)
func _atteint(v: Vector3, demi: float) -> bool:                           # touché : sous la masse, ou sous la tige
	if geste != "e_coup" or cible == Vector3.INF: return super(v, demi)
	var q := j.global_position - cible; var di := Vector3(sin(cap), 0, cos(cap)); var z := q.dot(di); var x := absf(q.dot(di.cross(Vector3.UP)))
	return absf(q.y) < 1.4 and (Vector2(x, z).length() < ZONE + 0.10 or x < 0.55 and z < 0.0 and z > -portee)
func _hampe(arme: float) -> void:                                         # au choc, la masse est vraiment posée sur son ombre
	super(arme); if etat != "frappe" or geste != "e_coup" or cible == Vector3.INF: return
	var w := smoothstep(0.575, 0.625, t) * smoothstep(1.60, 1.25, t); if w <= 0.0: return
	var md := sq.global_transform * sq.get_bone_global_pose(sq.find_bone("hand_r")) * Vector3(0, 0.09, 0); var a := hampe.global_basis.y.normalized(); var but := cible + Vector3.UP * 0.32 - md; var n := a.slerp(but.normalized(), w).normalized()
	var k := lerpf(0.62, clampf(Tenue.LONG - but.length() / grand, 0.15, 1.2), w); var bx := (Vector3.UP - n * n.y).normalized(); hampe.global_transform = Transform3D(Basis(bx, n, bx.cross(n)) * Basis.from_scale(Vector3.ONE * grand), md - n * k * grand)
func _viser_coup() -> void:
	if t < fige or cible == Vector3.INF:                                   # tant que l'arme monte, l'ombre suit le veilleur ; puis elle ne bouge plus
		var v := j.global_position - global_position; v.y = 0.0; var d := clampf(v.length(), portee - 0.9, portee + 1.9); cible = combat.marques.sol(global_position + Vector3(sin(cap), 0, cos(cap)) * d)
	combat.marques.annoncer(cible, Vector3(sin(cap), 0, cos(cap)), global_position, clampf(t / 0.67, 0.0, 1.0), smoothstep(fige, fige + 0.07, t), ZONE, portee)
func frapper_sol() -> void:                                               # appelé au choc par le chef d'orchestre
	if cible != Vector3.INF: combat.jeu.so.jouer("fracture", 0.9, 1.0, 0.03); combat.marques.fendre(cible, Vector3(sin(cap), 0, cos(cap)), global_position)
func avancer(dt: float) -> void:
	var coup := etat == "frappe" and geste == "e_coup"; lent = 0.74 if coup else 0.80; fige = 0.33 if coup else 0.46
	tors = move_toward(tors, -0.57 * smoothstep(0.05, 0.50, t) if coup and t < 1.25 else 0.0, dt * 2.2)      # elle s'enroule sur elle-même : la masse retombe droit devant
	if coup and not fait: _viser_coup()
	elif not coup: cible = Vector3.INF
	for k in 3:
		if ages[k] > 1.0: ondes[k].visible = false; continue
		ages[k] += dt / 1.35; var r := lerpf(1.2, 13.0, ages[k]); var mv: ShaderMaterial = ondes[k].material_override; ondes[k].scale = Vector3(r, 1.0, r); mv.set_shader_parameter("age", ages[k]); mv.set_shader_parameter("tour", 14.0 + r * 5.0)
		var v := j.global_position - ondes[k].global_position; v.y = 0.0
		if not vues[k] and vivant() and absf(v.length() - r) < 0.5 and j.global_position.y - mo.sous(j.global_position) < 0.42: vues[k] = true; combat.blesser(self)
		elif not vues[k] and vivant() and r > v.length() + 0.5: vues[k] = true; combat.jeu.so.jouer("grelot", 0.8, [1.0, 1.122, 1.335][mini(juste, 2)], 0.0); juste += 1; combat.formes.gagner(0.25)      # passée par-dessus : une note de plus, un peu de souffle
	if etat == "glas" and gel <= 0.0:
		if leve_ and tic and t > 0.09: tic = false; combat.jeu.so.jouer("dong", 0.5, 1.5, 0.0); bal = 0.8
		if coups > 0 and not leve_ and t > prochain - 0.50: leve_ = true; ap.stop(); ap.play("e_souffle", 0.16); ap.seek(0.45)
		if coups > 0 and t >= prochain: coups -= 1; leve_ = false; prochain += PERIODE; _onde()
		elif coups == 0 and t > prochain + 0.35: combat.rendre(self); etat = "guette"; t = 0.0; geste = ""; repos = randf_range(1.2, 2.0); ap.play("e_garde", 0.35)
	elif etat == "felure":
		if leve_ and t > 0.94: leve_ = false; _onde(); vues = [true, true, true]      # le coup part, mais celui-là n'est que pour l'œil
		if t > 2.5: combat.rendre(self); etat = "guette"; t = 0.0; repos = 0.4; ap.play("e_garde", 0.35)
	j.geant_but = 1.0 if visible and etat not in ["loin", "fin"] and j.global_position.distance_to(global_position) < 18.0 else 0.0      # la caméra recule et monte : on doit voir son bras se lever
	super(dt); fele = move_toward(fele, 0.0 if etat == "fin" and t > 2.0 else fele_but * (0.55 if etat == "felure" and t < 0.5 else 1.0), dt * 2.6); chant = move_toward(chant, 0.0, dt * 1.6); bal = move_toward(bal, 0.12, dt * 0.45); bronze.set_shader_parameter("felure", fele); bronze.set_shader_parameter("chant", chant)
	_pendre()
	for k in petites.size(): var p := petites[k]; p.transform = (p.get_meta("t") as Transform3D) * Transform3D(Basis(Vector3.BACK, bal * 0.55 * sin(Time.get_ticks_msec() * 0.009 + k * 0.7)) * Basis(Vector3.RIGHT, bal * 0.3 * sin(Time.get_ticks_msec() * 0.007 + k)), Vector3.ZERO)
# ---- Elle vient : trois coups de cloche, et à chaque coup elle est plus près
func arriver(p: Vector3) -> void:
	var jeu: Node = combat.jeu; var premiere := not venue; var court: bool = venue or not jeu.opt.get("eclats", true); venue = true; var v := (p - j.global_position) * Vector3(1, 0, 1); var l := v.length(); v = v.normalized(); naitre(p); etat = "arrive"; t = 0.0; visible = false; _p("nait", 1.0); fumee.emitting = false; j.regard = v; j.arme = 6.0; jeu.ui._cons += 1; jeu.ui.fondu(jeu.ui.conseil, 0.0, 0.3); jeu.so.effacer(18.0, 4.4)
	if not court:
		j.actif = false; j.velocity = Vector3.ZERO; j.lacet = atan2(-v.x, -v.z); var c := v.cross(Vector3.UP); combat.duel.plan(j.global_position - v * 3.3 + c * 1.15 + Vector3.UP * 0.85, j.global_position + v * l + Vector3.UP * 2.35, 50.0, 4.7)
		await get_tree().create_timer(0.55, false).timeout
		for k in 2:
			if etat != "arrive": return                                       # rangée entre-temps (combats coupés pendant la pause)
			_paraitre(_loin(v, [26.0, 14.0][k]), v); jeu.so.jouer("glas", [0.55, 0.85][k], 1.0, 0.0); j.secousse = maxf(j.secousse, 0.12 + 0.2 * k); await get_tree().create_timer(1.25, false).timeout
	if etat != "arrive": return
	_paraitre(p, v, true); jeu.so.jouer("glas", 1.4, 1.0, 0.0); jeu.so.jouer("frappe_sol", 1.0, 0.6); jeu._impact(milieu()); combat._ronde(p, 6.0); j.secousse = maxf(j.secousse, 0.8); Touches.vibrer(0.6, 1.0, 0.5); fumee.restart(); fumee.emitting = true
	if premiere:                                                            # son nom sort du dernier coup de cloche, et elle le coupe en deux
		var oe := p - v * 6.4 + Vector3.UP * 0.75; oe.y = maxf(oe.y, mo.sous(oe + Vector3.UP * 5.0) + 0.45); if not court: combat.duel.plan(oe, p + Vector3.UP * 2.35, 55.0, 2.75)
		Enseigne.poser(combat, p + v * 1.7 + Vector3.UP * 2.55, oe, "LA", "SONN", "EUSE", 12.6, 2.7, 2.1); jeu.ui.surnom("Celle qui sonnait les heures", 1.6)
	await get_tree().create_timer(2.75 if premiere else 1.2, false).timeout
	if etat != "arrive": return
	etat = "guette"; t = 0.0; repos = 0.8; fil = 0; await get_tree().create_timer(1.7, false).timeout
	if vivant() and not colere: jeu.ui.dire("« J'ai sonné toutes les heures. Personne n'est rentré. »", 4.0); await get_tree().create_timer(4.5, false).timeout; if vivant() and not colere: combat._conseils()
func _loin(v: Vector3, d: float) -> Vector3:                              # là où on la voit : pas dans la falaise, pas au fond du ravin (elle pend alors dans l'air, comme à un clocher absent)
	var h := j.global_position.y; var p := j.global_position + v * d
	while d > 9.0 and mo.sous(p + Vector3.UP * 30.0) > h + 2.6: d -= 1.5; p = j.global_position + v * d
	p.y = clampf(mo.sous(p + Vector3.UP * 6.0), h - 0.6, h + 3.0); return p
func _paraitre(p: Vector3, v: Vector3, pose := false) -> void:
	if pose: p.y = mo.sous(p + Vector3.UP * 6.0)
	global_position = p; y = p.y; cap = atan2(-v.x, -v.z); visible = true; chant = 1.0; bal = 1.0; ap.stop(); ap.play("e_souffle"); ap.seek(0.96, true)
func adieu() -> void:                                                     # elle a entendu répondre : elle peut s'arrêter
	var jeu: Node = combat.jeu; fele_but = 0.0; await get_tree().create_timer(1.6, false).timeout; jeu.ui.dire("« Tu as répondu. Quelqu'un écoutait, alors. »", 3.4)
	await get_tree().create_timer(4.0, false).timeout; jeu.so.jouer("grelot", 1.0, 1.0, 0.0); jeu.grelot = true; jeu.ui.forme("", "Le grelot", "Il tinte près de ce qui est caché"); jeu._sauver(); await get_tree().create_timer(3.4, false).timeout; jeu.ui.dire("« Garde-le. Il sait trouver ce qu'on a perdu. »", 3.6)
