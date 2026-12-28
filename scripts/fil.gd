class_name Fil extends Node3D
## Le chemin de la partie. On ne le montre jamais, jusqu'au dernier plan : là, une étincelle repart du premier jour et refait tout le trajet.
const TROU := Vector3(0, -999, 0); const PAS := 3.5; const MAXI := 3600
var pts := PackedVector3Array(); var t := 0.0; var der := TROU; var pas := PAS
func noter(p: Vector3, dt: float) -> void:
	t += dt; if t < 0.2: return
	t = 0.0; var d := p.distance_to(der); if der != TROU and d < pas: return
	if der != TROU and d > 34.0: pts.append(TROU)                           # emporté ailleurs : le trait se lève
	der = p; pts.append(p)
	if pts.size() > MAXI:                                                   # une très longue partie : un point sur deux, le dessin reste
		var q := PackedVector3Array(); for i in pts.size(): if pts[i] == TROU or i % 2 == 0: q.append(pts[i])
		pts = q; pas *= 1.6
func liste() -> Array:
	var l := []; for p in pts: l.append(roundi(p.x * 10.0)); l.append(roundi(p.y * 10.0)); l.append(roundi(p.z * 10.0))
	return l
func reprendre(l: Array) -> void:
	pts.clear(); for i in l.size() / 3: pts.append(Vector3(float(l[i * 3]), float(l[i * 3 + 1]), float(l[i * 3 + 2])) * 0.1)
	for i in pts.size(): if pts[i].y < -900.0: pts[i] = TROU
	if pts.size() > MAXI / 2 + 200: pas = PAS * 1.6
func tracer(jeu: Node, duree: float, reste: float) -> void:
	if pts.size() < 8: return
	var tous := PackedVector3Array(); var nor := PackedVector3Array(); var uv := PackedVector2Array(); var ix := PackedInt32Array(); var long := 0.0; var bouts: Array[PackedVector3Array] = []; var b := PackedVector3Array()
	for p in pts:
		if p == TROU: bouts.append(b); b = PackedVector3Array()
		else: b.append(p + Vector3.UP * 0.9)
	bouts.append(b); var pres: Array[float] = [1e9, 1e9, 1e9, 1e9, 1e9]; var ou: Array[float] = [0.0, 0.0, 0.0, 0.0, 0.0]
	for s in bouts:
		if s.size() < 3: continue
		for _k in 2:                                                         # deux passes de lissage : une main, pas une machine
			var q := PackedVector3Array([s[0]]); for i in s.size() - 1: q.append(s[i].lerp(s[i + 1], 0.25)); q.append(s[i].lerp(s[i + 1], 0.75))
			q.append(s[-1]); s = q
			if s.size() > 9000: break
		for i in s.size():
			if i > 0: long += s[i].distance_to(s[i - 1])
			var d := (s[mini(i + 1, s.size() - 1)] - s[maxi(i - 1, 0)]).normalized(); var o := tous.size()
			tous.append(s[i]); tous.append(s[i]); nor.append(d); nor.append(d); uv.append(Vector2(long, -1)); uv.append(Vector2(long, 1)); if i < s.size() - 1: ix.append_array([o, o + 1, o + 2, o + 1, o + 3, o + 2])
			for k in 5: var e: float = s[i].distance_to(jeu.feux[k].global_position); if e < pres[k] - 0.5: pres[k] = e; ou[k] = long
	if ix.is_empty(): return                                                 # venu tout droit par le raccourci : aucun chemin à redessiner
	var ar := []; ar.resize(Mesh.ARRAY_MAX); ar[Mesh.ARRAY_VERTEX] = tous; ar[Mesh.ARRAY_NORMAL] = nor; ar[Mesh.ARRAY_TEX_UV] = uv; ar[Mesh.ARRAY_INDEX] = ix; var am := ArrayMesh.new(); am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, ar)
	var mi := MeshInstance3D.new(); mi.mesh = am; mi.cast_shadow = 0; mi.extra_cull_margin = 4.0; var ma: ShaderMaterial = jeu.m.shader("fil", {}); mi.material_override = ma; add_child(mi); var faits: Array[bool] = [false, false, false, false, false]; var note := [0]
	var w := mi.create_tween(); w.tween_method(func(x: float) -> void:
		ma.set_shader_parameter("tete", x)
		for k in 5: if not faits[k] and x >= ou[k] and pres[k] < 30.0: faits[k] = true; var f: Feu = jeu.feux[k]; f.coup = 1.0; f.create_tween().tween_property(f, "coup", 0.0, 1.8); jeu.so.jouer("grelot", 1.1, [1.0, 1.122, 1.26, 1.498, 1.682][note[0]], 0.0); note[0] += 1      # à chaque feu, une note de plus
		, 0.0, long, duree).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	w.tween_interval(reste); w.tween_method(func(x: float) -> void: ma.set_shader_parameter("force", x), 1.0, 0.0, 4.0); w.tween_callback(mi.queue_free)
