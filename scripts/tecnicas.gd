extends RefCounted
## 2.3: técnicas de hacha, mazo y arco, con animaciones de Veloren que no se usaban.
## Las cargadas sustituyen al golpe cargado de tu clase; los remates, al tercer golpe (o al tercer disparo).
## id -> [nombre, texto, familia, "c" cargada / "r" remate, animación (@ = según las manos), espera, dominio que pide]
const T := {
	"hendir": ["Hendidura", "Saltas y abres una zanja de seis metros. Hace sangrar.", "hacha", "c", "hendir2", 6.0, 1],
	"fiera": ["Arremetida fiera", "Tres pasos, tres tajos. Nada te toca mientras avanzas.", "hacha", "c", "fiera2", 6.0, 2],
	"marea": ["Marea alta", "Arrastras hacia ti lo que hay cerca y lo despides de un tajo.", "hacha", "c", "marea2", 7.0, 3],
	"berserk": ["Rabia", "8 s pegando un 50 % más y un 25 % antes, pero recibes un 15 % más.", "hacha", "c", "berserk2", 15.0, 4],
	"ejecuta": ["Ejecución", "A una sola: el triple si le queda poca vida. Si cae, la recuperas al momento.", "hacha", "c", "ejecuta2", 7.0, 6],
	"lacera": ["Laceración", "Heridas hondas alrededor. Te curas por cada una que sangre.", "hacha", "c", "lacera2", 8.0, 8],
	"brutal": ["Vuelo brutal", "El remate da la vuelta entera y las lanza lejos.", "hacha", "r", "brutal2", 0.0, 2],
	"rastrillo": ["Rastrillo", "El remate abre heridas que sangran el doble.", "hacha", "r", "rastrillo2", 0.0, 5],
	"craneo": ["Cabezazo", "El remate aturde un segundo.", "hacha", "r", "craneo2", 0.0, 7],
	"triple": ["Triple tajo", "El remate son tres golpes seguidos.", "hacha", "r", "hacha_c2", 0.0, 9],
	"brecha": ["Brecha", "Un golpe enorme a una sola. Todo le duele más durante 6 s.", "mazo", "c", "brecha@", 6.0, 1],
	"terremoto": ["Terremoto", "Tres ondas que crecen a tu alrededor y aturden.", "mazo", "c", "terremoto2", 7.5, 2],
	"juicio": ["Juicio", "Caes desde el aire sobre la más cercana y todo tiembla.", "mazo", "c", "juicio2", 7.0, 3],
	"sismo": ["Línea sísmica", "El suelo revienta en línea durante nueve metros.", "mazo", "c", "sismo2", 6.5, 4],
	"tempestad": ["Tempestad de hierro", "Seis mazazos seguidos sin dejar de andar.", "mazo", "c", "tempestad2", 8.0, 6],
	"tenaz": ["Tenacidad", "6 s recibiendo la mitad. A quien te pega le devuelves el golpe.", "mazo", "c", "tenaz@", 16.0, 8],
	"vigor": ["Golpe vigoroso", "El remate te devuelve aguante y adelanta el golpe cargado.", "mazo", "r", "vigor2", 0.0, 2],
	"pulmon": ["Al pecho", "El remate las deja sin aire: van lentas 3 s.", "mazo", "r", "pulmon@", 0.0, 5],
	"yelmo": ["Rompeyelmos", "El remate pega un 60 % más a jefes, veteranas y duras.", "mazo", "r", "yelmo@", 0.0, 7],
	"clavar": ["Clavar", "El remate las deja clavadas en el suelo 1,5 s.", "mazo", "r", "clavo@", 0.0, 9],
	"estaca": ["Estaca de espino", "Una flecha que, al dar, llena el suelo de espinos y sujeta.", "arco", "c", "estaca2", 6.0, 1],
	"ignea": ["Flecha ígnea", "Estalla al dar y deja fuego en el suelo.", "arco", "c", "flechon2", 6.0, 2],
	"helada": ["Flecha helada", "Estalla en frío y congela lo que alcanza.", "arco", "c", "flechon2", 7.0, 3],
	"agil": ["Punto de apoyo", "Saltas hacia atrás y disparas un 60 % más rápido durante 5 s.", "arco", "c", "agil2", 11.0, 4],
	"trueno": ["Flecha del trueno", "El rayo salta hasta ocho veces de una a otra.", "arco", "c", "pesada2", 7.0, 6],
	"descarga": ["Descarga", "Durante 4 s llueven flechas sobre el sitio donde había más.", "arco", "c", "lluvia2", 9.0, 8],
	"corazon": ["Directo al corazón", "Una flecha enorme que lo atraviesa todo. Siempre es crítico.", "arco", "c", "pesada2", 7.0, 9],
	"andanada": ["Andanada", "Cada tercer disparo suelta tres flechas más.", "arco", "r", "salva2", 0.0, 2],
	"septica": ["Flecha séptica", "Cada tercer disparo envenena y contagia a las de al lado.", "arco", "r", "flecha2", 0.0, 5],
	"halcon": ["Vuelo de halcón", "Cada tercer disparo atraviesa todo y pega un 50 % más.", "arco", "r", "flechon2", 0.0, 7]}
