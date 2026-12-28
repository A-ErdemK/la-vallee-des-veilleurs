class_name Luret extends Node3D
## Le luret : un petit animal de la vallée, né de la lumière des feux. Curieux mais farouche : il fuit si on court, il vient si on reste calme.
## Une fois caressé, il suit le veilleur ; dès qu'on s'envole, il redevient étincelle. Aucune animation enregistrée : tout est calculé ici.
const ECH := 1.3; const PATTES := [["av", "G", 0.0], ["av", "D", 0.5], ["ar", "G", 0.0], ["ar", "D", 0.5]]
var jeu: Node; var mo: Monde; var sq: Skeleton3D; var corps := Node3D.new(); var mat: ShaderMaterial; var yeux: Array[Node3D] = []; var r := RandomNumberGenerator.new()
var ix := {}; var pr: Array[int] = []; var rl: Array[Transform3D] = []; var rg: Array[Transform3D] = []; var G: Array[Transform3D] = []
var etat := "absent"; var t := 0.0; var pos := Vector3.ZERO; var cap := 0.0; var vit := 0.0; var but := Vector3.ZERO; var confiance := 0.0; var ami := false; var dit := false; var vu_le := 0.0
var ph := 0.0; var assise := 0.0; var assise_v := 0.0; var salut := 0.0; var oreille := 1.0; var ov := Vector2.ZERO; var op := Vector2.ZERO; var regarde := Vector3.INF; var ry := 0.0; var rp := 0.0; var rz := 0.0; var clin := 2.0; var ferme := 0.0; var queue := 0.0; var qp := PackedVector2Array(); var qv := PackedVector2Array(); var taux := 0.0; var vy := 0.0; var pente := 0.0; var braise := 0.0; var braise_but := 0.12
var pieds: Array[float] = [0.0, 0.0, 0.0, 0.0]; var h := Vector3.ZERO; var hv := 0.0; var calme := 0.0; var bloque := 0.0; var main := Vector3.INF; var hausse := 0.0; var saut := 0.0; var saut_v := 0.0
var feu_follet: MeshInstance3D; var traine: MultiMesh; var hist := PackedVector3Array(); var ev := Vector3.ZERO; var lampe := OmniLight3D.new(); var ombre: MeshInstance3D; var voix := AudioStreamPlayer3D.new(); var ronron := AudioStreamPlayer3D.new(); var parle := 3.0; var tic := 1.0; var tics := Vector2.ZERO

func preparer(m: Monde) -> void:
	mo = m; process_mode = Node.PROCESS_MODE_PAUSABLE; physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; r.randomize(); add_child(corps); corps.scale = Vector3.ONE * ECH
	var s: Node = load("res://modeles/luret/luret.glb").instantiate(); corps.add_child(s); sq = s.find_children("*", "Skeleton3D", true, false)[0]; mat = m.shader("luret")
	for x in s.find_children("*", "MeshInstance3D", true, false): (x as MeshInstance3D).material_override = mat
	for i in sq.get_bone_count():
		ix[sq.get_bone_name(i)] = i; pr.append(sq.get_bone_parent(i)); rl.append(sq.get_bone_rest(i)); rg.append(sq.get_bone_global_rest(i)); G.append(rg[i])
	var att := BoneAttachment3D.new(); sq.add_child(att); att.bone_name = "tete"; var inv := rg[ix["tete"]].affine_inverse(); var sp := SphereMesh.new(); sp.radius = 0.5; sp.height = 1.0; sp.radial_segments = 14; sp.rings = 8
	for c in [1.0, -1.0]:
		var o := Node3D.new(); att.add_child(o); o.transform = inv * Transform3D(Basis(Vector3.UP, 0.62 * c), Vector3(0.078 * c, 0.488, 0.352)); yeux.append(o)
		for e in [[Vector3(0.040, 0.056, 0.030), Vector3.ZERO, "1d1626", 0.0], [Vector3(0.013, 0.016, 0.010), Vector3(-0.007, 0.012, 0.0135), "ffffff", 1.0], [Vector3(0.007, 0.007, 0.008), Vector3(0.008, -0.012, 0.0125), "ffd9a0", 0.8]]:
			var mi := MeshInstance3D.new(); mi.mesh = sp; mi.scale = e[0]; mi.position = e[1]; mi.cast_shadow = 0; mi.material_override = _uni(e[2], e[3]); o.add_child(mi)
	var nez := MeshInstance3D.new(); nez.mesh = sp; nez.transform = inv * Transform3D(Basis().scaled(Vector3(0.030, 0.021, 0.022)), Vector3(0, 0.462, 0.424)); nez.material_override = _uni("2a2030", 0.0); nez.cast_shadow = 0; att.add_child(nez)
	var q := QuadMesh.new(); q.size = Vector2.ONE; feu_follet = MeshInstance3D.new(); feu_follet.mesh = q; feu_follet.material_override = m.shader("lueur", {"teinte": Color("ff9a4a"), "force": 1.3}); feu_follet.cast_shadow = 0; feu_follet.visible = false; feu_follet.scale = Vector3.ONE * 0.8; add_child(feu_follet)
	traine = MultiMesh.new(); traine.transform_format = MultiMesh.TRANSFORM_3D; traine.mesh = q; traine.instance_count = 14; var mt := MultiMeshInstance3D.new(); mt.multimesh = traine; mt.name = "Traine"; mt.visible = false; mt.cast_shadow = 0; var pt := m.shader("trainee_luret"); mt.material_override = pt; mt.custom_aabb = AABB(Vector3.ONE * -300, Vector3.ONE * 600); mt.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; add_child(mt); hist.resize(14)
	lampe.light_color = Color("ffa860"); lampe.omni_range = 4.5; lampe.shadow_enabled = false; lampe.visible = false; add_child(lampe)
	for v in [voix, ronron]: v.bus = "Effets"; v.unit_size = 5.0; v.max_distance = 40.0; add_child(v)
	qp.resize(5); qv.resize(5); corps.visible = false
