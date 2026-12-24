extends RefCounted
## 1.712: la magia de los cuatro magos. Se lanza sola, como las demás armas, y cada hechizo tiene evolución.
## Farolero: lluvia de brasas y llamarada · Escarcha: nova helada y orbe de invierno
## Boticaria: burbujas ácidas y tormenta en frasco · Raizal: vendaval de hojas y flor de vigilia. (Sin class_name.)
var g
var caen := []             # brasas en el aire: [nodo, dónde, falta, radio, daño, deja fuego]
var ray := []              # rayos a la vista: [nodo, tiempo]
var _gi := 0.0
var _an := 0.0             # segunda nova de la evolución

func _init(juego) -> void: g = juego

func armas(d: float, ar: float, dm: float) -> void:
	_brasas(d)
	for q: Array in ray:
		q[1] -= d
		if q[1] <= 0.0: q[0].queue_free()
	ray = ray.filter(func(q): return q[1] > 0.0)
	for c: String in [g.cl, g.cl2]:
		match c:
			"farolero": _meteoro(d, ar, dm); _llamarada(d, ar, dm)
			"escarcha": _nova(d, ar, dm); _orbe(d, ar, dm)
			"boticaria": _burbujas(d, ar, dm); _tormenta(d, ar, dm)
			"raizal": _hojas(d, ar, dm); _flor(d, ar, dm); _drena(d, ar, dm); _aura(d, ar, dm)

## La criatura con más compañía: los hechizos de área no se gastan en una suelta
func _grupo(r: float, junto: float):
	var l: Array = g.cerca(g.pos, r)
	var mejor = null; var m := -1
	for i in mini(8, l.size()):
		var e = l[randi() % l.size()]
		var k: int = g.cerca(e.p, junto).size()
		if k > m: m = k; mejor = e
	return mejor

func _tira(p: Vector2, v: Vector2, x: float, vida: float, mas: Dictionary) -> void:
	var q := {"f": g.fte, "p": p, "v": v, "d": x, "vida": vida, "bus": null, "pasa": 0, "hit": {}}
	q.merge(mas, true); g.proys.append(q)

# ---------- Farolero ----------
func _meteoro(d: float, ar: float, dm: float) -> void:
	var n: int = g.lv("meteoro")
	g.fte = "meteoro"
	if n <= 0 or not g._listo("meteoro", d, 3.6 - 0.12 * n): return
	var ev: bool = g.lv("e_meteoro") > 0
	for i in 1 + n / 4 + (2 if ev else 0):
		var ob = _grupo(9.0, 2.2)
		if ob == null: break
		var no: MeshInstance3D = g._mi(Art.archivo("x_a_projectile_firerain_droplet1"), Art.mat(Art.SH_BODY))
		no.scale = Vector3.ONE * (2.4 + 0.12 * n)
		g.add_child(no)
		var r := (1.7 + 0.1 * n) * ar
		g.fx(0, ob.p, r, 0.55, Color("ff7a4a"))
		caen.append([no, ob.p, 0.5 + 0.16 * i, r, (21.0 + 9.0 * n) * dm, ev])
		no.position = Vector3(ob.p.x, 40.0, ob.p.y)

func _brasas(d: float) -> void:
	for q: Array in caen:
		q[2] -= d
		var no: Node3D = q[0]
		var p: Vector2 = q[1]
		var h := maxf(0.0, q[2]) * 16.0
		no.position = Vector3(p.x - h * 0.35, g.world.ras(p) + 0.3 + h, p.y - h * 0.25)
		if h < 9.0 and g.ef != null: g.ef.echa("FLAMETHROWER", p + Vector2(-h * 0.35, -h * 0.25), 1, 0.35, 0.15, 0.3 + h)
		if q[2] <= 0.0:
			no.queue_free()
			g.fte = "meteoro"
			g._estalla(p, q[3], q[4])
			if q[5]: g._suelo(p, q[3] * 0.85, 3.5, q[4] * 0.12, "quema", Color("ff7a3a"))
	caen = caen.filter(func(q): return q[2] > 0.0)

