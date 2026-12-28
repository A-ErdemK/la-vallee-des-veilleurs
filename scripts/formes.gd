class_name Formes extends Node3D
## Les cinq formes du veilleur. Chaque feu rallumé lui en rend une. La hampe devient fourreau, la main droite en tire une lame de feu : long silence, une seule image pour trancher, puis la lame rendue au bois d'un claquement, et c'est là que les coupes s'ouvrent.
const NOMS := ["", "Premier Éclat", "La Crue", "Chute d'Étoile", "Revers du Vent", "Les Cinq Veilles", "Dernière Ronde"]
const RANGS := ["", "Première forme", "Deuxième forme", "Troisième forme", "Quatrième forme", "Cinquième forme", "Contre"]
const CONSEILS := [[], ["#forme", "Premier Éclat : tout traverser d'un trait"], ["#forme", "garder appuyé : la Crue"], ["#forme", "en plein saut : Chute d'Étoile"], ["#roule", "puis", "#forme", "Revers du Vent"], ["#forme", "souffle plein, en frappant : Les Cinq Veilles"]]
const GESTE := ["", "degaine", "crue", "etoile", "revers", "veilles", "degaine"]; const FIN := [0.0, 2.25, 1.40, 9.0, 1.20, 5.10, 2.75]; const LIBRE := [0.0, 1.58, 0.92, 9.0, 0.66, 4.05, 2.05]
const LAMES := {"degaine": [[0.44, Vector3(0.40, 0.10, -0.91)], [0.46, Vector3(-0.90, 0.20, -0.36)], [0.98, Vector3(-0.90, 0.24, -0.36)], [1.24, Vector3(0.40, 0.10, -0.91)]],
	"crue": [[0.16, Vector3(-0.35, -0.12, -0.92)], [0.44, Vector3(-0.30, -0.06, -0.95)], [0.47, Vector3(-0.30, -0.10, 0.95)], [0.50, Vector3(0.32, 0.86, 0.38)]],
	"etoile": [[0.0, Vector3(0, 0.40, -0.92)], [0.36, Vector3(0, 0.30, -0.95)], [0.40, Vector3(0, -0.98, 0.18)]], "plantee": [[0.0, Vector3(0, -0.99, 0.10)]],
	"revers": [[0.09, Vector3(0.60, 0.05, -0.80)], [0.12, Vector3(-0.98, 0.12, -0.12)], [0.39, Vector3(-0.80, 0.30, -0.52)]],
	"veilles": [[0.60, Vector3(0.40, 0.10, -0.91)], [0.62, Vector3(-0.90, 0.20, -0.36)], [0.73, Vector3(0.32, 0.86, 0.38)], [0.84, Vector3(0.0, -0.25, 0.97)], [0.95, Vector3(0.90, 0.20, 0.36)], [1.06, Vector3(0.0, 0.05, 1.0)], [1.50, Vector3(0.0, 0.05, 1.0)], [1.72, Vector3(-0.93, -0.30, 0.10)], [2.28, Vector3(-0.93, -0.34, 0.10)], [2.52, Vector3(0.40, 0.10, -0.91)]]}
const ETUIS := {"degaine": [[0.0, Vector3(0.40, 0.10, -0.91)]], "crue": [[0.0, Vector3(0.40, 0.10, -0.91)], [0.16, Vector3(0.10, 0.42, 0.90)], [0.44, Vector3(0.10, 0.45, 0.89)], [0.50, Vector3(0.45, 0.18, -0.87)]], "etoile": [[0.0, Vector3(0.50, 0.10, -0.86)]], "plantee": [[0.0, Vector3(0.45, 0.42, -0.78)]], "revers": [[0.0, Vector3(0.42, 0.16, -0.89)]], "veilles": [[0.0, Vector3(0.40, 0.10, -0.91)]]}
var combat: Combat; var jeu: Node; var j: Joueur; var m: Monde; var n := 0; var t := 0.0; var pas := 0; var souffle := 1.0; const PLEIN := 3.0; var sil := 0.0; var sil_but := 0.0; var tire := 0.0; var tire_but := 0.0; var o := Vector3.ZERO; var d := Vector3.FORWARD; var chemin := PackedVector3Array(); var vises: Array[Eteint] = []; var roule_t := 9.0; var refus := 0.0; var montre := 0.0; var geste := ""; var gt := 0.0
var lame: MeshInstance3D; var ml: ShaderMaterial; var garde: Node3D; var lu := OmniLight3D.new(); var voile: ColorRect; var mv: ShaderMaterial; var oeil := Camera3D.new(); var retour := -1.0; var coupes: Array[MeshInstance3D] = []; var ic := 0; var vagues: Array[MeshInstance3D] = []; var vague_t := -1.0; var vague_o := Vector3.ZERO; var vague_d := Vector3.FORWARD; var pris: Array[Eteint] = []; var sommets := PackedVector3Array(); var centre := Vector3.ZERO; var dit := {}; var geants: Array[MeshInstance3D] = []; var nuee := GPUParticles3D.new(); var recul := -0.22; var tu := false; var marque := 99.0; var lieu_m := Vector3.ZERO; var encre_t := 0.0; var wc: Tween; var colonne := MeshInstance3D.new(); var vus := 0; var vide := 0.0
func preparer(c: Combat) -> void:
	combat = c; jeu = c.jeu; j = c.j; m = c.m; process_mode = Node.PROCESS_MODE_PAUSABLE; physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; process_priority = 6
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 21: for k in 2: st.set_uv(Vector2(i / 20.0, k)); st.add_vertex(Vector3(k - 0.5, i / 20.0, 0))
	for i in 20: var q := i * 2; for x in [q, q + 1, q + 2, q + 1, q + 3, q + 2]: st.add_index(x)
	ml = m.shader("lame"); lame = MeshInstance3D.new(); lame.mesh = st.commit(); lame.material_override = ml; lame.cast_shadow = 0; lame.extra_cull_margin = 3.0; lame.visible = false; add_child(lame)
	garde = Node3D.new(); add_child(garde); garde.visible = false; j._piece(garde, j._tour([[0.0, -0.17], [0.017, -0.165], [0.0185, -0.10], [0.0175, 0.05], [0.019, 0.085]], 10), j._etoffe("a8391f")); j._piece(garde, j._tour([[0.018, 0.080], [0.034, 0.090], [0.036, 0.098], [0.018, 0.108]], 12), j._etoffe("4b4f5c", 3))
	lu.light_color = Color("ff8f3c"); lu.omni_range = 7.5; lu.visible = false; add_child(lu); oeil.fov = 46.0; add_child(oeil)
	var cl := CanvasLayer.new(); cl.layer = 0; add_child(cl); voile = ColorRect.new(); voile.set_anchors_preset(Control.PRESET_FULL_RECT); voile.mouse_filter = Control.MOUSE_FILTER_IGNORE; mv = m.shader("silence"); voile.material = mv; voile.visible = false; cl.add_child(voile)
	for i in 10: var q := QuadMesh.new(); q.size = Vector2.ONE; var x := MeshInstance3D.new(); x.mesh = q; x.material_override = m.shader("coupe"); x.cast_shadow = 0; x.visible = false; x.extra_cull_margin = 4.0; add_child(x); coupes.append(x)
	_geants(); var crete := _crete(); for i in 3: var x := MeshInstance3D.new(); x.mesh = crete; x.material_override = m.shader("panache", {"tete": 1.3, "graine": i * 7.7, "rap": 2.3, "base": 0.46, "vitesse": 0.7}); x.cast_shadow = 0; x.visible = false; x.extra_cull_margin = 4.0; add_child(x); vagues.append(x)
