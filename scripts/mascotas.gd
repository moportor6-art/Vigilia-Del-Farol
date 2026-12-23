extends RefCounted
## Mascotas: se hacen amigas durante la noche, te siguen, ayudan y suben de nivel. (Sin class_name.)

## id -> nombre, zona donde aparece ("" = todas), texto, bonos, habilidad, escala
const M := {
	"gato": ["Hollín", "", "Araña a la criatura más cercana. +3 % de críticos.", {"crit": 0.03}, "muerde", 1.0],
	"zorro": ["Rescoldo", "bosque", "Trae las ascuas de lejos.", {"xp": 0.04}, "recoge", 1.0],
	"ardilla": ["Bellota", "bosque", "Encuentra materiales.", {"vel": 0.02}, "excava", 1.15],
	"erizo": ["Pincho", "bosque", "Se mete en el tumulto y hace sangrar.", {"red": 0.02}, "sangra", 0.9],
	"rana": ["Charco", "marjal", "Escupe veneno.", {"veneno": 1.0}, "veneno", 0.8],
	"tortuga": ["Musgosa", "marjal", "Para un golpe cada poco.", {"hp": 15.0}, "escudo", 0.9],
	"caracol": ["Babas", "marjal", "Deja un rastro que frena y envenena.", {"hp": 8.0}, "rastro", 0.9],
	"perro": ["Duna", "dunas", "Muerde fuerte y sin descanso.", {"dmg_arma": 0.04}, "muerde2", 1.0],
	"corredor": ["Zancas", "dunas", "Te contagia la prisa.", {"vel": 0.06}, "muerde", 0.55],
	"conejo": ["Copo", "cumbre", "Trae ascuas y suerte.", {"evita": 0.03}, "recoge", 1.1],
	"buho": ["Vigilante", "cumbre", "Marca a la más peligrosa: recibe más daño.", {"crit": 0.04}, "marca", 0.7],
	"oso": ["Avalancha", "cumbre", "Ruge y aturde.", {"hp": 20.0}, "ruge", 0.55],
	"quokka": ["Risueña", "galerias", "Encuentra materiales, y a veces gemas.", {"xp": 0.05}, "excava", 1.0],
	"murcielago": ["Eco", "galerias", "Cada baja suya te cura.", {"sangre": 0.05}, "chupa", 0.6],
	"ajolote": ["Branquia", "costa", "Te cura cada pocos segundos.", {"hp": 10.0}, "cura", 1.2],
	"cangrejo": ["Pinza", "costa", "Pellizca y sujeta.", {"red": 0.03}, "sujeta", 0.7],
	"gecko": ["Verdín", "selva", "Escupe veneno a lo lejos.", {"evita": 0.02, "veneno": 0.8}, "veneno", 0.8],
	"salamandra": ["Yesca", "quemada", "Quema a tu alrededor.", {"quema": 0.8}, "arde", 0.8],
	"aguila": ["Ráfaga", "cielo", "Marca a la más peligrosa.", {"vel": 0.04, "crit": 0.02}, "marca", 0.8],
	"tortugon": ["Coraza", "fondo", "Para un golpe cada poco.", {"red": 0.04}, "escudo", 0.55],
	"polilla": ["Candil", "", "Lanza chispas de luz.", {"ulti": 0.08}, "luz", 0.6],
	"fenix": ["Aurora", "alba", "Quema a tu alrededor. Solo llega a quien ve el alba tres veces.", {"quema": 1.5, "ulti": 0.1}, "arde", 0.16],
}
const TOPE := 20

## Colores de las crías: nombre, tinte, fuerza, peso
const COL := [["Natural", "ffffff", 0.0, 34.0], ["Crema", "f0dcb8", 0.7, 20.0], ["Ceniza", "8a90a0", 0.75, 16.0], ["Jade", "4fc48a", 0.7, 10.0], ["Azul", "4f8af0", 0.7, 8.0], ["Escarlata", "e0403a", 0.7, 6.0], ["Dorado", "ffc23a", 0.8, 4.0], ["Lunar", "c8b0ff", 0.85, 2.0]]
static func lin(d: Dictionary, id: String) -> Dictionary:
	var m := de(d)
	if not m.get("lin") is Dictionary: m["lin"] = {}
	return m["lin"].get(id, {"g": 0, "col": 0, "cols": [0], "bo": {}})
