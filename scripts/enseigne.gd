class_name Enseigne extends Node3D
## Le nom d'un grand adversaire, une seule fois : des lettres plus hautes qu'un homme, dressées dans le décor derrière lui. Sa silhouette coupe le nom en deux.
static func poser(pere: Node, ou: Vector3, cam: Vector3, avant: String, gauche: String, droite: String, larg: float, trou: float, tenue: float, froid := 0.0) -> Enseigne:
	var e := Enseigne.new(); pere.add_child(e); e.top_level = true; var v := (cam - ou) * Vector3(1, 0, 1); e.global_transform = Transform3D(Basis(Vector3.UP, atan2(v.x, v.z)), ou)
	var fo: FontFile = load("res://polices/Marcellus-Regular.ttf"); var lon := func(s: String) -> float: return fo.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, 100).x * 1.06
	var u := (larg - trou) * 0.5 / maxf(lon.call(gauche), lon.call(droite)); var tout: Array = []
	var x: float = -trou * 0.5 - lon.call(gauche) * u
	if avant != "": var xa := x; for c in avant: tout.append([c, xa, 92.0 * u, u * 0.42]); xa += lon.call(c) * u * 0.46
	for c in gauche: tout.append([c, x, 0.0, u]); x += lon.call(c) * u
	x = trou * 0.5
	for c in droite: tout.append([c, x, 0.0, u]); x += lon.call(c) * u
	for l: Array in tout:
		var t := TextMesh.new(); t.font = fo; t.text = l[0]; t.font_size = 100; t.pixel_size = l[3]; t.depth = 13.0 * float(l[3]); t.curve_step = 1.0; t.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT; t.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		var p := MeshInstance3D.new(); p.mesh = t; p.cast_shadow = 0; p.position = Vector3(l[1], l[2], 0); p.extra_cull_margin = 1.0; var ma := ShaderMaterial.new(); ma.shader = load("res://shaders/enseigne.gdshader"); ma.set_shader_parameter("graine", p.get_index() + tout.find(l) * 3.7); ma.set_shader_parameter("froid", froid); ma.set_shader_parameter("haut", 70.0 * float(l[3])); p.material_override = ma; p.visible = false; e.add_child(p)
		var loin := absf(float(l[1])) / larg; var q := p.create_tween(); q.tween_interval(0.05 + loin * 0.42); q.tween_callback(p.show); q.tween_method(func(k: float) -> void: ma.set_shader_parameter("age", k), 0.0, tenue, tenue)      # elles se dressent en partant de lui, comme l'onde du coup
		q.parallel().tween_property(p, "scale", Vector3.ONE, 0.16).from(Vector3(1.0, 1.7, 1.0)).set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT); q.tween_method(func(k: float) -> void: ma.set_shader_parameter("parti", k), 0.0, 1.0, 0.55)
	e.get_tree().create_timer(tenue + 1.4, false).timeout.connect(e.queue_free); return e
