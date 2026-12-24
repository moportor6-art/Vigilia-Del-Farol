extends Node3D
## 0.95: ruinas por salas. Una entrada, combates, trampas, acertijo de braseros, guardián con llave,
## sala del tesoro y un jefe que no sale en otra parte. (Sin class_name: llega por el actualizador.)

const PASO := 26.0
const M := 8.5              # media sala
const A := 2.5              # medio pasillo
## zona -> [nombre, jefe, título, ataques]
const R := {
	"castillo": ["Cripta de la Luna", "strigoi", "El Conde Strigoi", ["embiste", "aliento", "llamar"]],
	"guarida": ["Celda del Primer Lector", "desuellamentes", "El Primer Lector", ["anillo", "red", "haz"]],
	"capilla": ["Sacristía Hundida", "obispo_mar", "El Coadjutor", ["anillo", "barrido", "llamar"]],
	"brasa": ["Fragua Madre", "maestra_forja", "La Maestra Mayor", ["lluvia", "barrido", "pisoton"]],
	"nido": ["Despensa de Seda", "tejedora", "La Hermana", ["red", "hundir", "llamar"]],
	"templo": ["Horno del Alfarero", "golem_barro", "El Primer Molde", ["pisoton", "hundir", "lluvia"]],
	"bosque": ["Granero Hundido", "segador", "El Segador", ["embiste", "barrido", "llamar"]],
	"marjal": ["Capilla del Fango", "strigoi", "Strigoi", ["embiste", "aliento", "pisoton"]],
	"dunas": ["Cuartel de Barro", "general_barro", "General de Barro", ["barrido", "lluvia", "embiste"]],
	"cumbre": ["Salón Helado", "gigante_hielo", "Gigante de Escarcha", ["pisoton", "aliento", "lluvia"]],
	"galerias": ["Biblioteca Callada", "desuellamentes", "Lector de Mentes", ["anillo", "red", "haz"]],
	"costa": ["Iglesia de la Bajamar", "obispo_mar", "Obispo del Mar", ["anillo", "barrido", "llamar"]],
	"selva": ["Panteón de Raíces", "guardatumbas", "Guardatumbas", ["pisoton", "hundir", "lluvia"]],
	"quemada": ["Fragua Vieja", "maestra_forja", "Maestra de la Forja", ["lluvia", "barrido", "pisoton"]],
	"cielo": ["Torre sin Escalera", "sin_cabeza", "Jinete sin Cabeza", ["embiste", "haz", "anillo"]],
	"fondo": ["Templo Ahogado", "caudillo", "Caudillo del Culto", ["haz", "llamar", "barrido"]]}
const NOM := {"inicio": "Entrada", "lucha": "Emboscada", "trampa": "Sala de pinchos", "acertijo": "Los cuatro braseros", "guardia": "El de la llave", "tesoro": "Cámara del tesoro", "jefe": "Sala del trono"}

var g
var salas := []             # {c, k, tipo, est (0 cerrada, 1 en marcha, 2 hecha), luz, vista}
var pasos := []             # {a, b, r (Rect2), llave, reja}
var act := 0
var llave := false
var fin := -1.0
var _ola := 0
var _t := 0.0
var _pin := []              # pinchos: {p, n}
var _fase := 0
var _bra := []              # braseros del acertijo: {p, n, l, ok}
var _orden := []
var _va := 0
var _mue := 0.0
var nat := false            # suelo de roca en vez de losas
var _sol := []              # círculos macizos
var semilla := 0
var fosos := []             # lava: [centro, radio]

static func datos_de(d: Dictionary) -> Dictionary:
	if not d.get("ruinas") is Dictionary: d["ruinas"] = {}
	return d["ruinas"]

func _ready() -> void:
	semilla = int(g.vuelve["ruina"]["semilla"]) if g.vuelve.has("ruina") else randi()
	seed(semilla)
	_traza()
	_construye()
	for i in salas.size(): _amuebla(i)
	randomize()
	g.pos = salas[0]["c"]
	salas[0]["est"] = 2
	g.suceso.emit(R[g.zona][0], "Siete salas. La llave la tiene un guardián")