func _geants() -> void:                                                   # les cinq gardiens de la vallée, et leur bâton
	for i in 5:
		var src: String = ["ebreche", "penche", "droit", "sans_tete", "penche"][i]; var x := MeshInstance3D.new(); x.mesh = m.modele("res://modeles/veilleurs/%s.glb" % src, null)[0]; x.material_override = m.shader("veille", {"graine": i * 5.3, "haut": 2.93}); x.cast_shadow = 0; x.extra_cull_margin = 60.0; x.visible = false; add_child(x); geants.append(x)
		var b := MeshInstance3D.new(); b.mesh = Epreuves._tube(Epreuves._crosse(3.35, 0.42), 0.055, 0.035, 7); b.material_override = x.material_override; b.cast_shadow = 0; b.extra_cull_margin = 60.0; x.add_child(b); b.position = Vector3(1.28 if i < 3 else -1.28, 0, 0.35); b.rotation.y = 0.0 if i < 3 else PI
	var pm := ParticleProcessMaterial.new(); pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX; pm.emission_box_extents = Vector3(9, 1.5, 9); pm.direction = Vector3.UP; pm.spread = 25.0; pm.initial_velocity_min = 3.0; pm.initial_velocity_max = 11.0; pm.gravity = Vector3(0.8, 0.6, 0.3); pm.damping_min = 1.5; pm.damping_max = 3.0; pm.scale_min = 0.5; pm.scale_max = 1.6; pm.turbulence_enabled = true; pm.turbulence_noise_strength = 1.2
	var cu := Curve.new(); cu.add_point(Vector2(0, 1)); cu.add_point(Vector2(0.6, 0.8)); cu.add_point(Vector2(1, 0)); var ct := CurveTexture.new(); ct.curve = cu; pm.scale_curve = ct; var q := QuadMesh.new(); q.size = Vector2(0.055, 0.08); var mt := StandardMaterial3D.new(); mt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; mt.albedo_color = Color(1.0, 0.40, 0.09) * 1.7; mt.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES; mt.disable_fog = true; mt.distance_fade_mode = BaseMaterial3D.DISTANCE_FADE_PIXEL_DITHER; mt.distance_fade_min_distance = 3.0; mt.distance_fade_max_distance = 6.0
	var qc := QuadMesh.new(); qc.size = Vector2(8.0, 22.0); colonne.mesh = qc; colonne.material_override = m.shader("colonne"); colonne.cast_shadow = 0; colonne.visible = false; add_child(colonne)
	var ge := Gradient.new(); ge.offsets = PackedFloat32Array([0.0, 0.35, 1.0]); ge.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 0.9, 0.8, 0.8), Color(1, 0.6, 0.4, 0)]); var gt2 := GradientTexture2D.new(); gt2.gradient = ge; gt2.width = 32; gt2.height = 32; gt2.fill = GradientTexture2D.FILL_RADIAL; gt2.fill_from = Vector2(0.5, 0.5); gt2.fill_to = Vector2(0.98, 0.5); mt.albedo_texture = gt2; mt.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; mt.albedo_color = Color(1.0, 0.36, 0.07) * 2.6; mt.distance_fade_mode = BaseMaterial3D.DISTANCE_FADE_PIXEL_ALPHA; q.size = Vector2(0.075, 0.11)      # des étincelles rondes, jamais des carrés
	nuee.process_material = pm; nuee.draw_pass_1 = q; nuee.material_override = mt; nuee.amount = 170; nuee.lifetime = 2.6; nuee.one_shot = true; nuee.explosiveness = 0.55; nuee.emitting = false; nuee.cast_shadow = 0; nuee.visibility_aabb = AABB(Vector3(-20, -4, -20), Vector3(40, 40, 40)); add_child(nuee)
func chauffer(p: Vector3) -> Array:                                       # tout montrer une fois derrière le rideau
	lame.visible = true; lame.global_position = p; ml.set_shader_parameter("tire", 1.0); garde.visible = true; garde.global_position = p; coupes[0].global_position = p; coupes[0].visible = true; vagues[0].global_position = p; vagues[0].visible = true; voile.visible = true; mv.set_shader_parameter("k", 0.01); geants[0].global_position = p + Vector3(0, -1.5, -3.0); geants[0].visible = true; colonne.global_position = p; colonne.visible = true; nuee.global_position = p; nuee.restart(); nuee.emitting = true; arc(p, Basis.IDENTITY, -1.0, 1.0, 1.0, 1.0); return [lame, garde, coupes[0], vagues[0], voile, geants[0], colonne]
static func _crete() -> ArrayMesh:                                        # la crête de la Crue : un croissant vu d'en haut, qui se recourbe vers l'avant
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var a := 28; var b := 7
	for i in a + 1: for k in b + 1: var u := i / float(a); var v := k / float(b); var x := u * 2.0 - 1.0; st.set_uv(Vector2(u, v)); st.add_vertex(Vector3(x * 4.2, v * 4.8 - 0.3, -1.7 * x * x + 0.45 * v * v))
	for i in a: for k in b: var q := i * (b + 1) + k; for x in [q, q + 1, q + b + 1, q + 1, q + b + 2, q + b + 1]: st.add_index(x)
	return st.commit()
func panache(pts: PackedVector3Array, dirs: PackedVector3Array, haut: float, pose := 0.10, tenue := 0.12, fin := 0.55, vitesse := 1.0) -> MeshInstance3D:      # un ruban de grand feu : le bord bas suit les points, la crête part dans dirs
	var v := PackedVector3Array(); var uv := PackedVector2Array(); var ix := PackedInt32Array(); var nb := pts.size() - 1; var long := 0.0; for i in nb: long += pts[i].distance_to(pts[i + 1])
	for i in nb + 1: v.append(pts[i]); v.append(pts[i] + dirs[i] * haut); uv.append(Vector2(i / float(nb), 0)); uv.append(Vector2(i / float(nb), 1))
	for i in nb: var q := i * 2; ix.append_array([q, q + 1, q + 2, q + 1, q + 3, q + 2])
	var ar := []; ar.resize(Mesh.ARRAY_MAX); ar[Mesh.ARRAY_VERTEX] = v; ar[Mesh.ARRAY_TEX_UV] = uv; ar[Mesh.ARRAY_INDEX] = ix; var am := ArrayMesh.new(); am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, ar)
	var r := MeshInstance3D.new(); r.mesh = am; r.cast_shadow = 0; r.extra_cull_margin = 3.0; r.top_level = true; add_child(r); r.global_transform = Transform3D.IDENTITY; var ma := m.shader("panache", {"graine": randf() * 40.0, "rap": maxf(1.6, long / (0.77 * haut)), "vitesse": vitesse}); r.material_override = ma
	var w := r.create_tween(); w.tween_method(func(x: float) -> void: ma.set_shader_parameter("tete", x), 0.0, 1.2, pose); w.tween_interval(tenue); w.tween_method(func(x: float) -> void: ma.set_shader_parameter("queue", x); ma.set_shader_parameter("force", 1.0 - 0.45 * x), 0.0, 1.2, fin).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN); w.tween_callback(r.queue_free); return r
func arc(o_: Vector3, b: Basis, a0: float, a1: float, r: float, haut: float, pose := 0.05, tenue := 0.10, fin := 0.35) -> MeshInstance3D:      # le demi-tour de la lame, en croissant
	var p := PackedVector3Array(); var q := PackedVector3Array()
	for i in 33: var a := lerpf(a0, a1, i / 32.0); var e := b * Vector3(sin(a), 0, cos(a)); p.append(o_ + e * r); q.append(e)
	return panache(p, q, haut, pose, tenue, fin, 1.6)
