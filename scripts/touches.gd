class_name Touches
## Commandes : touches physiques (ZQSD sur un clavier français, WASD ailleurs), souris et manette.
static func installer() -> void:
	var t := {"avance": [KEY_W, KEY_UP], "recule": [KEY_S, KEY_DOWN], "gauche": [KEY_A, KEY_LEFT], "droite": [KEY_D, KEY_RIGHT], "saute": [KEY_SPACE], "sprint": [KEY_SHIFT], "roule": [KEY_CTRL, KEY_C], "frappe": [KEY_J], "forme": [KEY_K], "agir": [KEY_E], "vent": [KEY_F], "vise": [KEY_Q], "boire": [KEY_R], "sac": [KEY_TAB], "photo": [KEY_P], "pause": [KEY_ESCAPE], "cam_g": [], "cam_d": [], "cam_h": [], "cam_b": []}
	var axes := {"gauche": [JOY_AXIS_LEFT_X, -1.0], "droite": [JOY_AXIS_LEFT_X, 1.0], "avance": [JOY_AXIS_LEFT_Y, -1.0], "recule": [JOY_AXIS_LEFT_Y, 1.0], "cam_g": [JOY_AXIS_RIGHT_X, -1.0], "cam_d": [JOY_AXIS_RIGHT_X, 1.0], "cam_h": [JOY_AXIS_RIGHT_Y, -1.0], "cam_b": [JOY_AXIS_RIGHT_Y, 1.0], "sprint": [JOY_AXIS_TRIGGER_RIGHT, 1.0], "boire": [JOY_AXIS_TRIGGER_LEFT, 1.0]}
	var boutons := {"saute": [JOY_BUTTON_A], "frappe": [JOY_BUTTON_RIGHT_SHOULDER], "forme": [JOY_BUTTON_LEFT_SHOULDER], "agir": [JOY_BUTTON_X], "vent": [JOY_BUTTON_Y], "photo": [JOY_BUTTON_DPAD_UP], "vise": [JOY_BUTTON_RIGHT_STICK], "sac": [JOY_BUTTON_BACK], "roule": [JOY_BUTTON_B], "sprint": [JOY_BUTTON_LEFT_STICK], "pause": [JOY_BUTTON_START]}
	for a in t:
		if InputMap.has_action(a): continue
		InputMap.add_action(a, 0.2)
		for k in t[a]:
			var e := InputEventKey.new(); e.physical_keycode = k; InputMap.action_add_event(a, e)
		if axes.has(a):
			var j := InputEventJoypadMotion.new(); j.axis = axes[a][0]; j.axis_value = axes[a][1]; j.device = -1; InputMap.action_add_event(a, j)
		for b in boutons.get(a, []):
			var j := InputEventJoypadButton.new(); j.button_index = b; j.device = -1; InputMap.action_add_event(a, j)
	if InputMap.action_get_events("frappe").all(func(e: InputEvent) -> bool: return not e is InputEventMouseButton): var c := InputEventMouseButton.new(); c.button_index = MOUSE_BUTTON_LEFT; InputMap.action_add_event("frappe", c)
	if InputMap.action_get_events("forme").all(func(e: InputEvent) -> bool: return not e is InputEventMouseButton): var c := InputEventMouseButton.new(); c.button_index = MOUSE_BUTTON_RIGHT; InputMap.action_add_event("forme", c)
	if InputMap.action_get_events("vise").all(func(e: InputEvent) -> bool: return not e is InputEventMouseButton): var c := InputEventMouseButton.new(); c.button_index = MOUSE_BUTTON_MIDDLE; InputMap.action_add_event("vise", c)
	for x: Array in [["ui_accept", JOY_BUTTON_A], ["ui_cancel", JOY_BUTTON_B]]:      # dans les menus, A valide et B revient
		if InputMap.action_get_events(x[0]).all(func(e: InputEvent) -> bool: return not e is InputEventJoypadButton): var c := InputEventJoypadButton.new(); c.button_index = x[1]; c.device = -1; InputMap.action_add_event(x[0], c)
	appliquer()
