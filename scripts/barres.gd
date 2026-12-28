class_name Barres extends Control
## La mèche et le métal : la vie, l'endurance, les soins et le souffle en haut à gauche, le gardien en bas.
## Utilisation : add_child(Barres.new()), puis heros(...) et boss(...) à chaque image.

const PX_PAR_PV := 84.0                  # longueur = vie_max * PX_PAR_PV, bornée de 420 à 620
const PX_PAR_ENDU := 3.0
const X0 := 101.0; const Y_VIE := 53.0; const Y_ENDU := 70.0
const BOSS_L := 900.0; const BOSS_BAS := 120.0
const COUL_OS := Color(0.94, 0.90, 0.80)

var _titre: FontFile = load("res://polices/Marcellus-Regular.ttf")
var _jauge: Shader = load("res://shaders/barre_jauge.gdshader")
var _patine: Texture2D = load("res://textures/barre_patine.png")
var _lanterne: Texture2D = load("res://textures/barre_lanterne.png")
var _plein: Texture2D = load("res://textures/barre_goutte_pleine.png")
var _creux: Texture2D = load("res://textures/barre_goutte_vide.png")
var _croc: Texture2D = load("res://textures/barre_crochet.png")
var _croc_feu: Texture2D = load("res://textures/barre_crochet_feu.png")
var _bout: Texture2D = load("res://textures/barre_bout.png")
var _encoche: Texture2D = load("res://textures/barre_encoche.png")
var _fendue: Texture2D = load("res://textures/barre_encoche_fendue.png")

var _bloc := Control.new(); var _vie: ColorRect; var _endu: ColorRect; var _fond := TextureRect.new(); var _flamme := ColorRect.new(); var _orn := Control.new()
var _bas := Control.new(); var _ligne: ColorRect; var _sur := Control.new()

# état du héros
var _v := 5.0; var _vm := 5.0; var _e := 100.0; var _em := 100.0; var _s := 3; var _sm := 3; var _so := 0.0; var _som := 3
var _part := 1.0; var _tr := 1.0; var _att := 0.0; var _epart := 1.0; var _etr := 1.0; var _eatt := 0.0
var _eclat := 0.0; var _sec := 0.0; var _ref := 0.0; var _t := 0.0; var _op := 1.0
var _flash_croc := PackedFloat32Array(); var _flash_goutte := 0.0; var _sig := []
# état du gardien
var _nom := ""; var _bpart := 1.0; var _btr := 1.0; var _batt := 0.0; var _coul := Color.WHITE; var _ph2 := false; var _ba := 0.0; var _fente := 0.0; var _bsig := []

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _ready() -> void:
	_titre = _titre.duplicate()                       # sans accrochage aux pixels : les petites capitales restent à la même hauteur
	_titre.hinting = TextServer.HINTING_NONE; _titre.subpixel_positioning = TextServer.SUBPIXEL_POSITIONING_ONE_QUARTER
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for c: Control in [_bloc, _orn, _bas, _sur]: c.mouse_filter = Control.MOUSE_FILTER_IGNORE; c.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	add_child(_bloc); add_child(_bas)
	# un rectangle non vide : sans lui, les ornements disparaissaient quand la secousse remontait le bloc
	_bloc.size = Vector2(760, 160); _orn.size = Vector2(760, 160); _sur.position = Vector2(0, 0); _sur.size = Vector2(BOSS_L, 4)
	_vie = _rect(_bloc); _endu = _rect(_bloc)
	_regler(_endu, {"h0": 2.3, "h1": 1.7, "bord0": 2.3, "bord1": 1.8, "pointe": 14.0, "metal": Color(0.46, 0.47, 0.46), "reflet": Color(0.90, 0.92, 0.90),
		"fonce": Color(0.36, 0.43, 0.39), "vif": Color(0.74, 0.80, 0.70), "perdu": Color(0.95, 0.93, 0.84)})
	_fond.texture = load("res://textures/barre_lanterne_fond.png"); _fond.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; _fond.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fond.position = Vector2(34, 14); _fond.size = Vector2(56, 80); _bloc.add_child(_fond)
	var mf := ShaderMaterial.new(); mf.shader = load("res://shaders/barre_flamme.gdshader")
	_flamme.material = mf; _flamme.mouse_filter = Control.MOUSE_FILTER_IGNORE; _flamme.position = Vector2(42, 28); _flamme.size = Vector2(40, 52); mf.set_shader_parameter("taille", _flamme.size); _bloc.add_child(_flamme)
	_bloc.add_child(_orn); _orn.draw.connect(_dessiner_heros)

	_ligne = _rect(_bas)
	_regler(_ligne, {"h0": 5.6, "h1": 5.6, "bord0": 2.8, "bord1": 2.8, "pointe": 0.0, "viroles": 0.0, "metal": Color(0.34, 0.30, 0.27), "reflet": Color(0.80, 0.72, 0.60),
		"x0": 16.0, "longueur": BOSS_L, "taille": Vector2(BOSS_L + 32.0, 48.0)})
	_ligne.position = Vector2(-16, -24); _ligne.size = Vector2(BOSS_L + 32.0, 48.0)
	_bas.add_child(_sur); _sur.draw.connect(_dessiner_boss)
	_bas.modulate.a = 0.0; _bas.visible = false
	_longueurs()