const FAM := {"hacha": "Hacha", "mazo": "Mazo", "arco": "Arco"}
const TOPE := 10

# ---------- Datos: dominio y lo elegido ----------
static func de(d: Dictionary) -> Dictionary:
	if not d.get("tec") is Dictionary: d["tec"] = {}
	for k: String in ["xp", "c", "r"]: if not d["tec"].get(k) is Dictionary: d["tec"][k] = {}
	return d["tec"]
static func pide(n: int) -> int: return 60 * (n - 1) * (n - 1)          # bajas en total para llegar a n
static func nivel(d: Dictionary, f: String) -> int:
	var x := int(de(d)["xp"].get(f, 0)); var n := 1
	while n < TOPE and x >= pide(n + 1): n += 1
	return n
static func abierta(d: Dictionary, id: String) -> bool: return nivel(d, T[id][2]) >= int(T[id][6])
static func elige(d: Dictionary, cl: String, f: String, tipo: String, id: String) -> void:
	de(d)[tipo][cl + "." + f] = id
static func puesta(d: Dictionary, cl: String, f: String, tipo: String) -> String:
	var id := str(de(d)[tipo].get(cl + "." + f, ""))
	return id if T.has(id) and T[id][2] == f and T[id][3] == tipo else ""
## Familias que lleva encima, primero el arco si lo hay
static func lleva(eq: Dictionary) -> Array:
	var l := []
	if eq.get("arco") != null: l.append("arco")
	if eq.get("arma") != null and Items.fam(eq["arma"]) in ["hacha", "mazo"]: l.append(Items.fam(eq["arma"]))
	return l

# ---------- En la partida ----------
var g
var c := ""                  # cargada puesta
var r := ""                  # remate del arma
var ra := ""                 # remate del arco
var rabia := 0.0
var tenaz := 0.0
var agil := 0.0
var _n := 0                  # disparos
var _cola := []              # lo que falta de un golpe largo: [segundos, qué]
var _fam := []
func _init(juego) -> void: g = juego

func pon() -> void:                # al equiparse
	c = ""; r = ""; ra = ""; _fam = lleva(g.eq)
	var d: Dictionary = g.datos if g.prest.is_empty() or g.prest.has("mio") and not g.prest.has("tec") else g.prest
	for f: String in _fam:
		if c == "": c = puesta(d, g.cl, f, "c")
		if f == "arco": ra = puesta(d, g.cl, f, "r")
		else: r = puesta(d, g.cl, f, "r")
	if g.prest.is_empty():
		for q: String in ["c", "r", "ra"]: if get(q) != "" and not abierta(g.datos, get(q)): set(q, "")
	if c != "": g.hero.poder_c = clip(c)
func clip(id: String) -> String:
	var k: String = T[id][4]
	return k.replace("@", "1" if g.hero.postura.ends_with("1") else "2")
func espera() -> float: return float(T[c][5]) if c != "" else 0.0
func dano() -> float: return 1.5 if rabia > 0.0 else 1.0
func recibe() -> float: return (1.15 if rabia > 0.0 else 1.0) * (0.5 if tenaz > 0.0 else 1.0)
func ritmo(arco := false) -> float: return (1.0 / 1.25 if rabia > 0.0 else 1.0) * (1.0 / 1.6 if arco and agil > 0.0 else 1.0)