func _uni(c: String, l: float) -> StandardMaterial3D: var x := StandardMaterial3D.new(); x.albedo_color = Color(c); x.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED if l > 0.0 else BaseMaterial3D.SHADING_MODE_PER_PIXEL; x.roughness = 1.0; x.specular_mode = BaseMaterial3D.SPECULAR_DISABLED; return x
func reprendre(o: bool) -> void:
	if o: ami = true; confiance = 1.0; dit = true; braise = 1.0; braise_but = 1.0
func dire(n: String, v := 0.6, ht := 1.0) -> void: voix.stream = Sons.charge(n); voix.volume_db = linear_to_db(v); voix.pitch_scale = ht * r.randf_range(0.94, 1.07); voix.position = pos + Vector3.UP * 0.5; voix.play()

# --- décider -----------------------------------------------------------------------
func _sol(x: float, z: float, y: float) -> float:                         # le sol réel, dalles et ruines comprises
	var q: Dictionary = jeu.j._rayon(Vector3(x, y + 1.3, z), Vector3(x, y - 2.5, z)); return q.position.y if q and q.normal.y > 0.5 else mo.sous(Vector3(x, y, z))
func _libre(p: Vector3) -> bool: var y := mo.hauteur(p.x, p.z); return y > Monde.MER + 0.25 and mo.normale(p.x, p.z).y > 0.80
func _pose_pres(c: Vector3, a: float, b: float, dos := false) -> Vector3:         # une place sûre autour d'un point, plutôt devant le regard
	var av: Vector3 = -jeu.j.cam.global_basis.z
	for e in 40:
		var an := atan2(av.x, av.z) + (PI if dos else 0.0) + r.randf_range(-1.0, 1.0) * (0.5 + e * 0.07); var p := c + Vector3(sin(an), 0, cos(an)) * r.randf_range(a, b); p.y = mo.hauteur(p.x, p.z)
		if _libre(p) and absf(p.y - c.y) < 7.0 and not Monde.LIEUX.any(func(l: Array) -> bool: return Vector2(l[0], l[1]).distance_to(Vector2(p.x, p.z)) < float(l[2]) * 0.5): return p
	return Vector3.INF
func _aller(b: Vector3, v: float, dt: float) -> float:                     # avance vers un point en contournant l'eau et les pentes
	var d := Vector2(b.x - pos.x, b.z - pos.z); var l := d.length(); var veut := atan2(d.x, d.y); var vb := v * smoothstep(0.0, 0.9, l)
	if l > 0.15:
		for e in [0.0, 0.5, -0.5, 1.0, -1.0, 1.6, -1.6]:
			var x := veut + float(e); if _libre(pos + Vector3(sin(x), 0, cos(x)) * (0.8 + vit * 0.25)): veut = x; break
		var ecart := wrapf(veut - cap, -PI, PI); var tour := clampf(ecart * 7.0, -5.5, 5.5); cap += tour * dt; taux = lerpf(taux, tour, 1.0 - exp(-9.0 * dt)); vb *= clampf(1.25 - absf(ecart) * 0.7, 0.15, 1.0)
	vit = move_toward(vit, vb, dt * (9.0 if vb > vit else 13.0)); var av := Vector3(sin(cap), 0, cos(cap)) * vit * dt; var q: Dictionary = {}
	if vit > 0.3: q = jeu.j._rayon(pos + Vector3.UP * 0.45, pos + Vector3.UP * 0.45 + av.normalized() * 0.55, 1)
	if q and q.normal.y < 0.5: av = av.slide(Vector3(q.normal.x, 0, q.normal.z).normalized()); bloque += dt
	else: bloque = maxf(0.0, bloque - dt)
	pos += av; return l
