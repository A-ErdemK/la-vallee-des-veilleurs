class_name Trainee extends MeshInstance3D
## Deux filets de lumière au bout de l'aile, quand on va vite.
const N := 16
var a := PackedVector3Array(); var b := PackedVector3Array(); var f := PackedFloat32Array(); var am := ArrayMesh.new(); var t := 0.0; var avant := Vector3.ZERO; var parcours := 0.0; var large := 1.0; var ouvre := 0.0
func _ready() -> void:
	top_level = true; mesh = am; extra_cull_margin = 60.0; cast_shadow = 0; physics_interpolation_mode = PHYSICS_INTERPOLATION_MODE_OFF; a.resize(N); b.resize(N); f.resize(N)
	var m := ShaderMaterial.new(); m.shader = load("res://shaders/sillage.gdshader"); m.set_shader_parameter("ecume", 1.0 if ouvre > 0.0 else 0.0); material_override = m
func avancer(dt: float, g: Vector3, d: Vector3, force: float, oeil: Vector3) -> void:
	t += dt; a[0] = g; b[0] = d; f[0] = force
	if t > 0.022:
		t = 0.0
		for i in range(N - 1, 0, -1): a[i] = a[i - 1]; b[i] = b[i - 1]; f[i] = f[i - 1] * 0.97
	if ouvre > 0.0:
		for i in range(1, N): var e := (b[i] - a[i]).normalized() * ouvre * dt * (1.0 - i / float(N)); a[i] -= e; b[i] += e
	var fort := 0.0
	for x in f: fort = maxf(fort, x)
	am.clear_surfaces(); if fort < 0.02: return
	var v := PackedVector3Array(); var c := PackedVector2Array(); var w := PackedVector2Array(); var ix := PackedInt32Array(); parcours += (a[0] - avant).length(); avant = a[0]
	for l in [a, b]:
		var s := parcours
		for i in N:
			var q: Vector3 = l[i]; var u := i / float(N - 1); if i > 0: s -= (l[i - 1] as Vector3).distance_to(q)
			if ouvre <= 0.0: var ph := s * 2.1 + (PI if l == b else 0.0); var ax := (l[maxi(i - 1, 0)] - l[mini(i + 1, N - 1)] as Vector3).normalized().cross(Vector3.UP); q += (ax * cos(ph) * (-1.0 if l == b else 1.0) + Vector3.UP * sin(ph)) * 0.16 * smoothstep(0.05, 0.9, u)      # le tourbillon de bout d'aile s'enroule en vieillissant
			var dir: Vector3 = l[maxi(i - 1, 0)] - l[mini(i + 1, N - 1)]; var cote := (dir.cross(Vector3.UP) if ouvre > 0.0 else dir.cross(q - oeil)).normalized() * large * (0.05 + 0.30 * u if ouvre > 0.0 else 0.006 + 0.0035 * q.distance_to(oeil) * (1.0 - u))
			var k := Vector2(s * 0.05, f[i] * smoothstep(0.0, 0.22, u) * pow(1.0 - u, 1.5 if ouvre > 0.0 else 2.4) * (0.9 if ouvre > 0.0 else 0.8)); v.append(q + cote); v.append(q - cote); c.append(k); c.append(k); w.append(Vector2(u, 0)); w.append(Vector2(u, 1))
	for l in 2:
		for i in N - 1: var o := (l * N + i) * 2; ix.append_array([o, o + 1, o + 2, o + 1, o + 3, o + 2])
	var ar := []; ar.resize(Mesh.ARRAY_MAX); ar[Mesh.ARRAY_VERTEX] = v; ar[Mesh.ARRAY_TEX_UV2] = c; ar[Mesh.ARRAY_TEX_UV] = w; ar[Mesh.ARRAY_INDEX] = ix; am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, ar); global_transform = Transform3D.IDENTITY