## Cada baja con el arma en la mano suma dominio
func baja() -> void:
	if g.demo or not g.prest.is_empty() or _fam.is_empty(): return
	for f: String in _fam:
		var a := nivel(g.datos, f); var x: Dictionary = de(g.datos)["xp"]; x[f] = int(x.get(f, 0)) + 1
		var b := nivel(g.datos, f)
		if b > a:
			var nu := T.keys().filter(func(k): return T[k][2] == f and int(T[k][6]) == b)
			g.sfx.play("nivel"); g.suceso.emit("Dominio de %s: %d" % [FAM[f].to_lower(), b], "Técnica nueva: %s. Ponla en Equipo" % T[nu[0]][0] if not nu.is_empty() else "Tus técnicas pegan un poco más")
			Logros.maximo(g.datos, "dominio", b)

func _luego(s: float, f: Callable) -> void: _cola.append([s, f])
func tick(d: float) -> void:
	rabia = maxf(0.0, rabia - d); tenaz = maxf(0.0, tenaz - d); agil = maxf(0.0, agil - d)
	if _cola.is_empty(): return
	var l := _cola; _cola = []
	for q: Array in l:
		q[0] -= d
		if q[0] > 0.0: _cola.append(q)
		elif not g.acabado: g.fte = "poder"; g.cargado = true; q[1].call(); g.cargado = false

func _fx(m: int, p: Vector2, rad: float, s: float, col: String, dir := Vector2.UP, y := 0.12) -> void: g.fx(m, p, rad, s, Color(col), atan2(-dir.x, -dir.y), y)
func _anda(v: Vector2) -> void: g.pos = g.obs.fuera(g.world.push_out(g.pos + v, 0.4), 0.35)
func _linea(a: Vector2, b: Vector2, an: float) -> Array: return g.en.filter(func(e): return e.hp > 0.0 and Geometry2D.get_closest_point_to_segment(e.p, a, b).distance_to(e.p) < an + e.r)
func _echa(p: Dictionary) -> void:
	var q := {"f": "poder", "p": g.pos, "vida": 0.9, "bus": null, "pasa": 0, "hit": {}, "arco": true, "car": true}
	q.merge(p, true); g.proys.append(q)

