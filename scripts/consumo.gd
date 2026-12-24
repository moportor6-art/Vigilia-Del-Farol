extends RefCounted
## Materiales, recolección nocturna, consumibles y recetas. (Sin class_name: llega por el actualizador.)

const MAT := {
	"madera": ["Madera", "x_o_wood_wood"], "piedra": ["Piedra", "x_o_mineral_deposit_tin_1"], "hierro": ["Hierro", "x_o_mineral_deposit_iron_2"], "hierba": ["Hierbas", "x_o_flowers_flower_blue_1"], "seta": ["Setas", "x_o_mushrooms_mushroom_4"], "gema": ["Gemas", "x_o_mineral_gem_sapphire_2"],
	"savia": ["Savia de ceniza", "x_o_flowers_pyrebloom"], "lirio": ["Lirio de fango", "x_o_flowers_flower_purple_3"], "cobre": ["Cobre de duna", "x_o_mineral_deposit_copper_2"], "escarcha": ["Flor de escarcha", "x_o_flowers_snow_rose_3"], "cobalto": ["Cobalto hondo", "x_o_mineral_deposit_cobalt_2"], "perla": ["Lágrima de sal", "x_o_mineral_gem_topaz_2"], "esencia": ["Esencias de alba", "x_o_mineral_gem_amethyst_2"],
}
const ZONA := {"guarida": "cobalto", "capilla": "perla", "brasa": "cobre", "nido": "savia", "templo": "cobre", "castillo": "cobalto", "bosque": "savia", "marjal": "lirio", "dunas": "cobre", "cumbre": "escarcha", "galerias": "cobalto", "costa": "perla", "selva": "savia", "quemada": "cobre", "cielo": "gema", "fondo": "perla"}
const HERR := {"hacha": ["Hacha de tala", ["madera", "savia"]], "pico": ["Pico", ["piedra", "hierro", "gema", "cobre", "cobalto", "perla"]], "hoz": ["Hoz", ["hierba", "seta", "lirio", "escarcha"]]}

## Consumibles: nombre, texto, modelo, receta
const CONS := {
	"vida": ["Poción de vida", "Cura un 45 %.", "x_o_potion_potion_red", {"hierba": 3, "seta": 1}],
	"furia": ["Trago de furia", "20 s: +30 % de daño.", "x_o_fruit_apple", {"savia": 2, "seta": 2}],
	"piel": ["Ungüento de corteza", "20 s: recibes un 30 % menos.", "x_o_pumpkin_3", {"madera": 3, "hierba": 2}],
	"paso": ["Tónico de viento", "15 s: +30 % de velocidad.", "x_o_flowers_snow_forsythia_2", {"hierba": 4}],
	"bomba": ["Bomba de resina", "Estalla en un radio enorme.", "x_o_bomb_bomb", {"piedra": 3, "madera": 1}],
	"trampa": ["Trampa de púas", "Cinco cepos a tu alrededor.", "x_a_projectile_adlet_trap", {"hierro": 2, "madera": 2}],
	"totem": ["Tótem de brasa", "12 s: cura y quema a su alrededor.", "x_o_lantern_mine_lamp", {"madera": 2, "savia": 1, "hierro": 1}],
	"helada": ["Vial de escarcha", "Congela lo cercano.", "x_o_potion_potion_empty", {"escarcha": 2, "gema": 1}],
	"rayo": ["Pararrayos", "Moja y descarga rayos 6 s.", "x_o_lantern_seashell_lantern", {"perla": 2, "cobre": 1}],
	"iman": ["Cebo de luz", "Recoge todas las ascuas.", "x_o_mineral_gem_ruby_2", {"gema": 1, "seta": 1}],
	"segunda": ["Rescoldo guardado", "Si caes esta noche, vuelves con media vida.", "x_o_flowers_moonbell", {"gema": 3, "savia": 3, "lirio": 3}],
}
const TOPE := 9

static func mat(d: Dictionary) -> Dictionary:
	if not d.get("mat") is Dictionary: d["mat"] = {}
	return d["mat"]
static func bolsa(d: Dictionary) -> Dictionary:
	if not d.get("bolsa") is Dictionary: d["bolsa"] = {}
	return d["bolsa"]
static func herr(d: Dictionary, h: String) -> int:
	if not d.get("herr") is Dictionary: d["herr"] = {}
	return int(d["herr"].get(h, 1))
static func puede(d: Dictionary, r: Dictionary) -> bool:
	for k: String in r: if int(mat(d).get(k, 0)) < int(r[k]): return false
	return true
static func paga(d: Dictionary, r: Dictionary) -> void:
	for k: String in r: mat(d)[k] = int(mat(d)[k]) - int(r[k])