## Dos de nivel 5 hacen un huevo; nace tras dos noches de tres minutos o más
static func puede_criar(d: Dictionary, a: String, b: String) -> String:
	var m := de(d)
	if m.get("huevo") is Dictionary: return "Ya hay un huevo en el nido"
	if a == "" or b == "" or a == b: return "Elige dos mascotas distintas"
	if nivel(d, a)[0] < 5 or nivel(d, b)[0] < 5: return "Las dos necesitan nivel 5"
	if int(lin(d, a)["g"]) >= 5: return "%s ya es de quinta generación" % M[a][0]
	if int(d["cera"]) < 80: return "Hacen falta 80 de cera"
	return ""
static func cria(d: Dictionary, a: String, b: String) -> void:
	d["cera"] = int(d["cera"]) - 80
	de(d)["huevo"] = {"a": a, "b": b, "n": 2}
static func noche(d: Dictionary) -> String:
	var m := de(d)
	if not m.get("huevo") is Dictionary: return ""
	var h: Dictionary = m["huevo"]
	h["n"] = int(h["n"]) - 1
	if int(h["n"]) > 0: return "El huevo se mueve: nace la próxima noche"
	m.erase("huevo")
	return nace(d, h["a"], h["b"])
static func nace(d: Dictionary, a: String, b: String) -> String:
	var l: Dictionary = lin(d, a).duplicate(true)
	l["g"] = int(l["g"]) + 1
	var x := randf() * 100.0; var c := 0
	for i in COL.size():
		x -= COL[i][3]
		if x <= 0.0: c = i; break
	l["col"] = c
	var cs: Array = l["cols"].map(func(q): return int(q))
	if not c in cs: cs.append(c)
	l["cols"] = cs
	var k: String = M[b][3].keys().pick_random()
	l["bo"][k] = maxf(float(l["bo"].get(k, 0.0)), 0.0) + float(M[b][3][k]) * 0.4
	de(d)["lin"][a] = l
	Logros.suma(d, "crias")
	return "Nace la cría de %s: color %s, generación %d" % [M[a][0], COL[c][0].to_lower(), l["g"]]
static func tinte(d: Dictionary, id: String) -> Dictionary:
	var c := int(lin(d, id)["col"])
	var q := Art.rgb(COL[c][1])
	return {"tinte": Vector3(q.r, q.g, q.b), "tine": COL[c][2]} if c > 0 else {}

static func de(d: Dictionary) -> Dictionary:
	if not d.get("masc") is Dictionary: d["masc"] = {"mias": {"gato": 0}, "va": "gato"}
	return d["masc"]
static func pide(n: int) -> int: return 30 + 22 * n
static func nivel(d: Dictionary, id: String) -> Array:
	var x := int(de(d)["mias"].get(id, 0))
	var n := 1
	while n < TOPE and x >= pide(n): x -= pide(n); n += 1
	return [n, x, pide(n)]
static func suma(d: Dictionary, bo: Dictionary) -> void:
	var id: String = de(d)["va"]
	if not M.has(id): return
	var li := lin(d, id)
	var k: float = 1.0 + 0.07 * (nivel(d, id)[0] - 1) + 0.12 * int(li["g"])
	for b: String in li["bo"]: bo[b] = float(bo.get(b, 0.0)) + float(li["bo"][b])
	for b: String in M[id][3]: bo[b] = float(bo.get(b, 0.0)) + float(M[id][3][b]) * k

# ---------- En la noche ----------
var g
var id := ""
var niv := 1
var p := Vector2.ZERO
var rot := 0.0
var ph := 0.0
var cam := 0.0
var mm: MultiMesh
var zan := 1.0
var cd := 1.0
var gesto := 0.0
var yy := 0.0
var salvaje := {}          # la que se puede hacer amiga: {id, p, q, mm, l}
var _cuando := 0.0
var _ras := Vector2.ZERO

func _init(juego) -> void:
	g = juego
	_cuando = randf_range(90.0, 240.0)
	pon(de(g.datos)["va"])

func _hace(cual: String) -> Array:
	var me: ArrayMesh = Art.archivo(cual)
	var pa: Dictionary = preload("res://scripts/marcha.gd").de(cual)
	pa.merge(tinte(g.datos, cual), true)
	var m: MultiMesh = g._mm(me, Art.mat(Art.SH_BODY, pa), 1, true)
	m.visible_instance_count = 1
	return [m, preload("res://scripts/marcha.gd").paso_real(cual, 4.0)]

func pon(cual: String) -> void:
	id = cual if M.has(cual) else ""
	if id == "": return
	niv = nivel(g.datos, id)[0]
	var q := _hace(id)
	mm = q[0]; zan = q[1]
	p = g.pos + Vector2(1.2, 0.8)