## Le dernier appareil touché : les conseils montrent ses boutons à lui.
static var manette := false; static var sony := false
static func regarder(e: InputEvent) -> bool:                               # vrai quand on vient de changer d'appareil
	var m := manette
	if e is InputEventJoypadButton and e.pressed or e is InputEventJoypadMotion and absf(e.axis_value) > 0.5: m = true
	elif e is InputEventKey and e.pressed or e is InputEventMouseButton and e.pressed or e is InputEventMouseMotion and e.relative.length() > 6.0: m = false
	if m == manette: return false
	manette = m
	if m: var n := Input.get_joy_name(e.device).to_lower(); sony = n.contains("ps") and not n.contains("psp") or n.contains("dualsense") or n.contains("dualshock") or n.contains("sony")
	return true
const BOUTONS := {"deplacer": "Stick gauche", "souris": "Stick droit", "saute": "A", "roule": "B", "agir": "X", "vent": "Y", "frappe": "RB", "forme": "LB", "vise": "R3", "boire": "LT", "sac": "Select", "sprint": "RT", "photo": "Flèche haut", "pause": "Start", "sortir": "Start", "clic": "X", "molette": "LT  RT", "jour": "LB", "nuit": "RB", "penche_g": "R3", "penche_d": "Stick droit", "flou": "Flèche haut", "cadre": "Flèche droite", "teinte": "Flèche bas", "heros": "Flèche gauche", "cache": "Y"}
const SONY := {"A": "Croix", "B": "Rond", "X": "Carré", "Y": "Triangle", "RB": "R1", "LB": "L1", "RT": "R2", "LT": "L2", "Select": "Share", "LT  RT": "L2  R2", "Start": "Options"}
static func bouton(a: String) -> String: var b: String = BOUTONS.get(a, a); return SONY.get(b, b) if sony else b
## Vibration de la manette, dosée par le réglage « Secousses ». Sans manette, rien ne se passe.
static var force := 1.0
static func vibrer(faible: float, fort: float, duree: float) -> void:
	if force > 0.01: for d in Input.get_connected_joypads(): Input.start_joy_vibration(d, clampf(faible * force, 0, 1), clampf(fort * force, 0, 1), duree)

## Touches choisies par le joueur. Un code tient en quelques lettres : « k » clavier, « m » souris, « b » bouton, « x » gâchette, puis le numéro.
const DEFAUT := {"avance": "k%d" % KEY_W, "gauche": "k%d" % KEY_A, "recule": "k%d" % KEY_S, "droite": "k%d" % KEY_D, "saute": "k%d" % KEY_SPACE, "sprint": "k%d" % KEY_SHIFT, "roule": "k%d" % KEY_CTRL, "frappe": "m1", "forme": "m2", "agir": "k%d" % KEY_E, "vent": "k%d" % KEY_F, "vise": "k%d" % KEY_Q, "boire": "k%d" % KEY_R, "sac": "k%d" % KEY_TAB, "photo": "k%d" % KEY_P}
const DEFAUT_M := {"saute": "b0", "sprint": "x5", "roule": "b1", "frappe": "b10", "forme": "b9", "agir": "b2", "vent": "b3", "vise": "b8", "boire": "x4", "sac": "b4", "photo": "b11"}
const FICHIER := "user://touches.json"
static var choix := {}; static var choix_m := {}
static func code(a: String, m: bool) -> String: return (choix_m if m else choix).get(a, (DEFAUT_M if m else DEFAUT).get(a, ""))
static func lire(e: InputEvent) -> String:                                 # le code de ce qu'on vient d'enfoncer, vide si ça ne compte pas
	if e is InputEventKey and e.pressed and not e.echo: return "k%d" % e.physical_keycode if e.physical_keycode != KEY_NONE else ""
	if e is InputEventMouseButton and e.pressed: return "m%d" % e.button_index
	if e is InputEventJoypadButton and e.pressed: return "b%d" % e.button_index
	if e is InputEventJoypadMotion and e.axis in [JOY_AXIS_TRIGGER_LEFT, JOY_AXIS_TRIGGER_RIGHT] and e.axis_value > 0.6: return "x%d" % e.axis
	return ""
