class_name Feu extends Node3D
## Un grand feu de la vallée : éteint, il fume ; allumé, il éclaire, chauffe l'air et porte celui qui plane.
var numero := 0; var allume := false; var e := 1.0; var jeu: Node; var portee := 36.0
var lumiere := OmniLight3D.new(); var flammes: Array[MeshInstance3D] = []; var col: MeshInstance3D; var air: MeshInstance3D; var braises := GPUParticles3D.new(); var son := AudioStreamPlayer3D.new(); var appel: MeshInstance3D; var vie := 0.0; var coup := 0.0; var bois: ShaderMaterial; var fumee := GPUParticles3D.new(); var garde := 1.0

func _m(me: Mesh, ma: Material, p := Vector3.ZERO, r := Vector3.ZERO) -> MeshInstance3D: var n := MeshInstance3D.new(); n.mesh = me; n.material_override = ma; n.position = p; n.rotation = r; add_child(n); return n
func _uni(c: Color) -> StandardMaterial3D: var m := StandardMaterial3D.new(); m.albedo_color = c; m.roughness = 0.9; m.metallic_specular = 0.25; m.rim_enabled = true; m.rim = 0.3; return m
func _colonne(r: float, h: float, ma: Material) -> MeshInstance3D: var c := CylinderMesh.new(); c.top_radius = r; c.bottom_radius = r; c.height = h; c.cap_top = false; c.cap_bottom = false; c.radial_segments = 24; c.rings = 1; var n := _m(c, ma, Vector3(0, h / 2.0, 0)); n.cast_shadow = 0; n.extra_cull_margin = 10.0; return n

