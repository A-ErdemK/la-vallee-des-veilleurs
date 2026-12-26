class_name Air extends Node3D
## Ce qui flotte : feuilles d'automne et poussière dorée autour de la caméra, rayons entre les arbres, brume sur le lac.
var m: Monde; var j: Joueur; var feuilles: GPUParticles3D; var grains: GPUParticles3D; var rais: ShaderMaterial; var t := 0.0
func preparer(mo: Monde, jo: Joueur) -> void:
	m = mo; j = jo; feuilles = _nuee(false, 70, 8.0, Vector3(1.7, -0.55, 0.9), Vector2(0.085, 0.15)); grains = _nuee(true, 50, 7.0, Vector3(0.35, 0.05, 0.2), Vector2(0.018, 0.045))
	var r := RandomNumberGenerator.new(); r.seed = 5; var pl: Array[Transform3D] = []; var essais := 0
	while pl.size() < 230 and essais < 9000:                             # un rayon tombe juste à côté d'un arbre, sur un sol presque plat
		essais += 1; var a: Vector3 = m.troncs[r.randi() % m.troncs.size()]; var q := r.randf() * TAU; var p := a + Vector3(cos(q), 0, sin(q)) * r.randf_range(2.0, 4.5); p.y = m.hauteur(p.x, p.z)
		if absf(p.x) > 100.0 or absf(p.y - a.y) > 1.6 or p.y < Monde.MER + 0.8: continue
		pl.append(Transform3D(Basis(), p)); if r.randf() < 0.6: pl.append(Transform3D(Basis(), p + Vector3(r.randf_range(-1.6, 1.6), 0, r.randf_range(-1.6, 1.6))))
	rais = m.shader("rai"); var q1 := QuadMesh.new(); q1.size = Vector2(2, 2); _semis(q1, rais, pl)
	pl = []; essais = 0
	while pl.size() < 22 and essais < 6000:
		essais += 1; var x := r.randf_range(-75, 20); var z := r.randf_range(-60, 60); if m.hauteur(x, z) < Monde.MER - 1.2: pl.append(Transform3D(Basis(), Vector3(x, Monde.MER + 0.75, z)))
	var q2 := QuadMesh.new(); q2.size = Vector2(13.0, 2.6); _semis(q2, m.shader("nappe"), pl)
func _semis(q: Mesh, ma: Material, pl: Array[Transform3D]) -> void:
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = q; mm.instance_count = pl.size(); for i in pl.size(): mm.set_instance_transform(i, pl[i])
	var g := MultiMeshInstance3D.new(); g.multimesh = mm; g.material_override = ma; g.cast_shadow = 0; g.extra_cull_margin = 16.0; add_child(g)
func _nuee(po: bool, n: int, vie: float, v: Vector3, e: Vector2) -> GPUParticles3D:
	var p := GPUParticles3D.new(); var pm := ParticleProcessMaterial.new(); pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX; pm.emission_box_extents = Vector3(17, 6, 17); pm.direction = v.normalized(); pm.spread = 14.0; pm.initial_velocity_min = v.length() * 0.6; pm.initial_velocity_max = v.length() * 1.3; pm.gravity = Vector3.ZERO; pm.scale_min = e.x; pm.scale_max = e.y
	var cu := Curve.new(); cu.add_point(Vector2(0, 0)); cu.add_point(Vector2(0.12, 1)); cu.add_point(Vector2(0.85, 1)); cu.add_point(Vector2(1, 0)); var ct := CurveTexture.new(); ct.curve = cu; pm.scale_curve = ct
	var q := QuadMesh.new(); q.size = Vector2(2, 2) if po else Vector2(1.5, 2.2); q.material = m.shader("air", {"poussiere": po}); p.process_material = pm; p.draw_pass_1 = q; p.amount = n; p.lifetime = vie; p.preprocess = vie; p.fixed_fps = 30; p.local_coords = false; p.cast_shadow = 0; p.visibility_aabb = AABB(Vector3(-30, -16, -30), Vector3(60, 32, 60)); add_child(p); return p
func _process(dt: float) -> void:
	var c := get_viewport().get_camera_3d(); if not c: return
	var p := c.global_position - c.global_basis.z * 8.0; feuilles.global_position = p + Vector3(-5, 3, -3); grains.global_position = p; t -= dt
	if t <= 0.0:
		t = 0.5; var q := Vector2(-99, 0); if j: q = Grotte.repere(j.global_position)
		var dedans: bool = q.x > 5.0 and q.x < 40.0 and absf(q.y) < 9.0; feuilles.emitting = not dedans and p.y < 75.0; grains.emitting = not dedans; rais.set_shader_parameter("soleil", m.monts[0].get_shader_parameter("soleil")); rais.set_shader_parameter("teinte", m.monts[0].get_shader_parameter("clair"))