func _traza() -> void:
	var cam := []
	while cam.size() < 7:
		var k := Vector2i.ZERO
		cam = [k]
		for i in 6:
			var l := [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)].filter(func(v): return not (k + v) in cam)
			if l.is_empty(): break
			k += l.pick_random()
			cam.append(k)
	var medio := ["trampa", "acertijo"]
	medio.shuffle()
	var tipos := ["inicio", "lucha", medio[0], "guardia", medio[1], "lucha", "jefe"]
	for i in 7: salas.append({"c": Vector2(cam[i]) * PASO, "k": cam[i], "tipo": tipos[i], "est": 0, "vista": i == 0})
	for i in 6: _paso(i, i + 1, false)
	# la del tesoro cuelga de una de las salas de después del guardián
	for i in [4, 5, 3, 2]:
		var l := [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)].filter(func(v): return not (cam[i] + v) in cam)
		if l.is_empty(): continue
		var k: Vector2i = cam[i] + l.pick_random()
		salas.append({"c": Vector2(k) * PASO, "k": k, "tipo": "tesoro", "est": 0, "vista": false})
		_paso(i, 7, true)
		break

func _paso(a: int, b: int, ll: bool) -> void:
	var p: Vector2 = salas[a]["c"]; var q: Vector2 = salas[b]["c"]
	var r := Rect2(p.min(q), (q - p).abs()).grow_individual(A if p.x == q.x else 0.0, A if p.y == q.y else 0.0, A if p.x == q.x else 0.0, A if p.y == q.y else 0.0)
	pasos.append({"a": a, "b": b, "r": r, "llave": ll, "rejas": []})

func _sala(i: int) -> Rect2: return Rect2(salas[i]["c"] - Vector2.ONE * M, Vector2.ONE * M * 2.0)

func _construye() -> void:
	var F := {}
	for i in salas.size():
		var r := _sala(i)
		for x in range(floori(r.position.x + 0.5), floori(r.end.x + 0.5)):
			for y in range(floori(r.position.y + 0.5), floori(r.end.y + 0.5)): F[Vector2i(x, y)] = i
	for p: Dictionary in pasos:
		var r: Rect2 = p["r"]
		for x in range(floori(r.position.x + 0.5), floori(r.end.x + 0.5)):
			for y in range(floori(r.position.y + 0.5), floori(r.end.y + 0.5)): if not F.has(Vector2i(x, y)): F[Vector2i(x, y)] = -1
	_levanta(F)
	for p: Dictionary in pasos: if p["llave"]: _reja(p, true)

## Suelo y muros a partir de las casillas que se pisan
func _levanta(F: Dictionary) -> void:
	var z: Dictionary = Zonas.Z[g.zona]
	var c0 := Art.rgb(z["suelo"][1]).lerp(Art.rgb("6a6a74"), 0.45); var c1 := Art.rgb(z["suelo"][0]).lerp(Art.rgb("5a5a66"), 0.45); var cm := Art.rgb(z["suelo"][2]).lerp(Art.rgb("4a4a58"), 0.55)
	var a := Art.new(3)
	for k: Vector2i in F:
		var h := float(hash(k) % 100) / 100.0
		var man := sin(k.x * 0.55 + sin(k.y * 0.4) * 2.0) + cos(k.y * 0.5 + k.x * 0.21) if nat else 0.0
		var col := (c0.lerp(c1, clampf(0.5 + man * 0.45, 0.0, 1.0)) if nat else c0 if (k.x + k.y) % 2 == 0 else c1) * (0.82 + 0.3 * h)
		col.a = 0.0
		a.cara(Vector3(k.x - 0.5, -1.0 - (0.06 if h > 0.86 else 0.0), k.y - 0.5), Vector3i.UP, Vector3.ONE, col)
	var Mu := {}
	for k: Vector2i in F:
		for dx in range(-1, 2):
			for dy in range(-1, 2):
				var q := k + Vector2i(dx, dy)
				if not F.has(q): Mu[q] = 1 if F.has(q + Vector2i(0, -1)) or (F.has(q + Vector2i(1, -1)) or F.has(q + Vector2i(-1, -1))) and not F.has(q + Vector2i(0, 1)) else 3
	for k: Vector2i in Mu:
		for y in Mu[k]:
			var h := float(hash(Vector3i(k.x, y, k.y)) % 100) / 100.0
			if y == 2 and h < 0.22: continue          # almenas comidas
			var col := cm * (0.8 + 0.35 * h); col.a = 0.0
			for d: Vector3i in Art.DIRS:
				if d.y == 0 and Mu.get(k + Vector2i(d.x, d.z), 0) > y or d.y < 0 or d.y > 0 and y < Mu[k] - 1 and not (y == 1 and Mu[k] == 3): continue
				a.cara(Vector3(k.x - 0.5, y, k.y - 0.5), d, Vector3.ONE, col)
	var mi := MeshInstance3D.new()
	mi.mesh = a.mesh()
	mi.material_override = Art.mat(Art.SH_PROP, {"fijo": true})
	add_child(mi)

