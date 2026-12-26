class_name Vol extends Node3D
## Ce qu'on sent en volant : des traits de vent, et le sol qu'on frôle (embruns sur l'eau, brins sur l'herbe).
const N := 24
var j: Joueur; var mo: Monde; var mm := MultiMesh.new(); var age := PackedFloat32Array(); var duree := PackedFloat32Array(); var don: Array[Color] = []; var t := 0.0; var force := 1.0; var gouttes: GPUParticles3D; var brins: GPUParticles3D; var sillage := Trainee.new(); var anneaux: Array[MeshInstance3D] = []; var ages := [2.0, 2.0, 2.0]; var ia := 0; var avant := 0.0; var braises: GPUParticles3D; var buee: GPUParticles3D; var souffle := 0.0

func preparer(jo: Joueur, m: Monde) -> void:
	j = jo; mo = m; physics_interpolation_mode = PHYSICS_INTERPOLATION_MODE_OFF; process_priority = 5
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var s := 48
	for i in s + 1: for k in 2: st.set_uv(Vector2(i / float(s), k)); st.add_vertex(Vector3(k - 0.5, 0, -9.0 * i / float(s)))
	for i in s: var o := i * 2; for q in [o, o + 1, o + 2, o + 1, o + 3, o + 2]: st.add_index(q)
	var me := st.commit(); me.surface_set_material(0, m.shader("vent")); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_custom_data = true; mm.mesh = me; mm.instance_count = N
	var mi := MultiMeshInstance3D.new(); mi.multimesh = mm; mi.cast_shadow = 0; mi.custom_aabb = AABB(Vector3(-400, -100, -400), Vector3(800, 500, 800)); add_child(mi)
	for i in N: age.append(2.0); duree.append(1.0); don.append(Color(0, 0, 0, 0)); mm.set_instance_custom_data(i, Color(0, 0, 0, 0)); mm.set_instance_transform(i, Transform3D(Basis(), Vector3(0, -90, 0)))
	gouttes = _jet(m.shader("embrun", {"teinte": Color("fdf3e4"), "nuit": Color("b9cbff"), "allonge": 1.7}), 130, 0.8, Vector2(2.4, 6.2), -11.0, Vector2(0.05, 0.19)); brins = _jet(m.shader("embrun", {"teinte": Color("d9a441"), "nuit": Color("7f7391"), "allonge": 3.2}), 46, 1.25, Vector2(1.6, 4.2), -3.2, Vector2(0.05, 0.11))
	for i in 3: var q := QuadMesh.new(); q.size = Vector2(4.6, 4.6); var an := MeshInstance3D.new(); an.mesh = q; an.material_override = m.shader("onde", {"graine": i * 5.3}); an.cast_shadow = 0; an.visible = false; add_child(an); anneaux.append(an)
	braises = _jet(m.shader("embrun", {"teinte": Color("ffb347"), "nuit": Color("ffb347"), "allonge": 3.6}), 34, 0.55, Vector2(3.0, 9.0), -2.0, Vector2(0.03, 0.085)); braises.one_shot = true; braises.explosiveness = 0.95
	buee = _jet(m.shader("embrun", {"teinte": Color("f4f2ff"), "nuit": Color("b9c4ea"), "allonge": 1.9}), 4, 1.3, Vector2(0.3, 0.7), 0.30, Vector2(0.12, 0.24)); buee.one_shot = true; buee.explosiveness = 0.7; var pb: ParticleProcessMaterial = buee.process_material; pb.emission_box_extents = Vector3.ONE * 0.05; pb.spread = 20.0; pb.direction = Vector3(0, 0.15, 1); pb.color = Color(1, 1, 1, 0.20)
	sillage.ouvre = 2.2; add_child(sillage)
func _jet(ma: Material, n: int, vie: float, v: Vector2, g: float, e: Vector2) -> GPUParticles3D:
	var p := GPUParticles3D.new(); var pm := ParticleProcessMaterial.new(); pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX; pm.emission_box_extents = Vector3(0.75, 0.05, 0.5); pm.direction = Vector3(0, 0.9, 0.5); pm.spread = 34.0; pm.initial_velocity_min = v.x; pm.initial_velocity_max = v.y; pm.gravity = Vector3(0, g, 0); pm.scale_min = e.x; pm.scale_max = e.y; pm.particle_flag_align_y = true; pm.inherit_velocity_ratio = 0.25
	var cu := Curve.new(); cu.add_point(Vector2(0, 0.6)); cu.add_point(Vector2(0.2, 1)); cu.add_point(Vector2(1, 0)); var ct := CurveTexture.new(); ct.curve = cu; pm.scale_curve = ct; var q := QuadMesh.new(); q.size = Vector2.ONE; q.material = ma
	p.process_material = pm; p.draw_pass_1 = q; p.amount = n; p.lifetime = vie; p.emitting = false; p.local_coords = false; p.cast_shadow = 0; p.visibility_aabb = AABB(Vector3(-25, -8, -25), Vector3(50, 16, 50)); add_child(p); return p