func _changer(e: String) -> void: etat = e; t = 0.0
func _arreter(dt: float) -> void: vit = move_toward(vit, 0.0, dt * 12.0); taux = lerpf(taux, 0.0, 1.0 - exp(-8.0 * dt)); pos += Vector3(sin(cap), 0, cos(cap)) * vit * dt
func _face(p: Vector3, dt: float) -> void:
	var e := wrapf(atan2(p.x - pos.x, p.z - pos.z) - cap, -PI, PI); if absf(e) > 0.5 or absf(taux) > 0.4: var k := clampf(e * 4.0, -3.4, 3.4); cap += k * dt; taux = lerpf(taux, k, 1.0 - exp(-9.0 * dt)); ph += absf(k) * dt * 0.35
	else: taux = lerpf(taux, 0.0, 1.0 - exp(-8.0 * dt))
func proche_() -> bool: return etat in ["guet", "approche", "suit", "montre"] and confiance >= 1.0 and Vector2(pos.x - h.x, pos.z - h.z).length() < 2.8 and absf(pos.y - h.y) < 1.2 and vit < 1.9 and hv < 1.0
func _process(dt: float) -> void:
	if mo == null or not jeu.pret or sq == null: return
	var n: Vector3 = jeu.j.get_global_transform_interpolated().origin; hv = lerpf(hv, minf(25.0, n.distance_to(h) / maxf(dt, 0.001)), 1.0 - exp(-8.0 * dt)); h = n; calme = calme + dt if hv < 0.3 else 0.0; t += dt; var d := Vector2(pos.x - h.x, pos.z - h.z).length(); var sol: bool = jeu.j.etat == "sol"
	match etat:
		"absent":                                                         # il vient avec la lumière : jamais avant le premier feu
			if jeu.etat == "jeu" and sol and hv < 9.0 and (jeu._nb() > 0 or ami) and t > (2.0 if ami else 5.0):
				t = 0.0; if ami: _naitre()
				else: var p := _pose_pres(h, 11.0, 17.0); if p != Vector3.INF: pos = p; cap = atan2(h.x - p.x, h.z - p.z); corps.visible = true; assise = 1.0; _changer("guet"); _eclat(0.7); dire("luret0", 0.8)
		"guet": _guet(d, dt)
		"approche":
			var bien := lerpf(6.5, 1.45, minf(confiance, 1.0)); var w := _cote(bien); oreille = 0.75; regarde = h + Vector3.UP * 1.4
			var rl_ := _aller(w, 1.25 if confiance < 0.7 else 1.8, dt); if rl_ < 0.45 or t > 3.2: _changer("guet")
			if _peur(d): _fuir()
		"fuite":
			oreille = -0.8; regarde = Vector3.INF; var l := _aller(but, 7.2, dt); if l < 1.0 or t > 3.4 or bloque > 0.4: bloque = 0.0; _changer("guet")
		"suit": _suivre(d, dt, sol)
		"montre":                                                         # il a flairé quelque chose : il court devant, s'arrête et se retourne
			var l := _aller(but, 4.6, dt) if t < 4.0 else 0.0; if l < 1.2: _face(h, dt); regarde = h + Vector3.UP * 1.4 if fmod(t, 2.4) < 1.3 else but_loin; salut = move_toward(salut, 1.0 if fmod(t, 4.8) > 3.2 else 0.0, dt * 4.0)
			if t > 13.0 or d > 13.0 or not sol: salut = 0.0; _changer("suit")
		"caresse": _arreter(dt)
		"etincelle": _voler(dt, sol)
	if etat in ["guet", "approche", "fuite"] and (d > 60.0 or not ami and jeu.j.etat == "plane" and d > 25.0): corps.visible = false; _changer("absent")
	if corps.visible:
		var ca: Vector3 = jeu.j.cam.global_position if jeu.etat == "jeu" else jeu.cine.global_position; if ca.distance_to(pos) < 45.0: _animer(dt)
	_lumiere(dt)