## Suelta la cargada. x: daño base del golpe cargado
func lanza(x: float, dir: Vector2) -> void:
	x *= 1.0 + 0.02 * (nivel(g.datos, T[c][2]) - 1 if g.prest.is_empty() else 0)
	var pos: Vector2 = g.pos; var ar: float = g.m_area(); var ob = g.mas_cerca(pos, 9.0)
	var arco: bool = T[c][2] == "arco"
	if arco: x *= Items.mult(g.eq["arco"]) / Items.mult(g.eq["arma"]) * (1.0 + g.bono("dmg_arco")) / (1.0 + g.bono("dmg_arma"))
	g.hero.lanza_clip(clip(c), dir, {"tempestad": 1.5, "fiera": 0.75}.get(c, 0.8), arco, 0.7 if c in ["fiera", "tempestad"] else 0.85)
	match c:
		"hendir":
			g.sfx.play("tajo"); g.sfx.play("pisoton"); _anda(dir * 1.6); g.inv = maxf(g.inv, 0.3)
			var a: Vector2 = g.pos; var b: Vector2 = a + dir * 6.0
			for i in 6: _fx(0, a + dir * (0.8 + i), 1.1, 0.4, "ffb48a"); g.ef.polvo(a + dir * (0.8 + i), 0.6, 4)
			for i in 3: g._brota("roca", a + dir * (1.4 + i * 1.9), 0.8)
			for e in _linea(a, b, 1.2): g._sangra(e, x * 0.09, 5.0); g._toque(e, x * 1.05, dir * 3.0, "arma")
		"fiera":
			for i in 3:
				_luego(0.05 + 0.2 * i, func():
					var a: Vector2 = g.pos; _anda(dir * 2.1); g.inv = maxf(g.inv, 0.3); g.sfx.play("tajo", 0.05)
					_fx(1, g.pos, 3.0, 0.25, "ffd0a0", dir.rotated(0.3 * (i - 1)), 0.7)
					for e in _linea(a, g.pos + dir * 1.6, 1.7): g._toque(e, x * 0.48, dir * 2.0, "arma"))
		"marea":
			g.sfx.play("esquiva"); _fx(3, pos, 6.0 * ar, 0.35, "8fc8e0")
			for e in g.cerca(pos, 6.0 * ar): e.kb += (pos - e.p).limit_length(4.5) * 4.0; e.lento = maxf(e.lento, 0.6)
			_luego(0.38, func():
				g.sfx.play("tajo"); g.sac = maxf(g.sac, 0.25); _fx(0, g.pos, 3.8 * ar, 0.35, "bfe8ff", dir, 0.7)
				for e in g.cerca(g.pos, 3.7 * ar): g._toque(e, x * 1.05, (e.p - g.pos).normalized() * 14.0, "arma"))
		"berserk":
			rabia = 8.0; g.sfx.play("jefe"); _fx(0, pos, 4.0, 0.6, "ff5a4a"); g.ef.echa("ENRAGED", pos, 26, 0.7, 1.2, 0.6, Vector3(0, 1.0, 0), 0.5)
			for e in g.cerca(pos, 3.8): e.kb += (e.p - pos).normalized() * 8.0; g._aturde(e, 0.4)
		"ejecuta":
			g.sfx.play("tajo"); g.sfx.play("pisoton")
			if ob == null: return
			if ob.p.distance_to(pos) > 2.4: _anda((ob.p - pos).limit_length(minf(4.0, ob.p.distance_to(pos) - 1.6)))
			_fx(1, ob.p, 2.4, 0.4, "ff6a5a", dir, 0.8); g.ef.echa("BLOOD", ob.p, 14, 0.6, 0.4, 0.6, Vector3(0, 1.0, 0), 0.6)
			var poca: bool = ob.hp < ob.mhp * 0.35 if ob.mhp > 0.0 else false
			g._toque(ob, x * (3.6 if poca else 2.1), dir * 4.0, "arma")
			if ob.hp <= 0.0: g.pcd = 0.0; g.numero.emit(g.hero.position + Vector3(0, 2.4, 0), "¡Otra!", Color("ffd36b"))
		"lacera":
			g.sfx.play("tajo"); _fx(0, pos, 3.9 * ar, 0.35, "ff8a7a", dir, 0.7); var n := 0
			for e in g.cerca(pos, 3.8 * ar): g._sangra(e, x * 0.16, 6.0); g._toque(e, x * 0.55, (e.p - pos).normalized() * 3.0, "arma"); n += 1
			if n > 0: g.curar(minf(g.mhp * 0.12, g.mhp * 0.012 * n))
		"brecha":
			g.sfx.play("pisoton"); g.sac = maxf(g.sac, 0.3)
			if ob == null: return
			if ob.p.distance_to(pos) > 2.4: _anda((ob.p - pos).limit_length(minf(3.0, ob.p.distance_to(pos) - 1.6)))
			_fx(0, ob.p, 2.4, 0.4, "ffe0a0"); ob.mar = 6.0; g._aturde(ob, 1.4); g._toque(ob, x * 2.4, dir * 5.0, "arma")
			for e in g.cerca(ob.p, 2.2): if e != ob: g._toque(e, x * 0.6, (e.p - ob.p).normalized() * 6.0, "arma")
		"terremoto":
			for i in 3:
				_luego(0.05 + 0.3 * i, func():
					var ra_: float = (2.6 + 1.5 * i) * ar; g.sfx.play("pisoton", 0.05); g.sac = maxf(g.sac, 0.22); _fx(0, g.pos, ra_, 0.4, "e8c890"); g.ef.polvo(g.pos, ra_ * 0.8, 14)
					for e in g.cerca(g.pos, ra_): g._aturde(e, 0.7); g._toque(e, x * 0.36, (e.p - g.pos).normalized() * 3.0, "arma"))
		"juicio":
			var a: Vector2 = ob.p if ob != null else pos + dir * 3.0
			g.inv = maxf(g.inv, 0.7); g.alto = maxf(g.alto, 0.4); g.vy = 6.0
			for i in 5: _luego(0.05 * i, func(): _anda((a - g.pos) * 0.38))
			_luego(0.4, func():
				g.alto = 0.0; g.vy = 0.0; g.sfx.play("pisoton"); g.sfx.play("campana"); g.sac = maxf(g.sac, 0.45)
				_fx(0, g.pos, 4.0 * ar, 0.45, "fff0b0"); g.ef.estallido(g.pos, 3.0, "luz"); g._brota("roca", g.pos + dir, 1.0)
				for e in g.cerca(g.pos, 3.8 * ar): g._aturde(e, 1.0); g._toque(e, x * 1.15, (e.p - g.pos).normalized() * 9.0, "arma"))
		"sismo":
			g.sfx.play("pisoton"); var ya := {}
			for i in 7:
				_luego(0.05 + 0.07 * i, func():
					var p: Vector2 = pos + dir * (1.2 + 1.3 * i); g._brota("roca", p, 1.0); _fx(0, p, 1.6 * ar, 0.3, "e8c890"); g.sac = maxf(g.sac, 0.12); g.sfx.play("piedra", 0.05)
					for e in g.cerca(p, 1.6 * ar): if not ya.has(e): ya[e] = 1; g._aturde(e, 0.9); g._toque(e, x * 1.1, dir.orthogonal() * 4.0, "arma"))
		"tempestad":
			for i in 6:
				_luego(0.1 + 0.22 * i, func():
					var v := dir.rotated(TAU * i / 6.0 * 2.0); var p: Vector2 = g.pos + v * 1.2; g.sfx.play("golpe", 0.02); _fx(0, p, 2.7 * ar, 0.25, "cfd6e2"); g.sac = maxf(g.sac, 0.08)
					for e in g.cerca(p, 2.6 * ar): g._toque(e, x * 0.31, (e.p - g.pos).normalized() * 3.0, "arma"))
		"tenaz":
			tenaz = 6.0; g.sfx.play("campana"); _fx(0, pos, 3.2, 0.6, "8fb8ff"); g.ef.echa("ENERGY_BUFFING", pos, 20, 0.9, 0.8, 0.3, Vector3(0, 1.2, 0), 0.3)
		"estaca": g.sfx.play("disparo"); _echa({"v": dir * 19.0, "d": x * 0.9, "g": 1.4, "tec": self, "tq": "estaca", "tx": x})
		"ignea": g.sfx.play("disparo"); _echa({"v": dir * 18.0, "d": x * 0.6, "bola": 2.7 * ar, "fuego": x * 0.08, "ar": true})
		"helada": g.sfx.play("disparo"); _echa({"v": dir * 18.0, "d": x * 0.5, "tec": self, "tq": "helada", "tx": x})
		"agil":
			agil = 5.0; g.sfx.play("esquiva"); g.esq = 0.24; g.esq_dir = -dir; g.inv = maxf(g.inv, 0.4); g.ef.voltereta(pos)
			for i in 3: _echa({"v": dir.rotated((i - 1) * 0.16) * 20.0, "d": x * 0.5, "pasa": 2})
		"trueno": g.sfx.play("disparo"); _echa({"v": dir * 24.0, "d": x * 0.8, "tec": self, "tq": "trueno", "tx": x})
		"descarga":
			var me := pos + dir * 5.0; var mk := -1
			for e in g.cerca(pos, 10.0): var n: int = g.cerca(e.p, 3.2).size(); if n > mk: mk = n; me = e.p
			g.sfx.play("disparo"); _fx(3, me, 3.6 * ar, 4.0, "8fe6ff")
			for i in 20:
				_luego(0.3 + 0.19 * i, func():
					var p: Vector2 = me + Vector2.from_angle(randf() * TAU) * sqrt(randf()) * 2.8 * ar
					_fx(0, p, 1.7, 0.25, "bfefff"); if i % 3 == 0: g.sfx.play("disparo", 0.05)
					for e in g.cerca(p, 1.6): e.lento = maxf(e.lento, 0.5); g._toque(e, x * 0.19, Vector2.ZERO, "arco"))
		"corazon": g.sfx.play("disparo"); g.sfx.play("pesado"); g.sac = maxf(g.sac, 0.25); _echa({"v": dir * 27.0, "d": x * 1.3, "pasa": 99, "g": 2.2, "crit": true})