static var OMBRES := true
var plafond := 1.0                                                       # sous un toit, la flamme s'élargit au lieu de le traverser
func preparer(mo: Monde) -> void:
	bois = mo.shader("buche", {"vie": 0.0})
	var forge: Material = jeu.j._etoffe("3d3640", 3); (forge as ShaderMaterial).set_shader_parameter("grain", 0.13); var pr: Array = [[0.0, 0.30], [0.30, 0.31], [0.58, 0.38], [0.86, 0.52], [1.12, 0.70], [1.30, 0.88], [1.36, 0.93], [1.47, 0.95], [1.49, 1.0], [1.44, 1.05], [1.33, 1.03], [1.05, 0.90], [0.0, 0.84]].map(func(q: Array) -> Array: return [q[0] * e, q[1] * e])
	_m(jeu.j._tour(pr, 36, 0.012, 9.0), forge); _m(jeu.j._tour([[0.70 * e, 0.36 * e], [0.80 * e, 0.40 * e], [0.83 * e, 0.47 * e], [0.78 * e, 0.50 * e]], 36), forge)      # la vasque, forgée au marteau, et son cercle
	var pied := PackedVector3Array([Vector3(0.62, 0.52, 0), Vector3(0.92, 0.46, 0), Vector3(1.05, 0.20, 0), Vector3(1.04, -0.16, 0)]); for i in 13: var an := -PI + i * 0.36; var ra := 0.21 * (1.0 - 0.045 * i); pied.append(Vector3(1.25 + cos(an) * ra, -0.16 + sin(an) * ra * 1.0, 0))
	var pi := PackedVector3Array(); for q in pied: pi.append(q * e)
	var jambe := Epreuves._tube(pi, 0.115 * e, 0.035 * e, 8); for k in 5: _m(jambe, forge, Vector3(0, 0.02, 0), Vector3(0, k * TAU / 5.0 + 0.4, 0))      # cinq pieds en crosse, comme le fer du bâton
	for k in 7:
		var c := CylinderMesh.new(); c.top_radius = 0.10 * e; c.bottom_radius = 0.12 * e; c.height = 1.5 * e; c.radial_segments = 7; var a := k * TAU / 7; _m(c, bois, Vector3(cos(a) * 0.36 * e, 1.32 * e, sin(a) * 0.36 * e), Vector3(sin(a) * -0.55, 0, cos(a) * 0.55))
	var cy := CylinderShape3D.new(); cy.radius = 1.4 * e; cy.height = 1.5 * e; mo.bloc(cy, Transform3D(Basis(), global_position + Vector3(0, 0.6 * e, 0)))
	appel = _colonne(1.1 * e, 70.0, mo.shader("faisceau", {"teinte": Color("bcd3ff"), "force": 0.16}))
	col = _colonne(1.7 * e, 150.0, mo.shader("faisceau", {"teinte": Color("ff9c4a"), "force": 0.0})); col.visible = false
	air = _colonne(4.2, portee, mo.shader("faisceau", {"teinte": Color("ffc98a"), "force": 0.55, "traits": 1.0})); air.visible = false
	for k in 3:                                                            # trois nappes en profondeur : le fond, large et sombre, le corps, puis un feu bas et clair devant
		var q := QuadMesh.new(); q.size = [Vector2(4.4, 5.9), Vector2(3.9, 5.3), Vector2(3.3, 3.0)][k]; q.center_offset = Vector3(0, q.size.y / 2.0, 0); var f := _m(q, mo.shader("flamme", {"graine": k * 7.3 + numero, "prop": q.size.x / q.size.y, "recul": [0.022, 0.0, 0.0][k], "nb": [2, 3, 0][k]}), Vector3(0, [1.05, 1.0, 0.92][k] * e, 0)); (f.material_override as ShaderMaterial).render_priority = k; f.scale = Vector3.ONE * 0.001; f.cast_shadow = 0; f.extra_cull_margin = 4.0; f.visible = false; flammes.append(f)
	lumiere.light_color = Color("ff9a48"); lumiere.omni_range = 24.0 * e; lumiere.omni_attenuation = 0.62; lumiere.light_energy = 0.0; lumiere.position = Vector3(0, 3.4 * e, 0); lumiere.visible = false; add_child(lumiere)
	for n in get_children(): if n is GeometryInstance3D: (n as GeometryInstance3D).layers = 1 << 9                # la vasque n'assombrit pas son propre feu
	lumiere.omni_shadow_mode = OmniLight3D.SHADOW_DUAL_PARABOLOID; lumiere.shadow_caster_mask = 0xFFFFF & ~(1 << 9); lumiere.shadow_bias = 0.08; lumiere.shadow_normal_bias = 1.6; lumiere.shadow_opacity = 0.86; lumiere.shadow_blur = 0.6
	var pm := ParticleProcessMaterial.new(); pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE; pm.emission_sphere_radius = 0.8 * e; pm.direction = Vector3.UP; pm.spread = 16.0; pm.initial_velocity_min = 2.0; pm.initial_velocity_max = 5.5; pm.gravity = Vector3(0.6, 1.4, 0.2); pm.turbulence_enabled = true; pm.turbulence_noise_strength = 1.6; pm.turbulence_noise_scale = 2.0; pm.scale_min = 0.5; pm.scale_max = 1.3
	var cu := Curve.new(); cu.add_point(Vector2(0, 0.2)); cu.add_point(Vector2(0.15, 1)); cu.add_point(Vector2(1, 0)); var ct := CurveTexture.new(); ct.curve = cu; pm.scale_curve = ct
	var qm := QuadMesh.new(); qm.size = Vector2(0.26, 0.26); qm.material = mo.shader("lueur", {"teinte": Color("ff8a30"), "force": 1.6}); braises.draw_pass_1 = qm; braises.process_material = pm; braises.amount = 46; braises.lifetime = 3.2; braises.position = Vector3(0, 1.6 * e, 0); braises.emitting = false; braises.visibility_aabb = AABB(Vector3(-8, -2, -8), Vector3(16, 26, 16)); add_child(braises)
	var pf := ParticleProcessMaterial.new(); pf.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE; pf.emission_sphere_radius = 0.5 * e; pf.direction = Vector3.UP; pf.spread = 9.0; pf.initial_velocity_min = 1.5; pf.initial_velocity_max = 2.3; pf.gravity = Vector3(0.28, 0.10, 0.12); pf.scale_min = 0.8 * e; pf.scale_max = 1.35 * e; var cf := Curve.new(); cf.add_point(Vector2(0, 0.35)); cf.add_point(Vector2(1, 1)); cf.max_value = 1.0; var tf := CurveTexture.new(); tf.curve = cf; pf.scale_curve = tf
	var qf := QuadMesh.new(); qf.size = Vector2.ONE * 3.4; qf.material = mo.shader("fumee"); fumee.draw_pass_1 = qf; fumee.process_material = pf; fumee.amount = 9; fumee.lifetime = 5.5; fumee.position = Vector3(0, 4.6 * e, 0); fumee.emitting = false; fumee.visible = plafond >= 1.0; fumee.cast_shadow = 0; fumee.visibility_aabb = AABB(Vector3(-8, -2, -8), Vector3(16, 22, 16)); add_child(fumee)
	if numero < 5: RenderingServer.global_shader_parameter_set("feu%d" % numero, Vector4(global_position.x, global_position.y, global_position.z, 0.0))      # la cendre sait où sont les foyers
	son.stream = Sons.boucle("l_feu"); son.unit_size = 7.0 * e; son.max_distance = 70.0; son.bus = "Effets"; son.volume_db = 2.0; add_child(son)