func _rect(parent: Control) -> ColorRect:
	var r := ColorRect.new(); r.mouse_filter = Control.MOUSE_FILTER_IGNORE; var m := ShaderMaterial.new(); m.shader = _jauge; m.set_shader_parameter("patine", _patine); r.material = m; parent.add_child(r); return r

func _regler(r: ColorRect, valeurs: Dictionary) -> void:
	for k: String in valeurs: (r.material as ShaderMaterial).set_shader_parameter(k, valeurs[k])

func longueur_vie() -> float: return clampf(_vm * PX_PAR_PV, 420.0, 620.0)
func longueur_endurance() -> float: return clampf(_em * PX_PAR_ENDU, 240.0, 420.0)

func _longueurs() -> void:
	for x: Array in [[_vie, longueur_vie(), Y_VIE], [_endu, longueur_endurance(), Y_ENDU]]:
		var r: ColorRect = x[0]; var l: float = x[1]; var t := Vector2(l + 60.0, 48.0)
		r.position = Vector2(X0 - 16.0, float(x[2]) - 24.0); r.size = t
		_regler(r, {"x0": 16.0, "longueur": l, "taille": t})

# ------------------------------------------------------------------ ce que le jeu appelle
func heros(vie: float, vie_max: float, endurance: float, endurance_max: float, soins: int, soins_max: int, souffle: float, souffle_max: int) -> void:
	var refaire := not is_equal_approx(vie_max, _vm) or not is_equal_approx(endurance_max, _em)
	var part := clampf(vie / maxf(vie_max, 0.001), 0.0, 1.0); var ep := clampf(endurance / maxf(endurance_max, 0.001), 0.0, 1.0)
	if part < _part - 0.0005: _att = 0.6
	elif part > _part + 0.02: _eclat = 1.0
	if ep < _epart - 0.02: _eatt = 0.3
	if soins < _s: _flash_goutte = 1.0
	if _flash_croc.size() != souffle_max: _flash_croc.resize(souffle_max); _flash_croc.fill(0.0)
	else:
		for i in souffle_max:
			if souffle >= i + 1.0 and _so < i + 1.0: _flash_croc[i] = 1.0
	_v = vie; _vm = vie_max; _e = endurance; _em = endurance_max; _s = soins; _sm = soins_max; _so = souffle; _som = souffle_max; _part = part; _epart = ep
	if refaire and is_node_ready(): _longueurs()

func secouer(force: float) -> void: _sec = maxf(_sec, force)
func refuser() -> void: _ref = 1.0
func montrer(a: float) -> void: _op = clampf(a, 0.0, 1.0)

func boss(nom: String, part: float, couleur: Color, phase2: bool, a: float) -> void:
	part = clampf(part, 0.0, 1.0)
	if nom != _nom and _ba <= 0.001: _bpart = part; _btr = part; _fente = 1.0 if phase2 else 0.0       # un nouveau gardien
	elif part < _bpart - 0.0005: _batt = 0.6
	_nom = nom; _bpart = part; _coul = couleur; _ph2 = phase2; _ba = clampf(a, 0.0, 1.0)

# ------------------------------------------------------------------ le temps
func _process(dt: float) -> void:
	_t += dt
	_att -= dt; if _att <= 0.0: _tr = move_toward(_tr, _part, dt * 0.45)
	_tr = maxf(_tr, _part)
	_eatt -= dt; if _eatt <= 0.0: _etr = move_toward(_etr, _epart, dt * 1.1)
	_etr = maxf(_etr, _epart)
	_eclat = move_toward(_eclat, 0.0, dt * 1.6); _sec = move_toward(_sec, 0.0, dt * 3.0); _ref = move_toward(_ref, 0.0, dt * 2.2); _flash_goutte = move_toward(_flash_goutte, 0.0, dt * 2.0)
	for i in _flash_croc.size(): _flash_croc[i] = move_toward(_flash_croc[i], 0.0, dt * 2.0)

	_bloc.modulate.a = _op; _bloc.visible = _op > 0.001
	if _bloc.visible:
		_bloc.position = Vector2(sin(_t * 47.0) * 7.0, cos(_t * 61.0) * 3.0) * _sec
		_regler(_vie, {"part": _part, "trainee": _tr, "conso": 1.0 if _att <= 0.0 and _tr > _part + 0.001 else 0.0, "eclat": _eclat * 0.7,
			"braise": 1.0, "alerte": 1.0 if _part <= 0.3 else 0.0})
		_endu.position.x = X0 - 16.0 + sin(_t * 52.0) * 5.0 * _ref
		_regler(_endu, {"part": _epart, "trainee": _etr, "refus": _ref})
		(_flamme.material as ShaderMaterial).set_shader_parameter("force", _part)
		var sig := [_s, _sm, snappedf(_so, 0.02), _som, _flash_goutte, _flash_croc.duplicate(), _so >= 1.0 and Engine.get_process_frames() % 4 == 0]
		if sig != _sig: _sig = sig; _orn.queue_redraw()

	_bas.visible = _ba > 0.001 and _nom != ""
	if _bas.visible:
		_bas.modulate.a = _ba
		_bas.position = Vector2(roundf((size.x - BOSS_L) * 0.5), size.y - BOSS_BAS)
		_batt -= dt; if _batt <= 0.0: _btr = move_toward(_btr, _bpart, dt * 0.4)
		_btr = maxf(_btr, _bpart)
		_fente = move_toward(_fente, 1.0 if _ph2 else 0.0, dt * 1.4)
		_regler(_ligne, {"part": _bpart, "trainee": _btr, "conso": 1.0 if _batt <= 0.0 and _btr > _bpart + 0.001 else 0.0, "braise": 0.55,
			"vif": _coul, "fonce": _coul.darkened(0.55), "perdu": _coul.lerp(Color(1.0, 0.97, 0.90), 0.75)})
		var bsig := [_nom, _fente, _ph2]
		if bsig != _bsig: _bsig = bsig; _sur.queue_redraw()

