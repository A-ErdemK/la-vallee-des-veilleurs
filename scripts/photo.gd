class_name Photo extends Node
## Mode photo : le temps s'arrête, la caméra se libère, l'heure se règle. Les images vont dans le dossier Images.
var jeu: Node; var c := Camera3D.new(); var lac := 0.0; var tan := 0.0; var h0 := 0.0; var h := 0.0; var v := Vector3.ZERO; var barre := VBoxContainer.new(); var mot := Label.new(); var pris := false; var ancien := {}; var dossier := ""; var vf := 60.0; var pret := false; var ro := 0.0; var att := CameraAttributesPractical.new(); var net := 6.0; var flou := false; var cadre := 0; var teinte := 0; var caches: Array[ColorRect] = []; var filtre := ColorRect.new(); var tw: Tween
const CADRES := [[0.0, "Plein cadre"], [2.39, "Cadre cinéma"], [1.0, "Cadre carré"], [0.8, "Cadre portrait"]]; const TEINTES := ["Couleurs du jeu", "Encre", "Vieux papier", "Braise", "Clair de lune"]

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS; get_tree().paused = true; add_child(c); c.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; var k: Camera3D = jeu.j.cam; c.global_transform = k.global_transform; c.far = k.far; c.near = k.near; vf = k.fov; c.fov = vf; c.current = true
	var e := c.global_basis.get_euler(); lac = e.y; tan = e.x; h0 = jeu.heure; h = h0; ancien = {"e": get_viewport().scaling_3d_scale}; get_viewport().scaling_3d_scale = 1.0; jeu.ui.racine.visible = false; jeu.so.jouer("clic", 0.7)
	var l := CanvasLayer.new(); l.layer = 5; add_child(l); var z := Control.new(); z.set_anchors_preset(Control.PRESET_FULL_RECT); z.mouse_filter = Control.MOUSE_FILTER_IGNORE; l.add_child(z)
	c.attributes = att; att.dof_blur_amount = 0.09; var fm := ShaderMaterial.new(); fm.shader = load("res://shaders/filtre.gdshader"); filtre.material = fm; filtre.visible = false; filtre.set_anchors_preset(Control.PRESET_FULL_RECT); filtre.mouse_filter = Control.MOUSE_FILTER_IGNORE; z.add_child(filtre)
	for i in 4: var n := ColorRect.new(); n.color = Color(0.02, 0.015, 0.03); n.mouse_filter = Control.MOUSE_FILTER_IGNORE; z.add_child(n); caches.append(n)
	z.add_child(barre); barre.alignment = BoxContainer.ALIGNMENT_CENTER; barre.add_theme_constant_override("separation", 2); barre.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE); barre.offset_top = -128; barre.offset_bottom = -28; barre.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for x in [["#clic", "photo  ", "#deplacer", "bouger  ", "#molette", "zoom  ", "#jour", "#nuit", "heure  ", "#penche_g", "#penche_d", "pencher"], ["#flou", "flou  ", "#cadre", "cadre  ", "#teinte", "teinte  ", "#heros", "héros  ", "#cache", "aide  ", "#sortir", "sortir"]]:
		var b := HBoxContainer.new(); b.alignment = BoxContainer.ALIGNMENT_CENTER; b.add_theme_constant_override("separation", 10); b.mouse_filter = Control.MOUSE_FILTER_IGNORE; barre.add_child(b); jeu.ui._ligne(b, x); for y in b.get_children(): if y is Label: y.label_settings.font_size = 26
	mot = jeu.ui._label("", jeu.ui.texte_f, 30); z.add_child(mot); mot.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE); mot.offset_top = 60; mot.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; mot.modulate.a = 0.0
	dossier = OS.get_system_dir(OS.SYSTEM_DIR_PICTURES) if not jeu.test else ""; dossier = (dossier + "/La Vallée des Veilleurs") if dossier != "" else ProjectSettings.globalize_path("user://photos")
	await get_tree().process_frame; pret = true

