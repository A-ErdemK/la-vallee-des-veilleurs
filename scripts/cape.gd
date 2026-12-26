class_name Cape extends MeshInstance3D
## Tissu simulé : la cape pend des épaules, et s'ouvre entre les mains quand on plane.
const C := 11
const R := 9
var p := PackedVector3Array(); var o := PackedVector3Array(); var lx := 0.11; var ly := 0.138
var sq: Skeleton3D; var am := ArrayMesh.new(); var idx := PackedInt32Array(); var uv := PackedVector2Array(); var vent := Vector3.ZERO; var ouvert := 0.0; var chute := 0.0; var pret := false
var os := {}
func preparer(s: Skeleton3D, m: Material) -> void:
	sq = s; top_level = true; mesh = am; material_override = m; extra_cull_margin = 4.0; physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	p.resize(C * R); o.resize(C * R)
	for n in ["upperarm_l", "upperarm_r", "spine_03", "spine_01", "pelvis", "hand_l", "hand_r", "thigh_l", "thigh_r", "calf_l", "calf_r", "neck_01"]: os[n] = s.find_bone(n)
	for j in R:
		for i in C: uv.append(Vector2(i / float(C - 1), j / float(R - 1)))
	for j in R - 1:
		for i in C - 1:
			var a := j * C + i
			for k in [a, a + 1, a + C, a + 1, a + C + 1, a + C]: idx.append(k)