func _llamarada(d: float, ar: float, dm: float) -> void:
	var n: int = g.lv("llamarada")
	g.fte = "llamarada"
	if n <= 0: return
	var r := (3.4 + 0.2 * n) * ar
	var ob = g.mas_cerca(g.pos, r)
	if ob == null or not g._listo("llamarada", d, 1.9): return
	var ev: bool = g.lv("e_llamarada") > 0
	var di: Vector2 = (ob.p - g.pos).normalized()
	g.sfx.play("ascua", 0.05)
	for s: float in ([1.0, -1.0] if ev else [1.0]):
		if g.ef != null: g.ef.echa("FLAMETHROWER", g.pos + di * s * 0.6, 16, 0.5, 0.2, 0.9, Vector3(di.x, 0, di.y) * s * r * 0.75, 0.3)
	for e in g.cerca(g.pos, r):
		var a := absf(di.angle_to(e.p - g.pos))
		if a < 0.62 or ev and a > PI - 0.62 or e.p.distance_to(g.pos) < 0.7:
			g._quema(e, (3.0 + 1.2 * n) * dm, 2.5)
			g.herir(e, (13.0 + 6.0 * n) * dm, (e.p - g.pos).normalized() * 2.5, "fuego")

# ---------- Escarcha ----------
func _nova(d: float, ar: float, dm: float) -> void:
	var n: int = g.lv("nova_h")
	g.fte = "nova_h"
	if n <= 0: return
	var r := (2.8 + 0.2 * n) * ar
	if _an > 0.0:
		_an -= d
		if _an <= 0.0: _anillo(r * 1.45, (12.0 + 6.0 * n) * dm, n)
	if g.mas_cerca(g.pos, r) == null or not g._listo("nova_h", d, 3.4 - 0.1 * n): return
	_anillo(r, (15.0 + 7.5 * n) * dm, n)
	if g.lv("e_nova_h") > 0: _an = 0.4

func _anillo(r: float, x: float, n: int) -> void:
	g.fx(0, g.pos, r * 1.1, 0.45, Color(0.45, 0.72, 0.9, 0.55))
	if g.ef != null: g.ef.echa("ICE_SPIKES", g.pos, int(r * 5.0), 0.8, r * 0.8, 0.0, Vector3(0, 0.6, 0), 0.0, 0.0, true)
	g.sfx.play("estallido", 0.12)
	for e in g.cerca(g.pos, r):
		g._congela(e, 0.22 + 0.03 * n); g.herir(e, x, (e.p - g.pos).normalized() * 5.0, "hielo")

func _orbe(d: float, ar: float, dm: float) -> void:
	var n: int = g.lv("orbe_h")
	g.fte = "orbe_h"
	var ob = g.mas_cerca(g.pos, 9.0) if n > 0 else null
	if ob == null or not g._listo("orbe_h", d, 3.0): return
	var ev: bool = g.lv("e_orbe_h") > 0
	var di: Vector2 = (ob.p - g.pos).normalized()
	var k := 1 + n / 4
	for i in k:
		# despacio y a través de todo; al apagarse, estalla en hielo
		_tira(g.pos, di.rotated((i - (k - 1) / 2.0) * 0.5) * 5.2, (20.0 + 9.0 * n) * dm, 1.9, {"pasa": 999, "tp": "bola_h", "hie": 0.18, "ti": "hielo", "g": 0.62 + 0.03 * n, "orbe": (1.9 + 0.08 * n) * ar, "esq": ev})

## Un orbe de invierno se apaga: estallido y, evolucionado, seis esquirlas
func apaga(q: Dictionary) -> void:
	g.fte = q["f"]
	g.fx(0, q["p"], q["orbe"] * 1.1, 0.35, Color("9fd8ff")); g.ef.estallido(q["p"], q["orbe"], "hielo")
	for e in g.cerca(q["p"], q["orbe"]): g._congela(e, 0.25); g.herir(e, q["d"] * 0.8, Vector2.ZERO, "hielo")
	if q["esq"]:
		for i in 6: _tira(q["p"], Vector2.from_angle(TAU * i / 6.0) * 14.0, q["d"] * 0.6, 0.6, {"pasa": 3, "tp": "hielo", "hie": 0.12, "ti": "hielo", "g": 0.9})

