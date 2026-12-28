class_name Giclee extends Node3D
## Ce que chaque coup arrache : des filets sombres dans le sens de la lame, des gouttes, une tache au sol, et l'éclair du choc sur tout ce qui l'entoure.
var nappes: Array[MeshInstance3D] = []; var taches: Array[MeshInstance3D] = []; var ages: PackedFloat32Array = []; var inn := 0; var it := 0; var gouttes: GPUParticles3D; var lu := OmniLight3D.new(); var lt: Tween; var j: Joueur; var tn: Array = []
func preparer(jeu: Node) -> void:
	j = jeu.j
	for i in 5: var q := QuadMesh.new(); q.size = Vector2.ONE; var n := _piece(q, jeu.m.shader("giclee")); n.extra_cull_margin = 4.0; nappes.append(n); tn.append(null)
	for i in 10: var q := QuadMesh.new(); q.size = Vector2.ONE; q.orientation = PlaneMesh.FACE_Y; taches.append(_piece(q, jeu.m.shader("tache"))); ages.append(9.0)
	gouttes = jeu.vol._jet(jeu.m.shader("embrun", {"teinte": Color("241012"), "nuit": Color("1a0c10"), "allonge": 2.6}), 26, 0.75, Vector2(2.5, 8.5), -15.0, Vector2(0.02, 0.075)); gouttes.one_shot = true; gouttes.explosiveness = 1.0
	var pm: ParticleProcessMaterial = gouttes.process_material; pm.emission_box_extents = Vector3.ONE * 0.10; pm.spread = 30.0; pm.inherit_velocity_ratio = 0.0
	lu.light_color = Color("ffb46b"); lu.omni_range = 6.5; lu.omni_attenuation = 1.1; lu.light_energy = 0.0; lu.shadow_enabled = false; lu.visible = false; add_child(lu)
func _piece(me: Mesh, ma: Material) -> MeshInstance3D:
	var n := MeshInstance3D.new(); n.mesh = me; n.material_override = ma; n.cast_shadow = 0; n.visible = false; add_child(n); return n
func eclair(p: Vector3, force: float) -> void:
	if lt: lt.kill()
	lu.global_position = p; lu.visible = true; lu.light_energy = 2.6 * force; lt = create_tween(); lt.tween_property(lu, "light_energy", 0.0, 0.16 + 0.10 * force).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN); lt.tween_callback(lu.hide)
func jaillir(p: Vector3, d: Vector3, force: float) -> void:
	d = (d + Vector3.UP * 0.25).normalized(); eclair(p, force)
	for k in 1 if force < 1.2 else 2:
		var n := nappes[inn]; if tn[inn]: (tn[inn] as Tween).kill()
		var ma := n.material_override as ShaderMaterial; n.global_position = p; n.scale = Vector3.ONE * (2.7 + 1.4 * force) * (1.0 - 0.25 * k); n.visible = true; ma.set_shader_parameter("graine", randf() * 40.0); ma.set_shader_parameter("sens", d.rotated(Vector3.UP, 0.5 * k).normalized())
		var t := create_tween(); t.tween_method(func(x: float) -> void: ma.set_shader_parameter("age", x), 0.04, 1.0, 0.36 + 0.10 * force); t.tween_callback(n.hide); tn[inn] = t; inn = (inn + 1) % nappes.size()
	gouttes.global_transform = Transform3D(Basis.looking_at(-d, Vector3.UP if absf(d.y) < 0.95 else Vector3.RIGHT) * Basis(Vector3.RIGHT, -PI * 0.5 + 1.05), p); gouttes.restart(); gouttes.emitting = true
	var pl := Vector3(d.x, 0.0, d.z); var s := j._rayon(p + pl * (0.7 + 0.5 * force) + Vector3.UP * 0.6, p + pl * (0.7 + 0.5 * force) + Vector3.DOWN * 3.0, 1)
	if s and s.normal.y > 0.6 and not range(taches.size()).any(func(i: int) -> bool: return taches[i].visible and ages[i] < 4.0 and taches[i].global_position.distance_to(s.position) < 1.1):      # jamais deux taches l'une sur l'autre
		var n := taches[it]; var ma := n.material_override as ShaderMaterial; ma.set_shader_parameter("graine", randf() * 40.0); ages[it] = 0.0; it = (it + 1) % taches.size(); var y: Vector3 = s.normal; var z := (pl - y * pl.dot(y)); z = z.normalized() if z.length() > 0.05 else y.cross(Vector3.RIGHT).normalized()
		n.global_transform = Transform3D(Basis(y.cross(z), y, z).scaled_local(Vector3(1.0, 1.0, 1.7) * (1.0 + 0.55 * force)), s.position + y * 0.035); n.visible = true
func _process(dt: float) -> void:
	for i in taches.size():
		if not taches[i].visible: continue
		ages[i] += dt; (taches[i].material_override as ShaderMaterial).set_shader_parameter("age", ages[i]); if ages[i] > 7.0: taches[i].visible = false