var rep: Transform3D
func b(n: String) -> Vector3: return rep * sq.get_bone_global_pose(os[n]).origin
static var duree := 0; static var compte := false; static var replis := 0; static var vues := 0; static var mauvaises := 0
func avancer(dt: float, av: Vector3, bp: Basis) -> void:
	var t0 := Time.get_ticks_usec(); rep = sq.get_global_transform_interpolated()
	var g := b("upperarm_l"); var d := b("upperarm_r"); var cou := b("neck_01"); var dos := -av; var bas := b("pelvis"); var haut := (cou - bas).normalized()
	var ml := b("hand_l"); var mr := b("hand_r"); var pas := minf(dt, 0.033); var neuf := not pret or p[0].distance_to(g) > 3.0
	var ancre := PackedVector3Array()
	for i in C:                                                        # le col suit les épaules en arc derrière le cou
		var u := i / float(C - 1); var a := g.lerp(d, u) + haut * (0.055 + 0.035 * sin(u * PI)) + dos * (0.10 * sin(u * PI) + 0.015) + (g - d).normalized() * (0.5 - u) * 0.10; ancre.append(a)
	var aile := PackedVector3Array()
	if ouvert > 0.01:                                                    # forme de l'aile, tendue entre les mains et ondulante
		var cote := bp.x.normalized(); var ar := -bp.y.normalized(); var ht := -bp.z.normalized(); var tm := Time.get_ticks_msec() * 0.001; var mi := (g + d) * 0.5
		for j in R:
			var v := j / float(R - 1)
			for i in C:
				var u := 1.0 - 2.0 * i / float(C - 1); var u2 := u * u; aile.append(mi + ht * (0.13 + 0.16 * (1.0 - u2) * sin(minf(v * 1.6 + 0.35, 1.0) * PI * 0.5) - 0.10 * u2 * v + sin(tm * 11.0 - v * 7.0 + u * 2.0) * 0.045 * v) + cote * u * 1.08 * (1.0 - 0.12 * v) + ar * (v * (0.95 + 0.42 * u2) + 0.10 * u2 - 0.06))
		for i in C: ancre[i] = ancre[i].lerp(aile[i], ouvert)
	if neuf:
		for j in R:
			for i in C: p[j * C + i] = ancre[i] + (Vector3.DOWN + dos * 0.15) * ly * j; o[j * C + i] = p[j * C + i]
		pret = true
	var grav := Vector3(0, -9.0, 0) * pas * pas; var w := vent * pas * pas
	var claque := vent.length() * 2.4 * pas * pas; var tc := Time.get_ticks_msec() * 0.013      # en courant, une onde descend le tissu et le fait claquer
	for k in range(C, C * R):
		var v := (p[k] - o[k]) * 0.965; o[k] = p[k]; var rf := 0.75 + 0.5 * sin(Time.get_ticks_msec() * 0.006 + k * 0.9 + p[k].x); p[k] += v.limit_length(0.5) + grav + w * rf + haut * claque * sin(tc - (k / C) * 1.15 + (k % C) * 0.30)
	var c1 := b("spine_03") - av * 0.0; var tl := b("thigh_l"); var tr2 := b("thigh_r"); var kl := b("calf_l"); var kr := b("calf_r")
	for it in (2 if ouvert < 0.6 else 1):
		for i in C: p[i] = ancre[i]
		if ouvert > 0.01:
			for k in range(C, C * R): p[k] = p[k].lerp(aile[k], ouvert * 0.55)
		var ex := lx * (1.0 + ouvert * 0.95); var plaf := cou.y + 0.04
		for j in range(R):
			var larg := ex * lerpf(lerpf(0.50, 1.02, j / float(R - 1)), 1.0 + 0.045 * j, ouvert)
			for i in C:
				var k := j * C + i
				if j > 0:
					var e := p[k] - p[k - C]; var l := e.length(); var f := e * ((l - ly) / (l + 1e-5))
					if j == 1: p[k] -= f
					else: p[k] -= f * 0.5; p[k - C] += f * 0.5
					if i > 0:
						var e2 := p[k] - p[k - 1]; var l2 := e2.length(); var f2 := e2 * (0.5 * (l2 - larg) / (l2 + 1e-5)); p[k] -= f2; p[k - 1] += f2
		for k in range(C, C * R):                                        # ne pas traverser le corps
			p[k] = _hors(p[k], bas, c1, 0.200); p[k] = _hors(p[k], c1, cou, 0.165)
			if ouvert < 0.5: p[k] = _cone(p[k], bas + haut * 0.14, bas - haut * 0.27, 0.215, 0.290)
			p[k] = _hors(p[k], tl, kl, 0.115); p[k] = _hors(p[k], tr2, kr, 0.115)
			if ouvert < 0.3:                                                    # la cape reste dans le dos, même après une retombée
				var h := clampf((cou.y - p[k].y) / maxf(0.15, cou.y - bas.y), 0.0, 1.0); var dv := (p[k] - cou.lerp(bas, h)).dot(av) - 0.02 - 0.16 * float(k / C) / R
				if dv > 0.0: p[k] -= av * dv
				var q := ancre[k % C] + (Vector3.DOWN + dos * 0.14) * ly * float(k / C); var mal := smoothstep(0.30, 0.75, (p[k].y - q.y) / (ly * R)) * smoothstep(-16.0, -4.0, chute)     # tissu resté en l'air : il glisse vers le dos
				if mal > 0.0: p[k] = p[k].lerp(q, 0.10 * mal); o[k] = o[k].lerp(p[k], 0.10 * mal)
			if ouvert < 0.3 and p[k].y > plaf - 0.02 * (k / C): p[k].y = plaf - 0.02 * (k / C)
	if ouvert < 0.3:                                                     # l'ordre du tissu : un rang reste sous le précédent, une maille reste à côté de sa voisine
		var tr := (d - g).normalized(); var calme := smoothstep(-7.0, -3.0, chute) * (1.0 - ouvert / 0.3)
		for j in range(1, R):
			for i in C:
				var k := j * C + i; var dy := p[k].y - p[k - C].y + ly * 0.45; if dy > 0.0: p[k].y -= dy * calme; o[k].y -= dy * calme
				if i > 0: var dx := lx * 0.42 - (p[k] - p[k - 1]).dot(tr); if dx > 0.0: p[k] += tr * dx * calme; o[k] += tr * dx * calme
	if ouvert < 0.99:                                                    # attaches longues (Kim, Chentanez, Müller 2012) : aucun point ne s'éloigne de son épaule plus que la longueur du tissu
		for k in range(C, C * R):
			var h := p[k] - p[k % C]; var lo := (k / C) * ly * lerpf(1.03, 1.75, ouvert); var lh := h.length()
			if lh > lo: var c := h * ((lh - lo) / lh); p[k] -= c; o[k] -= c * 0.7
	var no := PackedVector3Array(); no.resize(C * R)
	for j in R:
		for i in C: no[j * C + i] = (p[j * C + mini(i + 1, C - 1)] - p[j * C + maxi(i - 1, 0)]).cross(p[mini(j + 1, R - 1) * C + i] - p[maxi(j - 1, 0) * C + i]).normalized()
	if compte:                                                           # essai : combien de points du tissu montrent la doublure
		vues += 1; var n := 0; for k in range(C, C * R): if ouvert < 0.05 and no[k].dot(av) < -0.25: n += 1
		replis += n; if n > 3: mauvaises += 1
	var pp := p.duplicate(); var cr := 0.020 * (1.0 - ouvert)                     # plis en creux et en relief, au rendu seulement
	for j in range(1, R):
		for i in C: pp[j * C + i] += no[j * C + i] * cr * minf(1.0, j / 3.0) * (1.0 if i % 2 == 0 else -1.0)
	var ar := []; ar.resize(Mesh.ARRAY_MAX); ar[Mesh.ARRAY_VERTEX] = pp; ar[Mesh.ARRAY_NORMAL] = no; ar[Mesh.ARRAY_TEX_UV] = uv; ar[Mesh.ARRAY_INDEX] = idx
	am.clear_surfaces(); am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, ar); global_transform = Transform3D.IDENTITY; duree += Time.get_ticks_usec() - t0
func _hors(q: Vector3, a: Vector3, c: Vector3, r: float) -> Vector3:
	var ab := c - a; var t := clampf((q - a).dot(ab) / ab.length_squared(), 0, 1); var e := q - (a + ab * t); var l := e.length(); return q if l > r or l < 1e-4 else q + e * ((r - l) / l)

func _cone(q: Vector3, a: Vector3, c: Vector3, r0: float, r1: float) -> Vector3:      # jupe de la tunique
	var ab := c - a; var t := (q - a).dot(ab) / ab.length_squared(); if t < 0.0 or t > 1.0: return q
	var e := q - (a + ab * t); var l := e.length(); var r := lerpf(r0, r1, t); return q if l > r or l < 1e-4 else q + e * ((r - l) / l)