func _dir(tab: Array, x: float) -> Vector3:
	var a: Array = tab[0]
	for c: Array in tab:
		if x < float(c[0]): return (a[1] as Vector3).normalized().slerp((c[1] as Vector3).normalized(), smoothstep(float(a[0]), float(c[0]), x)) if a != c else c[1]
		a = c
	return a[1]
func m_sol_(p: Vector3) -> Vector3: return Vector3(p.x, m.sous(p), p.z)
func _sol(p: Vector3) -> Vector3:
	var s := j._rayon(p + Vector3.UP * 1.5, p + Vector3.DOWN * 2.6, 1); return s.position if s and (s.position as Vector3).y > Monde.MER - 0.3 else Vector3.INF
func _tracer(de: Vector3, dir: Vector3, l: float) -> PackedVector3Array:   # le trajet au sol, arrêté par un mur, un vide ou l'eau
	var r := PackedVector3Array([de]); var p := de; var fait := 0.0
	while fait < l:
		var q := p + dir * 0.4; var s := _sol(q); if s == Vector3.INF or absf(s.y - p.y) > 0.62: break
		if j._rayon(p + Vector3.UP * 0.9, s + Vector3.UP * 0.9 + dir * 0.35, 3): break
		r.append(s); p = s; fait += 0.4
	return r
# ---- Choisir
func gagner(x: float) -> void: var av := floorf(souffle); souffle = minf(PLEIN, souffle + x * (1.4 if jeu.sac.porte(7) else 1.0)); if floorf(souffle) > av: jeu.so.jouer("luciole", 0.45, 0.9 + 0.2 * souffle, 0.0)
func nb() -> int: return 5 if jeu.fini else jeu._nb()
func _physics_process(dt: float) -> void:
	if j == null: return
	refus = maxf(0.0, refus - dt * 3.0); montre = maxf(0.0, montre - dt); roule_t = 0.0 if j.etat == "roule" else roule_t + dt
	if combat.lieu < 0: souffle = minf(PLEIN, souffle + dt * 0.5)
	if n == 0:
		if j.actif and j.combats and jeu.etat == "jeu" and nb() > 0 and Input.is_action_just_pressed("forme"): _choisir()
		return
	if j.etat != "forme" or combat.mort: _finir(false); return
	t += dt; gt += dt; j.arme = 3.2; j.f_vit = Vector3(0, -6.0 if j.is_on_floor() == false else -0.5, 0)
	match n:
		1: _eclat()
		2: _crue()
		3: _etoile(dt)
		4: _revers()
		5: _veilles()
		6: _derniere()
	if n > 0 and t > LIBRE[n]:                                             # la pose est rendue au joueur dès qu'il bouge
		var e := Input.get_vector("gauche", "droite", "avance", "recule"); if t > FIN[n] or j.actif and (e.length() > 0.3 or Input.is_action_just_pressed("frappe") or Input.is_action_just_pressed("saute") or Input.is_action_just_pressed("roule")): _finir(true)
func _choisir() -> void:
	var k := 0; var haut := j.global_position.y - m.sous(j.global_position); cible = null
	for e in combat.tous: if e.etat == "brise" and e.global_position.distance_to(j.global_position) < 5.5 and (cible == null or e.t < cible.t): cible = e
	if cible and j.is_on_floor() and j.etat in ["sol", "frappe", "serre", "roule"]: _lancer(6); return
	if j.etat == "frappe" and nb() >= 5 and souffle >= PLEIN - 0.01: k = 5
	elif j.etat in ["air", "plane"] and nb() >= 3 and haut > 1.6: k = 3
	elif roule_t < 0.35 and nb() >= 4 and j.is_on_floor(): k = 4
	elif j.etat in ["sol", "frappe", "serre", "roule"] and j.is_on_floor() and j.geste <= 0.3: k = 1
	if k == 0: return
	if souffle < 0.99: refus = 1.0; montre = 2.0; jeu.so.jouer("pas_souffle", 0.6); return
	_lancer(k)
func _viser(l: float) -> void:                                            # vers l'ennemi que l'on regarde, sinon là où pousse le joueur, sinon devant soi
	var e := Input.get_vector("gauche", "droite", "avance", "recule"); var av := Vector3(-sin(j.lacet), 0, -cos(j.lacet)); var v := Vector3(cos(j.lacet), 0, -sin(j.lacet)) * e.x - av * e.y; d = v.normalized() if v.length() > 0.2 else j.regard; var note := 1e9; var mieux: Eteint = null
	for x in combat.tous:
		if not x.vivant(): continue
		var w := x.global_position - j.global_position; w.y = 0.0; var q := w.length() - 4.0 * w.normalized().dot(d if v.length() > 0.2 else av); if w.length() < l and w.length() > 0.05 and q < note: note = q; mieux = x
	if mieux: d = mieux.global_position - j.global_position
	d.y = 0.0; d = d.normalized() if d.length() > 0.05 else j.regard; j.regard = d
func _lancer(k: int) -> void:
	n = k; t = 0.0; pas = 0; o = j.global_position; souffle -= PLEIN if k == 5 else (1.0 if k < 6 else 0.0); montre = 4.0; vises.clear(); j.etat = "forme"; j.vrille = 0.0; j.tampon_f = 0.0; j.attente = ""; j.immobile = 0.0; j.velocity = Vector3.ZERO; j.f_vit = Vector3.ZERO; _viser(11.0); _jouer(GESTE[k], 0.06); tire = 0.0; tire_but = 0.0; if k != 1: dit[k] = true
	jeu.so.jouer("degaine", 0.55, 1.0 if k != 4 else 1.35)
	if k in [1, 5, 6]: sil_but = 1.0; jeu.so.effacer(16.0, 2.9 if k == 5 else 1.6)
	if k == 6: jeu.ui._cons += 1; jeu.ui.fondu(jeu.ui.conseil, 0.0, 0.12); t = 0.30; gt = 0.30; j.ap.seek(0.30, true); d = ((cible.global_position - o) * Vector3(1, 0, 1)).normalized(); j.regard = d; cible.gel = 3.0; _figer(14.0, 1.4)
	if k != 1: jeu.ui.forme(RANGS[k], NOMS[k])                             # la première attend de savoir si l'on garde appuyé
func _jouer(g: String, f: float) -> void: geste = g; gt = 0.0; j.anim = ""; j.jouer(g, 1.0, f)
func _finir(propre: bool) -> void:
	if vide > 0.0: Engine.time_scale = 1.0
	n = 0; vide = 0.0; tu = false; recul = -0.22; sil_but = 0.0; for x in geants: x.visible = false
	j.lanterne.visible = true; tire_but = 0.0; j.vrille = 0.0; j.fourreau = Vector3.ZERO; if oeil.current: retour = 0.0
	if propre and j.etat == "forme": j.etat = "sol" if j.is_on_floor() else "air"; j.velocity = Vector3.ZERO; j.anim = ""; j.intouchable = maxf(j.intouchable, 0.35)
# ---- Trancher
func _toucher(e: Eteint, k: int, v: Vector3, etoiles := 1) -> void:
	if not e.vivant(): return
	e.gel = 0.0; e.toucher(k, v); combat._heurt(e.milieu(), 2.3, randf() * TAU); combat._gerbe(e.milieu(), v); combat.gic.jaillir(e.milieu(), v + v.cross(Vector3.UP) * randf_range(-0.6, 0.6), 1.5)
	for i in etoiles: _coupe(e.milieu() + Vector3(0, randf_range(-0.2, 0.25), 0), randf_range(3.8, 5.0), (0.35 + i * PI / etoiles) * (1.0 if randf() < 0.5 else -1.0), 0.035 * i)
