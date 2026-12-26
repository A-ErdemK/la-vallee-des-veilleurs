class_name Crosses extends Node3D
## Les arbres-crosses : au creux de chaque boucle pend une lanterne éteinte. La traverser en vol l'allume, et le vent rend de l'élan. Quand toutes brûlent, leurs feuilles volent avec le veilleur.
var jeu: Node; var arbres: Array[Transform3D] = []; var creux := PackedVector3Array(); var ray := PackedFloat32Array(); var lampes: Array[Node3D] = []; var papiers: Array[MeshInstance3D] = []; var halos: Array[MeshInstance3D] = []; var eveil := PackedFloat32Array(); var balance := PackedFloat32Array(); var ordre: Array = []
var gerbe := GPUParticles3D.new(); var suite_ := GPUParticles3D.new(); var lu := OmniLight3D.new(); var avant := Vector3.INF; var t := 0.0; var eteinte: Material; var vive: Material
const GAMME := [1.0, 1.125, 1.25, 1.5, 1.6875, 2.0, 2.25, 2.5, 3.0, 3.375, 4.0]      # chaque lanterne monte d'une note

func preparer(m: Monde) -> void:
	process_mode = Node.PROCESS_MODE_PAUSABLE; physics_interpolation_mode = PHYSICS_INTERPOLATION_MODE_OFF; var j: Joueur = jeu.j; vive = m.shader("lampion", {"bas": -0.98, "haut": -0.16}); eteinte = m.shader("etoffe", {"teinte": Color("8c4a3a"), "genre": 0, "tours": 6.0})
	var bois: Material = j._etoffe("4a2f24", 2); var corps := j._tour([[0.0, -0.98], [0.16, -0.97], [0.29, -0.86], [0.36, -0.62], [0.34, -0.40], [0.22, -0.20], [0.13, -0.16]], 20, 0.035, 8.0); var cha := j._tour([[0.01, 0.03], [0.10, -0.03], [0.30, -0.16], [0.42, -0.23], [0.40, -0.25], [0.10, -0.14]], 20, 0.02, 5.0); var fil := CylinderMesh.new(); fil.top_radius = 0.012; fil.bottom_radius = 0.012; fil.height = 0.7; fil.radial_segments = 4; fil.rings = 0
	for a: Array in m.crosses:
		var tr: Transform3D = a[0]; var me: Mesh = a[1]; arbres.append(tr); creux.append(me.get_meta("creux")); ray.append(me.get_meta("rayon")); eveil.append(-1.0); balance.append(0.0)
		var n := Node3D.new(); add_child(n); n.position = tr * (me.get_meta("lanterne") as Vector3); var f := MeshInstance3D.new(); f.mesh = fil; f.position.y = -0.35; f.material_override = bois; f.cast_shadow = 0; f.visibility_range_end = 60.0; n.add_child(f)
		var q := Node3D.new(); q.position.y = -0.66; q.scale = Vector3.ONE * 1.15; n.add_child(q)
		var p := MeshInstance3D.new(); p.mesh = corps; p.material_override = eteinte; p.cast_shadow = 0; p.visibility_range_end = 140.0; q.add_child(p); var c := MeshInstance3D.new(); c.mesh = cha; c.material_override = bois; c.cast_shadow = 0; c.visibility_range_end = 90.0; q.add_child(c)
		var h := MeshInstance3D.new(); var qm := QuadMesh.new(); qm.size = Vector2(5.0, 5.0); h.mesh = qm; h.position.y = -0.55; h.material_override = m.shader("lueur", {"teinte": Color("ff8a3c"), "force": 0.55}); h.cast_shadow = 0; h.visible = false; q.add_child(h)
		lampes.append(n); papiers.append(p); halos.append(h)
	for g: GPUParticles3D in [gerbe, suite_]:
		var pm := ParticleProcessMaterial.new(); pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE; pm.emission_sphere_radius = 1.9 if g == gerbe else 0.7; pm.direction = Vector3(0, 0.35, -1); pm.spread = 38.0 if g == gerbe else 24.0; pm.initial_velocity_min = 4.0 if g == gerbe else 0.4; pm.initial_velocity_max = 11.0 if g == gerbe else 1.6; pm.gravity = Vector3(0, -1.3, 0); pm.damping_min = 1.5; pm.damping_max = 3.0; pm.angular_velocity_min = -260.0; pm.angular_velocity_max = 260.0; pm.angle_min = 0.0; pm.angle_max = 360.0; pm.scale_min = 0.6; pm.scale_max = 1.3; pm.particle_flag_rotate_y = true
		var gr := Gradient.new(); gr.colors = PackedColorArray([Color("ff5a2a"), Color("ffb03c")]); var gt := GradientTexture1D.new(); gt.gradient = gr; pm.color_initial_ramp = gt; var cu := Curve.new(); cu.add_point(Vector2(0, 1)); cu.add_point(Vector2(0.7, 1)); cu.add_point(Vector2(1, 0)); var ct := CurveTexture.new(); ct.curve = cu; pm.scale_curve = ct
		var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)       # la feuille des arbres-crosses : longue, pliée sur sa nervure, la pointe qui s'enroule
		for i in 7:
			var u := i / 6.0; var l := 0.062 * pow(sin(PI * pow(u, 0.72)), 0.9); var y := 0.17 - 0.36 * u; var z := 0.05 * u * u
			for q: Vector3 in [Vector3(-l, y, z + 0.022), Vector3(0, y, z), Vector3(l, y, z + 0.022)]: st.set_color(Color(0.72, 0.72, 0.72) if q.x < 0.0 else Color.WHITE); st.set_normal(Vector3.UP); st.add_vertex(q)
		for i in 6: for k in 2: var q := i * 3 + k; for x in [q, q + 1, q + 3, q + 1, q + 4, q + 3]: st.add_index(x)
		var ma := StandardMaterial3D.new(); ma.vertex_color_use_as_albedo = true; ma.cull_mode = BaseMaterial3D.CULL_DISABLED; ma.roughness = 1.0; ma.backlight_enabled = true; ma.backlight = Color(0.6, 0.25, 0.1); g.draw_pass_1 = st.commit(); g.material_override = ma; g.process_material = pm; g.cast_shadow = 0; g.emitting = false; g.amount = 70 if g == gerbe else 26; g.lifetime = 2.6 if g == gerbe else 1.9; g.one_shot = g == gerbe; g.explosiveness = 0.92 if g == gerbe else 0.0; g.local_coords = false; g.visibility_aabb = AABB(Vector3(-30, -30, -30), Vector3(60, 60, 60)); add_child(g)
	lu.light_color = Color("ff9a4c"); lu.omni_range = 11.0; lu.light_energy = 0.0; lu.visible = false; add_child(lu)
	for i in ordre: _poser(int(i))