func _peur(d: float) -> bool: return not ami and (hv > 7.0 and d < 9.0 or hv > 3.0 and d < 4.2 and confiance < 0.9)
func _guet(d: float, dt: float) -> void:
	_arreter(dt); regarde = h + Vector3.UP * 1.4; oreille = 1.0; assise = move_toward(assise, 1.0 if t > 0.9 else 0.0, dt * 2.6); _face(h, dt); parle -= dt
	if not dit and d < 14.0 and hv < 6.5 and jeu.etat == "jeu" and not jeu.combat.outre.dedans and not jeu.combat.outre.occupe and not jeu.combat.actif() and (not jeu.j.combats or jeu.combat.a_faire.is_empty()) and jeu.ui.conseil.modulate.a < 0.05: dit = true; jeu.ui.conseiller(["Il est curieux. Ne bouge plus, il viendra."], 7.0)
	if _peur(d): _fuir(); return
	if d < 15.0 and hv < 2.5: confiance = minf(1.0, confiance + dt * (0.09 if calme > 0.5 else 0.035)); vu_le = temps_()
	if parle < 0.0 and d < 16.0: parle = r.randf_range(3.5, 8.0); dire("luret%d" % (r.randi() % 3), 0.5)
	if t > 1.3 and calme > 0.6 and _cote(lerpf(6.5, 1.45, confiance)).distance_to(Vector3(pos.x, h.y, pos.z)) > (0.6 if confiance >= 1.0 else 1.1) and d < 18.0: assise = minf(assise, 0.4); _changer("approche")
func temps_() -> float: return Time.get_ticks_msec() * 0.001
func _fuir() -> void:
	var p := _pose_pres(pos + (pos - h).normalized() * 6.0, 2.0, 7.0); but = p if p != Vector3.INF else pos + (pos - h).normalized() * 6.0; confiance = maxf(0.0, confiance - 0.12); assise = 0.0; _changer("fuite"); dire("luret1", 0.7, 1.25)
var but_loin := Vector3.INF; var flair := 0.0
func _cote(l: float) -> Vector3:                                          # une place à droite du regard, jamais cachée derrière le chapeau
	var f: Vector3 = -jeu.j.cam.global_basis.z; f.y = 0.0; f = f.normalized(); return h + (f * 0.72 + f.cross(Vector3.UP) * 0.95).normalized() * l
func _ecarter(dt: float) -> void:                                          # il ne se glisse pas dans les jambes
	var v := Vector3(pos.x - h.x, 0, pos.z - h.z); if v.length() < 1.05: pos += (v.normalized() if v.length() > 0.05 else jeu.j.regard.cross(Vector3.UP)) * minf(1.05 - v.length(), dt * 3.5)
func _suivre(d: float, dt: float, sol: bool) -> void:
	oreille = 0.8; var cote: Vector3 = jeu.j.regard.cross(Vector3.UP); var place: Vector3 = h + cote * 1.6 + jeu.j.regard * 2.5 if hv > 0.8 else _cote(1.55); _ecarter(dt); var loin := Vector2(place.x - pos.x, place.z - pos.z).length()
	if not sol and jeu.j.global_position.y - mo.sous(h) > 2.6 or jeu.j.etat in ["nage", "grimpe"] or d > 17.0 or absf(h.y - pos.y) > 5.0 or bloque > 0.8: _envoler(); return
	if hv > 0.8 or loin > (2.7 if assise > 0.2 else 0.9): assise = move_toward(assise, 0.0, dt * 5.0); regarde = h + Vector3.UP * 1.3 if d < 2.5 and fmod(t, 5.0) < 1.6 else Vector3.INF; _aller(place, clampf(hv * 1.03 + (loin - 0.8) * 1.6, 1.2, 10.5), dt); flair = 0.0
	else:
		_arreter(dt); flair += dt; regarde = h + Vector3.UP * 1.4 if fmod(flair, 7.0) < 4.5 else pos + Vector3(sin(flair * 0.4 + cap) * 6.0, 0.6, cos(flair * 0.4 + cap) * 6.0); _face(h, dt); assise = move_toward(assise, 1.0 if flair > 1.6 else 0.0, dt * 2.2); parle -= dt
		if parle < 0.0: parle = r.randf_range(6.0, 15.0); dire("luret%d" % (r.randi() % 3), 0.4)
		if flair > 7.0 and jeu.etat == "jeu":                              # on hésite ? il montre le petit veilleur le plus proche
			flair = -25.0; var m := 70.0; but_loin = Vector3.INF
			for i in jeu.petits.corps.size(): var c: Vector3 = jeu.petits.corps[i].global_position; if jeu.petits.eveil[i] < 0.0 and c.distance_to(h) < m and c.distance_to(h) > 4.0: m = c.distance_to(h); but_loin = c
			if but_loin != Vector3.INF: but = pos + (but_loin - pos).limit_length(6.5); assise = 0.0; dire("luret2", 0.8, 1.1); _changer("montre")