func _coupe(p: Vector3, e: float, a: float, delai := 0.0) -> void:
	var x := coupes[ic]; ic = (ic + 1) % coupes.size(); x.global_position = p; x.scale = Vector3.ONE * e; var ma: ShaderMaterial = x.material_override; ma.set_shader_parameter("incl", a); ma.set_shader_parameter("age", 0.0); var w := x.create_tween(); w.tween_interval(delai + 0.001); w.tween_callback(func() -> void: x.visible = true); w.tween_method(func(y: float) -> void: ma.set_shader_parameter("age", y), 0.0, 1.0, 0.34); w.tween_callback(func() -> void: x.visible = false)
func _choc(p: Vector3, fort: float, sens := Vector2(0, -9)) -> void:                              # l'image d'encre, la secousse, le temps qui se retient
	jeu._impact(p); j.secousse = maxf(j.secousse, 0.55 * fort); Touches.vibrer(0.6, minf(1.0, 0.8 * fort), 0.28); combat._geler(0.135 * fort); j.pousser(sens.x * fort, sens.y * fort)
func _figer(r: float, s: float) -> void: for e in combat.tous: if e.vivant() and e.global_position.distance_to(j.global_position) < r: e.gel = maxf(e.gel, s)
func _regarder(p: Vector3, dir: Vector3) -> void:                         # coupe : le veilleur de face, au premier plan, ceux qu'il vient de traverser derrière lui
	if not jeu.opt.get("eclats", true) or vises.is_empty(): return
	var cote := dir.cross(Vector3.UP); combat.fau[combat.fau_i] = Vector4(p.x, p.z, atan2(dir.x, dir.z), 0.0); combat.fau_i = 1 - combat.fau_i      # la course a couché l'herbe devant lui
	for x: Array in [[-1.25, 2.9], [1.25, 2.9], [-0.8, 2.4], [0.8, 2.4]]:
		var q := p + dir * float(x[1]) + cote * float(x[0]); q.y = maxf(p.y + 0.95, m.sous(q + Vector3.UP * 2.0) + 0.75); if j._rayon(p + Vector3.UP * 1.1, q + (q - p).normalized() * 0.3, 3): continue
		oeil.look_at_from_position(q, p + Vector3.UP * 1.12 - dir * 1.6 + cote * float(x[0]) * -0.30); oeil.fov = 52.0; oeil.current = true; retour = -1.0; j.lacet = atan2(dir.x, dir.z); j.souris_t = 0.0; return
func _eclat() -> void:
	if pas == 0 and t > 0.26 and Input.is_action_pressed("forme") and nb() >= 2: n = 2; t = 0.0; pas = 0; sil_but = 0.0; _jouer("crue", 0.08); jeu.ui.forme(RANGS[2], NOMS[2]); return
	if pas == 0 and t > 0.28: pas = 1; _figer(14.0, 1.35); jeu.so.jouer("clac", 0.5, 1.5); jeu.ui.forme(RANGS[1], NOMS[1])
	elif pas == 1 and t >= 0.455:                                         # une image : il était là, il est derrière eux
		pas = 2; _viser(11.0); chemin = _tracer(o, d, 8.4); var f := chemin[chemin.size() - 1]
		for e in combat.tous: if e.vivant() and Geometry3D.get_closest_point_to_segment(e.global_position, o, f).distance_to(e.global_position) < 1.7: vises.append(e)
		tire = 1.0; tire_but = 1.0; jeu.so.jouer("tranche", 1.1); _deplacer(f); j.coup = 1.0
		var li := PackedVector3Array(); for p in chemin: li.append(p + Vector3.UP * 1.12)
		if li.size() > 2: TraitFeu.peindre(self, m, li, Vector3.INF, j.cam.global_position, 0.17, 0.03, 0.90, 0.10, 0.5)
		_de_cote(f); _traversee()
		if not oeil.current: arc(f + Vector3.UP * 1.15, Basis(Vector3.UP, atan2(d.x, d.z)) * Basis(Vector3.BACK, 0.16), 1.7, -2.0, 1.15, 1.5, 0.04, 0.16, 0.4)
	elif pas == 2 and t > 0.84: pas = 3; _regarder(chemin[chemin.size() - 1], d)      # on passe devant lui : la lame rentre, eux tiennent encore debout
	elif pas == 3 and t > 1.24: pas = 4; tire_but = 0.0
	elif pas == 4 and t >= 1.42:                                          # le bois claque : tout s'ouvre
		pas = 5; tire = 0.0; sil_but = 0.0; jeu.so.jouer("clac", 1.0); encre_t = 0.38; _sillon(chemin.slice(0, maxi(4, chemin.size() - 4)), 1.5)
		if vises.is_empty(): jeu.so.jouer("rallume", 0.35, 0.8); j.secousse = maxf(j.secousse, 0.3)
		else: jeu.so.jouer("coupes", 1.2); jeu.so.jouer("frappe_sol", 1.1, 0.85); _choc(vises[0].milieu(), 1.2, Vector2(10, -1))
		for i in vises.size(): _ouvrir_un(vises[i], i)
func _ouvrir_un(e: Eteint, i: int) -> void:                               # une grande balafre par ennemi, l'une après l'autre : tac, tac, tac
	if i > 0: await get_tree().create_timer(0.075 * i, false, false, true).timeout
	if not is_instance_valid(e): return
	var p := e.milieu(); _toucher(e, 8, d, 1); balafre(p, [0.52, -0.34, 0.16, -0.62, 0.38][i % 5], 3.4, 0.62, 0.10)
func _de_cote(f: Vector3) -> void:                                        # vu de côté, d'assez loin : on voit la lame passer au travers d'eux
	if not jeu.opt.get("eclats", true) or vises.is_empty(): return
	var c := (o + f) * 0.5; var co := d.cross(Vector3.UP); if co.dot(j.cam.global_position - c) < 0.0: co = -co
	var q := _libre(c, [(co - d * 0.35).normalized(), (-co - d * 0.35).normalized(), co, -co], clampf(o.distance_to(f) * 0.86, 5.0, 7.4), 1.25); if q != Vector3.INF: _oeil(q, c + Vector3.UP * 1.25 + d * 0.5, 47.0, -0.55)
func _traversee() -> void:                                                # la traînée de la lame : une nappe de feu couchée dans le vent de la course
	if chemin.size() < 4: return
	var a := PackedVector3Array(); var h := PackedVector3Array(); var b := PackedVector3Array(); var nb := chemin.size()
	for i in nb: var u := i / float(nb - 1); a.append(chemin[i] + Vector3.UP * (1.12 + 0.10 * sin(u * PI))); h.append((Vector3.UP * (0.55 + 0.45 * u) - d * 0.75).normalized()); b.append((Vector3.DOWN * 0.8 - d * 0.75).normalized())
	panache(a, h, 1.45, 0.06, 0.14, 0.42, 1.8); panache(a, b, 0.42, 0.06, 0.08, 0.34, 1.8)