func _pon(id: String, p: Vector2, s := 1.0, rad := 0.0, rot := -1.0) -> MeshInstance3D:
	var n: MeshInstance3D = g._mi(Art.archivo("d_" + id) if id != "brasero" else Art.prop(id), Art.mat(Art.SH_BODY))
	n.position = Vector3(p.x, 0, p.y); n.scale = Vector3.ONE * s; n.rotation.y = randf() * TAU if rot < 0.0 else rot
	add_child(n)
	if rad > 0.0: _sol.append([p, rad])
	return n

## Foso de lava en el suelo de una sala
func foso(p: Vector2, r: float) -> void:
	fosos.append([p, r])
	var n: Node3D = g.pel._poza(r)
	n.position = Vector3(p.x, 0.0, p.y)
	add_child(n)

func _luz(p: Vector2, col: Color, e := 2.2, r := 10.0) -> OmniLight3D:
	var l := OmniLight3D.new()
	l.light_color = col; l.light_energy = e; l.omni_range = r; l.position = Vector3(p.x, 2.4, p.y)
	add_child(l)
	return l

func _amuebla(i: int) -> void:
	var s: Dictionary = salas[i]
	var c: Vector2 = s["c"]
	s["luz"] = _luz(c, Color(Zonas.Z[g.zona]["luz"]).lerp(Color("ffb060"), 0.5), 2.0, 13.0)
	var esq := [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1)]
	match s["tipo"]:
		"inicio": _pon("portal", c, 0.8); for q: Vector2 in esq: _pon("tumba1", c + q * 6.4, 1.6, 0.6, PI)
		"lucha":
			for q: Vector2 in esq: _pon("pilar1", c + q * 4.4, 1.0, 0.75, 0.0)
			for k in 6: g.obs.pon(["barril", "caja", "cajon", "vasija", "polvora"].pick_random(), c + Vector2(randf_range(-7, 7), [-7.2, 7.2].pick_random()))
			if g.zona == "quemada": for q: Vector2 in [Vector2(-3.2, 0), Vector2(3.2, 0)]: foso(c + q, 1.5)
		"trampa":
			for x in range(-3, 4): for y in range(-3, 4):
				var p := c + Vector2(x, y) * 2.2
				var n := _pon("pincho", p, 1.0, 0.0, 0.0); n.position.y = -1.6
				_pin.append({"p": p, "n": n, "par": (x + y) & 1})
		"acertijo":
			for q: Vector2 in esq:
				var p := c + q * 5.0
				_pon("barril", p, 0.85, 0.0, 0.0)
				var n := _pon("brasero", p, 1.3, 0.0, 0.0); n.position.y = 0.75
				var l := _luz(p, Color("8fd8ff"), 0.0, 7.0)
				var an: MeshInstance3D = g._disco(2, Color(0.5, 0.8, 1.0, 0.5), 1.7); an.position = Vector3(p.x, 0.08, p.y); add_child(an)
				_bra.append({"p": p, "n": n, "l": l, "ok": false})
			_orden = [0, 1, 2, 3]; _orden.shuffle()
		"guardia": for q: Vector2 in esq: _pon("estatua", c + q * 6.2, 1.0, 0.9, 0.0)
		"tesoro":
			for q: Vector2 in esq: _pon("faro_calle", c + q * 6.4, 1.0, 0.4)
			s["cofre"] = _pon("cofre_oro", c, 1.6, 0.0, PI)
		"jefe":
			for q: Vector2 in esq: _pon("pilar2", c + q * 6.6, 1.4, 0.8, 0.0)
			_pon("altar", c + Vector2(0, -7.2), 1.3, 0.8, 0.0)

