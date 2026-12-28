class_name Duel extends Node3D
## Le duel au sommet. Il se lève face à la vallée ; à mi-combat il souffle les cinq feux un à un et le ciel se met à tourner ; chaque forme qui le touche en rallume un.
var combat: Combat; var jeu: Node; var m: Monde; var j: Joueur; var e: Eteint
var cam := Camera3D.new(); var tient := 0.0; var retour := -1.0; var force := 0.0; var force_but := 0.0; var derive := 0.0; var souffles: Array[int] = []; var orage := false; var t_vent := 0.0
var lame: MeshInstance3D; var ml: ShaderMaterial; var a0 := 0.0; var a1 := 0.0; var ray := 4.8; var pas := 0; var cache := false
func preparer(c: Combat) -> void:
	combat = c; jeu = c.jeu; m = c.m; j = c.j; e = c.premier; process_priority = 7; physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; add_child(cam); cam.far = 1500.0
	_ouvrir_la_scene()
	ml = m.shader("lame", {"froid": 1.0, "long": 1.75}); lame = MeshInstance3D.new(); lame.mesh = c.formes.lame.mesh; lame.material_override = ml; lame.cast_shadow = 0; lame.extra_cull_margin = 3.0; lame.visible = false; add_child(lame)
# ---- De l'air : colonnes et grande lanterne s'effacent devant les combattants, et la caméra de combat recule
var colonnes: Array[MeshInstance3D] = []; var ajours: Array[ShaderMaterial] = []; var lutte := 0.0; var large := false
func _ouvrir_la_scene() -> void:
	var fut: Material = m.mats["fut"]; var neuf := _ajourer(fut, true); if neuf == null: return
	for n in m.get_children(): if n is MeshInstance3D and n.material_override == fut and Vector2(n.position.x - m.sommet.x, n.position.z - m.sommet.z).length() < 6.0 and absf(n.position.y - m.sommet.y - 4.0) < 1.0: colonnes.append(n); n.material_override = neuf
	var faits := {}
	for n in jeu.lanterne.get_children():                                  # la vasque, son cercle et ses pieds : tout ce qui est forgé
		if n is MeshInstance3D and n.material_override is ShaderMaterial and n.mesh is ArrayMesh:
			var a: Material = n.material_override; if not faits.has(a): faits[a] = _ajourer(a, false)
			if faits[a]: n.material_override = faits[a]
func _ajourer(ma: ShaderMaterial, eclaire: bool) -> ShaderMaterial:        # le même matériau, plus l'effacement : si l'original change, la copie suit
	var c := ma.shader.code; var i := c.find("void fragment() {"); var z := c.rfind("}"); if i < 0 or not "commun.gdshaderinc" in c: return null
	c = c.substr(0, z) + "	ALBEDO *= mix(1.0, 0.10, smoothstep(-0.10, -0.02, aj_)); EMISSION *= smoothstep(-0.02, -0.10, aj_);\n}\n"
	c = c.substr(0, i) + "#include \"ajour.gdshaderinc\"\nvoid fragment() {\n	float aj_ = -1.0; if (!IN_SHADOW_PASS) { aj_ = ajour((INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).xyz, CAMERA_POSITION_WORLD, NODE_POSITION_WORLD); if (aj_ > 0.0) discard; }" + c.substr(i + 17)
	var s := Shader.new(); s.code = c.replace("#include \"", "#include \"res://shaders/"); var n: ShaderMaterial = ma.duplicate(); n.shader = s; n.set_shader_parameter("sol_y", m.sommet.y); if eclaire: n.set_shader_parameter("ouvre", false); n.set_shader_parameter("droit", true); m._eclairer(n)
	ajours.append(n); return n
func _degager(p: Vector3, vers: Vector3) -> void:                          # pendant un plan filmé : la colonne posée devant lui, ou juste derrière sa tête, n'est pas là
	var d := vers - p; d.y = 0.0; var l := d.length(); d = d / maxf(l, 0.01)
	for c in colonnes: var q := (c.global_position - p) * Vector3(1, 0, 1); var k := q.dot(d); c.visible = not (k > -0.5 and k < l + 9.0 and (q - d * k).length() < (1.15 if k < l + 1.0 else 2.7))