func tick(d: float) -> void:
	_salvaje(d)
	if id == "": return
	var es: float = M[id][5]
	var meta: Vector2 = g.pos + Vector2(-g.mira.y, g.mira.x) * 1.3 - g.mira * 0.8
	var o = null
	var hab: String = M[id][4]
	if hab in ["muerde", "muerde2", "sangra", "sujeta", "chupa"]:
		o = g.mas_cerca(g.pos, 5.5)
		if o != null: meta = o.p - (o.p - p).normalized() * (o.r + 0.5)
	var v := meta - p
	var l := v.length()
	if l > 16.0: p = meta; l = 0.0
	var vel := clampf(l * 3.0, 0.0, 8.5)
	if l > 0.25: p += v / l * minf(l, vel * d); rot = lerp_angle(rot, atan2(-v.x, -v.y), minf(1.0, d * 9.0))
	cam = move_toward(cam, clampf(vel / 4.0, 0.0, 1.0) if l > 0.25 else 0.0, d * 5.0)
	ph += zan / es * vel * d if l > 0.25 else 0.0
	if g.fichas.get(id, {}).has("vuela") or id in ["buho", "polilla", "murcielago", "fenix", "aguila"]: ph += 9.0 * d; cam = 1.0
	if gesto > 0.0: gesto = gesto + d * 3.5 if gesto < 2.9 else 0.0
	yy = move_toward(yy, maxf(-0.3, g.world.y(p)), d * 9.0)
	mm.set_instance_transform(0, Transform3D(Basis(Vector3.UP, rot).scaled(Vector3.ONE * es), Vector3(p.x, yy, p.y)))
	mm.set_instance_custom_data(0, Color(ph, 0.0, cam, gesto))
	cd -= d
	if hab == "recoge":
		for q: Array in g.orbes: if q[0].distance_to(g.pos) < 6.0 + 0.25 * niv: q[2] = maxf(q[2], 1.0)
	elif hab == "rastro" and p.distance_to(_ras) > 1.6:
		_ras = p
		g._suelo(p, 1.1, 3.0, (2.0 + 0.6 * niv) * g.m_dmg(), "humo", Color("8fd060"))
	if cd > 0.0 or g.acabado: return
	var x: float = (9.0 + 2.2 * niv + 0.9 * g.niv) * g.m_dmg() * (1.0 + 0.12 * int(lin(g.datos, id)["g"]))
	match hab:
		"muerde", "muerde2", "sangra", "sujeta", "chupa":
			if o == null or o.p.distance_to(p) > o.r + 1.1: cd = 0.1; return
			cd = 0.55 if hab == "muerde2" else 0.9; gesto = 1.0
			g.fx(1, p, 1.2, 0.18, Color("fff0c8"), rot, 0.6)
			if hab == "sangra": for e in g.cerca(p, 1.4): g._sangra(e, 3.0 + 0.5 * niv, 3.0); g.herir(e, x * 0.6, Vector2.ZERO, "punta")
			else: g.herir(o, x, (o.p - p).normalized() * 2.0, "corte")
			if hab == "sujeta": o.rai = maxf(o.rai, 1.2)
			if hab == "chupa": g.hp = minf(g.mhp, g.hp + 0.4 + 0.08 * niv)
		"veneno", "luz":
			var e = g.mas_cerca(p, 8.0)
			if e == null: cd = 0.3; return
			cd = 1.1; gesto = 1.0
			g.proys.append({"f": g.fte, "p": p, "v": (e.p - p).normalized() * 12.0, "d": x, "vida": 0.9, "bus": e if hab == "luz" else null, "pasa": 1, "hit": {}, "tp": "veneno" if hab == "veneno" else "luz", "ti": hab, "g": 0.9, "ar": true})
			if hab == "veneno": g._envenena(e, 3.0 + 0.6 * niv, 3.0)
		"cura":
			cd = maxf(4.0, 9.0 - 0.2 * niv); gesto = 1.0
			g.hp = minf(g.mhp, g.hp + 4.0 + 0.7 * niv); g.fx(0, g.pos, 1.6, 0.4, Color("ff9fc0"))
		"escudo":
			if g.roble > 0: cd = 1.0; return
			cd = maxf(12.0, 30.0 - 0.8 * niv); g.roble = 1; g.fx(0, g.pos, 1.8, 0.4, Color("8fd060"))
		"ruge":
			cd = maxf(7.0, 14.0 - 0.3 * niv); gesto = 1.0
			g.fx(0, p, 5.0, 0.5, Color("e8dcc8")); g.sfx.play("pisoton")
			for e in g.cerca(p, 4.8): g._aturde(e, 1.2); g.herir(e, x, (e.p - p).normalized() * 6.0, "impacto")
		"marca":
			cd = 4.0
			var me = null
			for e in g.cerca(g.pos, 10.0): if me == null or e.hp > me.hp: me = e
			if me != null: me.mar = 4.5; g.fx(0, me.p, 1.2, 0.3, Color.WHITE)
		"arde":
			cd = 1.4; gesto = 1.0
			g.fx(0, p, 3.4, 0.4, Color("ff9a50"))
			for e in g.cerca(p, 3.2): g._quema(e, 4.0 + niv, 3.0); g.herir(e, x * 0.6, Vector2.ZERO, "fuego")
		"excava":
			cd = maxf(16.0, 34.0 - 0.8 * niv); gesto = 1.0
			var C = g.Consumo
			var k: String = ["madera", "piedra", "hierba", "seta", "hierro", C.ZONA.get(g.zona, "gema"), "gema" if id == "quokka" else "hierba"].pick_random()
			C.mat(g.datos)[k] = int(C.mat(g.datos).get(k, 0)) + 1
			g.con_b.cogido[k] = int(g.con_b.cogido.get(k, 0)) + 1
			g.numero.emit(Vector3(p.x, 1.2, p.y), "+1 %s" % C.MAT[k][0], Color("ffe0a0"))
		_: cd = 1.0