func _reja(p: Dictionary, con_llave := false) -> void:
	for e in [p["a"], p["b"]]:
		if con_llave and e == p["b"]: continue
		var d: Vector2 = (salas[p["b"] if e == p["a"] else p["a"]]["c"] - salas[e]["c"]).normalized()
		var q: Vector2 = salas[e]["c"] + d * (M + 0.5)
		for k in [-1.5, 0.0, 1.5]:
			var n := _pon("reja", q + d.orthogonal() * k, 1.0, 0.0, PI / 2.0 if absf(d.x) > 0.5 else 0.0)
			p["rejas"].append(n)

func _abre_rejas(p: Dictionary) -> void:
	for n in p["rejas"]: if is_instance_valid(n): n.queue_free()
	p["rejas"] = []

## Mantiene un círculo dentro de lo que se puede pisar ahora
func fuera(p: Vector2, rad: float) -> Vector2:
	var rs := []
	if salas[act]["est"] == 1: rs = [_sala(act)]
	else:
		for i in salas.size(): rs.append(_sala(i))
		for q: Dictionary in pasos: if not q["llave"]: rs.append(q["r"])
	var mej := p; var md := 1e9
	for r: Rect2 in rs:
		var b := r.grow(-rad)
		var c := p.clamp(b.position, b.end)
		var d := c.distance_squared_to(p)
		if d < 0.0001: mej = p; md = 0.0; break
		if d < md: md = d; mej = c
	p = mej
	for s: Array in _sol:
		var d: Vector2 = p - s[0]
		var m: float = s[1] + rad
		if d.length_squared() < m * m: p = s[0] + (d.normalized() if d.length_squared() > 0.0001 else Vector2.RIGHT) * m
	return p

func hechas() -> int: return salas.filter(func(s): return s["est"] == 2 and s["tipo"] != "tesoro").size()

func paso(d: float) -> void:
	for s: Dictionary in salas: s["luz"].visible = s["c"].distance_to(g.pos) < 24.0
	if fin >= 0.0:
		fin -= d
		if fin <= 0.0 and not g.acabado: g._acabar(true)
		return
	for i in salas.size():
		if salas[i]["est"] == 0 and _sala(i).grow(-1.2).has_point(g.pos): _entra(i)
	if llave:
		for p: Dictionary in pasos:
			if p["llave"]: p["llave"] = false; _abre_rejas(p)
	var s: Dictionary = salas[act]
	for e in g.en: if e.b.has("ataques") and e.est != 6 and s["est"] == 1: e.p = e.p.clamp(s["c"] - Vector2.ONE * (M - e.r * 0.6), s["c"] + Vector2.ONE * (M - e.r * 0.6))
	if s["est"] != 1: return
	match s["tipo"]:
		"lucha", "trampa":
			if s["tipo"] == "trampa": _pinchos(d)
			if g.en.is_empty():
				if _ola > 0: _ola -= 1; _suelta(5 + act * 2)
				else: _hecha()
		"guardia":
			if g.menor == null or g.menor.hp <= 0.0:
				if g.en.is_empty():
					llave = true
					g.sfx.play("campana"); g.fx(0, g.pos, 2.5, 0.5, Color("ffe08a"))
					_hecha("Tienes la llave", "La cámara del tesoro está abierta")
		"acertijo": _acertijo(d)
		"jefe":
			if g.jefe != null and g.jefe.hp <= 0.0:
				s["est"] = 2
				fin = 7.0
				for e in g.en: e.hp = 0.0; e.fuera = true
				g._extra("cofre", s["c"]); g.soltar_equipo(s["c"] + Vector2(1.6, 1.0), true); g.soltar_equipo(s["c"] + Vector2(-1.6, 1.0), true)
				g.suceso.emit("%s: vencida" % R[g.zona][0], "Recoge lo que queda. Sales en unos segundos")