func _air(dt: float) -> void:
	var la := combat.lieu == 5 and not combat.mort; var pres: bool = e.etat in ["genoux", "recoit"] and j.global_position.distance_to(e.global_position) < 9.0; lutte = move_toward(lutte, 1.0 if (la or pres) and e.visible else 0.0, dt * 1.6)
	for a in ajours: a.set_shader_parameter("lui", Vector4(e.global_position.x, e.global_position.y, e.global_position.z, lutte))
	if la and combat.outre.dedans: large = false      # dans la grande lanterne, c'est le colosse qui règle l'œil
	elif la: large = true; j.geant_but = 0.30                                # plus loin et plus large, comme face à la géante
	elif large: large = false; j.geant_but = 0.0
	if tient <= 0.0: for c in colonnes: c.visible = true
func dessus() -> bool: var v := j.global_position - m.sommet; return v.y > -1.6 and Vector2(v.x, v.z).length() < 9.0      # encore sur la tour, ou à peine sorti
func _couper(p: Vector3, vers: Vector3, fov: float, duree: float) -> void: plan(m.sommet + p, m.sommet + vers, fov, duree)
func plan(p: Vector3, vers: Vector3, fov: float, duree: float) -> void:
	combat.formes.retour = -1.0; cam.look_at_from_position(p, vers); cam.fov = fov; if dessus(): _degager(p, vers)
	cam.current = true; tient = duree; retour = -1.0
# ---- Il se lève
const ENTREE := Vector3(-5.3, 0.22, 4.9)                                  # l'œil au ras des dalles, de côté : derrière lui il n'y a que le ciel
func entree() -> void:
	var nom: bool = not jeu.vus.has("nom_premier"); jeu.vus["nom_premier"] = true; if nom: Enseigne.poser(combat, m.sommet + ENTREE + (Vector3(0.0, 0.0, 4.25) - ENTREE) * Vector3(1.30, 0, 1.30) + Vector3(0.05, 1.95, 0.72), m.sommet + ENTREE, "LE", "PREMIER", "VEILLEUR", 5.2, 1.35, 1.9, 1.0); jeu.ui.surnom("Celui qui a soufflé les feux", 1.5)
	if jeu.opt.get("eclats", true): _couper(ENTREE, Vector3(0.0, 1.50, 4.55), 39.0, 2.3); j.actif = false; j.visible = false; cache = true
	await get_tree().create_timer(3.7, false).timeout
	if combat.lieu == 5 and not orage: jeu.ui.dire(Combat.DIT[0], 3.6)
# ---- Il souffle la vallée
func tempete() -> void:
	combat.formes._finir(false); j.etat = "sol"; j.velocity = Vector3.ZERO; j.anim = ""; j.actif = false; orage = true; force_but = 1.0; combat.formes.sil_but = 0.35
	e.global_position = m.sommet + Vector3(-1.4, e.global_position.y - m.sommet.y, 4.5); e.cap = 0.0
	var p := m.sommet + Vector3(3.3, 0.05, 3.3); j.global_position = p; j.regard = Vector3(-0.96, 0, 0.27); j.lacet = atan2(0.96, -0.27); j.reset_physics_interpolation()
	_couper(Vector3(3.0, 0.22, 6.6), Vector3(-1.4, 1.85, 4.5), 54.0, 4.2); jeu.so.jouer("inspire", 1.2, 0.8, 0.0); jeu.so.effacer(10.0, 3.0)
	souffles.clear(); var ordre := range(5); ordre.sort_custom(func(a: int, b: int) -> bool: return (jeu.feux[a].global_position as Vector3).distance_to(m.sommet) < (jeu.feux[b].global_position as Vector3).distance_to(m.sommet))
	await get_tree().create_timer(1.05, false).timeout
	_couper(Vector3(12.0, 15.0, -40.0), Vector3(-3.0, -22.0, 60.0), 62.0, 3.3); jeu.so.jouer("vague", 1.2, 0.8, 0.0); j.secousse = maxf(j.secousse, 0.8); Touches.vibrer(0.7, 1.0, 0.5); combat._ronde(e.global_position, 5.0)
	for i: int in ordre:
		if not orage: return
		souffles.append(i); jeu.so.monter(5 - souffles.size()); _feu(i, 0.02, 0.45); jeu.so.jouer("eteint", 0.8, 1.15 - 0.07 * souffles.size(), 0.0); await get_tree().create_timer(0.36, false).timeout
	combat.formes.sil_but = 0.0; combat.formes.souffle = maxf(combat.formes.souffle, 1.0); jeu.ui.dire(Combat.DIT[1], 3.6)
	await get_tree().create_timer(3.8, false).timeout
	if orage and jeu.ui: jeu.ui.conseiller(["#forme", "chaque forme qui le touche rallume un feu"], 8.0)
