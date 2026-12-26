class_name Touches
## Commandes : touches physiques (ZQSD sur un clavier français, WASD ailleurs), souris et manette.
static func installer() -> void:
	var t := {"avance": [KEY_W, KEY_UP], "recule": [KEY_S, KEY_DOWN], "gauche": [KEY_A, KEY_LEFT], "droite": [KEY_D, KEY_RIGHT], "saute": [KEY_SPACE], "sprint": [KEY_SHIFT], "roule": [KEY_CTRL, KEY_C], "frappe": [KEY_J], "forme": [KEY_K], "agir": [KEY_E], "vent": [KEY_F], "photo": [KEY_P], "pause": [KEY_ESCAPE], "cam_g": [], "cam_d": [], "cam_h": [], "cam_b": []}
	var axes := {"gauche": [JOY_AXIS_LEFT_X, -1.0], "droite": [JOY_AXIS_LEFT_X, 1.0], "avance": [JOY_AXIS_LEFT_Y, -1.0], "recule": [JOY_AXIS_LEFT_Y, 1.0], "cam_g": [JOY_AXIS_RIGHT_X, -1.0], "cam_d": [JOY_AXIS_RIGHT_X, 1.0], "cam_h": [JOY_AXIS_RIGHT_Y, -1.0], "cam_b": [JOY_AXIS_RIGHT_Y, 1.0], "sprint": [JOY_AXIS_TRIGGER_RIGHT, 1.0]}
	var boutons := {"saute": [JOY_BUTTON_A], "frappe": [JOY_BUTTON_RIGHT_SHOULDER], "forme": [JOY_BUTTON_LEFT_SHOULDER], "agir": [JOY_BUTTON_X], "vent": [JOY_BUTTON_Y], "photo": [JOY_BUTTON_DPAD_UP], "roule": [JOY_BUTTON_B], "sprint": [JOY_BUTTON_LEFT_STICK], "pause": [JOY_BUTTON_START]}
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
const BOUTONS := {"deplacer": "Stick gauche", "souris": "Stick droit", "saute": "A", "roule": "B", "agir": "X", "vent": "Y", "frappe": "RB", "forme": "LB", "sprint": "RT", "photo": "Flèche haut", "pause": "Start", "sortir": "Start", "clic": "X", "molette": "LT  RT", "jour": "LB", "nuit": "RB", "penche_g": "R3", "penche_d": "Stick droit", "flou": "Flèche haut", "cadre": "Flèche droite", "teinte": "Flèche bas", "heros": "Flèche gauche", "cache": "Y"}
const SONY := {"A": "Croix", "B": "Rond", "X": "Carré", "Y": "Triangle", "RB": "R1", "LB": "L1", "RT": "R2", "LT  RT": "L2  R2", "Start": "Options"}
static func bouton(a: String) -> String: var b: String = BOUTONS.get(a, a); return SONY.get(b, b) if sony else b
## Vibration de la manette, dosée par le réglage « Secousses ». Sans manette, rien ne se passe.
static var force := 1.0
static func vibrer(faible: float, fort: float, duree: float) -> void:
	if force > 0.01: for d in Input.get_connected_joypads(): Input.start_joy_vibration(d, clampf(faible * force, 0, 1), clampf(fort * force, 0, 1), duree)