# ------------------------------------------------------------------ les ornements
func _dessiner_heros() -> void:
	_orn.draw_texture_rect(_lanterne, Rect2(34, 14, 56, 80), false)
	for i in _sm:                                                            # les soins : gouttes d'huile pendues sous le filet
		var r := Rect2(X0 + 2.0 + i * 23.0, 75.0, 24, 36)
		_orn.draw_texture_rect(_plein if i < _s else _creux, r, false)
		if i == _s and _flash_goutte > 0.0: _orn.draw_texture_rect(_plein, r.grow(_flash_goutte * 3.0), false, Color(1, 1, 1, _flash_goutte))
	var x := X0 + 2.0 + _sm * 23.0 + 18.0
	for i in _som:                                                           # le souffle : des crochets de fer qui s'embrasent par le bas
		var r := Rect2(x + i * 26.0, 74.0, 28, 38)
		_orn.draw_texture_rect(_croc, r, false)
		var a := clampf(_so - i, 0.0, 1.0)
		if a >= 1.0:
			_orn.draw_texture_rect(_croc_feu, r, false, Color(1, 1, 1, 0.90 + 0.10 * sin(_t * 5.0 + i * 1.7)))
			if _flash_croc[i] > 0.0: _orn.draw_texture_rect(_croc_feu, r.grow(_flash_croc[i] * 6.0), false, Color(1, 1, 1, _flash_croc[i]))
		elif a > 0.02:
			var h := 3.0 + 32.0 * a; var s := _croc_feu.get_size() / Vector2(28, 38)
			_orn.draw_texture_rect_region(_croc_feu, Rect2(r.position.x, r.position.y + 38.0 - h, 28, h), Rect2(Vector2(0, 38.0 - h) * s, Vector2(28, h) * s), Color(0.90, 0.55, 0.45, 0.85))

func _dessiner_boss() -> void:
	_sur.draw_texture_rect(_bout, Rect2(-84, -24, 96, 48), false)
	_sur.draw_set_transform(Vector2(BOSS_L, 0), 0.0, Vector2(-1, 1))
	_sur.draw_texture_rect(_bout, Rect2(-84, -24, 96, 48), false)
	_sur.draw_set_transform(Vector2.ZERO)
	var r := Rect2(BOSS_L * 0.5 - 16.0, -24, 32, 48)                        # l'encoche de mi-vie, qui cède à la deuxième phase
	if _fente < 1.0: _sur.draw_texture_rect(_encoche, r, false, Color(1, 1, 1, 1.0 - _fente))
	if _fente > 0.0: _sur.draw_texture_rect(_fendue, r.grow((1.0 - _fente) * 8.0), false, Color(1, 1, 1, _fente))
	_petites_capitales(Vector2(2, -27), _nom)

## Petites capitales : la première lettre de chaque mot à 34, le reste à 27. Aucun fond : un contour doux en trois couches.
func _petites_capitales(o: Vector2, texte: String) -> void:
	var morceaux: Array = []; var x := o.x
	for ch in texte:
		var maj := ch.to_upper(); var t := 42 if x == o.x or (ch == maj and ch != ch.to_lower()) else 33
		morceaux.append([Vector2(x, o.y), maj, t]); x += _titre.get_string_size(maj, HORIZONTAL_ALIGNMENT_LEFT, -1, t).x + 2.2
	for c: Array in [[22, 0.16], [14, 0.30], [8, 0.55], [4, 0.90]]:
		for m: Array in morceaux: _sur.draw_string_outline(_titre, m[0] + Vector2(0, 1), m[1], HORIZONTAL_ALIGNMENT_LEFT, -1, m[2], c[0], Color(0.05, 0.03, 0.035, c[1]))
	for m: Array in morceaux: _sur.draw_string(_titre, m[0], m[1], HORIZONTAL_ALIGNMENT_LEFT, -1, m[2], COUL_OS)
