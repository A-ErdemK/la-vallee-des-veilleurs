class_name Outre extends Node3D
## La dernière nuit d'un gardien : le lieu où il a cessé d'y croire. On y entre depuis le feu, on en sort par le feu. Pendant ce temps la vallée dort, cachée.
const OU := Vector3(2000, 40, 0)
var combat: Combat; var jeu: Node; var m: Monde; var j: Joueur; var greve: Node3D; var lieux := {}; var dedans := false; var n := -1; var we: WorldEnvironment; var env_val: Environment; var cam := Camera3D.new(); var plans: Array = []; var plan_t := 0.0; var joue := false; var passe := 0.0; var vus := {}; var retour := Vector3.ZERO; var retour_l := 0.0; var occupe := false
func preparer(c: Combat) -> void:
	combat = c; jeu = c.jeu; m = c.m; j = c.j; add_child(cam); cam.far = 600.0; position = OU; physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; process_priority = 5
	for x in m.get_children(): if x is WorldEnvironment: we = x
	env_val = we.environment
func _batir() -> void:
	var c := combat.colosse; if lieux.has(c.qui): greve = lieux[c.qui]; return
	greve = c.lieu_(); lieux[c.qui] = greve; add_child(greve); greve.batir(); greve.visible = false
func rayon() -> float: return greve.RAYON
func _lieu(o: bool) -> void:                                               # un monde à la fois : l'autre ne coûte rien
	dedans = o; m.visible = not o; RenderingServer.global_shader_parameter_set("ailleurs", 1.0 if o else 0.0); RenderingServer.global_shader_parameter_set("froid", 0.0); if greve: greve.visible = o; greve.process_mode = Node.PROCESS_MODE_INHERIT if o else Node.PROCESS_MODE_DISABLED
	we.environment = greve.ambiance() if o else env_val; m.ailleurs = OU.y if o else 0.0; jeu.ui.voile.color = Color(Color("08090a") if o else Color("120e18"), jeu.ui.voile.color.a); if greve and greve.soleil: greve.soleil.visible = o
	jeu.ui.chez_un_gardien(o); _eclairer(o)
	for x: Node in jeu.get_children(): if x is Node3D and x not in [m, j, combat, jeu.cine] and x.has_method("get_class"): _taire(x as Node3D, o)
# ---- Deux lumières de plateau, qui ne touchent que les acteurs : une froide de côté sur le géant, une chaude dans le dos du héros
var l_boss := OmniLight3D.new(); var l_heros := OmniLight3D.new()
func _eclairer(o: bool) -> void:
	if not l_boss.get_parent():
		for x: OmniLight3D in [l_boss, l_heros]: add_child(x); x.top_level = true; x.shadow_enabled = false; x.light_specular = 0.25
		l_boss.light_cull_mask = 1 << 10; l_boss.omni_range = 15.0; l_boss.omni_attenuation = 0.7; l_heros.light_cull_mask = 1 << 11; l_heros.omni_range = 4.5; l_heros.omni_attenuation = 0.8; l_heros.light_color = Color(1.0, 0.76, 0.52)
	for x: GeometryInstance3D in j.find_children("*", "GeometryInstance3D", true, false): if o: x.layers |= 1 << 11
	l_boss.visible = o; l_heros.visible = o
func _suivre_lumieres() -> void:
	var k := get_viewport().get_camera_3d(); var c := combat.colosse; if k == null or not l_boss.visible: return
	var d := k.global_basis.x; var a := k.global_basis.z * Vector3(1, 0, 1); a = a.normalized() if a.length() > 0.1 else Vector3.BACK
	l_boss.global_position = c.global_position + d * 6.0 + a * 4.5 + Vector3.UP * 5.5; l_boss.light_color = c.teinte_plateau; l_boss.light_energy = (1.5 if not c.colere else 2.6) * c.clarte_boss
	l_heros.global_position = j.global_position + a * 1.7 - d * 1.1 + Vector3.UP * 2.3; l_heros.light_energy = c.clarte_heros * (1.0 if not c.colere else 1.35)
var caches: Array = []
func _taire(x: Node3D, o: bool) -> void:
	if o and x.visible: caches.append(x); x.visible = false
	elif not o and x in caches: caches.erase(x); x.visible = true