func _elan() -> void:                                                    # le coup d'élan : un anneau déchiré, une gerbe de traits, des braises de la lanterne
	var d := j.velocity.normalized(); var h := j.global_position + Vector3.UP * 0.9; var haut := Vector3.UP if absf(d.y) < 0.95 else Vector3.RIGHT
	for k in 2: var an := anneaux[ia]; ages[ia] = -0.22 * k; ia = (ia + 1) % 3; an.global_transform = Transform3D(Basis.looking_at(d, haut).scaled(Vector3.ONE * (1.0 - 0.38 * k)), h - d * 0.3 + d * 2.4 * k)
	braises.global_transform = Transform3D(Basis.looking_at(-d, haut) * Basis(Vector3.RIGHT, -PI * 0.5), h); braises.restart(); braises.emitting = true
	for k in 9: _naitre()
func _naitre() -> void:
	var i := -1
	for k in N: if age[k] >= 1.0: i = k; break
	if i < 0: return
	var v := j.velocity.length(); var vole := v > 9.0; var d := j.velocity.normalized() if vole else Vector3(0.86, 0.02, 0.43).normalized(); var c := j.cam.global_transform; var o: Vector3
	if vole: var a := randf() * TAU; var r := randf_range(1.9, 5.2); var b := Basis.looking_at(d, Vector3.UP if absf(d.y) < 0.95 else Vector3.RIGHT); o = j.global_position + d * (v * 0.34 + randf_range(2.0, 9.0)) + b.x * cos(a) * r + b.y * sin(a) * r * 0.75
	else: o = c.origin - c.basis.z * randf_range(9.0, 22.0) + c.basis.x * randf_range(-9.0, 4.0) - d * 4.0; o.y = maxf(mo.hauteur(o.x, o.z), Monde.MER) + randf_range(1.6, 5.0)
	if vole: o.y = maxf(o.y, maxf(mo.hauteur(o.x, o.z), Monde.MER) + 0.8)
	var sens := -d if vole else d                                         # en vol le trait file vers nous ; au sol il passe avec le vent
	age[i] = 0.0; duree[i] = lerpf(1.1, 0.72, clampf((v - 9.0) / 20.0, 0.0, 1.0)) if vole else randf_range(1.9, 2.6); don[i] = Color(0, 0.0 if vole else (randf_range(0.5, 0.95) if randf() < 0.5 else 0.0), randf(), (0.70 * smoothstep(9.0, 20.0, v) + 0.2 if vole else 0.55) * force)
	mm.set_instance_transform(i, Transform3D(Basis.looking_at(sens, Vector3.UP if absf(sens.y) < 0.95 else Vector3.RIGHT), o))
func _process(dt: float) -> void:
	if j == null or get_tree().paused: return
	var v := j.velocity.length(); var vole := j.etat == "plane" or v > 14.0; t -= dt * force
	if t <= 0.0 and j.actif: t = lerpf(0.26, 0.045, clampf((v - 10.0) / 18.0, 0.0, 1.0)) if vole and v > 10.0 else randf_range(1.6, 3.6); _naitre()
	for i in N:
		if age[i] >= 1.0: continue
		age[i] += dt / duree[i]; var c := don[i]; c.r = age[i]; if age[i] >= 1.0: c.a = 0.0
		mm.set_instance_custom_data(i, c)
	souffle -= dt                                                        # en altitude, l'haleine se voit
	if j.anim in ["repos", "froid", "assis"] and j.global_position.y > 42.0 and j._foyer() == Vector3.INF and souffle <= 0.0: souffle = 1.1 if j.anim == "froid" else 2.6; buee.global_transform = Transform3D(Basis.looking_at(-j.regard, Vector3.UP), j.sq.global_transform * j.sq.get_bone_global_pose(j.sq.find_bone("Head")).origin + j.regard * 0.17 + Vector3.UP * 0.05); buee.restart(); buee.emitting = true
	if j.elan_t > avant + 0.1: _elan()
	avant = j.elan_t
	for i in 3:
		if ages[i] >= 1.0: anneaux[i].visible = false; continue
		ages[i] += dt / 0.42; anneaux[i].visible = ages[i] > 0.0; (anneaux[i].material_override as ShaderMaterial).set_shader_parameter("age", clampf(floorf(ages[i] * 7.0) / 7.0 + 0.06, 0.0, 1.0))      # dessiné à quinze images par seconde, comme un effet d'animé
	var p := j.global_position; var r := j.rase; var eau := mo.sous(p) < Monde.MER; var b := Basis(Vector3.UP, atan2(-j.regard.x, -j.regard.z)); var o := Vector3(p.x, maxf(mo.sous(p), Monde.MER) + 0.06, p.z)
	for x in [[gouttes, eau], [brins, not eau]]: var g: GPUParticles3D = x[0]; g.emitting = x[1] and r > 0.15; if g.emitting: g.amount_ratio = clampf(r, 0.2, 1.0); g.global_transform = Transform3D(b, o + j.velocity * 0.03)
	sillage.avancer(dt, o - b.x * 0.35, o + b.x * 0.35, r * (0.9 if eau else 0.0), j.cam.global_position)
