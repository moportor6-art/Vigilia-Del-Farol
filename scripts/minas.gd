extends "res://scripts/ruinas.gd"
## 0.984: Mina Honda. Cincuenta pisos en cinco vetas. En cada uno hay que hallar la trampilla (bajo una roca
## o venciendo a bastantes); cada cinco, un guardián y un elevador que deja la mina abierta desde ahí.

const HONDO := 50
## zona de cada tramo de diez pisos -> nombre
const VETA := [["galerias", "Veta Vieja"], ["cumbre", "Hielo Hondo"], ["selva", "Raíces de Abajo"], ["quemada", "La Fragua"], ["fondo", "El Abismo"]]
## raro -> [título, texto]
const RARO := {"rica": ["Veta rica", "Cada roca da el doble"], "nido": ["Nido", "Vence a todas y se abre el paso"], "oscura": ["Sin luz", "Solo alumbra tu farol"], "olvidada": ["Galería olvidada", "Alguien dejó aquí un cofre"]}

static func de(d: Dictionary) -> Dictionary:
	if not d.get("mina") is Dictionary: d["mina"] = {"abre": 0, "va": 0}
	return d["mina"]
## Pisos desde los que se puede entrar: 1, 6, 11…
static func entradas(d: Dictionary) -> Array:
	var l := [1]
	for i in range(5, mini(int(de(d)["abre"]), HONDO - 1) + 1, 5): l.append(i + 1)
	return l
static func tramo(piso: int) -> int: return clampi((piso - 1) / 10, 0, 4)

var F := {}                 # casillas que se pisan
var cen := []               # centros de cada hueco
var campo := {}             # pasos hasta la portadora, para que nadie se atasque
var raro := ""
var tramp := Vector2.INF    # dónde está la trampilla
var vista_t := false
var elev := Vector2.INF
var bajas0 := 0
var pide := 0
var guar = null
var _nt: Node3D
var _baja := 0.0
var _gota := 3.0
var _cam := 0.0
var _amb := Color.WHITE

func _ready() -> void:
	_amb = g.env.ambient_light_color; nat = true
	if g.vuelve.has("mina"): semilla = int(g.vuelve["mina"]["semilla"])
	_piso()

func fondo() -> bool: return g.piso % 5 == 0

## La semilla se guarda: al retomar una noche, el piso sale igual
func _piso() -> void:
	if semilla == 0: semilla = randi()
	seed(semilla)
	_piso_b()
	randomize()

func _piso_b() -> void:
	for n in get_children(): n.queue_free()
	g.obs.limpia(); fosos.clear()
	_sol.clear(); F.clear(); cen.clear(); campo.clear()
	vista_t = false; tramp = Vector2.INF; elev = Vector2.INF; guar = null; _nt = null
	_baja = 0.0; _gota = 5.0; bajas0 = g.bajas
	# huecos encadenados
	var c := Vector2.ZERO
	var rs := []
	var va := randf() * TAU
	for i in 1 if fondo() else 4 + mini(3, g.piso / 9) + randi() % 2:
		var r := 13.0 if fondo() else randf_range(5.0, 7.5)
		if i > 0:
			for tr in 12:
				va += randf_range(-1.1, 1.1)
				var q: Vector2 = cen[-1] + Vector2.from_angle(va) * (rs[-1] + r) * 0.82
				if tr == 11 or cen.all(func(o): return o.distance_to(q) > 9.0): c = q; break
		cen.append(c); rs.append(r)
	for i in cen.size():
		var r: float = rs[i]
		for x in range(-ceili(r) - 1, ceili(r) + 2):
			for y in range(-ceili(r) - 1, ceili(r) + 2):
				var k := Vector2i(roundi(cen[i].x) + x, roundi(cen[i].y) + y)
				if Vector2(x, y).length() < r + 1.1 * sin(atan2(y, x) * 5.0 + i * 2.0): F[k] = i
		if i > 0:                      # paso ancho entre huecos
			var a: Vector2 = cen[i - 1]; var b: Vector2 = cen[i]
			for s in int(a.distance_to(b)) + 1:
				var p := a.move_toward(b, s)
				for x in range(-2, 3): for y in range(-2, 3):
					var k := Vector2i(roundi(p.x) + x, roundi(p.y) + y)
					if not F.has(k): F[k] = i
	_levanta(F)
	g.pos = cen[0]
	if g.con_b != null:
		for q: Dictionary in g.con_b.vetas: q["n"].queue_free()
		g.con_b.vetas.clear()
	raro = "" if fondo() or g.piso == 1 or randf() > 0.4 else RARO.keys().pick_random()
	g.env.ambient_light_color = _amb * (0.25 if raro == "oscura" else 0.8)
	_pon("faro_calle", cen[0] + Vector2(-1.8, -1.8), 0.9)
	for i in cen.size():
		if raro != "oscura": _luz(cen[i], Color(Zonas.Z[g.zona]["luz"]).lerp(Color("ffb060"), 0.4), 1.7, 12.0)
	_rocas()
	if fondo(): _guardian()
	else:
		pide = 10 + g.piso / 2
		_suelta_en(5 + g.piso / 4 + (8 if raro == "nido" else 0), 7.0)
		if raro == "nido": tramp = _hueco(cen.size() - 1, 2.0)
		if raro == "olvidada": g._extra("cofre", _hueco(cen.size() - 1, 1.5))
		if raro != "": g.suceso.emit("Piso %d: %s" % [g.piso, RARO[raro][0]], RARO[raro][1])
		else: g.suceso.emit("Piso %d" % g.piso, "Busca la trampilla bajo las rocas o vence a %d" % pide)

