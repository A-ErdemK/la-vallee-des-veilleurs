class_name Sons extends Node
## Musique par couches (un instrument par feu), ambiances et bruitages.
static var _c := {}
static func charge(n: String) -> AudioStreamWAV:
	if not _c.has(n): _c[n] = load("res://sons/%s.wav" % n)
	return _c[n]
static func boucle(n: String) -> AudioStreamWAV:
	var s := charge(n); s.loop_mode = AudioStreamWAV.LOOP_FORWARD; s.loop_begin = 0; s.loop_end = int(round(s.get_length() * s.mix_rate)); return s
var couches := AudioStreamSynchronized.new(); var musique := AudioStreamPlayer.new(); var vol: Array[float] = [0, 0, 0, 0, 0, 0, 0, 0]; var but: Array[float] = [0, 0, 0, 0, 0, 0, 0, 0]; var amb := {}; var libres: Array[AudioStreamPlayer] = []; var gamme := 0; var t_gamme := 0.0
const PISTES := ["m0_nappe", "m1_kalimba", "m2_harpe", "m3_flute", "m4_tambours", "m5_choeur", "m6_combat", "m7_sonneuse"]      # but[6] : un combat ; but[7] : la Sonneuse (cloches qui changent de rang, grandes peaux), par-dessus le reste
static func bus() -> void:
	for n in ["Musique", "Effets", "Voix"]:
		if AudioServer.get_bus_index(n) < 0: AudioServer.add_bus(); AudioServer.set_bus_name(AudioServer.bus_count - 1, n)
	if AudioServer.get_bus_index("Ambiance") < 0: AudioServer.add_bus(); AudioServer.set_bus_name(AudioServer.bus_count - 1, "Ambiance"); AudioServer.set_bus_send(AudioServer.bus_count - 1, "Effets")      # le vent et la nuit passent par ici : ils s'écartent devant un coup
var passe := AudioEffectLowPassFilter.new(); var efface := 0.0; var efface_t := 0.0; var coupe := 20500.0
func _mixage() -> void:                                                 # un limiteur protège la sortie ; un filtre assourdit la musique quand le jeu est en pause
	if AudioServer.get_bus_effect_count(0) == 0: var li := AudioEffectHardLimiter.new(); li.ceiling_db = -1.0; li.release = 0.12; AudioServer.add_bus_effect(0, li)
	var b := AudioServer.get_bus_index("Musique")
	while AudioServer.get_bus_effect_count(b) > 0: AudioServer.remove_bus_effect(b, 0)
	passe.cutoff_hz = 20500.0; passe.resonance = 0.4; AudioServer.add_bus_effect(b, passe)
func effacer(db: float, duree: float) -> void: efface = maxf(efface, db); efface_t = maxf(efface_t, duree)      # la musique s'incline un instant devant un son important
func _ready() -> void:
	_mixage()
	process_mode = Node.PROCESS_MODE_ALWAYS; couches.stream_count = PISTES.size()
	for i in PISTES.size(): couches.set_sync_stream(i, boucle(PISTES[i])); couches.set_sync_stream_volume(i, -60.0)
	musique.stream = couches; musique.bus = "Musique"; add_child(musique); musique.play()
	for n in ["l_vent", "l_vol", "l_jour", "l_nuit", "l_cape", "l_rase"]:
		var a := AudioStreamPlayer.new(); a.stream = boucle(n); a.bus = "Ambiance"; a.volume_db = -60.0; add_child(a); a.play(); amb[n] = a
	voix.bus = "Voix"; voix.process_mode = Node.PROCESS_MODE_PAUSABLE; add_child(voix)
	for i in 18: var a := AudioStreamPlayer.new(); a.bus = "Effets"; add_child(a); libres.append(a)
	for n: String in VARIANTES: for k in int(VARIANTES[n]): charge(_fichier(n, k))      # chargés d'avance : aucun accroc au premier coup