var cible: Eteint; var rondes := 0; var fente_t := 9.0; var fente_a := 0.3; var fente_p := Vector3.ZERO
func _derniere() -> void:                                                 # il traverse, souffle sa lanterne ; le noir ; il la rallume, et l'image elle-même est tranchée
	var cadre: bool = jeu.opt.get("eclats", true)
	if pas == 0 and t >= 0.455:
		pas = 1; rondes += 1; var l := (cible.global_position - o) * Vector3(1, 0, 1); chemin = _tracer(o, d, l.length() + 2.5); var f := chemin[chemin.size() - 1]; vises.append(cible); tire = 1.0; tire_but = 1.0; jeu.so.jouer("tranche", 1.2, 0.92); _deplacer(f); j.coup = 1.0; Touches.vibrer(0.5, 0.9, 0.10)
		var li := PackedVector3Array(); for k in 13: li.append((o - d * 5.0).lerp(f + d * 5.0, k / 12.0) + Vector3.UP * 1.15)
		TraitFeu.peindre(self, m, li, Vector3.INF, j.cam.global_position, 0.13, 0.03, 0.50, 0.10, 0.5); _regarder(f, d); arc(f + Vector3.UP * 1.15, Basis(Vector3.UP, atan2(d.x, d.z)) * Basis(Vector3.BACK, 0.16), 1.7, -2.0, 1.15, 1.5, 0.04, 0.16, 0.4)
	elif pas == 1 and rondes > 2 and t > 0.62 and t < 0.90: t = 0.92; gt = 0.92; j.ap.seek(0.92, true)      # on la connaît : l'attente se raccourcit
	elif pas == 1 and t >= 0.96: pas = 2; jeu.so.jouer("souffle", 1.0, 1.5); jeu.so.taire(0.22)      # il souffle sa propre flamme
	elif pas == 2 and t >= 1.14: pas = 3; tire_but = 0.0; tire = 0.0; j.lanterne.visible = false; vide = 1.0 if cadre else vide
	elif pas == 3 and t >= 1.42:
		pas = 4; vide = 0.0; sil_but = 0.0; encre_t = 0.85; j.lanterne.visible = true; var p := cible.milieu(); fente_a = 0.30 if d.dot(j.cam.global_basis.x) > 0.0 else -0.30; fente_p = p
		if cadre:
			var co := d.cross(Vector3.UP); var q := _libre((p + j.global_position) * 0.5 - Vector3.UP * 1.0, [co, -co, (co - d * 0.4).normalized(), (-co - d * 0.4).normalized()], 6.4, 1.0); if q != Vector3.INF: _oeil(q, (p + j.global_position) * 0.5 + Vector3.UP * 0.35, 48.0, 0.5)
			fente_t = 0.0
		jeu.so.jouer("clac", 1.2, 0.9); jeu.so.jouer("coupes", 1.3, 0.85); jeu.so.jouer("frappe_sol", 1.2, 0.75); jeu.so.jouer("allume", 0.6, 1.3, 0.0); _sillon(chemin.slice(0, maxi(4, chemin.size() - 5)), 1.3); _choc(p, 1.5, Vector2(12, -2)); _toucher(cible, 13, d, 2); _entaille(p)
	elif pas == 4 and t > 1.98: pas = 5; if oeil.current: retour = 0.0
func _entaille(p: Vector3) -> void:                                       # la flamme jaillit dans le sens de la coupe, des deux côtés du corps
	balafre(p, fente_a, 3.6, 0.70, 0.14)
func balafre(p: Vector3, a: float, long: float, haut: float, tenue := 0.22) -> void:      # une longue coupe de feu en travers de l'image, inclinée de a
	var b := get_viewport().get_camera_3d().global_basis; var u := b.x * cos(a) - b.y * sin(a); var h := (b.y * cos(a) + b.x * sin(a)).normalized()
	var q := PackedVector3Array(); for i in 29: var k := i / 28.0 * 2.0 - 1.0; q.append(p + u * long * k + h * long * 0.16 * (1.0 - k * k) + b.z * 0.35)
	TraitFeu.peindre(self, m, q, p - h * long * 2.0, get_viewport().get_camera_3d().global_position, haut * 1.5, 0.05, tenue, 0.34, 0.35)
	q = PackedVector3Array(); var g := PackedVector3Array(); for i in 13: var k := i / 12.0 * 2.0 - 1.0; q.append(p + u * long * 0.72 * k + h * long * 0.115 * (1.0 - k * k) + b.z * 0.3); g.append((h * 0.35 + u * 0.9 + Vector3.UP * 0.5).normalized())
	panache(q, g, haut, 0.05, tenue, 0.45, 1.4)
func _colonne(p: Vector3, taille: float, tenue: float) -> void:           # la grande langue de feu qui monte au ciel
	var vc := get_viewport().get_camera_3d().global_position; colonne.global_transform = Transform3D(Basis(Vector3.UP, atan2(vc.x - p.x, vc.z - p.z)).scaled(Vector3.ONE * taille), p + Vector3.UP * (11.0 * taille - 0.6)); colonne.visible = true; if wc: wc.kill()
	var mc: ShaderMaterial = colonne.material_override; mc.set_shader_parameter("graine", randf() * 30.0); mc.set_shader_parameter("queue", 0.0); wc = colonne.create_tween(); wc.tween_method(func(x: float) -> void: mc.set_shader_parameter("tete", x), 0.15, 1.12, 0.20).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC); wc.tween_interval(tenue); wc.tween_method(func(x: float) -> void: mc.set_shader_parameter("queue", x), 0.01, 1.4, 0.72 * minf(1.0, 0.3 + taille)).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD); wc.tween_callback(func() -> void: colonne.visible = false)
func _deplacer(f: Vector3) -> void: j.global_position = f + Vector3.UP * 0.03; j.reset_physics_interpolation(); j.dernier_sur = f
func _sillon(c: PackedVector3Array, h: float) -> void:                    # le trajet s'ouvre en deux nappes de feu, comme une terre labourée
	if c.size() < 3: return
	var p := PackedVector3Array(); var g := PackedVector3Array(); var r := PackedVector3Array(); var l := (c[c.size() - 1] - c[0]).normalized().cross(Vector3.UP).normalized()
	for x in c: p.append(x + Vector3.DOWN * 0.1); g.append((Vector3.UP * 0.86 + l * 0.52).normalized()); r.append((Vector3.UP * 0.80 - l * 0.60).normalized())
	panache(p, g, h, 0.08, 0.16, 0.65); panache(p, r, h * 0.86, 0.08, 0.10, 0.6)
func _buisson(p: Vector3) -> void:                                        # le feu jaillit de la coupe, face à l'œil : un bouquet de crosses
	var c := get_viewport().get_camera_3d().global_position; var v := (p - c) * Vector3(1, 0, 1); v = v.normalized() if v.length() > 0.1 else Vector3.FORWARD; var l := v.cross(Vector3.UP)
	for k in 2:
		var q := PackedVector3Array(); var g := PackedVector3Array(); var s := 1.0 if k == 0 else -1.0; for i in 13: var u := i / 12.0 * 2.0 - 1.0; q.append(p + l * u * s * (2.1 - 0.5 * k) + v * (0.3 - 0.5 * k) + Vector3.DOWN * 0.15); g.append((Vector3.UP + l * u * s * 0.35).normalized())
		panache(q, g, 3.5 - 0.9 * k, 0.07, 0.20, 0.55, 1.3)
func _crue() -> void:
	if pas == 0 and t > 0.10: pas = 1; encre_t = 1.05; tire_but = 1.0; tire = maxf(tire, 0.3); jeu.so.jouer("inspire", 0.7, 1.25)
	elif pas == 1 and t >= 0.49:
		pas = 2; _viser(12.0); jeu.so.jouer("crue", 1.15); j.secousse = maxf(j.secousse, 0.7); Touches.vibrer(0.7, 0.8, 0.5); j.coup = 0.8
		var b := Basis(Vector3.UP, atan2(d.x, d.z)); var p := PackedVector3Array(); var q := PackedVector3Array(); var c := j.global_position + Vector3.UP * 1.1
		for i in 25: var a := lerpf(-2.5, 1.7, i / 24.0); var e := b * Vector3(0.30 * sin(a) - 0.1, sin(a), cos(a)).normalized(); p.append(c + e * 1.2); q.append(e)
		panache(p, q, 2.6, 0.05, 0.14, 0.4, 1.6); vague_t = 0.0; vague_o = j.global_position; vague_d = d; pris.clear(); combat._ronde(j.global_position + d * 0.6, 3.0)
	elif pas == 2 and t > 1.05: pas = 3; tire_but = 0.0