func _hueco(i: int, mar: float) -> Vector2:
	for k in 40:
		var p: Vector2 = cen[i] + Vector2.from_angle(randf() * TAU) * randf_range(0.0, 5.0)
		if fuera(p, mar).distance_to(p) < 0.01: return p
	return cen[i]

func _rocas() -> void:
	var z: String = g.zona
	var n := 6 if fondo() else mini(20, 9 + g.piso / 5 + cen.size())
	var hecho := 0
	for k in n * 5:
		if hecho >= n: break
		var i := randi() % cen.size()
		var p: Vector2 = cen[i] + Vector2.from_angle(randf() * TAU) * randf_range(2.0, 12.0 if fondo() else 6.5)
		if fuera(p, 1.0).distance_to(p) > 0.01 or p.distance_to(cen[0]) < 4.0 and not fondo() or p.distance_to(cen[0]) < 7.0 and fondo(): continue
		if g.con_b.vetas.any(func(v): return v["p"].distance_to(p) < 2.4): continue
		var x := randf()
		var m: String = "gema" if x < 0.07 + 0.002 * g.piso else g.Consumo.ZONA.get(z, "gema") if x < 0.28 else "hierro" if x < 0.5 else "piedra"
		g.con_b.pon(m, p, 3.0 if m == "piedra" else 4.0)
		g.con_b.vetas[-1]["mina"] = true
		hecho += 1
		if not fondo() and tramp == Vector2.INF and i > 0 and k > n and raro != "nido": tramp = p; g.con_b.vetas[-1]["tapa"] = true
	if not fondo() and tramp == Vector2.INF and raro != "nido": tramp = _hueco(cen.size() - 1, 2.0)
	if tramo(g.piso) == 3 and not fondo():         # La Fragua: fosos de lava
		for k in cen.size() * 2:
			var i := 1 + randi() % maxi(1, cen.size() - 1)
			var p: Vector2 = cen[mini(i, cen.size() - 1)] + Vector2.from_angle(randf() * TAU) * randf_range(0.0, 4.0)
			if fuera(p, 1.3).distance_to(p) < 0.01 and p.distance_to(cen[0]) > 6.0 and (raro != "nido" or p.distance_to(cen[-1]) > 7.5) and (tramp == Vector2.INF or p.distance_to(tramp) > 3.4) and fosos.size() < 5 and not fosos.any(func(q): return q[0].distance_to(p) < 4.0) and not g.con_b.vetas.any(func(v): return v["p"].distance_to(p) < 2.0): foso(p, randf_range(1.1, 1.7))
	for k in 12:
		var i := randi() % cen.size()
		var a := randf() * TAU
		var p := fuera(cen[i] + Vector2.from_angle(a) * 14.0, 0.7)
		if p.distance_to(cen[0]) > 3.0 and p.distance_to(tramp) > 2.0:
			var que: String = ["caja", "barril", "cajon", "polvora", "hueso2", "gema1", "veta1", "hueso1"].pick_random()
			if que in g.obs.TIPO: g.obs.pon(que, p)
			else: _pon(que, p, 0.9)

func _guardian() -> void:
	if g.piso % 10 == 0:
		g.jefe_i = 0
		g.crear_jefe(0.8 + 0.06 * g.piso)
		guar = g.jefe
		if g.piso == HONDO: guar.titulo = "El Corazón de la Veta"; guar.hp *= 1.5; guar.mhp = guar.hp
	else:
		g._menor((g.piso / 10) % 2)
		guar = g.menor
		guar.hp *= 0.6 + 0.03 * g.piso; guar.dmg *= 0.8; guar.mhp = guar.hp
	guar.p = cen[0] + Vector2(0, -7.0)
	g.suceso.emit("Piso %d: %s" % [g.piso, guar.titulo], "Cierra el paso y el elevador")