var axe := {}; var tenu := {}                                              # manette : gâchettes = zoom, L1/R1 = heure, stick droit enfoncé = pencher
func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventJoypadMotion: axe[e.axis] = e.axis_value if absf(e.axis_value) > 0.12 else 0.0
	elif e is InputEventJoypadButton: tenu[e.button_index] = e.pressed
	if not pret: return
	if e is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED: lac -= e.relative.x * jeu.j.sensi * 0.7 * vf / 60.0; tan = clampf(tan - e.relative.y * jeu.j.sensi * 0.7 * vf / 60.0, -1.5, 1.5)
	elif e is InputEventMouseButton and e.pressed:
		if e.button_index == MOUSE_BUTTON_LEFT:
			if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED and not jeu.test: Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
			else: prendre()
		elif e.button_index == MOUSE_BUTTON_WHEEL_UP: vf = maxf(16.0, vf * 0.92)
		elif e.button_index == MOUSE_BUTTON_WHEEL_DOWN: vf = minf(95.0, vf / 0.92)
	elif e.is_action_pressed("photo") and not e is InputEventJoypadButton or e.is_action_pressed("pause"): get_viewport().set_input_as_handled(); sortir()
	elif e.is_action_pressed("agir") and e is InputEventJoypadButton: prendre()
	elif e is InputEventKey and e.pressed and not e.echo: _reglage({KEY_H: "aide", KEY_F: "flou", KEY_C: "cadre", KEY_G: "teinte", KEY_J: "heros"}.get(e.physical_keycode, ""))
	elif e is InputEventJoypadButton and e.pressed: _reglage({JOY_BUTTON_DPAD_UP: "flou", JOY_BUTTON_DPAD_RIGHT: "cadre", JOY_BUTTON_DPAD_DOWN: "teinte", JOY_BUTTON_DPAD_LEFT: "heros", JOY_BUTTON_Y: "aide"}.get(e.button_index, ""))

func _reglage(q: String) -> void:
	match q:
		"aide": barre.visible = not barre.visible; return
		"flou": flou = not flou; _dire("Flou d'arrière-plan" if flou else "Tout est net")
		"cadre": cadre = (cadre + 1) % CADRES.size(); _dire(CADRES[cadre][1])
		"teinte": teinte = (teinte + 1) % TEINTES.size(); filtre.visible = teinte > 0; (filtre.material as ShaderMaterial).set_shader_parameter("genre", teinte); _dire(TEINTES[teinte])
		"heros": jeu.j.visible = not jeu.j.visible; _dire("Le veilleur est là" if jeu.j.visible else "Le veilleur s'est écarté")
		_: return
	jeu.so.jouer("clic", 0.5, 1.1)

func _dire(t: String) -> void:
	mot.text = t; if tw: tw.kill()
	tw = create_tween(); tw.tween_property(mot, "modulate:a", 1.0, 0.12); tw.tween_interval(1.4); tw.tween_property(mot, "modulate:a", 0.0, 0.5)

func _zone(t: Vector2) -> Rect2:                                          # la partie de l'écran qui sera gardée
	var k: float = CADRES[cadre][0]; if k == 0.0: return Rect2(Vector2.ZERO, t)
	var s := Vector2(t.x, t.x / k) if t.x / t.y < k else Vector2(t.y * k, t.y); return Rect2((t - s) * 0.5, s)

func _point() -> float:                                                   # distance du point net : le veilleur s'il est au milieu de l'image, sinon ce que l'on vise
	var av := -c.global_basis.z; var h1: Vector3 = jeu.j.global_position + Vector3.UP * 1.2 - c.global_position; var o := c.global_position
	if jeu.j.visible and h1.normalized().dot(av) > cos(deg_to_rad(c.fov * 0.30)): return h1.dot(av)
	var r := c.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(o, o + av * 200.0)); return (r.position as Vector3).distance_to(o) if r else 200.0