# ---------- Boticaria ----------
func _burbujas(d: float, ar: float, dm: float) -> void:
	var n: int = g.lv("burbujas")
	g.fte = "burbujas"
	if n <= 0 or g.mas_cerca(g.pos, 11.0) == null or not g._listo("burbujas", d, 2.0): return
	var ev: bool = g.lv("e_burbujas") > 0
	var ya := {}
	for i in 1 + (n + 1) / 3 + (2 if ev else 0):
		var ob = g.mas_cerca(g.pos, 11.0, ya)
		if ob == null: break
		ya[ob] = 1
		_tira(g.pos, (ob.p - g.pos).normalized().rotated(randf_range(-1.1, 1.1)) * 7.0, (13.0 + 5.0 * n) * dm, 2.4, {"bus": ob, "bola": (1.2 + 0.05 * n) * ar * (1.4 if ev else 1.0), "tp": "veneno", "acido": (3.0 + 1.5 * n) * dm, "g": 0.9})
	g.sfx.play("agua", 0.1)

func _tormenta(d: float, ar: float, dm: float) -> void:
	var n: int = g.lv("tormenta")
	g.fte = "tormenta"
	var e = g.mas_cerca(g.pos, 9.0) if n > 0 else null
	if e == null or not g._listo("tormenta", d, 2.3): return
	var ev: bool = g.lv("e_tormenta") > 0
	var ya := {}
	var de: Vector2 = g.pos
	var x := (18.0 + 8.0 * n) * dm
	for i in 2 + n / 2 + (3 if ev else 0):                 # salta de una a otra y cada salto pierde un poco
		ya[e] = 1
		var a: Vector2 = e.p
		for k in 6: g.ef.echa("ELECTRIC_SPARKS", de.lerp(a, k / 5.0), 2, 0.3, 0.12, 0.8, Vector3(0, 0.3, 0), 0.5)
		g.fx(0, a, 0.9, 0.25, Color("fff27a"), 0.0, 0.6); _rayo(a)
		if ev: g._aturde(e, 0.4)
		var moj: bool = e.moj > 0.0
		g.herir(e, x, Vector2.ZERO, "rayo")
		if moj: g._rayo(e, x * 0.5)
		x *= 0.88; de = a
		e = g.mas_cerca(a, 4.5 * ar, ya)
		if e == null: break
	g.sfx.play("golpe", 0.12)

func _rayo(p: Vector2) -> void:
	if ray.size() > 12: return
	var no: MeshInstance3D = g._mi(Art.archivo("x_a_projectile_lightning_bolt"), Art.mat(Art.SH_BODY))
	var a := no.mesh.get_aabb()
	var eje := a.size.max_axis_index()                # el modelo viene tumbado: se pone de pie
	no.basis = (Basis(Vector3.RIGHT, PI / 2) if eje == 2 else Basis(Vector3.BACK, PI / 2) if eje == 0 else Basis.IDENTITY).scaled(Vector3.ONE * 4.6 / a.size[eje])
	no.position = Vector3(p.x, g.world.ras(p) + 2.3, p.y)
	g.add_child(no); ray.append([no, 0.16])

# ---------- Raizal ----------
func _hojas(d: float, _ar: float, dm: float) -> void:
	var n: int = g.lv("hojas")
	g.fte = "hojas"
	if n <= 0 or g.mas_cerca(g.pos, 8.0) == null or not g._listo("hojas", d, 0.42 if g.lv("e_hojas") > 0 else 0.7): return
	_gi += 0.85
	var k := 2 + n / 2
	for i in k: _tira(g.pos, Vector2.from_angle(_gi + TAU * i / k) * 10.0, (9.0 + 3.6 * n) * dm, 0.75, {"pasa": 2 + n / 3, "tp": "hoja", "ti": "filo", "g": 1.0})
	if g.ef != null: g.ef.echa("LEAF", g.pos, 3, 0.9, 1.2, 0.6)