## Una vez por noche asoma una criatura mansa: quédate a su lado y se viene contigo
func _salvaje(d: float) -> void:
	if salvaje.is_empty():
		_cuando -= d
		if _cuando > 0.0: return
		_cuando = 1e9
		var l := M.keys().filter(func(k): return not de(g.datos)["mias"].has(k) and (M[k][1] in ["", g.zona] or M[k][1] == "alba" and int(g.datos["cont"].get("alba", 0)) >= 3))
		if l.is_empty(): return
		var c: String = l.pick_random()
		var q := _hace(c)
		var la: Label3D = Label3D.new()
		la.billboard = BaseMaterial3D.BILLBOARD_ENABLED; la.no_depth_test = true
		la.font_size = 40; la.outline_size = 12; la.pixel_size = 0.007; la.modulate = Color("ffe0a0")
		g.add_child(la)
		var an: MeshInstance3D = g._disco(2, Color(1.0, 0.9, 0.5, 0.5), 2.2)
		g.add_child(an)
		salvaje = {"id": c, "p": g.world.push_out(g.pos + Vector2.from_angle(randf() * TAU) * 10.0, 0.8), "q": 0.0, "mm": q[0], "l": la, "an": an, "t": 50.0}
		g.aviso.emit("Una criatura mansa anda cerca")
		return
	if not salvaje.has("mm"): return
	var s := salvaje
	s["t"] -= d
	var dis: float = s["p"].distance_to(g.pos)
	s["q"] = clampf(s["q"] + (d / 2.4 if dis < 2.4 else -d * 0.3), 0.0, 1.0)
	var vv: Vector2 = g.pos - s["p"]
	s["mm"].set_instance_transform(0, Transform3D(Basis(Vector3.UP, atan2(-vv.x, -vv.y)).scaled(Vector3.ONE * M[s["id"]][5]), Vector3(s["p"].x, g.world.ras(s["p"]) + absf(sin(s["t"] * 5.0)) * 0.12, s["p"].y)))
	s["l"].position = Vector3(s["p"].x, 2.1 + g.world.ras(s["p"]), s["p"].y)
	s["l"].text = "%s\n%s" % [M[s["id"]][0], "%d %%" % int(s["q"] * 100) if s["q"] > 0.0 else "Quédate a su lado  (%d m)" % int(dis)]
	s["an"].position = Vector3(s["p"].x, 0.08 + g.world.ras(s["p"]), s["p"].y)
	if s["q"] >= 1.0 or s["t"] <= 0.0:
		if s["q"] >= 1.0:
			de(g.datos)["mias"][s["id"]] = 0
			g.cuenta("mascotas"); g.sfx.play("nivel"); g.fx(0, s["p"], 3.0, 0.6, Color("ffe0a0"))
			g.aviso.emit("%s se viene contigo" % M[s["id"]][0])
			if id == "" : pon(s["id"]); de(g.datos)["va"] = s["id"]
		s["mm"].visible_instance_count = 0
		s["l"].queue_free(); s["an"].queue_free()
		salvaje = {"fin": true}
