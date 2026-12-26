class_name Souffle extends MultiMeshInstance3D
## Le vent sait où aller : une poignée d'étincelles part de la lanterne vers le prochain feu et suit le relief.
const N := 60
var t := 9.0; var a := Vector3.ZERO; var d := Vector3.FORWARD; var mo: Monde; var long := 30.0
func preparer(m: Monde) -> void:
	mo = m; multimesh = MultiMesh.new(); multimesh.transform_format = MultiMesh.TRANSFORM_3D; multimesh.use_custom_data = true; var q := QuadMesh.new(); q.size = Vector2.ONE; q.material = m.shader("lueur", {"teinte": Color("ffd08a"), "force": 1.3}); multimesh.mesh = q; multimesh.instance_count = N; cast_shadow = 0; physics_interpolation_mode = PHYSICS_INTERPOLATION_MODE_OFF; custom_aabb = AABB(Vector3(-300, -50, -300), Vector3(600, 300, 600)); visible = false
	for i in N: multimesh.set_instance_custom_data(i, Color(randf() * 50.0, randf() * 50.0, 0, 1))
func lancer(de: Vector3, vers: Vector3) -> void: a = de; var p := Vector3(vers.x - de.x, 0, vers.z - de.z); d = p.normalized(); long = minf(34.0, p.length()); t = 0.0; visible = true
func _process(dt: float) -> void:
	if not visible or get_tree().paused: return
	t += dt; var c := d.cross(Vector3.UP); if t > 3.6: visible = false
	for i in N:
		var r := i / float(N); var u := clampf((t - r * 0.9) / 2.1, 0.0, 1.0); var s := u * u * (3.0 - 2.0 * u) * long; var br := (i % 3 - 1) * 0.55; var p := a + d * s + c * (br + sin(s * 0.42 + r * 5.0 + (i % 3) * 2.1) * 0.75)
		p.y = lerpf(a.y, maxf(mo.hauteur(p.x, p.z), Monde.MER) + 1.25 + sin(s * 0.6 + (i % 3) * 2.0) * 0.45, smoothstep(0.0, 0.25, u)); multimesh.set_instance_transform(i, Transform3D(Basis().scaled(Vector3.ONE * 1.05 * smoothstep(0.0, 0.08, u) * smoothstep(1.0, 0.65, u) * (0.6 + 0.4 * sin(i * 7.0))), p))