func _suelta_en(n: int, lejos: float) -> void:
	for k in n:
		var p := Vector2.INF
		for tr in 14:
			var q: Vector2 = cen.pick_random() + Vector2.from_angle(randf() * TAU) * randf_range(0.0, 5.5)
			if q.distance_to(g.pos) > lejos and q.distance_to(g.pos) < 40.0: p = q; break
		if p == Vector2.INF: continue
		var pa: String = ["andar", "andar", "rapido", "duro", "salta", "tira"].pick_random()
		g.crear(g.z["esp"][pa].pick_random(), fuera(p, 0.6), 1.0 + 0.028 * g.piso)
		g.fx(0, p, 1.0, 0.3, Color("c8a0ff"))

func _descubre() -> void:
	vista_t = true
	_nt = _trampilla(tramp)
	g.sfx.play("campana"); g.fx(0, tramp, 2.6, 0.5, Color("ffe08a"))
	g.suceso.emit("La trampilla", "Ponte encima para bajar")

func _trampilla(p: Vector2) -> Node3D:
	var a := Art.new(1)
	for x in range(-1, 2): for y in range(-1, 2):
		var bor := x != 0 or y != 0
		var col := Art.rgb("7a5430") * (0.9 + 0.15 * ((x + y) & 1)) if bor else Art.rgb("050508"); col.a = 0.0
		for d: Vector3i in Art.DIRS: a.cara(Vector3(x * 0.8 - 0.4, 0.0, y * 0.8 - 0.4), d, Vector3(0.8, 0.16 if bor else 0.05, 0.8), col)
	var mi := MeshInstance3D.new()
	mi.mesh = a.mesh(); mi.material_override = Art.mat(Art.SH_PROP, {"fijo": true}); mi.position = Vector3(p.x, 0.02, p.y)
	add_child(mi)
	var an: MeshInstance3D = g._disco(2, Color(1.0, 0.85, 0.4, 0.5), 1.9); an.position.y = 0.06
	mi.add_child(an)
	var l := _luz(p, Color("ffd890"), 2.4, 7.0); l.position.y = 1.6
	return mi

func fuera(p: Vector2, rad: float) -> Vector2:
	var r := minf(rad, 1.3)
	var k := Vector2i(roundi(p.x), roundi(p.y))
	if not F.has(k):                  # metida en la roca: a la casilla libre más próxima
		var mej := 1e9; var q := p
		for an in range(1, 40):
			for x in range(-an, an + 1):
				for y in ([-an, an] if absi(x) != an else range(-an, an + 1)):
					var o := k + Vector2i(x, y)
					if F.has(o):
						var di := p.distance_squared_to(Vector2(o))
						if di < mej: mej = di; q = p.clamp(Vector2(o) - Vector2(0.45, 0.45), Vector2(o) + Vector2(0.45, 0.45))
			if mej < 1e8: break
		p = q
		k = Vector2i(roundi(p.x), roundi(p.y))
	for pasa in 2:
		for x in range(-2, 3):
			for y in range(-2, 3):
				var o := k + Vector2i(x, y)
				if F.has(o): continue
				var c := p.clamp(Vector2(o) - Vector2(0.5, 0.5), Vector2(o) + Vector2(0.5, 0.5))
				var d := p - c
				if d.length_squared() < r * r and d.length_squared() > 0.000001: p = c + d.normalized() * r
	for s: Array in _sol:
		var d: Vector2 = p - s[0]
		var m: float = s[1] + rad
		if d.length_squared() < m * m: p = s[0] + (d.normalized() if d.length_squared() > 0.0001 else Vector2.RIGHT) * m
	return p

## Rumbo para rodear paredes: hacia la casilla vecina más cercana a la portadora
func guia(p: Vector2, dir: Vector2) -> Vector2:
	var k := Vector2i(roundi(p.x), roundi(p.y))
	var n: int = campo.get(k, -1)
	if n < 5: return dir
	var mej := n; var q := k
	for x in range(-1, 2): for y in range(-1, 2):
		var o := k + Vector2i(x, y)
		var v: int = campo.get(o, 9999)
		if v < mej and (x == 0 or y == 0 or F.has(k + Vector2i(x, 0)) and F.has(k + Vector2i(0, y))): mej = v; q = o
	return (Vector2(q) - p).normalized() if q != k else dir