func _vague(dt: float) -> void:
	vague_t += dt; var u := vague_t / 1.25; var b := Basis(Vector3.UP, atan2(vague_d.x, vague_d.z))
	for i in 3:
		var w := clampf(u - 0.09 * i, 0.0, 1.0); var l := 1.0 + 13.5 * (1.0 - pow(1.0 - w, 1.7)) - 0.9 * i; var p := vague_o + vague_d * l; var s := _sol(Vector3(p.x, vagues[i].global_position.y if w > 0.02 else vague_o.y, p.z)); p.y = s.y if s != Vector3.INF else maxf(m.sous(p + Vector3.UP * 2.0), Monde.MER)
		var h := smoothstep(0.0, 0.22, w) * (1.75 - 0.42 * i); vagues[i].visible = w > 0.0 and w < 1.0; vagues[i].global_transform = Transform3D(b.scaled_local(Vector3(0.60 + 0.68 * smoothstep(0.0, 0.5, w), maxf(0.05, h), 1.0)), p); (vagues[i].material_override as ShaderMaterial).set_shader_parameter("force", smoothstep(1.0, 0.62, w))
		if i == 0 and w < 0.85:
			for e in combat.tous:
				var v := e.global_position - vague_o; var x := v.dot(vague_d)
				if not e.vivant() or pris.has(e) or x < -0.5 or x > l + 0.9 or absf(v.dot(b.x)) > 5.0 or absf(e.global_position.y - p.y) > 2.4: continue
				pris.append(e); _toucher(e, 9, vague_d); jeu.so.jouer("coupes", 0.8, 0.85)
				if pris.size() == 1: _choc(e.milieu(), 0.8, Vector2(0, 9))
	if u > 1.2:
		vague_t = -1.0
		for x in vagues: x.visible = false
func _etoile(dt: float) -> void:
	if geste == "etoile":
		if t < 0.39: j.f_vit = Vector3(d.x * 2.0, 5.5 * (1.0 - t / 0.36), d.z * 2.0); tire_but = 1.0; if pas == 0:
				pas = 1; tire = 0.4; encre_t = 1.15; var s0 := _sol(j.global_position + Vector3.DOWN * 0.5); s0 = s0 if s0 != Vector3.INF else m_sol_(j.global_position); var li := PackedVector3Array(); for k in 9: li.append((j.global_position + Vector3.UP * 14.0).lerp(s0, k / 8.0))
				TraitFeu.peindre(self, m, li, Vector3.INF, j.cam.global_position, 0.07, 0.10, 0.22, 0.10, 0.6)      # un fil de feu tombe du ciel : c'est là qu'il va frapper
		else:
			if pas == 1: pas = 2; _viser(9.0); jeu.so.jouer("tranche", 0.9, 0.8); j.coup = 1.0
			j.f_vit = d * 9.0 + Vector3.DOWN * 44.0
			if j.is_on_floor() or Monde.MER - j.global_position.y > 0.2 or t > 4.0:
				var ok := j.is_on_floor(); if not ok: _finir(true); return
				_jouer("plantee", 0.0); pas = 3; o = j.global_position; encre_t = 0.55; _colonne(o + (o - j.cam.global_position).slide(Vector3.UP).normalized() * 1.2, 0.62, 0.12); nuee.global_position = o; nuee.restart(); nuee.emitting = true; j.elans = j.elans_max; j.ecrase_v = -2.6; j.vmax = 0.0; jeu.so.jouer("frappe_sol", 1.3); jeu.so.jouer("crue", 0.9, 1.15); combat._ronde(o + Vector3.UP * 0.05, 6.4); combat._gerbe(o + Vector3.UP * 0.3, Vector3.UP); var touche := false
				var a0 := atan2(-sin(j.lacet), -cos(j.lacet))      # jamais une branche droit vers l'œil
				for i in 5:
					var e := Vector3(sin(a0 + i * TAU / 5.0), 0, cos(a0 + i * TAU / 5.0)); var c := _tracer(o, e, 5.6); if c.size() < 4: continue
					var q := PackedVector3Array(); for x in c: q.append((Vector3.UP * 0.92 + e * 0.38).normalized())
					panache(c, q, 3.2, 0.10, 0.07, 0.36)
				for e in combat.tous: if e.vivant() and e.global_position.distance_to(o) < 5.6: _toucher(e, 10, ((e.global_position - o) * Vector3(1, 0, 1)).normalized(), 2); touche = true
				if touche: jeu.so.jouer("coupes", 0.9)
				_choc(o + Vector3.UP, 1.1, Vector2(0, -11)); marque = 0.0; lieu_m = Vector3(o.x, o.z, a0); if not touche: j.secousse = 0.9
	else:
		if gt > 0.55: tire_but = 0.0
		if gt > 0.62: var e := Input.get_vector("gauche", "droite", "avance", "recule"); if gt > 1.0 or j.actif and (e.length() > 0.3 or Input.is_action_just_pressed("frappe") or Input.is_action_just_pressed("saute")): _finir(true)
func _revers() -> void:
	if pas == 0: pas = 1; tire = 0.5; tire_but = 1.0; encre_t = 0.62
	elif pas == 1 and t >= 0.115:
		pas = 2; _viser(9.0); jeu.so.jouer("tranche", 1.0, 1.15); jeu.so.jouer("vague", 0.5, 1.5); j.coup = 0.7; var b := Basis(Vector3.UP, atan2(d.x, d.z)); var c := j.global_position + Vector3.UP * 1.05
		arc(c, b * Basis(Vector3.BACK, 0.22), 2.6, -3.4, 1.25, 2.3, 0.14, 0.05, 0.4); var lg := PackedVector3Array(); for k in 17: lg.append(c + d * 2.6 + b * Vector3(lerpf(-13.0, 13.0, k / 16.0), lerpf(-0.9, 1.5, k / 16.0), 0.0))
		TraitFeu.peindre(self, m, lg, Vector3.INF, j.cam.global_position, 0.16, 0.04, 0.24, 0.12, 0.5)
		var f := arc(c + Vector3.UP * 0.9, b * Basis(Vector3.BACK, -1.12), 1.55, -1.55, 2.1, 3.0, 0.05, 0.34, 0.35); f.create_tween().tween_property(f, "global_position", d * 9.5, 0.62).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT); var touche := false
		for e in combat.tous:
			if not e.vivant(): continue
			var v := e.global_position - j.global_position; v.y = 0.0; var x := v.dot(d); if v.length() < 3.6 or x > 0.0 and x < 9.0 and absf(v.dot(b.x)) < 3.2: _toucher(e, 11, v.normalized()); touche = true
		if touche: jeu.so.jouer("coupes", 0.8, 1.15); _choc(j.global_position + d * 2.0 + Vector3.UP, 0.8, Vector2(-12, 0))
	if t > 0.115 and t < 0.39: j.vrille = -smoothstep(0.115, 0.39, t) * TAU; j.f_vit = d * 5.0 + Vector3.DOWN * 2.0
	else: j.vrille = 0.0
	if pas == 2 and t > 0.72: pas = 3; tire_but = 0.0
func _geant(i: int, cle: String, v: float) -> void: (geants[i].material_override as ShaderMaterial).set_shader_parameter(cle, v)
func _oeil(q: Vector3, vise: Vector3, champ: float, r := -0.22) -> void: oeil.look_at_from_position(q, vise); oeil.fov = champ; oeil.current = true; retour = -1.0; recul = r
func _libre(p: Vector3, dirs: Array, loin: float, haut: float) -> Vector3:     # le premier point de vue que rien ne bouche
	for l: float in [1.0, 0.8, 0.6]:
		for x: Vector3 in dirs:
			var q := p + x * loin * l; q.y = maxf(p.y + haut * l, m.sous(q + Vector3.UP * 6.0) + 0.5); var s := (q - p).cross(Vector3.UP).normalized() * (1.6 if loin > 10.0 else 0.3); if not j._rayon(p + Vector3.UP * 1.3, q + (q - p).normalized() * 0.4, 3) and not j._rayon(q - s, q + s, 3) and not j._rayon(p + Vector3.UP * 1.3, q - s, 3) and not j._rayon(p + Vector3.UP * 1.3, q + s, 3): return q
	return Vector3.INF