const PAROLES := {"Plus personne ne traverse.": "v_traverse", "L'eau est froide. Tu verras.": "v_eau", "Tout ce qui dépasse, je le couche.": "v_couche", "L'hiver vient. Il faut finir.": "v_hiver", "Le champ est fini. Je peux poser la faux.": "v_champ", "Tu sais ce qu'il reste d'un feu ? Moi.": "v_reste", "Alors respire-la. Toute.": "v_respire", "Une lumière, à cette heure ? Éteins ça.": "v_lumiere", "Personne ne passe. Personne !": "v_personne_passe", "Alors regarde-la finir.": "v_finir",
	"J'ai sonné toutes les heures. Personne n'est rentré.": "v_sonne", "Écoute. C'est l'heure où l'on oublie.": "v_ecoute", "Tu as répondu. Quelqu'un écoutait, alors.": "v_repondu", "Garde-le. Il sait trouver ce qu'on a perdu.": "v_garde", "N'allume rien. Une flamme, ça finit toujours.": "v_premier0", "Je les ai soufflées pour ne plus les voir mourir.": "v_premier1", "La mienne s'est éteinte la première.": "v_premier2", "Tu vois bien. Tout finit par s'éteindre.": "v_premier3",
	"Elle est chaude. Je l'avais oublié.": "v_chaude", "Regarde. Elle danse encore.": "v_danse", "Allume-la. À deux, on tiendra jusqu'au matin.": "v_matin", "Cinq feux gardaient la vallée. Il n'en reste que ta lanterne.": "v_cinq",
	"Ici, le premier veilleur attendait les voyageurs.": "v_feu0", "Les barques rentraient à la lueur de l'îlot.": "v_feu1", "D'ici, on voyait venir la neige trois jours avant.": "v_feu2", "Quand le vent tournait, on chantait pour rester éveillé.": "v_feu3", "On n'a jamais su qui a laissé mourir les feux.": "v_feu4",
	"Le feu, lui, ne s'est pas éteint.": "v_eteint", "Quand les feux sont morts, on en a confié l'étincelle au ciel.": "v_ciel", "Pour qu'un soir, quelqu'un vienne la redescendre.": "v_soir", "Il attend les voyageurs, de nouveau.": "v_attend",
	"J'avais si froid. Merci.": "v_froid", "Je gardais l'îlot. J'ai fermé les yeux un instant.": "v_ilot", "On nous avait dit de ne plus attendre personne.": "v_personne", "Il est encore là-haut. C'est lui qui a soufflé les feux.": "v_lahaut", "Monte. Rends-lui sa flamme.": "v_monte",
	"Je comptais les nuages. J'en étais à douze.": "v_petit0", "Chut. La cascade raconte la fin.": "v_petit1", "D'ici, personne ne me trouve. Enfin, presque.": "v_petit2", "Tu es venu à pied ? Moi aussi. Il y a longtemps.": "v_petit3", "Le chapeau, c'est pour la dignité.": "v_petit4", "J'attendais qu'il fasse nuit. C'est bientôt ?": "v_petit5", "Si tu vois les autres, dis-leur que j'ai gagné.": "v_petit6"}
var voix := AudioStreamPlayer.new(); var _tv: Tween; var fort_effets := 0.0; var place := 0.0      # place : de combien les bruitages s'inclinent devant une voix (dB)
func se_taire(d := 0.18) -> void:
	if not voix.playing: return
	if _tv: _tv.kill()
	_tv = create_tween(); _tv.tween_property(voix, "volume_db", -50.0, d); _tv.tween_callback(voix.stop)
var japonais := true
func parler(t: String) -> float:                                         # la phrase affichée est dite, si elle a une voix ; rend sa durée
	var n: String = PAROLES.get(t.trim_prefix("« ").trim_suffix(" »"), ""); if japonais and n != "": n = "ja_" + n      # japonais de base, sous-titres français ; la version française reste dans les réglages
	if n == "" or not ResourceLoader.exists("res://sons/%s.wav" % n): se_taire(); return 0.0
	if _tv: _tv.kill()
	voix.stream = charge(n); voix.volume_db = 0.0; voix.play(); var d := voix.stream.get_length(); effacer(10.0, d - 0.3); return d