func _inunda() -> void:
	campo.clear()
	var k := Vector2i(roundi(g.pos.x), roundi(g.pos.y))
	if not F.has(k): return
	var cola: Array[Vector2i] = [k]
	campo[k] = 0
	var i := 0
	while i < cola.size():
		var o := cola[i]; i += 1
		var v: int = campo[o] + 1
		for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			if F.has(o + d) and not campo.has(o + d): campo[o + d] = v; cola.append(o + d)

func hechas() -> int: return 0
func meta() -> Vector2: return tramp if vista_t else Vector2.INF

func paso(d: float) -> void:
	if fin >= 0.0:
		fin -= d
		if fin <= 0.0 and not g.acabado: g._acabar(true)
		return
	_cam -= d
	if _cam <= 0.0: _cam = 0.4; _inunda()
	if fondo():
		if elev == Vector2.INF:
			if guar == null or guar.hp <= 0.0: _libre()
	else:
		_gota -= d
		if _gota <= 0.0 and raro != "nido":
			_gota = maxf(1.3, 3.6 - 0.045 * g.piso)
			if g.en.size() < 10 + g.piso / 2: _suelta_en(1 + g.piso / 15, 9.0)
		if not vista_t:
			if raro == "nido":
				if g.en.is_empty(): g._extra("cofre", tramp + Vector2(1.8, 0)); _descubre()
			elif g.bajas - bajas0 >= pide or not g.con_b.vetas.any(func(q): return q.has("tapa")): _descubre()
	if elev != Vector2.INF and g.pos.distance_to(elev) < 1.2:
		_baja += d
		if _baja > 1.0: g._acabar(true)
	elif vista_t and g.pos.distance_to(tramp) < 1.0:
		_baja += d
		if _baja > 0.5: _desciende()
	else: _baja = 0.0

func _libre(premio := true) -> void:
	var c: Vector2 = cen[0]
	if premio: _premio(c)
	if g.piso >= HONDO: fin = 9.0; return
	_salidas(c)

func _premio(c: Vector2) -> void:
	for e in g.en: e.hp = 0.0; e.fuera = true
	de(g.datos)["abre"] = maxi(int(de(g.datos)["abre"]), g.piso)
	Data.save_store(g.datos)
	g._extra("cofre", c + Vector2(0, 2.5)); g.soltar_equipo(c + Vector2(2.0, 3.0), true)
	g.curar(g.mhp * 0.4)
	g.datos["chispas"] = int(g.datos["chispas"]) + g.piso / 10 + 1
	if g.piso >= HONDO:
		for k in 3: g.soltar_equipo(c + Vector2.from_angle(TAU * k / 3.0) * 3.0, true)
		g.datos["chispas"] = int(g.datos["chispas"]) + 15
		g.cuenta("minas")
		g.suceso.emit("El Corazón se apaga", "Has tocado el fondo. 15 chispas"); g.sfx.play("nivel")

func _salidas(c: Vector2) -> void:
	elev = c + Vector2(-4.5, 0); tramp = c + Vector2(4.5, 0)
	_descubre()
	_pon("portal", elev, 0.8)
	_luz(elev, Color("8fe6ff"), 2.4, 7.0)
	for q: Array in [[elev, "Elevador: sal con todo", "8fe6ff"], [tramp, "Trampilla: piso %d" % (g.piso + 1), "ffd890"]]:
		var la := Label3D.new()
		la.text = q[1]; la.modulate = Color(q[2]); la.billboard = BaseMaterial3D.BILLBOARD_ENABLED; la.no_depth_test = true
		la.font_size = 40; la.outline_size = 12; la.pixel_size = 0.007; la.position = Vector3(q[0].x, 2.7, q[0].y)
		add_child(la)
	g.suceso.emit("Elevador abierto", "Sube con todo, o sigue: si caes pierdes la mitad de lo recogido")

func _desciende() -> void:
	Logros.maximo(g.datos, "hondo", g.piso)
	g.cuenta("pisos")
	for o: Array in g.orbes: g.xp += int(o[1])
	g.orbes.clear()
	for q: Array in g.extras:           # lo que quedó en el suelo baja contigo
		if q.size() > 3: g._guardar_botin(q[3])
		q[0].queue_free()
	g.extras.clear()
	for e in g.en: e.hp = 0.0; e.fuera = true
	g.sfx.play("esquiva")
	g.piso += 1
	g.pend += 1; g.niv += 1; g.curar(g.mhp * 0.2)      # cada piso, una mejora
	if tramo(g.piso) != tramo(g.piso - 1):
		g.acabado = true
		g.siguiente.emit()
		return
	semilla = 0
	_piso()
	_inunda()