func total() -> int: return arbres.size()
func reprendre(l: Array) -> void:
	for x in l: if int(x) >= 0 and not ordre.has(int(x)): ordre.append(int(x)); if int(x) < arbres.size(): _poser(int(x))
func _poser(i: int) -> void:
	if i < arbres.size(): eveil[i] = 9.0; papiers[i].material_override = vive; halos[i].visible = true
func centre(i: int) -> Vector3: return arbres[i] * creux[i]
func _process(dt: float) -> void:
	if arbres.is_empty(): return
	t += dt; var j: Joueur = jeu.j; var h := j.global_position + Vector3.UP * 0.9; var vole := j.etat in ["plane", "air"]; var pres := -1; var dp := 34.0; var d1 := h.distance_to(avant)
	for i in arbres.size():
		var c := centre(i); var d := c.distance_to(h)
		if d < dp and eveil[i] >= 0.0: dp = d; pres = i
		if d > 140.0: continue
		balance[i] = move_toward(balance[i], 0.0, dt * 0.35); var n := lampes[i]; n.rotation = Vector3(sin(t * 1.1 + i * 2.0) * (0.05 + 0.75 * balance[i]), 0, cos(t * 0.9 + i) * 0.05 + sin(t * 3.4) * 0.35 * balance[i])
		if eveil[i] >= 0.0:
			if eveil[i] < 5.0: eveil[i] += dt; halos[i].scale = Vector3.ONE * (smoothstep(0.0, 0.35, eveil[i]) + 1.4 * exp(-eveil[i] * 2.6))
			continue
		if jeu.etat != "jeu" or not vole: continue
		if d < 30.0 and j.etat == "plane" and not jeu.vus.has("crosse_dit"): jeu.vus["crosse_dit"] = true; jeu.ui.conseiller(["Traverse la boucle de l'arbre"], 5.0)
		if d1 < 8.0 and d < 9.0:
			var a := arbres[i].affine_inverse() * avant - creux[i]; var b := arbres[i].affine_inverse() * h - creux[i]
			if a.z * b.z <= 0.0 and absf(a.z - b.z) > 0.0001: var u := a.z / (a.z - b.z); var p := a.lerp(b, u); if Vector2(p.x, p.y).length() < ray[i] * 1.05: _traverser(i)
	avant = h
	if pres >= 0: lu.global_position = lampes[pres].global_position + Vector3.DOWN * 1.6; lu.light_energy = 1.5 * smoothstep(34.0, 24.0, dp) * smoothstep(0.0, 0.4, eveil[pres]) * (1.0 + 0.08 * sin(t * 11.0))
	lu.visible = pres >= 0 and lu.light_energy > 0.16
	var plein := ordre.size() >= arbres.size() and j.etat == "plane"; suite_.emitting = plein; if plein: suite_.global_position = j.global_position + Vector3.UP * 0.6
func _traverser(i: int) -> void:
	eveil[i] = 0.0; balance[i] = 1.0; ordre.append(i); papiers[i].material_override = vive; halos[i].visible = true; var j: Joueur = jeu.j; var v := j.velocity.normalized()
	gerbe.global_transform = Transform3D(Basis.looking_at(v, Vector3.UP if absf(v.y) < 0.95 else Vector3.RIGHT), centre(i)); gerbe.restart(); gerbe.emitting = true; j.elans = mini(j.elans + 1, j.elans_max); j.vit = minf(31.0, j.vit + 7.0); j.coup = 1.0; jeu.ui.elan_rendu(); jeu.vol._elan()
	var g: float = GAMME[mini(ordre.size() - 1, GAMME.size() - 1)]; jeu.so.jouer("rallume", 0.7, 1.15); jeu.so.jouer("elan", 0.8, 1.05); jeu.so.jouer("cloche", 0.6, 0.5 * g, 0.0); Touches.vibrer(0.5, 0.35, 0.22); jeu.ui.noter("%d / %d arbres-crosses" % [ordre.size(), arbres.size()])
	if ordre.size() == arbres.size(): await get_tree().create_timer(1.6, false).timeout; jeu.so.effacer(6.0, 2.5); jeu.ui.dire("Toutes les boucles brûlent. Les feuilles volent avec toi.", 6.0)