func _flor(d: float, ar: float, dm: float) -> void:
	var n: int = g.lv("flor")
	g.fte = "flor"
	if n <= 0 or not g._listo("flor", d, 6.5 - 0.3 * n): return
	var ev: bool = g.lv("e_flor") > 0
	var r := (2.0 + 0.14 * n) * ar * (1.35 if ev else 1.0)
	g._suelo(g.pos, r, 5.0, (4.0 + 2.0 * n) * dm, "flor_e" if ev else "flor", Color("ff9ad0"))
	var no: MeshInstance3D = g._mi(Art.archivo("x_o_flowers_flower_pink_2"), Art.mat(Art.SH_BODY))
	var su: Dictionary = g.suelos[-1]
	no.scale = Vector3.ONE * (5.0 if ev else 4.0) / (su["n"] as Node3D).scale
	(su["n"] as Node3D).add_child(no)
	su["cura"] = g.mhp * (0.006 + 0.0012 * n) * (1.5 if ev else 1.0)

# ---------- 1.8: rayo de savia y aura ----------
var hilos := []            # [nodo, criatura]
func _drena(d: float, ar: float, dm: float) -> void:
	var n: int = g.lv("drena")
	if n <= 0: return
	g.fte = "drena"
	var r := (5.0 + 0.35 * n) * ar
	hilos = hilos.filter(func(h):
		if h[1].hp > 0.0 and not h[1].fuera and h[1].p.distance_to(g.pos) < r + 1.0: return true
		h[0].queue_free(); return false)
	var quiere := 3 if g.lv("e_drena") > 0 else 1
	if hilos.size() < quiere:
		var ya := {}
		for h: Array in hilos: ya[h[1]] = 1
		var e = g.mas_cerca(g.pos, r, ya)
		if e != null:
			var bm := BoxMesh.new(); bm.size = Vector3(0.13, 0.13, 1.0)
			var mt := StandardMaterial3D.new(); mt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; mt.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; mt.albedo_color = Color(0.55, 1.0, 0.5, 0.75)
			var no: MeshInstance3D = g._mi(bm, mt); g.add_child(no); hilos.append([no, e])
	var pega: bool = g._listo("drena", d, 0.35)
	for h: Array in hilos:
		var e = h[1]
		var a := Vector3(g.pos.x, g.base_y + g.alto + 1.2, g.pos.y); var b := Vector3(e.p.x, e.y + 0.7 * e.esc, e.p.y)
		if a.distance_to(b) > 0.1: h[0].look_at_from_position((a + b) * 0.5, b, Vector3.UP); h[0].scale = Vector3.ONE * (1.0 + 0.4 * sin(g.t * 20.0)); h[0].scale.z = a.distance_to(b)
		if pega:
			g.herir(e, (6.0 + 2.4 * n) * dm, Vector2.ZERO, "luz")
			if not g.acabado: g.hp = minf(g.mhp, g.hp + (0.18 + 0.05 * n) * (0.5 if g.mal != null and g.mal.hay("maldita") else 1.0))
			g.ef.echa("LEAF", e.p, 1, 0.5, 0.3, 0.7)

func _aura(d: float, ar: float, dm: float) -> void:
	var n: int = g.lv("aura_v")
	if n <= 0 or not g._listo("aura_v", d, 6.5 - 0.35 * n): return
	g.fte = "aura_v"
	var r := (3.0 + 0.2 * n) * ar
	g.fx(0, g.pos, r, 0.7, Color("7fe88a")); g.sfx.play("tisana", 0.2)
	if g.mal != null and not g.mal.l.is_empty(): g.mal.quita()
	if g.hp < g.mhp: g.curar(g.mhp * (0.02 + 0.004 * n))
	if g.lv("e_aura_v") > 0:
		for e in g.cerca(g.pos, r): e.lento = maxf(e.lento, 1.5); g.herir(e, (14.0 + 6.0 * n) * dm, Vector2.ZERO, "luz")