func invite() -> bool:                                                     # pour un ami, l'invite reste discrète : seulement quand on le regarde, un court moment
	if not proche_(): return false
	if not ami: return true
	var v: Vector3 = pos + Vector3.UP * 0.5 - jeu.j.cam.global_position; return calme > 1.4 and calme < 6.0 and v.normalized().dot(-jeu.j.cam.global_basis.z) > 0.88
func caresser(o: bool) -> void:
	if o: _changer("caresse"); vit = 0.0; ronron.stream = Sons.boucle("l_ronron"); ronron.volume_db = -14.0; ronron.position = pos; ronron.play(); create_tween().tween_property(ronron, "volume_db", -3.0, 0.9)
	else: main = Vector3.INF; confiance = 1.0; ami = true; create_tween().tween_property(ronron, "volume_db", -40.0, 0.8); get_tree().create_timer(0.9).timeout.connect(ronron.stop); _changer("suit"); flair = 0.0

# --- l'étincelle -------------------------------------------------------------------
func _eclat(f: float) -> void:
	var g := GPUParticles3D.new(); g.amount = 22; g.lifetime = 0.8; g.one_shot = true; g.explosiveness = 0.95; g.fixed_fps = 30; var p := ParticleProcessMaterial.new(); p.direction = Vector3.UP; p.spread = 100.0; p.initial_velocity_min = 1.0; p.initial_velocity_max = 3.2 * f + 0.6; p.gravity = Vector3(0, -1.6, 0); p.damping_min = 2.0; p.damping_max = 3.0; p.scale_min = 0.10; p.scale_max = 0.26; p.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE; p.emission_sphere_radius = 0.28; var c := Curve.new(); c.add_point(Vector2(0, 1)); c.add_point(Vector2(1, 0)); var ct := CurveTexture.new(); ct.curve = c; p.scale_curve = ct
	g.process_material = p; g.draw_pass_1 = traine.mesh; g.material_override = mo.shader("trainee_luret"); g.position = pos + Vector3.UP * 0.4; g.cast_shadow = 0; add_child(g); g.emitting = true; g.finished.connect(g.queue_free)
func _envoler() -> void: _eclat(0.8); dire("luret_vif", 0.55, 1.2); feu_follet.position = pos + Vector3.UP * 0.5; ev = Vector3.UP * 5.0; corps.visible = false; feu_follet.visible = true; get_node("Traine").visible = true; hist.fill(feu_follet.position); bloque = 0.0; _changer("etincelle")
func _voler(dt: float, sol: bool) -> void:
	var a := t * 2.6; var c := h + Vector3.UP * 1.5 + Vector3(sin(a) * 1.5, sin(a * 1.7) * 0.45, cos(a) * 1.5); var p := feu_follet.position; ev += ((c - p) * 26.0 - ev * 7.5) * dt + jeu.j.velocity * dt * 7.5; p += ev * dt; if p.distance_to(h) > 14.0: p = h + (p - h).normalized() * 14.0
	feu_follet.position = p; for i in 14: hist[i] = hist[i].lerp(p if i == 0 else hist[i - 1], 1.0 - exp(-34.0 * dt)); traine.set_instance_transform(i, Transform3D(Basis().scaled(Vector3.ONE * 0.34 * (1.0 - i / 14.0)), hist[i]))
	if t > 1.0 and sol and hv < 7.5 and jeu.etat == "jeu": var q := _pose_pres(h, 1.7, 3.2); if q != Vector3.INF and absf(q.y - h.y) < 1.4: pos = q; _naitre(true)
func _naitre(la := false) -> void:
	if not la: var q := _pose_pres(h, 2.0, 4.5); if q == Vector3.INF: return
	else: pos = q
	pos.y = _sol(pos.x, pos.z, h.y); cap = atan2(h.x - pos.x, h.z - pos.z); vit = 0.0; assise = 0.0; saut = 0.0; saut_v = 2.6; corps.visible = true; feu_follet.visible = false; get_node("Traine").visible = false; _eclat(1.0); dire("luret_vif", 0.5); _changer("suit")