static func pide(r: Dictionary) -> String:
	var o := []
	for k: String in r: o.append("%d %s" % [r[k], MAT[k][0].to_lower().trim_suffix("s") if int(r[k]) == 1 else MAT[k][0].to_lower()])
	return ", ".join(o)
static func coste_herr(n: int) -> Dictionary: return {"madera": 6 * n, "hierro": 4 * n, "gema": maxi(0, 2 * n - 2)} if n > 1 else {"madera": 6, "hierro": 4}
## Forja: subir el poder de un objeto en 1. Cada vez cuesta más; el tope es 5 sobre lo mejor que llevas
static func coste_poder(it: Dictionary) -> Dictionary:
	var p := int(it["p"])
	return {"hierro": 2 + p / 2, "madera": 2 + p / 3, "gema": 1 + p / 6 + int(it["r"]) / 2}

# ---------- En la noche ----------
var g
var vetas: Array = []       # {n, p, m, v (vida), r}
var sel := ""
var furia := 0.0
var piel := 0.0
var paso_v := 0.0
var rayos := 0.0
var _c := 0.0
var _t := 1.0
var _g := 0.0
var cogido := {}

func _init(juego) -> void: g = juego

func tick(d: float) -> void:
	furia = maxf(0.0, furia - d); piel = maxf(0.0, piel - d); paso_v = maxf(0.0, paso_v - d)
	if rayos > 0.0:
		rayos -= d; _c -= d
		if _c <= 0.0:
			_c = 0.35
			var l: Array = g.cerca(g.pos, 8.0)
			if not l.is_empty():
				var e = l.pick_random()
				e.moj = 3.0
				g.fx(0, e.p, 1.3, 0.3, Color("fff27a"), 0.0, 0.7); g.sfx.play("disparo", 0.2)
				g.herir(e, (18.0 + 3.0 * g.niv) * g.m_dmg(), Vector2.ZERO, "rayo")
	_t -= d
	if _t <= 0.0:
		_t = 1.4
		for q in vetas:
			if q["p"].distance_to(g.pos) > 30.0 and not q.has("mina"): q["v"] = -9.0
		if vetas.size() < 9 and not g.modo in ["mina", "refugio", "final"]: _nace()
	_g -= d
	for q: Dictionary in vetas:
		if q["v"] > 0.0 and q["p"].distance_to(g.pos) < 1.7 + q["r"] and _g <= 0.0 and g.esq <= 0.0:
			_g = 0.32
			q["v"] -= 1.0 + 0.5 * (herr(g.datos, _de(q["m"])) - 1)
			g.fx(0, q["p"], 0.9, 0.2, Color("ffe0a0"), 0.0, 0.5)
			g.sfx.play("piedra" if _de(q["m"]) == "pico" else "golpe", 0.15)
			q["n"].scale = Vector3.ONE * q["e"] * 0.86
			if q["v"] <= 0.0: _coge(q)
		q["n"].scale = q["n"].scale.lerp(Vector3.ONE * q["e"], minf(1.0, d * 9.0))
		if q["v"] <= 0.0: q["n"].queue_free()
	vetas = vetas.filter(func(q): return q["v"] > 0.0)

func _de(m: String) -> String:
	for h: String in HERR: if m in HERR[h][1]: return h
	return "pico"

func _nace() -> void:
	var x := randf()
	var m: String = "madera" if x < 0.24 else "piedra" if x < 0.4 else "hierba" if x < 0.58 else "seta" if x < 0.7 else "hierro" if x < 0.82 else "gema" if x < 0.87 else ZONA.get(g.zona, "gema")
	var p: Vector2 = g.pos + Vector2.from_angle(randf() * TAU) * randf_range(11.0, 19.0)
	if g.world.push_out(p, 1.0).distance_to(p) > 0.01 or g.pel.hay_charco(p) or g.world.y(p) < -0.1: return
	pon(m, p, 4.0 if _de(m) == "pico" else 3.0 if m == "madera" else 1.0)

func pon(m: String, p: Vector2, v: float) -> void:
	var n: MeshInstance3D = g._mi(Art.archivo(MAT[m][1]), Art.mat(Art.SH_BODY))
	var a: Vector3 = n.mesh.get_aabb().size
	var e := clampf(1.25 / maxf(maxf(a.x, a.z), a.y * 0.8), 0.5, 3.0)
	n.scale = Vector3.ONE * e
	n.rotation.y = randf() * TAU
	n.position = Vector3(p.x, -n.mesh.get_aabb().position.y * e + g.world.y(p), p.y)
	g.add_child(n)
	var b: MeshInstance3D = g._disco(2, Color(1.0, 0.9, 0.5, 0.35), 1.1)
	b.position = Vector3(0, 0.06 / e + n.mesh.get_aabb().position.y, 0); b.scale = Vector3(1.1 / e, 1, 1.1 / e)
	n.add_child(b)
	vetas.append({"n": n, "p": p, "m": m, "v": v, "r": 0.4, "e": e})