## Donde da la flecha especial
func impacta(q: Dictionary) -> void:
	var p: Vector2 = q["p"]; var x: float = q["tx"]; var ar: float = g.m_area()
	g.fte = "poder"
	match q["tq"]:
		"estaca":
			g.sfx.play("piedra"); _fx(0, p, 3.0 * ar, 0.4, "a8d070"); g._brota("zarza", p, 2.4 * ar, 3.0)
			g._suelo(p, 2.7 * ar, 4.0, x * 0.13, "zarza", Color("7fc46a"))
			for e in g.cerca(p, 2.8 * ar): e.rai = maxf(e.rai, 2.2); g.herir(e, x * 0.35, Vector2.ZERO, "punta")
		"helada":
			g.sfx.play("cristal" if g.sfx.cache.has("cristal") else "fulgor"); _fx(0, p, 3.2 * ar, 0.45, "9fd8ff"); g.ef.estallido(p, 2.6, "hielo"); g._brota("hielo", p, 1.4, 0.8)
			for e in g.cerca(p, 3.1 * ar): g._congela(e, 1.2); g.herir(e, x * 0.85, Vector2.ZERO, "hielo")
		"trueno":
			g.sfx.play("estallido"); var ya := {}; var a := p; var k := 1.0
			for i in 8:
				var e = g.mas_cerca(a, 5.5, ya)
				if e == null: break
				ya[e] = 1; k *= 0.92; g.ef.echa("ELECTRIC_SPARKS", e.p, 5, 0.4, 0.3, 0.8); _fx(0, e.p, 1.2, 0.3, "fff27a", Vector2.UP, 0.7)
				for j in 4: _fx(0, a.lerp(e.p, (j + 1) / 5.0), 0.35, 0.25, "fff8b0", Vector2.UP, 0.9)
				g._aturde(e, 0.4); g.herir(e, x * 0.82 * k, Vector2.ZERO, "rayo"); a = e.p
		"septica":
			_fx(0, p, 2.0, 0.35, "a8e070"); g.ef.echa("POISON", p, 8, 0.8, 0.8, 0.4, Vector3(0, 0.7, 0), 0.4)
			for e in g.cerca(p, 2.0): g._envenena(e, x * 0.22, 4.0)