func _process(dt: float) -> void:
	if pris: return
	var r := Input.get_vector("cam_g", "cam_d", "cam_h", "cam_b") * vf / 60.0; var pe: bool = tenu.get(JOY_BUTTON_RIGHT_STICK, false); var incl := r.x if pe else 0.0; if pe: r = Vector2.ZERO
	vf = clampf(vf * exp((float(axe.get(JOY_AXIS_TRIGGER_LEFT, 0.0)) - float(axe.get(JOY_AXIS_TRIGGER_RIGHT, 0.0))) * dt * 1.3), 16.0, 95.0); lac -= r.x * dt * 2.0; tan = clampf(tan - r.y * dt * 1.6, -1.5, 1.5)
	var q := Basis(Vector3.UP, lac) * Basis(Vector3.RIGHT, tan) * Basis(Vector3.BACK, ro); var e := Input.get_vector("gauche", "droite", "avance", "recule"); var mo := q * Vector3(e.x, 0, e.y) + Vector3.UP * (Input.get_action_strength("saute") - Input.get_action_strength("roule"))
	v = v.lerp(mo * (14.0 if (Input.is_physical_key_pressed(KEY_SHIFT) or tenu.get(JOY_BUTTON_LEFT_STICK, false)) else 4.5), 1.0 - exp(-6.0 * dt)); var p := c.global_position + v * dt; var ce: Vector3 = jeu.j.global_position + Vector3.UP * 1.2; p = ce + (p - ce).limit_length(45.0)
	p.y = maxf(p.y, maxf(jeu.m.hauteur(p.x, p.z), Monde.MER) + 0.25); c.global_position = p; c.global_basis = q; c.fov = lerpf(c.fov, vf, 1.0 - exp(-9.0 * dt)); jeu.m.suivre(p)
	var dr := (1.0 if Input.is_physical_key_pressed(KEY_Z) else 0.0) - (1.0 if Input.is_physical_key_pressed(KEY_X) else 0.0) - incl; if dr != 0.0: ro = clampf(ro + dr * dt * 0.6, -0.8, 0.8)
	elif absf(ro) < 0.035: ro = lerpf(ro, 0.0, 1.0 - exp(-8.0 * dt))      # l'horizon se remet droit tout seul quand on en est près
	net = lerpf(net, _point(), 1.0 - exp(-5.0 * dt)); att.dof_blur_far_enabled = flou; att.dof_blur_near_enabled = flou; att.dof_blur_far_distance = net * 1.15 + 0.8; att.dof_blur_far_transition = net * 2.2 + 2.0; att.dof_blur_near_distance = net * 0.55; att.dof_blur_near_transition = net * 0.4
	var ta := caches[0].get_viewport_rect().size; var zo := _zone(ta); var fi := zo.end; var pl := [Rect2(0, 0, ta.x, zo.position.y), Rect2(0, fi.y, ta.x, ta.y - fi.y), Rect2(0, 0, zo.position.x, ta.y), Rect2(fi.x, 0, ta.x - fi.x, ta.y)]; for i in 4: caches[i].position = pl[i].position; caches[i].size = pl[i].size
	var dh := (1.0 if Input.is_physical_key_pressed(KEY_E) else 0.0) - (1.0 if Input.is_physical_key_pressed(KEY_Q) else 0.0) + (1.0 if tenu.get(JOY_BUTTON_RIGHT_SHOULDER, false) else 0.0) - (1.0 if tenu.get(JOY_BUTTON_LEFT_SHOULDER, false) else 0.0)
	if dh != 0.0: h = clampf(h + dh * dt * 0.35, 0.0, 1.0); jeu.m.regler(h)

func prendre() -> void:
	if pris: return
	pris = true; var b := barre.visible; barre.visible = false; if tw: tw.kill()
	mot.modulate.a = 0.0; await get_tree().process_frame; await RenderingServer.frame_post_draw; var i := get_viewport().get_texture().get_image(); if cadre > 0: var zi := _zone(Vector2(i.get_size())); i = i.get_region(Rect2i(zi))
	jeu.so.jouer("photo", 0.9, 1.0, 0.0)
	DirAccess.make_dir_recursive_absolute(dossier); var n := dossier + "/veilleur_" + Time.get_datetime_string_from_system().replace(":", "-").replace("T", "_") + ".png"; var ok := i.save_png(n) == OK
	mot.text = "Photo gardée dans tes Images, dossier La Vallée des Veilleurs" if ok else "La photo n'a pas pu être enregistrée"; barre.visible = b; pris = false; _dire(mot.text)

func sortir() -> void:
	pret = false; jeu.j.visible = true; jeu.heure = h0; jeu.m.regler(h0); jeu.j.cam.current = true; get_viewport().scaling_3d_scale = jeu.echelle; jeu.ui.racine.visible = true; get_tree().paused = false; jeu.etat = "jeu"; jeu.so.jouer("clic", 0.6, 0.9); queue_free()
