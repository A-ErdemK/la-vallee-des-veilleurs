class_name Petales extends Node3D
## Courir dans un champ ouvert : les pétales se lèvent derrière le veilleur, il prend de l'élan, et chaque foulée joue une note. Chaque champ a sa phrase.
const PHRASES := [[-12, -5, 0, 3, 5, 3, 0, -2], [-5, 0, 3, 7, 5, 3, 0, 3], [-12, 0, -2, 3, 0, 7, 5, 0], [-9, -5, -2, 0, 3, 0, -2, -5], [0, 3, 5, 7, 10, 7, 12, 5]]      # demi-tons, pentatonique mineure, comme les lucioles
const TEINTES := [Color(0.62, 0.42, 0.95), Color(1.0, 0.76, 0.36), Color(0.95, 0.24, 0.16), Color(0.30, 0.72, 0.82), Color(1.0, 0.52, 0.70)]
var jeu: Node; var j: Joueur; var m: Monde; var g := GPUParticles3D.new(); var ma: ShaderMaterial; var pm := ParticleProcessMaterial.new(); var champ := -1; var pas := 0
func preparer(je: Node) -> void:
	jeu = je; j = je.j; m = je.m; ma = m.shader("petale"); physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)                                        # un pétale : la goutte de la veilleuse, creusée en coque
	for v in [Vector3(0, -0.055, 0), Vector3(0.034, 0.0, 0.012), Vector3(0, 0.075, -0.006), Vector3(0, -0.055, 0), Vector3(0, 0.075, -0.006), Vector3(-0.034, 0.0, 0.012)]: st.set_normal(Vector3.BACK); st.add_vertex(v)
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX; pm.emission_box_extents = Vector3(1.15, 0.30, 1.15); pm.direction = Vector3.UP; pm.gravity = Vector3(1.1, -1.5, 0.45); pm.damping_min = 0.5; pm.damping_max = 3.2; pm.scale_min = 0.55; pm.scale_max = 1.25
	var c := Curve.new(); c.add_point(Vector2(0, 0.2)); c.add_point(Vector2(0.12, 1)); c.add_point(Vector2(0.7, 1)); c.add_point(Vector2(1, 0)); var ct := CurveTexture.new(); ct.curve = c; pm.scale_curve = ct
	g.draw_pass_1 = st.commit(); g.material_override = ma; g.process_material = pm; g.amount = 260; g.lifetime = 2.4; g.randomness = 0.4; g.local_coords = false; g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; g.visibility_aabb = AABB(Vector3(-14, -4, -14), Vector3(28, 12, 28)); g.emitting = false; add_child(g)

func _process(dt: float) -> void:
	if j == null: return
	var p := j.global_position; var k := 0.0; var v := Vector2(j.velocity.x, j.velocity.z).length(); var haut := p.y - m.hauteur(p.x, p.z)
	if haut < 3.0 and v > 3.0: k = smoothstep(0.15, 0.45, m._c(p.x, p.z, 3))
	if k > 0.0:
		var n := 0; var u := 9.0
		for i in Champs.LIEUX.size():
			var l: Array = Champs.LIEUX[i]; var w := Vector2((p.x - l[0]) / l[2], (p.z - l[1]) / l[3]).length()
			if w < u: u = w; n = i
		if not jeu.feux[n].allume: k = 0.0
		elif n != champ: champ = n; pas = 0; ma.set_shader_parameter("teinte", TEINTES[n])
	var lance: bool = k > 0.0 and v > 5.0 and j.melee < 0.3
	j.fleuri = move_toward(j.fleuri, k if lance else 0.0, dt * (0.85 if lance else 0.42))                  # l'élan vient en une seconde, et dure un peu après le champ
	var av := Vector3(j.velocity.x, 0, j.velocity.z); var di := (av * 0.86 + Vector3.UP * 3.7); pm.direction = di.normalized(); pm.spread = 17.0; pm.initial_velocity_min = di.length() * 0.62; pm.initial_velocity_max = di.length() * 1.04      # emportés avec lui : les uns le suivent, les autres décrochent
	g.global_position = p + Vector3(j.velocity.x, 0, j.velocity.z) * 0.09 + Vector3.UP * 0.45; g.emitting = k > 0.05; g.amount_ratio = clampf(k * v / 11.0, 0.08, 1.0)

func note() -> void:                                                     # à chaque pas
	if champ < 0 or not g.emitting: return
	var s: float = PHRASES[champ][pas % 8]; pas += 1; jeu.so.jouer("luciole", 0.13 + 0.24 * j.fleuri, pow(2.0, s / 12.0), 0.0)