func _veilles() -> void:                                                   # garde, étoile vue du ciel, les cinq gardiens se dressent, la lame rentre, tout s'embrase
	var cadre: bool = jeu.opt.get("eclats", true)
	if pas == 0:
		pas = 1; vus += 1; _figer(20.0, 3.4); jeu.so.jouer("inspire", 0.9, 0.7); var c := Vector3.ZERO
		for e in combat.tous: if e.vivant() and e.global_position.distance_to(o) < 9.0: vises.append(e); c += e.global_position
		centre = c / vises.size() if not vises.is_empty() else o + d * 4.0; var haut_ := combat.au_sommet(); var axe := m.sommet if haut_ else centre; axe.y = o.y if haut_ else centre.y; var a0 := atan2(o.x - axe.x, o.z - axe.z); sommets = PackedVector3Array([o])      # là-haut, l'étoile se trace autour de la grande lanterne : jamais un pas dans le vide
		for i in 5:
			var a := a0 + (i + 1) * TAU * 0.4; var p := Vector3.INF; var r := 4.6
			while r > 0.9 and p == Vector3.INF:
				var q := axe + Vector3(sin(a), 0, cos(a)) * minf(r, 4.2 if haut_ else 9.0); r -= 0.5; p = _sol(Vector3(q.x, axe.y, q.z))
				if p != Vector3.INF and (absf(p.y - axe.y) > 1.3 or not haut_ and j._rayon(centre + Vector3.UP, p + Vector3.UP, 3)): p = Vector3.INF
				if haut_: break
			sommets.append(p if p != Vector3.INF else o)
		if vus > 2: t = 0.40; gt = 0.40; j.ap.seek(0.40, true)                # on la connaît : la garde se raccourcit
		elif cadre: var co := d.cross(Vector3.UP); var q := _libre(o, [(d * 0.9 + co * 0.55).normalized(), (d * 0.9 - co * 0.55).normalized(), co, -co], 2.1, 0.55); if q != Vector3.INF: _oeil(q, o + Vector3.UP * 1.08, 40.0, -0.55)
	elif pas == 1 and t > 0.34: pas = 2; jeu.so.jouer("clac", 0.5, 1.5)
	elif pas == 2 and t > 0.55:
		pas = 3
		if cadre: var v := (o - centre) * Vector3(1, 0, 1); v = v.normalized() if v.length() > 0.1 else -d; var q := _libre(centre, [v * 0.35 + Vector3.ZERO, -v * 0.35, v.cross(Vector3.UP) * 0.35], 9.0, 9.5); if q != Vector3.INF: _oeil(q, centre + Vector3.UP * 0.6, 62.0, 0.9)
	for i in 5:
		if pas == i + 3 and t >= 0.62 + 0.11 * i:
			pas = i + 4; var de := sommets[i]; var a := sommets[i + 1]; var v := (a - de) * Vector3(1, 0, 1); d = v.normalized() if v.length() > 0.1 else d; j.regard = d; j.pivot.rotation.y = atan2(d.x, d.z); _deplacer(a); tire = 1.0; tire_but = 1.0; jeu.so.jouer("tranche", 0.55, 0.85 + 0.10 * i, 0.0); j.secousse = maxf(j.secousse, 0.35); Touches.vibrer(0.4, 0.5, 0.08)
			var vue := oeil.global_position if oeil.current else j.cam.global_position; var li := PackedVector3Array(); for k in 17: li.append((de - d * 9.0).lerp(a + d * 9.0, k / 16.0) + Vector3.UP * (1.05 + 0.10 * (i % 3)))      # le trait sort du cadre des deux côtés
			if de.distance_to(a) > 0.5: TraitFeu.peindre(self, m, li, Vector3.INF, vue, 0.24, 0.04, 0.72 - 0.11 * i, 0.08, 0.5)
			if i < 4: arc(a + Vector3.UP * 1.1, Basis(Vector3.UP, atan2(d.x, d.z)) * Basis(Vector3.BACK, [0.2, -1.1, 1.4, -0.2, 0.9][i]), 1.6, -1.8, 1.0, 1.3, 0.03, 0.08, 0.3)
	if pas == 8 and t > 1.50:                                              # au premier plan le veilleur ; derrière, ceux d'avant
		pas = 9; var f := j.global_position; var haut_ := combat.au_sommet(); var av := ((f - (m.sommet if haut_ else centre)) * Vector3(1, 0, 1)).normalized(); d = av if av.length() > 0.5 else d; j.regard = d; j.pivot.rotation.y = atan2(d.x, d.z)
		if cadre: var co := d.cross(Vector3.UP); var q := _libre(f, [d * 0.97 + co * 0.26, d * 0.97 - co * 0.26, d * 0.8 + co * 0.6, d * 0.8 - co * 0.6], 1.85 if haut_ else 2.25, 0.42); if q != Vector3.INF: _oeil(q, f + Vector3.UP * 1.62, 66.0, 0.14)
		var ca := oeil if oeil.current else j.cam; var vd := -ca.global_basis.z * Vector3(1, 0, 1); vd = vd.normalized() if vd.length() > 0.1 else -d; var dr := vd.cross(Vector3.UP); j.lacet = atan2(d.x, d.z)
		for i in 5:
			var k := i - 2.0; var p := ca.global_position + vd * (19.0 - 1.1 * k * k) + dr * k * 6.4; p.y = f.y - 0.6; geants[i].global_transform = Transform3D(Basis(Vector3.UP, atan2(ca.global_position.x - p.x, ca.global_position.z - p.z)).scaled(Vector3.ONE * (4.1 if i == 2 else 3.5)), p); geants[i].visible = true
			for x: Array in [["monte", 0.0], ["braise", 0.0], ["feu", 0.0], ["mort", 0.0], ["courbe", 0.0], ["prof", 0.5]]: _geant(i, x[0], x[1])
		jeu.so.jouer("frappe_sol", 0.9, 0.55); jeu.so.jouer("crue", 0.55, 0.5)
	if pas >= 9 and pas < 15:
		for i in 5:
			var g := [2, 1, 3, 0, 4][i] as int; var u := clampf((t - 1.52 - 0.10 * i) / 0.42, 0.0, 1.0); _geant(g, "monte", 1.0 - pow(1.0 - u, 3.0))
		if pas < 14 and t > 1.78 + 0.10 * (pas - 9): var g := [2, 1, 3, 0, 4][pas - 9] as int; _geant(g, "braise", 1.0); jeu.so.jouer("chant", 0.55, 0.5 * pow(1.1225, [0, 2, 4, 7, 9][pas - 9]), 0.0); j.secousse = maxf(j.secousse, 0.12); pas += 1
		if t < 2.24 and pas == 14 and j.actif and (Input.is_action_just_pressed("saute") or Input.is_action_just_pressed("frappe")): t = 2.24; gt = 2.24; j.ap.seek(2.24, true)
		if t > 2.30 and not tu: tu = true; tire_but = 0.0; jeu.so.taire(0.20); jeu.so.effacer(40.0, 0.55)
		if pas == 14 and t >= 2.60: pas = 15; tire = 0.0; jeu.so.jouer("clac", 1.1, 0.9); if cadre: vide = 1.0; Engine.time_scale = 0.32                      # le noir dure une demi-seconde : on retient son souffle
	if pas == 15 and t >= 2.76:
		pas = 16; vide = 0.0; Engine.time_scale = 1.0; var f := j.global_position
		if cadre: var co := d.cross(Vector3.UP); var q := _libre(centre, [d * 0.94 + co * 0.34, d * 0.94 - co * 0.34, d * 0.75 + co * 0.66, d * 0.75 - co * 0.66, co, -co], 17.6, 2.9); if q != Vector3.INF: _oeil(q.lerp(centre + Vector3.UP * 2.0, 0.14), centre + Vector3.UP * 3.9, 62.0, 1.5)
		if oeil.current:
			var vd := ((centre - oeil.global_position) * Vector3(1, 0, 1)).normalized(); var dr := vd.cross(Vector3.UP)
			for i in 5: var k := i - 2.0; var p := centre + vd * (13.0 - 1.3 * k * k) + dr * k * 8.7; p.y = centre.y - 0.8; geants[i].global_transform = Transform3D(Basis(Vector3.UP, atan2(centre.x - vd.x * 4.0 - p.x, centre.z - vd.z * 4.0 - p.z)).scaled(Vector3.ONE * (4.9 if i == 2 else 4.1)), p); _geant(i, "prof", 0.86)
		jeu.so.jouer("coupes", 1.2, 0.8); jeu.so.jouer("crue", 1.1, 0.75); jeu.so.jouer("frappe_sol", 1.2, 0.7); _choc(centre + Vector3.UP * 2.0, 1.6); combat._ronde(centre + Vector3.UP * 0.1, 9.0); nuee.global_position = centre + Vector3.UP; nuee.restart(); nuee.emitting = true
		for i in 5:
			var c := PackedVector3Array(); for k in 14: var p := sommets[i].lerp(sommets[i + 1], k / 13.0); var s := _sol(p); c.append(s if s != Vector3.INF else p)
			if sommets[i].distance_to(sommets[i + 1]) > 1.0: _sillon(c, 2.9)
		_colonne(centre, 1.0, 0.62)
		for e in vises: _buisson(e.global_position); _toucher(e, 12, (e.global_position - centre).normalized() if e.global_position.distance_to(centre) > 0.3 else d, 3)
		if n != 5: return                                                    # le coup a déclenché sa tempête : elle prend la main
	if pas == 16:
		var u := t - 2.76
		for i in 5: _geant(i, "feu", smoothstep(0.0, 0.22, u)); _geant(i, "courbe", 0.62 * smoothstep(0.02, 0.16, u) - 0.12 * smoothstep(0.16, 0.5, u)); _geant(i, "mort", smoothstep(0.75, 1.55, u - 0.05 * absf(i - 2.0)))
		sil_but = 0.96 * (1.0 - smoothstep(0.80, 1.45, u)); sil = sil_but      # l'encre tient encore : seul le feu a des couleurs, puis la vallée revient
		if u > 1.7:
			pas = 17; for x in geants: x.visible = false
		if u > 1.45 and oeil.current and retour < 0.0: retour = 0.0
