class_name Souvenirs extends Node3D
## Quand un feu brûle à nouveau, ceux qui l'ont gardé reviennent un instant, faits de sa lumière. Aucun texte : on regarde.
# [geste, à droite, vers l'arrière, tourné de (0 = vers le feu), taille, départ]
const SCENES := [
	[["Sitting_Talking", -0.8, 0.0, 0.5, 1.0, 0.0], ["Idle_Lantern", 0.9, -0.5, -1.3, 1.04, 0.4]],
	[["Idle_Rail_Call", 0.0, 0.3, PI, 1.0, 0.0], ["Sitting_Idle", 1.3, 0.2, 2.6, 0.72, 0.5]],
	[["horizon", -0.5, 0.2, PI - 0.3, 1.05, 0.0], ["Idle_Talking", 0.6, 0.0, PI + 0.5, 0.66, 1.0]],
	[["Sitting_Talking", -1.5, 0.3, 0.5, 1.0, 0.7], ["danse", 0.0, -0.9, 0.0, 0.94, 0.0], ["Sitting_Idle", 1.5, 0.3, -0.5, 1.05, 0.3]],
	[["Fixing_Kneeling", -0.75, 0.0, -1.57, 1.0, 0.0], ["Spell_Simple_Idle", 0.95, 0.1, 1.57, 1.0, 0.0]]]
var jeu: Node; var mo: Monde; var gens: Array[Dictionary] = []; var ancre: Array[Transform3D] = []; var actif := -1; var epilogue := false; var t := 0.0; var vie := 0.0; var pret_ := [true, true, true, true, true]; var depuis := [0.0, 0.0, 0.0, 0.0, 0.0]
var sols: Array = []; var lampion := Node3D.new(); var lu := OmniLight3D.new(); var poussiere := GPUParticles3D.new(); var mats: Array[ShaderMaterial] = []; var fonds: Array[ShaderMaterial] = []; var voix := AudioStreamPlayer3D.new()