func _feu(i: int, v: float, d: float) -> void:
	var f: Feu = jeu.feux[i]; var p := f.global_position; var de := f.vie; var g := func(x: float) -> void: f.vie = x; RenderingServer.global_shader_parameter_set("feu%d" % i, Vector4(p.x, p.y, p.z, lerpf(2.0, 80.0, x)))
	f.create_tween().tween_method(g, de, v, d).set_trans(Tween.TRANS_QUAD)
func raviver() -> void:                                                   # une forme l'a touché : quelque part en bas, un feu reprend
	if souffles.is_empty(): return
	var i: int = souffles.pop_back(); var f: Feu = jeu.feux[i]; _feu(i, 1.0, 0.8); f.coup = 1.0; f.create_tween().tween_property(f, "coup", 0.0, 1.6)
	var n := 5 - souffles.size(); jeu.so.monter(n); jeu.so.jouer("rallume", 1.0, 0.8 + 0.1 * n, 0.0); jeu.ui.noter("%d / 5 feux rallumés" % n); force_but = souffles.size() / 5.0;
	if souffles.is_empty(): e.pv = minf(e.pv, 1.0); j.secousse = maxf(j.secousse, 0.6); jeu.so.jouer("allume", 0.8, 0.8)
func calmer() -> void:
	orage = false; force_but = 0.0; combat.formes.sil_but = 0.0
	for i in souffles: _feu(i, 1.0, 1.8)
	souffles.clear(); jeu.so.monter(5)
# ---- Son Premier Éclat à lui : froid, en rond autour de la grande lanterne
var vise := false
func viser() -> void:
	vise = true
	var c := m.sommet; var v := e.global_position - c; var w := j.global_position - c; a0 = atan2(v.x, v.z); var da := wrapf(atan2(w.x, w.z) - a0, -PI, PI); a1 = a0 + da + 0.75 * signf(da if absf(da) > 0.05 else e.sens); ray = clampf(Vector2(v.x, v.z).length(), 4.2, 5.4); pas = 0; ml.set_shader_parameter("tire", 0.0)
	combat.formes.sil_but = 0.32; jeu.so.jouer("degaine", 0.9, 0.7, 0.0); jeu.so.effacer(9.0, 1.2)
	if not jeu.vus.has("trait_dit"): jeu.vus["trait_dit"] = true; jeu.ui.conseiller(["#roule", "esquiver", "#saute", "ou sauter quand il disparaît"], 5.0)
func _ligne(h: float, larg: float, pose: float, tenue: float, fin: float) -> void:
	var l := PackedVector3Array(); var c := m.sommet
	for i in 33: var a := lerpf(a0, a1, i / 32.0); l.append(Vector3(c.x + sin(a) * ray, e.y + h, c.z + cos(a) * ray))
	var r := TraitFeu.peindre(self, m, l, Vector3.INF, get_viewport().get_camera_3d().global_position if h > 0.5 else l[16] + Vector3.UP * 9.0, larg, pose, tenue, fin, 0.6); (r.material_override as ShaderMaterial).set_shader_parameter("froid", 1.0)