# ---- Entrer
func entrer(feu: int) -> void:
	if occupe: return
	occupe = true; n = feu; combat.choisir(feu); var c := combat.colosse; j.actif = false; jeu.ui.ne_plus_demander(); retour = j.global_position; retour_l = j.lacet; var f: Vector3 = combat._foyer(feu); var v := (f - j.global_position) * Vector3(1, 0, 1); j.velocity = Vector3.ZERO; j.regard = v.normalized(); j.anim = ""; j.jouer("assoit", 1.0, 0.2); j.geste = 3.0
	combat.lieu = feu; combat.pause = 99.0; combat.jeton = null; jeu.so.jouer("eteint", 0.8, 0.6); jeu.so.effacer(20.0, 3.0); jeu.ui.rideau_nu(); jeu.ui.fondu(jeu.ui.voile, 1.0, 1.0); await _att(1.15); _batir(); _lieu(true); jeu.ui.conseiller([], 0.0)
	var neuf: bool = not vus.has(feu) and jeu.opt.get("eclats", true); vus[feu] = true; combat.arene.chef = c; combat.vie = combat.vie_m; combat.gorgees = combat.soins_m; j.endu = j.endu_m; greve.humeur(0.0)
	if greve.has_method("repousser"): greve.repousser()
	c.greve = greve; c.centre = OU; c.rayon = rayon(); c.devenir(0, int(combat.revanches.get(feu, 0)) + 1 if combat.defi == feu else 0); var depart := OU + Vector3(0, 0.05, 11.5 if neuf else 9.5)
	if neuf: depart.x -= 1.9
	j.global_position = depart; j.velocity = Vector3.ZERO; j.regard = Vector3.FORWARD; j.lacet = 0.0; j.tangage = -0.10; j.geste = 0.0; j.etat = "sol"; j.anim = ""; j.arme = 0.0; j.lisse = depart; j.reset_physics_interpolation(); j.geant = 2.3; c.reprendre(OU + Vector3(0, 0, -1.0), 0.0); c.visible = true
	if neuf: await _arrivee(c)
	else: c.etat = "arrive"; j.cam.current = true; await _att(0.25); jeu.ui.fondu(jeu.ui.voile, 0.0, 0.7); await _att(0.5); c.reprendre(c.global_position, 0.0)
	j.actif = true; j.arme = 6.0; combat.pause = 0.7; j.vise = c; occupe = false
# ---- Trois plans. L'épave respire ; une main prend la rame ; il se soulève
func _arrivee(c: Colosse) -> void:
	c.eveiller(OU + Vector3(0, 0, -1.0), 0.0); jeu.ui.cinema(true); joue = true; plan_t = 0.0; passe = 0.0
	plans = c.plans()
	cam.current = true; _cadrer(0.0); await _att(0.15); jeu.ui.fondu(jeu.ui.voile, 0.0, 1.1); jeu.so.jouer("vague", 0.5, 0.5, 0.0); j.jouer("marche", 0.8, 0.0); j.geste = 3.2; var dits := {}
	while plan_t < c.DUREE_ARRIVEE and c.etat == "arrive":
		var dt := get_process_delta_time(); if jeu.etat == "jeu": plan_t += dt
		if plan_t < 3.1: j.global_position.z -= dt * 1.0
		for e: Array in c.moments():
			if plan_t >= float(e[0]) and not dits.has(e[0]): dits[e[0]] = true; c.moment(e[1]); if e[1] == "frappe": tremble = 1.0
		passe = passe + dt if Input.is_action_pressed("saute") or Input.is_action_pressed("agir") else 0.0; if passe > 0.45: break
		await get_tree().process_frame
	if plan_t < c.DUREE_ARRIVEE - 0.1: jeu.ui.fondu(jeu.ui.voile, 1.0, 0.12); await _att(0.14); c.reprendre(c.global_position, 0.0); jeu.ui.fondu(jeu.ui.voile, 0.0, 0.4)
	else: c.commencer()
	joue = false; jeu.ui.cinema(false); j.geste = 0.0; j.anim = ""; j.lacet = 0.0; j.tangage = -0.06; j.cam.current = true
var tremble := 0.0
func _cadrer(x: float) -> void:
	for p: Array in plans:
		if x < float(p[0]) or x > float(p[1]): continue
		var u := (x - float(p[0])) / (float(p[1]) - float(p[0])); u = u * u * (3.0 - 2.0 * u); var o: Vector3 = (p[2] as Vector3).lerp(p[3], u); var v: Vector3 = (p[4] as Vector3).lerp(p[5], u)
		if p.size() > 8: var h := (combat.colosse.fanal.global_position if p[8] == "fanal" else combat.colosse._main(String(p[8]))) - OU; o += h; v += h; o.y = maxf(o.y, 0.30)      # le cadre tient la main, où qu'elle aille
		o += Vector3(sin(x * 1.3), cos(x * 1.7), 0) * 0.02 + Vector3(sin(x * 61.0), cos(x * 53.0), 0) * 0.10 * tremble
		cam.look_at_from_position(OU + o, OU + v); cam.fov = lerpf(p[6], p[7], u); return
func _process(dt: float) -> void:
	tremble = maxf(0.0, tremble - dt * 1.8); if joue: _cadrer(plan_t)
	j.enclos = Vector4(OU.x, OU.y, OU.z, rayon() + 0.7) if dedans else Vector4.ZERO; if not dedans: return
	_suivre_lumieres(); var v := (j.global_position - OU) * Vector3(1, 0, 1); var r := rayon() - 2.0
	if v.length() > r: v = v.normalized() * r; j.global_position.x = OU.x + v.x; j.global_position.z = OU.z + v.z
	if j.global_position.y > OU.y + 9.0: j.velocity.y = minf(j.velocity.y, -2.0)
	if j.global_position.y < OU.y - 1.0: j.global_position.y = OU.y + 0.1; j.velocity = Vector3.ZERO