func preparer(m: Monde) -> void:
	mo = m; process_mode = Node.PROCESS_MODE_PAUSABLE; physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; var j: Joueur = jeu.j
	var chapeau := j._tour([[0.005, 0.20], [0.07, 0.165], [0.125, 0.085], [0.15, 0.03], [0.30, -0.012], [0.43, -0.055]], 32, 0.012, 5.0, 0.10); var robe := j._tour([[0.165, 0.13], [0.178, 0.04], [0.205, -0.06], [0.245, -0.20], [0.275, -0.36]], 36, 0.075, 9.0); var poncho := j._tour([[0.085, 0.10], [0.125, 0.075], [0.205, 0.0], [0.262, -0.10], [0.285, -0.24], [0.305, -0.40], [0.315, -0.47]], 40, 0.075, 6.0); var col := j._tour([[0.10, 0.135], [0.135, 0.11], [0.15, 0.06], [0.175, 0.01], [0.165, -0.045]], 28, 0.075, 5.0, 0.55)
	for i in 3:
		var c: Node3D = load("res://modeles/heros/corps.glb").instantiate(); add_child(c); var sq: Skeleton3D = c.find_children("*", "Skeleton3D", true, false)[0]; var mi: MeshInstance3D = c.find_children("*", "MeshInstance3D", true, false)[0]; mi.mesh = load("res://modeles/heros/corps_colore.res")
		var ma := m.shader("fond_souvenir", {"graine_": i}); var md := m.shader("souvenir", {"graine": float(i) * 3.7}); ma.next_pass = md; ma.render_priority = 2; md.render_priority = 3; mats.append(md); fonds.append(ma); var me := m.shader("ombre_encre", {"relief": m.tex_relief, "taille": m.TAILLE}); md.next_pass = me; encres.append(me); mi.extra_cull_margin = 7.0; mi.material_override = ma; mi.cast_shadow = 0
		var ap := AnimationPlayer.new(); sq.get_parent().add_child(ap); ap.root_node = NodePath(".."); ap.add_animation_library("", load("res://modeles/heros/anims.res")); ap.playback_default_blend_time = 0.0; ap.animation_finished.connect(func(n: StringName) -> void: ap.play(n, 0.35))
		if i == 0: for n in ["Sitting_Talking", "Idle_Talking", "Spell_Simple_Idle", "Sitting_Idle", "danse", "Idle_Lantern"]: ap.get_animation(n).loop_mode = Animation.LOOP_LINEAR
		for x in [["Head", chapeau, Vector3(0, 0.195, 0.01)], ["pelvis", robe, Vector3.ZERO], ["neck_01", poncho, Vector3(0, -0.01, 0.01)], ["neck_01", col, Vector3(0, 0, 0.01)]]:
			var b := BoneAttachment3D.new(); sq.add_child(b); b.bone_name = x[0]; var re := sq.get_bone_global_rest(sq.find_bone(x[0])); var p := MeshInstance3D.new(); p.mesh = x[1]; p.material_override = ma; p.cast_shadow = 0; p.extra_cull_margin = 7.0; p.transform = re.affine_inverse() * Transform3D(Basis(Vector3.RIGHT, -0.1 if x[0] == "Head" else 0.0), re.origin + x[2]); b.add_child(p)
		c.visible = false; gens.append({"c": c, "ap": ap, "sq": sq})
	# le lampion que l'on confie au ciel
	add_child(lampion); lampion.visible = false; var pa := MeshInstance3D.new(); pa.mesh = j._tour([[0.10, 0.0], [0.19, 0.10], [0.24, 0.28], [0.22, 0.44], [0.12, 0.54], [0.0, 0.57]], 20, 0.03, 6.0); pa.material_override = m.shader("lampion"); pa.cast_shadow = 0; lampion.add_child(pa)
	var q := QuadMesh.new(); q.size = Vector2(2.2, 2.2); var ha := MeshInstance3D.new(); ha.mesh = q; ha.position.y = 0.28; ha.material_override = m.shader("lueur", {"teinte": Color("ff9c48"), "force": 0.7}); ha.cast_shadow = 0; lampion.add_child(ha)
	lu.light_color = Color("ffa04a"); lu.omni_range = 7.0; lu.shadow_enabled = false; lu.visible = false; add_child(lu); voix.bus = "Effets"; voix.unit_size = 9.0; voix.max_distance = 50.0; add_child(voix)
	var pp := ParticleProcessMaterial.new(); pp.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX; pp.emission_box_extents = Vector3(1.6, 0.8, 0.7); pp.direction = Vector3.UP; pp.spread = 14.0; pp.initial_velocity_min = 0.3; pp.initial_velocity_max = 1.1; pp.gravity = Vector3(0.15, 0.35, 0); pp.scale_min = 0.05; pp.scale_max = 0.16; var cu := Curve.new(); cu.add_point(Vector2(0, 0)); cu.add_point(Vector2(0.2, 1)); cu.add_point(Vector2(1, 0)); var ct := CurveTexture.new(); ct.curve = cu; pp.scale_curve = ct
	var q1 := QuadMesh.new(); q1.size = Vector2.ONE; poussiere.process_material = pp; poussiere.draw_pass_1 = q1; poussiere.material_override = m.shader("trainee_luret"); poussiere.amount = 40; poussiere.lifetime = 2.6; poussiere.emitting = false; poussiere.fixed_fps = 30; poussiere.cast_shadow = 0; add_child(poussiere)
	await get_tree().physics_frame; await get_tree().physics_frame; await get_tree().physics_frame
	for i in 5: ancre.append(_place(i))
	var billot := j._tour([[0.0, 0.0], [0.215, 0.0], [0.20, 0.10], [0.19, 0.30], [0.205, 0.43], [0.19, 0.445], [0.0, 0.45]], 14, 0.04, 5.0); var bois := m.shader("etoffe", {"teinte": Color("8a5f42"), "genre": 0, "tours": 6.0}); var forme := CylinderShape3D.new(); forme.radius = 0.2; forme.height = 0.45
	for i in 5: sols.append(range(SCENES[i].size()).map(func(k: int) -> Vector3: return _pied(i, k)))
	for i in 5:                                                          # leurs sièges, eux, sont restés
		for k in SCENES[i].size():
			var s: Array = SCENES[i][k]; if not String(s[0]).begins_with("Sitting"): continue
			var q2 := _pied(i, k); var b2 := Basis(Vector3.UP, ancre[i].basis.get_euler().y + float(s[3])); q2 -= b2 * Vector3(0, 0, RECUL) * float(s[4]); var n := MeshInstance3D.new(); n.mesh = billot; n.material_override = bois; add_child(n); n.global_transform = Transform3D(b2.scaled(Vector3(1.0, float(s[4]) * 1.0, 1.0)), q2); mo.bloc(forme, Transform3D(Basis(), q2 + Vector3.UP * 0.22))