func _entra(i: int) -> void:
	act = i
	var s: Dictionary = salas[i]
	s["vista"] = true
	if s["tipo"] == "tesoro":
		s["est"] = 2
		s["cofre"].queue_free()
		g._extra("cofre", s["c"])
		for k in 3: g.soltar_equipo(s["c"] + Vector2.from_angle(TAU * k / 3.0) * 2.4, true)
		g.datos["chispas"] = int(g.datos["chispas"]) + 3
		g.cuenta("tesoros")
		g.suceso.emit("Cámara del tesoro", "Tres piezas, un cofre y tres chispas"); g.sfx.play("nivel")
		return
	s["est"] = 1
	for p: Dictionary in pasos: if (p["a"] == i or p["b"] == i) and not p["llave"]: _reja(p)
	g.sfx.play("pisoton")
	g.suceso.emit(NOM[s["tipo"]], {"lucha": "Vence a todas", "trampa": "Pisa donde no brille", "guardia": "Vence al guardián y llévate la llave", "acertijo": "Fíjate en el orden y písalos igual", "jefe": R[g.zona][2]}[s["tipo"]])
	match s["tipo"]:
		"lucha": _ola = 1 + i / 4; _suelta(6 + i * 2)
		"trampa": _ola = 1; _suelta(5 + i)
		"guardia":
			g._menor(randi() % 2)
			g.menor.p = s["c"] + Vector2(0, -4.0)
			_suelta(3)
		"jefe":
			g.crear_jefe(1.9)
			g.jefe.p = s["c"] + Vector2(0, -4.0)

func _suelta(n: int) -> void:
	var c: Vector2 = salas[act]["c"]
	for i in n:
		var pa: String = ["andar", "andar", "rapido", "duro", "salta", "tira"].pick_random()
		var id: String = g.z["esp"][pa].pick_random()
		var p := c + Vector2.from_angle(TAU * i / n) * randf_range(4.5, 7.0)
		if p.distance_to(g.pos) < 3.0: p = c * 2.0 - p
		g.crear(id, p, 1.0 + 0.32 * act + g.t / 400.0)
		g.fx(0, p, 1.0, 0.3, Color("c8a0ff"))

func _hecha(t := "Sala despejada", x := "Sigue adelante") -> void:
	salas[act]["est"] = 2
	for p: Dictionary in pasos: if not p["llave"]: _abre_rejas(p)
	g.sfx.play("nivel")
	g.orbes.append([g.pos + Vector2(0.5, 0), int(g.xp_sig() * 0.8) + 1, 1.0])
	for o: Array in g.orbes: o[2] = maxf(o[2], 1.0)
	g.curar(g.mhp * 0.15)
	g.suceso.emit(t, x)

## Los pinchos salen por turnos: primero brillan y luego suben
func _pinchos(d: float) -> void:
	_t -= d
	if _t <= 0.0:
		_fase = (_fase + 1) % 4
		_t = [0.9, 0.7, 0.9, 0.7][_fase]
		if _fase in [0, 2]:
			for q: Dictionary in _pin: if q["par"] == _fase / 2: g.fx(3, q["p"], 1.05, 0.9, Color("ff2f3c"))
		else:
			g.sfx.play("tajo", 0.2)
			for q: Dictionary in _pin:
				if q["par"] != (_fase - 1) / 2: continue
				if absf(q["p"].x - g.pos.x) < 1.1 and absf(q["p"].y - g.pos.y) < 1.1: g.dano_suelo(15.0 * (1.0 + g.t / 900.0))
				for e in g.cerca(q["p"], 0.7): g.herir(e, 25.0 + 4.0 * g.niv, Vector2.ZERO, "punta")
	for q: Dictionary in _pin:
		var sube: bool = _fase in [1, 3] and q["par"] == (_fase - 1) / 2
		q["n"].position.y = move_toward(q["n"].position.y, 0.0 if sube else -1.6, d * (14.0 if sube else 5.0))

func _acertijo(d: float) -> void:
	_mue += d
	var k := int(_mue / 0.7) % 6
	for i in 4:
		var q: Dictionary = _bra[i]
		var luce: bool = q["ok"] or _va == 0 and k < 4 and _orden[k] == i and g.en.is_empty()
		q["l"].light_energy = move_toward(q["l"].light_energy, 4.0 if luce else 0.0, d * 18.0)
		q["n"].visible = luce
	if not g.en.is_empty(): return
	for i in 4:
		var q: Dictionary = _bra[i]
		if q["ok"] or q["p"].distance_to(g.pos) > 1.5: continue
		if _orden[_va] == i:
			q["ok"] = true; _va += 1
			g.sfx.play("campana", 0.05); g.fx(0, q["p"], 2.0, 0.4, Color("8fd8ff"))
			if _va == 4: _hecha("Los cuatro arden", "Se abre el paso"); return
		else:
			for o: Dictionary in _bra: o["ok"] = false
			_va = 0; _mue = 0.0
			g.sfx.play("estallido"); g.suceso.emit("Ese no era", "Vence a las que despiertan y vuelve a mirar")
			_suelta(5)
			return