static func _evenement(c: String) -> InputEvent:
	var n := c.substr(1).to_int()
	match c.left(1):
		"k": var e := InputEventKey.new(); e.physical_keycode = n as Key; return e
		"m": var e := InputEventMouseButton.new(); e.button_index = n as MouseButton; return e
		"b": var e := InputEventJoypadButton.new(); e.button_index = n as JoyButton; e.device = -1; return e
		"x": var e := InputEventJoypadMotion.new(); e.axis = n as JoyAxis; e.axis_value = 1.0; e.device = -1; return e
	return null
static func _de_manette(e: InputEvent) -> bool: return e is InputEventJoypadButton or e is InputEventJoypadMotion
static func _mettre(a: String, m: bool) -> void:                           # les flèches et le stick marchent toujours
	for e in InputMap.action_get_events(a):
		if _de_manette(e) == m and not (e is InputEventKey and e.physical_keycode in [KEY_UP, KEY_DOWN, KEY_LEFT, KEY_RIGHT]): InputMap.action_erase_event(a, e)
	var n := _evenement(code(a, m)); if n: InputMap.action_add_event(a, n)
static func appliquer() -> void:
	if FileAccess.file_exists(FICHIER):
		var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(FICHIER))
		if d is Dictionary: choix = _propre(d.get("clavier"), DEFAUT, "km"); choix_m = _propre(d.get("manette"), DEFAUT_M, "bx")
	for a in choix: _mettre(a, false)
	for a in choix_m: _mettre(a, true)
static func _propre(d: Variant, defaut: Dictionary, sortes: String) -> Dictionary:      # un fichier abîmé ne casse rien
	var r := {}; if d is Dictionary: for a in d: if defaut.has(a) and d[a] is String and (d[a] as String).length() > 1 and sortes.contains((d[a] as String).left(1)) and (d[a] as String).substr(1).is_valid_int(): r[a] = d[a]
	return r
static func changer(a: String, c: String) -> void:                         # si une autre action tenait cette touche, les deux échangent
	var m := c.left(1) in ["b", "x"]; var d := choix_m if m else choix; var avant := code(a, m)
	for b in (DEFAUT_M if m else DEFAUT): if b != a and code(b, m) == c: d[b] = avant; _mettre(b, m)
	d[a] = c; _mettre(a, m); _garder()
static func d_origine() -> void:
	for a in choix.keys(): choix.erase(a); _mettre(a, false)
	for a in choix_m.keys(): choix_m.erase(a); _mettre(a, true)
	_garder()
static func _garder() -> void: var f := FileAccess.open(FICHIER, FileAccess.WRITE); if f: f.store_string(JSON.stringify({"clavier": choix, "manette": choix_m}))
const NOMS_B := {0: "A", 1: "B", 2: "X", 3: "Y", 4: "Select", 7: "L3", 8: "R3", 9: "LB", 10: "RB", 11: "Flèche haut", 12: "Flèche bas", 13: "Flèche gauche", 14: "Flèche droite"}
static func dire(c: String) -> String:
	var n := c.substr(1).to_int()
	match c.left(1):
		"m": return {1: "Clic gauche", 2: "Clic droit", 3: "Clic molette", 4: "Molette haut", 5: "Molette bas"}.get(n, "Souris %d" % n)
		"b": var b: String = NOMS_B.get(n, "Bouton %d" % n); return SONY.get(b, b) if sony else b
		"x": var b := "LT" if n == JOY_AXIS_TRIGGER_LEFT else "RT"; return SONY.get(b, "L2") if sony else b
	var connus := {KEY_SPACE: "Espace", KEY_SHIFT: "Maj", KEY_CTRL: "Ctrl", KEY_ALT: "Alt", KEY_TAB: "Tab", KEY_ENTER: "Entrée", KEY_BACKSPACE: "Retour", KEY_CAPSLOCK: "Verr. Maj", KEY_UP: "Haut", KEY_DOWN: "Bas", KEY_LEFT: "Gauche", KEY_RIGHT: "Droite"}
	return connus[n] if connus.has(n) else OS.get_keycode_string(DisplayServer.keyboard_get_label_from_physical(n as Key))