const RECUL := 0.33
func _pied(i: int, k: int) -> Vector3:
	var s: Array = SCENES[i][k]; var p := ancre[i] * Vector3(-float(s[1]), 0, -float(s[2])); var r := (jeu.j as Joueur)._rayon(p + Vector3.UP * 1.9, p - Vector3.UP * 2.5, 1); if r: p.y = r.position.y
	return p
func _place(i: int) -> Transform3D:                                        # cherche autour du feu un endroit plat et dégagé, face à la vue
	var f: Vector3 = jeu.feux[i].global_position - Vector3.UP * 0.7; var mieux := Transform3D(Basis(), f + Vector3(0, 0, 4)); var note := 1e9; var j: Joueur = jeu.j
	for k in 36:
		for r in [3.7, 4.4]:
			var a := k * TAU / 36.0; var d := Vector3(sin(a), 0, cos(a)); var b := Basis(Vector3.UP, a + PI); var c: Vector3 = f + d * float(r); var n := absf(float(r) - 4.0) * 0.2
			for g in SCENES[i]:
				var p := c + b * Vector3(-float(g[1]), 0, -float(g[2])); var s := j._rayon(p + Vector3.UP * 1.9, p - Vector3.UP * 2.5)
				if not s: n += 4.0; continue
				n += absf(s.position.y - f.y) * 5.0
				for e in 6: var v := Vector3(sin(e * PI / 3.0), 0, cos(e * PI / 3.0)); if j._rayon(s.position + Vector3.UP * 0.9, s.position + Vector3.UP * 0.9 + v * 0.75): n += 1.2
			if i in [1, 2]: n += 0.6 * absf(wrapf(a - (-0.6 if i == 1 else PI), -PI, PI))                       # face au lac, face aux neiges
			for c2 in Monde.CHEMINS: for pt in c2: if Vector2(pt[0], pt[1]).distance_to(Vector2(c.x, c.z)) < 2.2: n += 0.8
			if n < note: note = n; mieux = Transform3D(b, c)
	return mieux
var encres: Array[ShaderMaterial] = []; var encre := 0.0; var trous := PackedVector4Array(); var der_pas := Vector3.INF; const RESTE := 26.0      # l'ombre d'encre survit à celui qui la porte
func _ombres(dt: float, dur: float, loin: bool) -> void:
	encre = move_toward(encre, 0.0 if jeu.fini or loin or t > dur + RESTE or t < 0.8 else 1.0, dt / (0.4 if jeu.fini and loin else (3.2 if t < dur else 4.5))); var h: Vector3 = jeu.j.global_position; var foyer: Vector3 = jeu.feux[actif].global_position
	for k in trous.size(): trous[k].z = minf(trous[k].z + dt * 1.1, 0.62); trous[k].w = maxf(0.02, trous[k].w - dt * 0.55)      # la braise ronge l'encre autour du pas, puis s'éteint
	var dessus := false
	if encre > 0.5 and h.y < foyer.y + 1.5:
		for k in SCENES[actif].size():
			var q := sols[actif][k] as Vector3; var d := Vector2(q.x - foyer.x, q.z - foyer.z).normalized(); var v := Vector2(h.x - q.x, h.z - q.z); var u := v.dot(d); if u > -0.2 and u < 4.4 and absf(v.cross(d)) < 0.55 + 0.12 * u: dessus = true
	if dessus and h.distance_to(der_pas) > 0.55:
		if der_pas == Vector3.INF or h.distance_to(der_pas) > 3.0: jeu.so.jouer("luciole", 0.30, 0.45, 0.0)
		der_pas = h; if trous.size() >= 16: trous.remove_at(0)
		trous.append(Vector4(h.x, h.z, 0.05, 1.0))
	var l := trous.duplicate(); l.resize(16); for k in encres.size(): encres[k].set_shader_parameter("encre", encre); encres[k].set_shader_parameter("trous", l)