func monter(n: int) -> void: for i in 6: but[i] = (0.75 if i == 0 else 1.0) if i <= n else 0.0
var fondus := {}
func _baisser(a: AudioStreamPlayer, d: float) -> void: _lacher(a); var w := a.create_tween(); w.set_ignore_time_scale(true); w.tween_property(a, "volume_db", -50.0, d); w.tween_callback(a.stop); fondus[a] = w
func _lacher(a: AudioStreamPlayer) -> void:                               # une voix reprise par un nouveau son ne doit pas garder l'ancien fondu
	if fondus.has(a): (fondus[a] as Tween).kill(); fondus.erase(a)
func taire(d: float) -> void:                                            # tout se tait d'un coup : le silence avant le grand choc
	for a in libres: if a.playing: _baisser(a, d)
const GAIN := {"parade": 3.0, "parade3": 3.0, "choc": 3.5, "tranche": 3.0, "clac": 3.5, "fouet": 2.0, "frappe_sol": 1.5, "blesse": 1.5, "elan": -3.0, "souffle": -3.0, "lance": -1.5, "vague": -1.5, "crue": -1.0}      # dB, mesurés à l'oreille pondérée : la lame passe devant le vent
const VARIANTES := {"herbe_fauche": 3, "choc": 4, "fouet": 4, "tranche": 3, "frappe_sol": 3, "sol": 3, "saut": 3, "grimpe": 3, "blesse": 2, "coupes": 2, "roule": 2, "pas_lourd": 2, "pas_herbe": 6, "pas_terre": 6, "pas_pierre": 6, "pas_eau": 6}      # combien de prises par son ; jamais deux fois la même de suite
const DEVANT := {"parade3": 11.0, "masque": 10.0, "fracture": 6.0, "choc": 5.0, "parade": 9.0, "tranche": 6.0, "coupes": 7.0, "frappe_sol": 4.0, "blesse": 6.0, "vague": 6.0, "crue": 5.0, "glas": 7.0, "felure": 10.0, "allume": 6.0, "clac": 3.0}      # de combien (dB) le vent s'écarte un quart de seconde
var derniers := {}; var recul := 0.0; var recul_t := 0.0; var recul_but := 0.0
static func _fichier(n: String, k: int) -> String: return "%s%d" % [n, k] if n.begins_with("pas_") and n != "pas_lourd" or k > 0 else n
func _prise(n: String) -> String:
	if not VARIANTES.has(n): return n
	var q: int = VARIANTES[n]; var k := randi() % q; if k == int(derniers.get(n, -1)): k = (k + 1 + randi() % (q - 1)) % q
	derniers[n] = k; return _fichier(n, k)
# ---- le pas : la matière du sol, et le poids du corps quand on court
static func sol_ici(j: Joueur, dedans := false) -> String:                # ce qu'il y a sous le pied : eau, pierre, terre ou herbe (les mêmes seuils que le dessin du sol)
	var p := j.global_position; var mo := j.monde
	if not dedans and p.y < Monde.MER + 0.05: return "eau"
	var ny := mo.normale(p.x, p.z).y                                       # sur une pente, le corps rond du veilleur flotte un peu : ce n'est pas une dalle
	if dedans or ny < 0.65 or j.get_floor_normal().y > 0.0 and p.y - mo.sous(p) > 0.12 + 0.45 * (1.0 / ny - 1.0): return "pierre"
	return "terre" if p.y < 5.0 or mo._c(p.x, p.z, 0) > 0.48 else "herbe"
func pas(sol: String, f: float) -> void:                                  # f : 0,3 en marchant, 1 au plus vite
	jouer("pas_" + sol, (0.35 + 0.4 * f) * randf_range(0.86, 1.10), 1.0, 0.05); if f > 0.55 and sol != "eau": jouer("pas_lourd", 0.08 + 0.26 * smoothstep(0.55, 1.0, f), 1.0, 0.05)
func _voix() -> AudioStreamPlayer:                                       # une voix libre ; sinon celle qui a le moins à dire encore
	var mieux := libres[0]; var r := 1e9
	for a in libres:
		if not a.playing: return a
		var reste := a.stream.get_length() - a.get_playback_position(); if reste < r: r = reste; mieux = a
	return mieux