func trancher(t: float) -> void:                                          # appelé par lui à chaque image de son geste
	var s := signf(a1 - a0)
	if t < 0.95: e.cap = a0 + s * PI * 0.5
	if pas == 0 and t > 0.22: pas = 1; _ligne(0.07, 0.42, 0.55, 0.22, 0.2)                      # le trait posé au sol dit exactement où il passera
	elif pas == 1 and t > 0.80: pas = 2; jeu.so.jouer("clac", 0.6, 1.5, 0.0)
	elif pas == 2 and t >= 1.0:
		pas = 3; combat.formes.sil_but = 0.0; _ligne(1.1, 0.85, 0.03, 0.20, 0.55); _ligne(1.45, 0.30, 0.03, 0.32, 0.6); jeu.so.jouer("tranche", 1.1, 0.75, 0.0); j.secousse = maxf(j.secousse, 0.5); var c := m.sommet
		e.global_position = Vector3(c.x + sin(a1) * ray, e.y, c.z + cos(a1) * ray); e.cap = a1 + s * PI * 0.5
		var w := j.global_position - c; var x := wrapf(atan2(w.x, w.z) - a0, -PI, PI) * s; if absf(wrapf(atan2(w.x, w.z) - a0, -PI, PI)) > 2.6: x = absf(x)
		if x > -0.12 and x < absf(a1 - a0) + 0.1 and absf(Vector2(w.x, w.z).length() - ray) < 1.5 and w.y < 1.15: combat.blesser(e)
# ---- Ce que l'œil voit
func _process(dt: float) -> void:
	if e == null: return
	_air(dt)
	if orage and combat.lieu != 5: calmer()
	force = move_toward(force, force_but, dt * 0.7)
	if force > 0.001 or force_but > 0.0:
		derive += dt * 0.055 * force; m.ciel.set_shader_parameter("tempete", force); m.ciel.set_shader_parameter("derive", derive); t_vent -= dt * force
		if t_vent < 0.0:                                                       # le vent se peint en rond autour de la tour
			t_vent = 0.16; var a := randf() * TAU; var r := randf_range(8.5, 15.0); var y := randf_range(-3.0, 7.0); var l := PackedVector3Array()
			for i in 21: var q := a + i * 0.055; l.append(m.sommet + Vector3(sin(q) * r, y + i * 0.05, cos(q) * r))
			var k := TraitFeu.peindre(self, m, l, Vector3.INF, get_viewport().get_camera_3d().global_position, randf_range(0.10, 0.26), 0.22, 0.02, 0.40, 0.1); (k.material_override as ShaderMaterial).set_shader_parameter("froid", 1.0)
	if cache and tient <= 0.0: cache = false; j.visible = true
	if jeu.etat == "cine": tient = 0.0; retour = -1.0                      # une scène du jeu a pris l'image : on ne la lui reprend pas
	if tient > 0.0:
		tient -= dt; cam.global_position -= cam.global_basis.z * dt * 0.35
		if tient <= 0.0: retour = 0.0; if not combat.mort: j.actif = true
	elif retour >= 0.0:
		retour += dt / 0.7; var u := smoothstep(0.0, 1.0, retour)
		if retour >= 1.0: retour = -1.0; j.cam.current = true
		else: cam.global_transform = cam.global_transform.interpolate_with(j.cam.global_transform, clampf(u * u + dt * 6.0 * u, 0.0, 1.0)); cam.fov = lerpf(cam.fov, j.cam.fov, u)
	lame.visible = e.etat == "trait" and e.t > 0.98 and e.t < 1.75
	if e.etat != "trait" and vise:
		pas = 0; vise = false
		if combat.formes.n == 0: combat.formes.sil_but = 0.0
	if lame.visible:
		var b := Basis(Vector3.UP, e.cap); var ax := (b * combat.formes._dir(Formes.LAMES["degaine"], 0.7)).normalized(); var md := e.sq.global_transform * e.sq.get_bone_global_pose(e.sq.find_bone("hand_r")) * Vector3(0, 0.09, 0); var bx := (Vector3.UP - ax * ax.y).normalized()
		lame.global_transform = Transform3D(Basis(bx, ax, bx.cross(ax)), md); ml.set_shader_parameter("tire", smoothstep(1.75, 1.45, e.t)); ml.set_shader_parameter("vif", smoothstep(1.3, 1.0, e.t))