func _lumiere(dt: float) -> void:
	var nuit := smoothstep(0.2, 0.6, jeu.heure); braise = lerpf(braise, 1.0 if ami else braise_but, 1.0 - exp(-1.6 * dt)); mat.set_shader_parameter("braise", braise * (1.0 + 0.16 * sin(temps_() * 5.0) + 0.08 * sin(temps_() * 13.0)))
	var vol := etat == "etincelle"; var e := ((0.75 if ami else 0.0) + (0.5 if vol else 0.0)) * lerpf(0.35, 1.0, nuit) * (1.0 if corps.visible or vol else 0.0); lampe.visible = e > 0.14; lampe.light_energy = maxf(e, 0.16); lampe.position = feu_follet.position if vol else pos - Vector3(sin(cap), 0, cos(cap)) * 0.5 + Vector3.UP * 0.9

# --- animer ------------------------------------------------------------------------
func _os(n: String, d: Basis, dep := Vector3.ZERO) -> void:                 # d : rotation voulue par rapport au repos, dans le repère du corps
	var i: int = ix[n]; var gp := G[pr[i]] if pr[i] >= 0 else Transform3D.IDENTITY; var o := gp * rl[i].origin + dep; G[i] = Transform3D(d * rg[i].basis, o); var pi := gp.basis.inverse()
	sq.set_bone_pose_rotation(i, (pi * G[i].basis).get_rotation_quaternion()); if pr[i] < 0 or dep != Vector3.ZERO: sq.set_bone_pose_position(i, pi * (o - gp.origin))
func _d(n: String) -> Basis: var i: int = ix[n]; return G[i].basis * rg[i].basis.inverse()
func _repos(n: String) -> Vector3: return rg[ix[n]].origin
func _patte(k: int, cible: Vector3, talon: float) -> void:                  # deux os et un pied : le genou suit tout seul
	var av: bool = PATTES[k][0] == "av"; var c: String = PATTES[k][1]; var a := String(PATTES[k][0]); var n1 := a + "1" + c; var n2 := a + "2" + c; var n3 := a + "3" + c; var dp := _d("torse" if av else "bassin"); var o := G[pr[ix[n1]]] * rl[ix[n1]].origin
	var v1 := _repos(n2) - _repos(n1); var v2 := _repos(n3) - _repos(n2); var l1 := v1.length(); var l2 := v2.length(); var d := cible - o; var lg := clampf(d.length(), 0.06, (l1 + l2) * 0.995); var u := d.normalized(); var x := (l1 * l1 - l2 * l2 + lg * lg) / (2.0 * lg)
	var pole := dp * Vector3(0, 0.15 if av else 0.35, -1.0 if av else 1.0); pole = (pole - u * pole.dot(u)).normalized(); var ge := o + u * x + pole * sqrt(maxf(l1 * l1 - x * x, 0.0)); var fin := o + u * lg
	_os(n1, Basis(Quaternion((dp * v1).normalized(), (ge - o).normalized())) * dp); var d1 := _d(n1); _os(n2, Basis(Quaternion((d1 * v2).normalized(), (fin - ge).normalized())) * d1); _os(n3, Basis(Vector3.RIGHT, talon))