func _coge(q: Dictionary) -> void:
	var h := herr(g.datos, _de(q["m"]))
	var k := (1 if q["m"] == "gema" else 2) + (1 if randf() < 0.25 * h else 0) + h / 3
	if g.noc != null and g.noc.luna == "azul" or g.rui != null and g.modo == "mina" and g.rui.raro == "rica": k *= 2
	mat(g.datos)[q["m"]] = int(mat(g.datos).get(q["m"], 0)) + k
	cogido[q["m"]] = int(cogido.get(q["m"], 0)) + k
	g.cuenta("cosecha", k); g.hero.gesto("recoge", 0.55)
	g.fx(0, q["p"], 1.5, 0.35, Color("ffe0a0")); g.sfx.play("nivel" if q["m"] == "gema" else "ascua", 0.1)
	g.numero.emit(Vector3(q["p"].x, 1.6, q["p"].y), "+%d %s" % [k, MAT[q["m"]][0]], Color("ffe0a0"))

func hay() -> Array: return CONS.keys().filter(func(c): return c != "segunda" and int(bolsa(g.datos).get(c, 0)) > 0)
func elegido() -> String:
	var l := hay()
	if l.is_empty(): return ""
	if not sel in l: sel = l[0]
	return sel
func cambia() -> void:
	var l := hay()
	if l.size() > 1: sel = l[(l.find(elegido()) + 1) % l.size()]

func usa() -> void:
	var c := elegido()
	if c == "" or g.acabado or g.con == "seco" and c == "vida": return
	bolsa(g.datos)[c] = int(bolsa(g.datos)[c]) - 1
	g.cuenta("consumidos")
	g.hero.bebe = 0.0; g.fte = "bolsa"
	var x: float = (40.0 + 6.0 * g.niv) * g.m_dmg()
	g.aviso.emit(CONS[c][0])
	match c:
		"vida": g.sfx.play("tisana"); g.hp = minf(g.mhp, g.hp + g.mhp * 0.45); g.fx(0, g.pos, 2.4, 0.5, Color("ff8f8f"))
		"furia": g.sfx.play("fulgor"); furia = 20.0; g.fx(0, g.pos, 2.4, 0.5, Color("ff7a4a"))
		"piel": g.sfx.play("tisana"); piel = 20.0; g.fx(0, g.pos, 2.4, 0.5, Color("7fc46a"))
		"paso": g.sfx.play("esquiva"); paso_v = 15.0; g.fx(0, g.pos, 2.4, 0.5, Color("d8f3ff"))
		"bomba":
			g.sfx.play("disparo")
			g.expl.append([g.pos + g.mira * 3.0, 5.0 * g.m_area(), x * 1.8, "bolsa"])
			g.fx(3, g.pos + g.mira * 3.0, 5.0, 0.5, Color("ffb050")); g.sac = 0.6
		"trampa":
			g.sfx.play("golpe")
			for i in 5: g._suelo(g.pos + Vector2.from_angle(TAU * i / 5.0) * 2.4, 0.95, 20.0, x * 0.8, "cepo", Color("c8d8e8"))
		"totem":
			g.sfx.play("fulgor")
			g._suelo(g.pos, 3.4, 12.0, x * 0.16, "luz", Color("ffd38a"))
		"helada":
			g.sfx.play("fulgor"); g.fx(0, g.pos, 8.0, 0.7, Color("9fd8ff"))
			for e in g.cerca(g.pos, 7.5): g._congela(e, 2.0); g.herir(e, x * 0.4, Vector2.ZERO, "hielo")
		"rayo": g.sfx.play("campana"); rayos = 6.0
		"iman":
			g.sfx.play("campana")
			for o: Array in g.orbes: o[2] = maxf(o[2], 1.0)

## Al caer: si guardas un rescoldo, vuelves (una vez por noche)
var _ya := false
func revive() -> bool:
	if _ya or int(bolsa(g.datos).get("segunda", 0)) <= 0: return false
	_ya = true
	bolsa(g.datos)["segunda"] = int(bolsa(g.datos)["segunda"]) - 1
	g.hp = g.mhp * 0.5; g.inv = 3.0
	g.sfx.play("fulgor"); g.aviso.emit("Rescoldo guardado")
	for e in g.cerca(g.pos, 8.0): g._aturde(e, 2.0); e.kb = (e.p - g.pos).normalized() * 14.0
	g.fx(0, g.pos, 8.0, 0.9, Color("ffe0a0"))
	return true