## Remate: animación y lo que añade
func clip_remate(k: String) -> String: return clip(r) if r != "" else k
func arco_remate(arco: float) -> float: return -2.0 if r == "brutal" else arco
func remata(e, x: float, dir: Vector2) -> float:          # por cada una que alcanza el remate; devuelve el daño
	match r:
		"brutal": e.kb += dir * 9.0
		"rastrillo": g._sangra(e, 4.0 + 0.5 * g.niv + x * 0.1, 5.0)
		"craneo": g._aturde(e, 1.0)
		"pulmon": e.lento = maxf(e.lento, 3.0); e.kb += dir * 4.0
		"yelmo": if e.esc > 1.3 or e.b.has("jefe") or e.b.has("menor") or e.b["papel"] in ["duro", "mole"]: return x * 1.6
		"clavar": e.rai = maxf(e.rai, 1.5)
	return x
func tras_remate(dir: Vector2, rad: float, n: int, x: float, fam: String) -> void:
	if r == "vigor": g.agu = minf(100.0, g.agu + 18.0); g.pcd = maxf(0.0, g.pcd - 0.7)
	elif r == "triple":
		for i in 2: _cola.append([0.13 * (i + 1), func(): g.cargado = false; g.fte = "arma"; g._pega(dir.rotated(0.25 * (1 - 2 * i)), rad, n, x * 0.4, false, fam)])
## Disparo normal: el tercero lleva la técnica
func tercero() -> String:
	if ra == "": return ""
	_n += 1
	return ra if _n % 3 == 0 else ""