func _animer(dt: float) -> void:
	var y := _sol(pos.x, pos.z, maxf(pos.y, h.y - 6.0) if pos.y == 0.0 else pos.y); vy = lerpf(vy, clampf((y - pos.y) / maxf(dt, 0.001), -6.0, 6.0), 1.0 - exp(-8.0 * dt)); pos.y = lerpf(pos.y, y, 1.0 - exp(-18.0 * dt)) if absf(y - pos.y) < 1.5 else y
	saut_v -= 13.0 * dt; saut += saut_v * dt; if saut < 0.0: saut = 0.0; saut_v = 0.0
	var av := Vector3(sin(cap), 0, cos(cap)); corps.position = pos + Vector3.UP * saut; corps.rotation = Vector3(0, cap, 0); corps.scale = Vector3.ONE * ECH; var tm := temps_()
	# allure : pas, trot, puis bonds
	var ve := vit / ECH; var trot := smoothstep(1.1, 1.9, vit); var bond := smoothstep(4.2, 5.8, vit); var duree := lerpf(lerpf(0.66, 0.50, trot), 0.34, bond); var pas := lerpf(lerpf(0.13, 0.22, trot), 0.36, bond) * smoothstep(0.0, 0.4, vit + absf(taux) * 0.12); ph = fposmod(ph + dt * ve * duree / maxf(pas, 0.05), 1.0) if vit > 0.05 else ph
	var de := [lerpf(lerpf(0.25, 0.5, trot), 0.52, bond), lerpf(lerpf(0.75, 0.0, trot), 0.44, bond), lerpf(0.0, 0.06, bond), lerpf(0.5, -0.02, bond)]; var bouge := smoothstep(0.05, 0.5, vit + absf(taux) * 0.15)
	var a := assise; a = a * a * (3.0 - 2.0 * a); var on := ph * TAU
	var haut := -0.128 * a + bouge * (sin(on * 2.0 + 0.6) * 0.010 * (1.0 - bond) + bond * (0.045 * sin(on - 0.4) + 0.01)) + sin(tm * 2.1) * 0.0025 - ecrase_(dt); var cab := 0.62 * a + bond * 0.26 * sin(on + 0.9) - salut * 0.34 + hausse * 0.6 + sin(tm * 2.1) * 0.006; var flex := bond * 0.42 * sin(on - 0.7) - 0.10 * a
	var fa := _sol(pos.x + av.x * 0.22, pos.z + av.z * 0.22, pos.y); var fr := _sol(pos.x - av.x * 0.24, pos.z - av.z * 0.24, pos.y); pente = lerpf(pente, clampf(atan2(fa - fr, 0.46), -0.7, 0.7), 1.0 - exp(-12.0 * dt))
	var roul := sin(on) * 0.05 * bouge * (1.0 - bond) - taux * vit * 0.012; var DB := Basis(Vector3.RIGHT, -(cab + pente) - flex * 0.5) * Basis(Vector3.UP, sin(on) * 0.07 * bouge * (1.0 - bond)) * Basis(Vector3.BACK, roul)
	_os("bassin", DB, Vector3(0, haut + ((fr - pos.y) / ECH) * 0.8 + salut * 0.02, -0.02 * a)); _os("torse", Basis(Vector3.UP, clampf(taux * 0.09, -0.35, 0.35)) * Basis(Vector3.RIGHT, flex) * DB * Basis(Vector3.RIGHT, 0.10 * a))
	# le regard : la tête reste stable pendant que le corps bouge
	var ly := taux * 0.16; var lp := -0.06 - 0.10 * bond; var li := 0.0
	if main != Vector3.INF: ly = 0.10 * sin(tm * 2.6); lp = 0.34; li = 0.26 * sin(tm * 2.6 + 0.8)
	elif regarde != Vector3.INF: var o := corps.global_transform * Vector3(0, 0.48, 0.25); var v := regarde - o; ly = clampf(wrapf(atan2(v.x, v.z) - cap, -PI, PI), -1.25, 1.25); lp = clampf(atan2(v.y, Vector2(v.x, v.z).length()), -0.5, 0.75); li = 0.24 * sin(floorf(tm * 0.45) * 2.4) if vit < 0.3 and etat != "fuite" else 0.0
	var kr := 1.0 - exp(-9.0 * dt); ry = lerpf(ry, ly, kr); rp = lerpf(rp, lp, kr); rz = lerpf(rz, li, 1.0 - exp(-6.0 * dt)); var DT := _d("torse"); var DH := Basis(Vector3.UP, ry) * Basis(Vector3.RIGHT, -rp) * Basis(Vector3.BACK, rz)
	_os("cou", Basis(DT.get_rotation_quaternion().slerp(DH.get_rotation_quaternion(), 0.45)) * Basis(Vector3.RIGHT, 0.22 * bond - 0.12 * a - hausse)); _os("tete", DH)
	if main != Vector3.INF:                                                # c'est lui qui vient chercher la main, et non l'inverse
		var crane := corps.global_transform * (G[ix["tete"]].origin + DH * Vector3(0, 0.150, 0.045)); hausse = clampf(hausse + (main.y - 0.03 - crane.y) * dt * 5.0, -0.5, 0.45)
	else: hausse = lerpf(hausse, 0.0, 1.0 - exp(-5.0 * dt))
	# oreilles : ressorts, et un petit tic de temps en temps
	tic -= dt; if tic < 0.0: tic = r.randf_range(0.8, 4.0); tics[r.randi() % 2] = 1.0
	var tire := -bond * 0.55 - clampf(vit * 0.035, 0.0, 0.3) + (1.0 - oreille) * -0.55 - (0.5 if main != Vector3.INF else 0.0)
	for k in 2:
		var ac := (tire - op[k]) * 190.0 - ov[k] * 15.0 - (vy + saut_v) * 5.0 + cos(on * 2.0) * bouge * 22.0 * (1.0 - bond) + tics[k] * 150.0; ov[k] += ac * dt; op[k] = clampf(op[k] + ov[k] * dt, -1.3, 0.6); tics[k] = maxf(0.0, tics[k] - dt * 14.0)
		var s := 1.0 if k == 0 else -1.0; var c := "G" if k == 0 else "D"; var D1 := DH * Basis(Vector3.BACK, -s * (0.10 + (0.30 if main != Vector3.INF else 0.0) + (1.0 - oreille) * 0.2)) * Basis(Vector3.RIGHT, op[k]); _os("or1" + c, D1); _os("or2" + c, D1 * Basis(Vector3.RIGHT, op[k] * 0.55 + ov[k] * 0.03))
	# queue : chaque os traîne derrière le précédent
	var joie := 1.0 if main != Vector3.INF or etat == "montre" else maxf(0.55, envie) if ami and vit < 0.4 else 0.18 if vit < 0.4 else 0.12; queue += dt * lerpf(2.2, 10.0, joie if main != Vector3.INF or etat == "montre" else 0.12); var DQ := DB
	for k in 5:
		var bx := sin(queue - k * 0.62) * (0.10 + 0.20 * joie) - taux * 0.055; var by := -0.30 * bond * sin(on - 0.6 - k * 0.5) - clampf(vit * 0.05, 0.0, 0.42) * (1.0 if k < 2 else 0.35) + (0.12 * a if k > 0 else -0.50 * a) - vy * 0.03 - saut_v * 0.05
		var q := qp[k]; var v := qv[k]; v += ((Vector2(bx, by) - q) * 120.0 - v * 13.0) * dt; q += v * dt; qp[k] = q; qv[k] = v; DQ = DQ * Basis(Vector3.UP, q.x) * Basis(Vector3.RIGHT, q.y); _os("q%d" % (k + 1), DQ)
	envie = move_toward(envie, 1.0 if proche_() and fmod(tm, 6.0) < 2.2 else 0.0, dt * 5.0)
	# pattes : chaque pied touche le sol réel
	for k in 4:
		var avn: bool = k < 2; var s := 1.0 if k % 2 == 0 else -1.0; var rep := _repos(String(PATTES[k][0]) + "3" + String(PATTES[k][1])); var p := fposmod(ph + float(de[k]), 1.0); var z := 0.0; var l := 0.0; var ta := 0.0
		if p < duree: z = pas * (0.5 - p / duree)
		else: var u := (p - duree) / (1.0 - duree); var su := u * u * (3.0 - 2.0 * u); z = pas * (su - 0.5); l = sin(u * PI) * lerpf(lerpf(0.045, 0.075, trot), 0.11, bond) * bouge; ta = sin(u * PI) * 0.9 * bouge * (1.0 - u * 0.6)
		var c := rep + Vector3(0, l, z * bouge); c.x *= lerpf(1.0, 0.72, trot)
		if avn: c.z += salut * 0.13 - 0.085 * a; c.y += maxf(0.0, sin(tm * 17.0) * s) * 0.030 * envie
		else: c.z += 0.085 * a; c.x += s * 0.035 * a
		var w := corps.global_transform * c; var g := (_sol(w.x, w.z, pos.y) - pos.y) / ECH if k == 0 or bouge > 0.0 or absf(pieds[k]) >= 0.0 else 0.0; pieds[k] = lerpf(pieds[k], clampf(g, -0.22, 0.22), 1.0 - exp(-20.0 * dt)); c.y += pieds[k]
		if saut > 0.02: c.y -= minf(0.03, saut); c.z -= 0.05 if not avn else -0.03
		_patte(k, c, ta - pente * 0.8)
	# yeux : clins, et fermés de bonheur sous la main
	clin -= dt; if clin < -0.13: clin = r.randf_range(1.6, 5.0)
	ferme = move_toward(ferme, 1.0 if main != Vector3.INF else 0.0, dt * 4.0); var o := minf(1.0 - ferme, 1.0 if clin > 0.0 else 0.0); for e in yeux: e.scale = Vector3(1.0 + (1.0 - o) * 0.25, maxf(0.11, lerpf(e.scale.y, o, 1.0 - exp(-38.0 * dt))), 1.0)
var envie := 0.0                                                      # il trépigne quand la main est à portée
var _ec := 0.0; var _ecv := 0.0
func _ecrase_choc(f: float) -> void: _ecv += f
func ecrase_(dt: float) -> float: _ecv += (-_ec * 260.0 - _ecv * 16.0) * dt; _ec += _ecv * dt; return clampf(_ec, -0.03, 0.06)