func jouer(n: String, v := 1.0, h := 1.0, alea := 0.06) -> void:
	if n in ["choc", "parade", "parade3", "coupes"]: for q in libres: if q.playing and q.get_meta("son", "") == "fouet": _baisser(q, 0.05)      # le coup qui touche coupe net le souffle du geste
	if DEVANT.has(n): recul_but = maxf(recul_but if recul_t > 0.0 else 0.0, float(DEVANT[n]) * clampf(v, 0.0, 1.0)); recul_t = 0.25
	var a := _voix(); _lacher(a); a.stream = charge(_prise(n)); a.set_meta("son", n); a.volume_db = linear_to_db(clampf(v, 0.01, 2.0)) + float(GAIN.get(n, 0.0)); a.pitch_scale = h * randf_range(1.0 - alea, 1.0 + alea); a.play()
func luciole() -> void: gamme = 0 if t_gamme <= 0.0 else mini(gamme + 1, 9); t_gamme = 2.6; jouer("luciole", 0.55, pow(2.0, [0, 3, 5, 7, 10, 12, 15, 17, 19, 22][gamme] / 12.0), 0.0)
func ambiance(vit: float, plane: bool, alt: float, heure: float, dt: float, rase := 0.0, vire := 0.0, chute := 0.0) -> void:
	for x in [["l_vent", 0.22 + clampf(alt / 60.0, 0, 0.5)], ["l_vol", clampf((vit - 7.0) / 12.0, 0.0, 1.0) * (0.9 if plane else 0.35)], ["l_cape", (0.16 + 0.55 * clampf(vire, 0.0, 1.0) + 0.45 * clampf(chute / 16.0, 0.0, 1.0)) * clampf((vit - 5.0) / 9.0, 0.0, 1.0) if plane else 0.0], ["l_rase", rase * 0.85], ["l_jour", 0.35 * (1.0 - smoothstep(0.35, 0.7, heure))], ["l_nuit", 0.30 * smoothstep(0.5, 0.85, heure)]]:
		var a: AudioStreamPlayer = amb[x[0]]; a.volume_db = linear_to_db(maxf(0.001, lerpf(db_to_linear(a.volume_db), x[1], 1.0 - exp(-3.0 * dt))))
	(amb["l_vol"] as AudioStreamPlayer).pitch_scale = clampf(0.75 + vit / 34.0, 0.8, 1.7); (amb["l_cape"] as AudioStreamPlayer).pitch_scale = clampf(0.75 + vit / 40.0, 0.8, 1.5); (amb["l_rase"] as AudioStreamPlayer).pitch_scale = clampf(0.7 + vit / 50.0, 0.8, 1.4)
func _process(dt: float) -> void:
	var laisse := voix.playing and voix.get_playback_position() < voix.stream.get_length() - 0.7; place = move_toward(place, 10.0 if laisse else 0.0, dt * (45.0 if laisse else 9.0)); AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Effets"), fort_effets - place)
	t_gamme -= dt; efface_t -= dt; if efface_t <= 0.0: efface = 0.0
	var rd := dt / maxf(Engine.time_scale, 0.05); recul_t -= rd; recul = move_toward(recul, recul_but if recul_t > 0.0 else 0.0, rd * (160.0 if recul_t > 0.0 else 14.0)); AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Ambiance"), -recul)
	musique.volume_db = move_toward(musique.volume_db, -efface, dt * (90.0 if -efface < musique.volume_db else 7.0))
	coupe = lerpf(coupe, 900.0 if get_tree().paused else 20500.0, 1.0 - exp(-5.0 * dt)); passe.cutoff_hz = coupe
	for i in PISTES.size(): vol[i] = move_toward(vol[i], but[i], dt / (5.0 if i < 6 else (0.8 if but[i] > vol[i] else (3.0 if i == 6 else 4.5)))); couches.set_sync_stream_volume(i, linear_to_db(maxf(0.001, vol[i])))
func _notification(w: int) -> void: if w == NOTIFICATION_PREDELETE: _c.clear()
