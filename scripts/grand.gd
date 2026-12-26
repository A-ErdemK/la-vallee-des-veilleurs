class_name Grand extends MeshInstance3D
## Le Grand d'en face : quand le veilleur vole haut, le soleil bas dans le dos, une brume se lève et son ombre s'y dresse. À l'aube, du haut de la tour, elle lève sa lanterne. Lui, non.
const LOIN := 82.0
var jeu: Node; var ma: ShaderMaterial; var k := 0.0; var salut := 0.0; var calme := 0.0; var salue := false; var vole := 0.0; var vu_t := 0.0; var reste := 0.0; var repos := 0.0; var axe := Vector3.FORWARD
func preparer(jeu_: Node) -> void:
	jeu = jeu_; ma = jeu.m.shader("grand"); var q := QuadMesh.new(); q.size = Vector2.ONE; mesh = q; material_override = ma; cast_shadow = 0; visible = false; physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; sorting_offset = 40.0; extra_cull_margin = 60.0
func _place(p: Vector3) -> bool:                                           # l'air est-il libre devant, au centre et autour ?
	if jeu.fini and jeu.combat.au_sommet(): return true                    # devant la tour il n'y a que les nuages
	var d := axe.cross(Vector3.UP).normalized(); var h := d.cross(axe); var c := p + axe * LOIN
	for o: Vector3 in [h * 14.0, d * 20.0 + h * 8.0, -d * 20.0 + h * 8.0, h * 34.0, Vector3.ZERO]: if not (jeu.j as Joueur)._rayon(p, c + o, 1).is_empty(): return false
	return true
func _process(dt: float) -> void:
	if not jeu.pret: return
	var j: Joueur = jeu.j; var p := j.get_global_transform_interpolated().origin + Vector3.UP * 0.9; var so: Vector3 = jeu.m.mer.get_shader_parameter("soleil"); axe = -so; var plane := j.etat == "plane"; var la_haut: bool = jeu.fini and jeu.combat.au_sommet()
	var cam := get_viewport().get_camera_3d(); var vu := (-cam.global_basis.z).dot(axe) > 0.88; repos = maxf(0.0, repos - dt)
	var bon: bool = jeu.heure < 0.34 and so.y < 0.55 and so.y > 0.04 and jeu.etat in ["jeu", "photo"] and (plane and p.y - jeu.m.sous(p) > 9.0 or la_haut)
	if reste <= 0.0:
		vu_t = vu_t + dt if bon and vu and repos <= 0.0 else 0.0
		if vu_t > 0.5: vu_t = 0.2; if _place(p): reste = 16.0
	else:
		reste -= dt; if not bon and reste > 1.0: reste = 1.0
		if la_haut and vu: reste = maxf(reste, 2.0)
		if reste <= 0.0: repos = 70.0 if not la_haut else 20.0
	k = move_toward(k, 1.0 if reste > 0.0 else 0.0, dt * (0.55 if reste > 0.0 else 0.8)); vole = move_toward(vole, 1.0 if plane else 0.0, dt * 1.6); visible = k > 0.002
	if not visible: return
	calme = calme + dt if la_haut and not salue and k > 0.95 and vu and j.velocity.length() < 0.5 else 0.0; if calme > 2.6: salue = true; _saluer()
	global_transform = Transform3D(Basis.looking_at(axe, Vector3.UP).scaled_local(Vector3(LOIN, LOIN, 1.0) * 2.1), p + axe * LOIN + Vector3.UP * LOIN * (0.17 if not la_haut else 0.26) + (axe.cross(Vector3.UP).normalized() * LOIN * 0.40 if la_haut else Vector3.ZERO))
	ma.set_shader_parameter("grand", smoothstep(0.0, 1.0, k)); ma.set_shader_parameter("vole", smoothstep(0.0, 1.0, vole)); ma.set_shader_parameter("leve", salut); ma.set_shader_parameter("roulis", j.penche * 0.9 if plane else 0.0)
func _saluer() -> void:                                                    # une seule fois par partie : l'ombre fait un geste que le veilleur n'a pas fait
	jeu.so.effacer(8.0, 5.0); var t := create_tween(); t.tween_property(self, "salut", 1.0, 2.4).set_trans(Tween.TRANS_SINE); t.tween_callback(func() -> void: jeu.so.jouer("rallume", 0.5, 0.6, 0.0)); t.tween_interval(6.0); t.tween_property(self, "salut", 0.0, 2.6).set_trans(Tween.TRANS_SINE)