# ---- Il s'apaise : il pose son fanal, puis sa rame. Le héros s'approche et le rallume. Alors seulement, il parle
func adieu(mot: String) -> void:
	await _att(0.5); if not dedans: return
	var c := combat.colosse; if c.cap_adieu != INF: c.cap = c.cap_adieu; c.corps.rotation.y = c.cap      # le plan change : on en profite pour l'asseoir face au beau côté
	var b := Basis(Vector3.UP, c.cap); var s := c.fanal_cote; var p := c.global_position - OU; var ou := c.ou_fanal(); var place := c.global_position + b * Vector3(1.15 * s, 0.0, 3.12)
	j.actif = false; j.velocity = Vector3.ZERO; j.vise = null; j.geste = 9.0; var depart := place + b * Vector3(1.0 * s, 0.0, 1.9); if j.global_position.distance_to(place) > 2.8 or (b.inverse() * (j.global_position - c.global_position)).z < 2.2: j.global_position = depart; j.reset_physics_interpolation()
	jeu.ui.cinema(true); var coupe := 3.55; var fait := {}
	plans = [[0.0, coupe, p + b * Vector3(-s * 4.0, 0.85, 10.2), p + b * Vector3(-s * 3.4, 0.80, 8.8), p + b * Vector3(0.65 * s, 1.95, 1.4), p + b * Vector3(0.55 * s, 1.70, 1.3), 46.0, 43.0],
		[coupe, 9.6, p + b * Vector3(-s * 1.5, 0.95, 5.9), p + b * Vector3(-s * 2.5, 0.80, 7.4), p + b * Vector3(0.45 * s, 1.35, 1.6), p + b * Vector3(0.30 * s, 1.75, 1.0), 44.0, 46.0]]
	plan_t = c.t; joue = true; _cadrer(plan_t); cam.current = true
	while dedans and joue and c.etat == "fin" and plan_t < 9.5:
		plan_t = c.t; var va := (place - j.global_position) * Vector3(1, 0, 1); var dt := get_process_delta_time(); var vers := ((ou - j.global_position) * Vector3(1, 0, 1)).normalized()
		if plan_t < 3.3 and va.length() > 0.12: j.regard = va.normalized(); j.global_position += va.normalized() * minf(va.length(), dt * 1.25); j.jouer("marche", 0.85, 0.2); j.geste = 9.0
		elif c.FLAMME > 20.0 and plan_t > 4.0 and not fait.has("g"): fait["g"] = true; j.regard = vers; j.anim = ""; j.jouer("offre", 0.8, 0.3); j.geste = 9.0      # lui aussi se met à genoux
		elif plan_t < c.FLAMME - 0.83 and not fait.has("g"): j.regard = vers; j.geste = 0.0
		if plan_t > c.FLAMME - 0.83 and not fait.has("a"): fait["a"] = true; j.regard = vers; j.anim = ""; j.jouer("allumer", 1.0, 0.15); j.geste = 6.0; jeu.so.jouer("charge", 0.6, 1.1, 0.0)
		if plan_t > c.FLAMME and not fait.has("f"): fait["f"] = true; jeu.so.jouer("allume", 0.9, 1.1, 0.0); combat._gerbe(ou + Vector3.UP * 0.6, Vector3.UP)
		if plan_t > (c.FLAMME + 1.2 if c.FLAMME < 20.0 else 4.8) and mot != "" and not fait.has("m"): fait["m"] = true; jeu.ui.dire(mot, 3.4)
		await get_tree().process_frame
# ---- Sortir : par le feu, toujours
func sortir(attente: float, mort := false) -> void:
	if not dedans: return
	occupe = true; await _att(attente); if not mort: j.actif = false; jeu.ui.rideau_nu(); jeu.ui.fondu(jeu.ui.voile, 1.0, 1.2); await _att(1.35)
	if joue: joue = false; jeu.ui.cinema(false)
	combat.colosse.ranger(); _lieu(false); m.regler(jeu.heure); j.geant_but = 0.0; j.vise = null; j.global_position = retour + Vector3.UP * 0.05; j.velocity = Vector3.ZERO; j.lacet = retour_l; j.lisse = j.global_position; j.etat = "sol"; j.anim = ""; j.geste = 0.0; j.dernier_sur = retour; j.reset_physics_interpolation(); m.suivre(j.global_position); occupe = false; j.cam.current = true
	if not mort: await _att(0.25); jeu.ui.fondu(jeu.ui.voile, 0.0, 1.2); j.actif = true
func _att(d: float) -> void: await get_tree().create_timer(d, false).timeout