func place() -> Vector3: return sols[0][1] if sols.size() > 0 else Vector3.INF
func voisin() -> Vector3: return sols[0][0]
func libre() -> bool: return actif == 0 and vie > 0.5
func _jouer(i: int) -> void:
	trous.clear(); der_pas = Vector3.INF; encre = 0.0; var fe: Vector3 = jeu.feux[i].global_position
	for k in SCENES[i].size(): encres[k].set_shader_parameter("sol", (sols[i][k] as Vector3).y); encres[k].set_shader_parameter("foyer", Vector3(fe.x, (sols[i][k] as Vector3).y + 4.3, fe.z))
	actif = i; t = 0.0; pret_[i] = false; var a := ancre[i]
	for k in gens.size():
		var g := gens[k]; var c: Node3D = g.c; c.visible = k < SCENES[i].size() and not (jeu.fini and i == 0 and k == 1); if not c.visible: continue      # au matin, la place du voyageur est vide : c'est la nôtre
		var s: Array = SCENES[i][k]; var p := sols[i][k] as Vector3
		c.global_transform = Transform3D(a.basis * Basis(Vector3.UP, s[3]) * Basis().scaled(Vector3.ONE * float(s[4])), p); var ap: AnimationPlayer = g.ap; ap.play(s[0]); ap.seek(float(s[5]), true); ap.speed_scale = 0.9
	poussiere.global_transform = Transform3D(a.basis, a.origin + Vector3.UP * 0.8); poussiere.emitting = true; lu.position = a.origin + Vector3.UP * 1.3; voix.stream = Sons.charge("fredon%d" % i); voix.position = a.origin + Vector3.UP * 1.4; voix.volume_db = -3.0; voix.play(); jeu.so.jouer("luciole", 0.35, 0.5, 0.0); jeu.so.effacer(7.0, 9.0)
	lampion.visible = i == 4; if i == 4: lampion.global_position = a * Vector3(0.05, 0.95, 0.1)
func _process(dt: float) -> void:
	if mo == null or not jeu.pret or ancre.size() < 5: return
	var h: Vector3 = jeu.j.global_position
	if actif < 0:
		for i in 5:
			if not jeu.feux[i].allume: continue
			var d := ancre[i].origin.distance_to(h); if d > 28.0 or jeu.fini and d < 26.0: pret_[i] = true
			var bat: bool = jeu.combat.lieu >= 0 or jeu.j.combats and jeu.combat.a_faire.has(i)      # d'abord ceux qui ont froid ; les souvenirs viennent ensuite, quand le feu est à tout le monde
			if bat or not pret_[i] or d > (26.0 if jeu.fini else 11.0) or jeu.etat != "jeu": depuis[i] = 0.0; continue
			depuis[i] += dt; if depuis[i] > (0.3 if jeu.fini else (1.0 if jeu.combat.faits.has(i) else 2.2)): _jouer(i); break
		return
	t += dt; var dur := 17.0 if actif == 4 else 14.0; if jeu.fini: dur = INF      # après la grande lanterne, le premier veilleur a repris sa place, et il reste
	if jeu.combat.lieu >= 0 and jeu.combat.lieu < 5: t = maxf(t, dur)
	if actif == 0 and jeu.fini and not epilogue and t > 3.0 and jeu.etat == "jeu": epilogue = true; jeu.ui.dire("« Il attend les voyageurs, de nouveau. »", 6.0)
	var loin := ancre[actif].origin.distance_to(h) > 30.0
	vie = move_toward(vie, 0.0 if t > dur or loin else 1.0, dt / (0.5 if jeu.fini and loin else 1.9)); for k in 3: mats[k].set_shader_parameter("vie", vie); fonds[k].set_shader_parameter("vie", vie)
	_ombres(dt, dur, loin)
	lu.light_energy = maxf(0.16, vie * (0.9 + 0.15 * sin(t * 9.0))); lu.visible = vie > 0.14
	if actif == 3:                                                       # la danse tourne sur elle-même, un quart de tour à chaque frappe du pied
		var c: Node3D = gens[1].c; var bat := t * 0.9 / 0.76; var tour := (floorf(bat) + smoothstep(0.25, 0.75, fposmod(bat, 1.0))) * PI / 4.0; var pc := sols[3][1] as Vector3; var bd := ancre[3].basis * Basis(Vector3.UP, tour); c.global_transform = Transform3D(bd * Basis().scaled(Vector3.ONE * 0.94), pc + ancre[3].basis * Vector3(sin(tour) * 0.38, 0, cos(tour) * 0.22))
	if actif == 4 and t > 60.0: lampion.visible = false
	if actif == 4: var u := maxf(0.0, t - 4.5); lampion.global_position.y += dt * minf(u * 0.55, 2.6); lampion.global_position += Vector3(sin(t * 0.7) * 0.12, 0, 0.10) * dt * minf(u, 3.0)
	if t > dur - 0.6: poussiere.emitting = false
	if vie <= 0.0 and encre <= 0.0 and t > 3.0 and (actif != 4 or t > 30.0 or loin): lampion.visible = false; lu.visible = false; for g in gens: (g.c as Node3D).visible = false; (g.ap as AnimationPlayer).stop()
	if vie <= 0.0 and encre <= 0.0 and t > 3.0 and (actif != 4 or t > 30.0 or loin): actif = -1