func allumer(vite := false) -> void:
	allume = true; appel.visible = false; for n in [col, air, lumiere] + flammes: n.visible = true
	braises.emitting = true; fumee.emitting = true; son.play(randf() * 5.0)
	var g := func(r: float) -> void: RenderingServer.global_shader_parameter_set("feu%d" % numero, Vector4(global_position.x, global_position.y, global_position.z, r))
	if vite: vie = 1.0; g.call(80.0); return
	var t := create_tween().set_parallel(); t.tween_property(self, "vie", 1.0, 1.1).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); t.tween_method(g, 0.5, 80.0, 4.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

func eclater(mo: Monde) -> void:                                          # la première seconde : une gerbe, puis le feu se pose
	coup = 1.0; create_tween().tween_property(self, "coup", 0.0, 1.1).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	var g := GPUParticles3D.new(); var pm := ParticleProcessMaterial.new(); pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE; pm.emission_sphere_radius = 0.6 * e; pm.direction = Vector3.UP; pm.spread = 68.0; pm.initial_velocity_min = 5.0; pm.initial_velocity_max = 15.0; pm.gravity = Vector3(0, -7.0, 0); pm.damping_min = 2.0; pm.damping_max = 5.0; pm.scale_min = 0.5; pm.scale_max = 1.8; pm.scale_curve = (braises.process_material as ParticleProcessMaterial).scale_curve
	g.draw_pass_1 = braises.draw_pass_1; g.process_material = pm; g.amount = 90; g.lifetime = 1.7; g.one_shot = true; g.explosiveness = 0.96; g.position = Vector3(0, 1.5 * e, 0); g.visibility_aabb = AABB(Vector3(-14, -4, -14), Vector3(28, 26, 28)); add_child(g); g.emitting = true; get_tree().create_timer(2.5).timeout.connect(g.queue_free)
	for k in 3:                                                                # trois langues de feu s'ouvrent autour du foyer
		var a := k * TAU / 3.0 + 0.6; var c := global_position + Vector3.UP * 1.2 * e; var l := func(r: float, h: float, da: float) -> Vector3: return c + Vector3(cos(a + da) * r, h, sin(a + da) * r) * e
		TraitFeu.peindre(self, mo, TraitFeu.courbe(l.call(0.9, 0.0, 0.0), l.call(2.6, 0.5, 0.9), l.call(2.0, 2.6, 1.9), l.call(0.5, 4.2, 2.6)), c + Vector3.UP * 1.4, c, 0.7, 0.12, 0.05, 0.4, 0.2)

func _process(dt: float) -> void:
	if not allume: return
	var t := Time.get_ticks_msec() * 0.001 + numero * 3.0; var v := 0.86 + 0.09 * sin(t * 11.0) + 0.07 * sin(t * 17.3 + 1.0)
	lumiere.shadow_enabled = OMBRES and jeu.j.global_position.distance_to(global_position) < 24.0      # statues et veilleur jettent de longues ombres en étoile, qui bougent avec la flamme
	garde = lerpf(garde, 0.62 if jeu.combat.actif() and coup <= 0.0 else 1.0, 1.0 - exp(-2.2 * dt))      # pendant un combat il se tasse : l'œil doit aller aux ombres, pas au foyer
	bois.set_shader_parameter("vie", vie); lumiere.position = Vector3(0.45 * sin(t * 7.1), 3.0 + 0.35 * sin(t * 9.7), 0.45 * cos(t * 5.9)) * e      # la source bouge : les ombres peintes sur la pierre dansent
	lumiere.light_energy = maxf(0.16, (lerpf(3.2, 6.0, smoothstep(0.15, 0.5, jeu.heure)) + 5.0 * coup) * vie * v); for f in flammes: f.scale = Vector3(1.0 + 0.5 * coup, (1.0 + 0.55 * coup) * plafond if plafond == 1.0 else minf(1.0 + 0.55 * coup, 1.0) * plafond, 1.0) * maxf(0.001, vie * e) * Vector3(lerpf(1.0, garde, 0.45), garde, 1.0)
	(col.material_override as ShaderMaterial).set_shader_parameter("force", 0.30 * vie); (air.material_override as ShaderMaterial).set_shader_parameter("force", 0.5 * vie)