# ---- Ce que l'œil voit
func _process(dt: float) -> void:
	if j == null: return
	if vague_t >= 0.0: _vague(dt)
	if marque < 20.0: marque += dt; RenderingServer.global_shader_parameter_set("brulure", Vector4(lieu_m.x, lieu_m.y, lieu_m.z, marque if marque < 14.5 else 99.0))
	oeil.h_offset = j.recul_c.x * j.secoue; oeil.v_offset = j.recul_c.y * j.secoue; encre_t = maxf(0.0, encre_t - dt); var but := maxf(sil_but, 0.92 if encre_t > 0.0 else 0.0); sil = move_toward(sil, but, dt * ((4.0 if encre_t <= 0.0 else 14.0) if but > sil else (9.0 if n in [1, 5, 6] else 3.2))); fente_t += dt; var fe := smoothstep(0.0, 0.012, fente_t) * (1.0 - smoothstep(0.34, 0.62, fente_t)); voile.visible = sil > 0.01 or vide > 0.0 or fe > 0.001
	if voile.visible: var ca := get_viewport().get_camera_3d(); var e := get_viewport().get_visible_rect().size; mv.set_shader_parameter("k", sil * 0.94); mv.set_shader_parameter("clarte", 1.3 if n == 5 and pas in [3, 4, 5, 6, 7, 8] and oeil.current else 1.0); mv.set_shader_parameter("large", 0.0 if n == 1 and pas < 4 or n == 5 and pas < 3 else 1.0); mv.set_shader_parameter("vide", vide); mv.set_shader_parameter("centre", ca.unproject_position(j.global_position + Vector3.UP) / e); mv.set_shader_parameter("fente", fe); mv.set_shader_parameter("angle", fente_a); if fe > 0.0: mv.set_shader_parameter("coupure", ca.unproject_position(fente_p) / e)
	if voile.visible: mv.set_shader_parameter("point", get_viewport().get_camera_3d().unproject_position(j.lanterne.global_position) / get_viewport().get_visible_rect().size if n == 6 else Vector2(0.5, 0.56))
	if retour >= 0.0:                                                      # le regard revient à l'épaule du joueur, sans coupure
		retour += dt / 0.55; var u := smoothstep(0.0, 1.0, retour); if retour >= 1.0: retour = -1.0; j.cam.current = j.cam.current or jeu.etat != "cine"
		else: oeil.global_transform = oeil.global_transform.interpolate_with(j.cam.global_transform, clampf(u * u + dt * 6.0 * u, 0.0, 1.0)); oeil.fov = lerpf(oeil.fov, j.cam.fov, u)
	elif oeil.current: oeil.global_position += oeil.global_basis.z * dt * recul; if n == 0: retour = 0.0
	tire = move_toward(tire, tire_but, dt * (16.0 if tire_but > tire else 6.5)); lame.visible = tire > 0.03; garde.visible = lame.visible and tire > 0.03
	if geste != "" and (n > 0 or lame.visible):
		var b := Basis(Vector3.UP, atan2(j.regard.x, j.regard.z)) * Basis(Vector3.UP, j.vrille); if n > 0: j.fourreau = b * _dir(ETUIS[geste], gt)
		var ax := (b * _dir(LAMES[geste], gt)).normalized(); var md := j.sq.global_transform * j.sq.get_bone_global_pose(j.sq.find_bone("hand_r")) * Vector3(0, 0.09, 0); var haut := Vector3.UP if absf(ax.y) < 0.9 else -j.regard; var bx := (haut - ax * haut.dot(ax)).normalized(); var tr := Transform3D(Basis(bx, ax, bx.cross(ax)), md)
		garde.global_transform = tr; lame.global_transform = Transform3D(tr.basis, md + ax * 0.10); ml.set_shader_parameter("tire", tire); ml.set_shader_parameter("vif", 0.35 + 0.9 * clampf(1.0 - j.coup, 0.0, 1.0) * (1.0 if n in [2, 3] else 0.2)); lu.global_position = md + ax * 0.7
	j.serre_cam = move_toward(j.serre_cam, 1.0 if n in [1, 5, 6] and pas < (2 if n < 6 else 1) or n == 2 and pas < 2 else 0.0, dt * (2.6 if n > 0 and pas < 2 else 7.0))
	lu.light_energy = 1.9 * tire; lu.visible = lu.light_energy > 0.16 and lame.visible
	if n == 5 and pas in [10, 11, 12, 13, 14]: lu.visible = true; lu.light_energy = 1.1 * (pas - 9); lu.global_position = j.global_position - j.regard * 1.1 + Vector3.UP * 2.0      # les braises des gardiens le découpent à contre-jour
