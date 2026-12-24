extends RefCounted
## 1.5: AUTO. Elige mejoras según tu clase, bebe, usa la bolsa, los artefactos y la definitiva, y te pone lo mejor que
## recoges. Tú te mueves, esquivas y te cubres. Cada parte se apaga por separado en Ajustes. (Sin class_name.)

## Daño por segundo de cada arma sola, a nivel 1, 4 y 7. Medido con tools/fuerza_armas.gd, no puesto a ojo
const FUERZA := {"meteoro": [60.0, 242.0, 378.8], "llamarada": [46.5, 119.6, 186.7], "nova_h": [34.7, 100.0, 181.3], "orbe_h": [35.8, 122.8, 175.7], "burbujas": [24.8, 105.0, 228.4], "tormenta": [28.2, 94.7, 159.0], "hojas": [21.6, 98.8, 181.0], "flor": [56.2, 171.8, 291.7], "farol": [187.0, 369.0, 510.0], "ascuas": [31.0, 71.0, 169.0], "halo": [64.0, 193.0, 339.0], "campana": [94.0, 224.0, 457.0], "lucier": [56.0, 215.0, 338.0], "astas": [31.0, 193.0, 316.0], "raices": [28.0, 110.0, 224.0], "zarzas": [73.0, 171.0, 265.0], "gemelo": [87.0, 262.0, 325.0], "humo": [46.0, 110.0, 171.0], "temblor": [73.0, 134.0, 182.0], "resaca": [58.0, 125.0, 195.0], "cepo": [30.0, 78.0, 138.0], "reguero": [85.0, 204.0, 302.0], "frascos": [55.0, 142.0, 200.0], "brotes_a": [41.0, 192.0, 457.0], "puas_e": [61.0, 152.0, 252.0], "carambanos": [38.0, 176.0, 286.0], "jabalinas": [57.0, 164.0, 266.0], "petardos": [44.0, 179.0, 284.0]}
const APARTA := {"campana": 0.16, "halo": 0.07, "lucier": 0.09, "temblor": 0.12, "raices": 0.08, "resaca": 0.05, "puas_e": 0.07, "carambanos": 0.1, "humo": 0.07, "brotes_a": 0.06, "cepo": 0.05, "frascos": 0.05, "nova_h": 0.14, "orbe_h": 0.08, "flor": 0.14}

var g
var apuro := 0.0           # 0 vas sobrada, 1 vas muy justa: media de los últimos segundos
var dice := ""             # lo último que hizo, para enseñarlo
var dice_t := 0.0
var _c := 0.0
var _bol := 6.0

func _init(juego) -> void: g = juego

static func on() -> bool: return bool(Data.aj.get("au_on", false))
func activo(k: String) -> bool: return on() and bool(Data.aj.get(k, true)) and g.modo != "refugio" and not g.demo

func di(t: String) -> void: dice = t; dice_t = 3.0

# ---------- Mejoras ----------
static func fuerza(id: String, n: int) -> float:
	if n <= 0 or not FUERZA.has(id): return 0.0
	var q: Array = FUERZA[id]
	return lerpf(q[0], q[1], (n - 1) / 3.0) if n <= 4 else lerpf(q[1], q[2], (n - 4) / 3.0)

## Cuánto conviene una mejora ahora: lo que sube tu daño y lo que sube tu aguante, en tanto por uno
func nota(id: String) -> float:
	var m: Dictionary = Data.MEJORAS[id]
	if m.has("evo"): return 1000.0
	var n: int = g.lv(id)
	var ka := 1.0; var kd := 1.0
	match int(Data.aj.get("au_est", 0)):            # 0 se adapta, 1 ataque, 2 defensa
		0:
			kd = 1.0 + 1.2 * apuro
			if g.jefe != null and g.jefe.hp > 0.0: ka = 1.2
		1: ka = 1.25; kd = 0.3
		2: ka = 0.6; kd = 1.9
	var tot := 1.0
	for k: String in g.niveles: tot += fuerza(k, g.lv(k))
	var arco: float = 230.0 if g.eq.get("arco") != null else 0.0      # el arco no tiene nivel: pesa según tus flechas
	tot += arco
	var fa := fuerza("farol", g.lv("farol")) / tot
	var fr := arco / tot
	var a := 0.0; var b := 0.0
	if m.has("arma"):
		var ya := fuerza(id, n)
		a = (fuerza(id, n + 1) - ya) / tot * 0.6 + (fuerza(id, 7) - ya) / (7.0 - n) / tot * 0.6     # lo de ahora y lo que promete
		b = float(APARTA.get(id, 0.0)) * (1.0 if n == 0 else 0.25)      # lo que empuja, frena o aturde también protege
	elif m.has("b"):
		for k: String in m["b"]:
			var x := float(m["b"][k])
			match k:
				"dmg_arma": a += x * fa / (1.0 + g.bono(k))
				"cd_arma": a += x * fa / maxf(0.4, 1.0 - g.bono(k))
				"rad": a += 1.3 * x * fa
				"dmg_arco": a += x * fr / (1.0 + g.bono(k))
				"cd_arco": a += x * fr / maxf(0.4, 1.0 - g.bono(k))
				"flechas": a += 0.45 * x * fr
				"pasa": a += 0.12 * x * fr
				"crit": a += x * (1.0 + g.bono("critx"))
				"critx": a += x * (0.08 + g.bono("crit"))
				"veneno", "quema": a += 5.0 * x / tot
				"explota": a += 0.5 * x
				"dmg_debil": a += 0.5 * x
				"furia": a += 0.3 * x
				"hiela": a += 0.6 * x; b += 0.4 * x
				"ulti": a += 0.15 * x
				"ulti_t": a += 0.015 * x
				"poder_cd": a += 0.3 * x
				"esq_dmg": a += 0.8 * x / tot
				"aturde": b += 0.7 * x
				"hp": b += x / g.mhp
				"red": b += x / maxf(0.3, 1.0 - g.red - g.bono(k))
				"evita": b += x
				"sangre": b += 1.1 * x
				"cura_crit": b += 0.35 * x
				"vel": b += 0.8 * x
				"esq_cd": b += 0.4 * x
				"xp": a += (1.1 if g.niv < 20 else 0.35) * x
				"suerte": a += 0.12 * x
	else:
		match id:
			"aceite": a = 0.12 / (1.0 + 0.12 * n)
			"mecha": a = 0.087
			"cristal": a = 0.1
			"s_fuerza": a = 0.04
			"abrigo": b = 20.0 / g.mhp
			"botas": b = 0.056
			"raicilla": b = 0.075
			"iman": a = 0.07 if g.niv < 20 else 0.02
	var r := a * ka + b * kd
	for e: String in Data.MEJORAS:                   # caminos de evolución
		var q: Dictionary = Data.MEJORAS[e]
		if not q.has("evo") or g.lv(e) > 0: continue
		var fu: float = float(FUERZA.get(q["evo"][0], [0.0, 0.0, 0.0])[2]) / 600.0
		if q["evo"][1] == id and n == 0 and g.lv(q["evo"][0]) > 0: r += 0.055 * g.lv(q["evo"][0]) * fu
		if q["evo"][0] == id and g.lv(q["evo"][1]) > 0: r += 0.06 * fu
	return r

func mejor(ops: Array) -> String:
	var b := ""; var bn := -1e9
	for id: String in ops:
		var x := nota(id)
		if x > bn: bn = x; b = id
	return b

func elige() -> void:
	var ops: Array = g.opciones()
	if ops.is_empty(): g.curar(20.0); return
	var id := mejor(ops)
	if nota(id) < 0.07 and g.barajas > 0 and g.niv > 6:      # nada bueno: se tiran las cartas
		ops = g.baraja(ops); id = mejor(ops)
	var n: int = g.lv(id)
	g.elegir(id)
	di("%s%s" % [Data.MEJORAS[id]["n"], "" if n == 0 else " %d" % (n + 1)])
	g.sfx.play("nivel", 0.1)

# ---------- Lo demás ----------
func tick(d: float) -> void:
	dice_t = maxf(0.0, dice_t - d)
	if g.mhp > 0.0: apuro = lerpf(apuro, clampf(1.0 - (g.hp / g.mhp - 0.25) / 0.6, 0.0, 1.0), minf(1.0, d * 0.05))
	_bol -= d; _c -= d
	if _c > 0.0 or not on() or g.modo == "refugio" or g.acabado: return
	_c = 0.2
	var v: float = g.hp / g.mhp
	var jefe := false
	for e in [g.jefe, g.menor]: if e != null and e.hp > 0.0 and e.p.distance_to(g.pos) < 9.0: jefe = true
	var n5: int = g.cerca(g.pos, 5.0).size()
	var n8: int = g.cerca(g.pos, 8.0).size()
	if activo("au_tis") and v < 0.58 and g.tis_cd <= 0.0 and g.con != "seco": g.tisana(); di("Tisana")
	if activo("au_def") and g.ful >= 1.0 and g.con != "apagado" and (jefe or n8 >= 5 or v < 0.5 and n5 > 0): g.fulgor()
	if activo("au_art") and g.con != "manos":
		for i in 3:
			var it = g.eq.get("art%d" % (i + 1))
			if it != null and g.acd[i] <= 0.0 and _conviene(it["b"], v, n5, n8, jefe): g.artefacto(i); break
	if activo("au_bolsa") and _bol <= 0.0: _bolsa(v, n5, n8, jefe)

func _conviene(b: String, v: float, n5: int, n8: int, jefe: bool) -> bool:
	match b:
		"brasero": return v < 0.7 and n5 > 0
		"alborada": return v < 0.5
		"espejo", "roble": return v < 0.6 and (n5 >= 3 or jefe)
		"viento": return v < 0.35 and n5 >= 4
		"arena": return n8 >= 14 or v < 0.35 and n5 >= 4
		"cuerno": return jefe or n8 >= 12
		"vela": return v > 0.75 and (jefe or n5 >= 5)
		"fuelle": return n5 >= 5 or v < 0.6 and n5 >= 2
	return jefe or n5 >= 4

func _bolsa(v: float, n5: int, n8: int, jefe: bool) -> void:
	var l: Array = g.con_b.hay()
	var c := ""
	if v < 0.32 and "vida" in l and g.tis_cd > 0.0 and g.con != "seco": c = "vida"
	elif v < 0.5 and "piel" in l and (jefe or n5 >= 6) and g.con_b.piel <= 0.0: c = "piel"
	elif "iman" in l and g.orbes.size() > 70: c = "iman"
	elif jefe or n8 >= 18:
		for k: String in ["furia", "bomba", "rayo", "totem", "helada", "trampa"]:
			if k in l and not (k == "furia" and g.con_b.furia > 0.0): c = k; break
	if c == "": return
	var antes: String = g.con_b.sel
	g.con_b.sel = c; g.con_b.usa(); g.con_b.sel = antes
	_bol = 4.0 if c in ["vida", "piel"] else 14.0             # que no se la gaste toda de golpe

# ---------- Equipo ----------
static func familia(cl: String) -> String:
	var a: String = Clases.C[cl]["arma"]
	return Items.BASES[a].get("fam", a)

## Lo que vale una pieza para esa clase (solo sirve para comparar con otras de la misma ranura)
static func valor(it, cl: String, eq := {}) -> float:
	if it == null: return 0.0
	var b: Dictionary = Items.BASES[it["b"]]
	var x: float = Items.mult(it)
	match b["t"]:
		"arma":
			x *= float(b["dmg"]) / float(b["cd"]) * (1.6 if b.has("bola") else pow(float(b["rad"]) / 2.7, 0.8) * (1.35 if float(b["arc"]) < -1.0 else 1.1 if float(b["arc"]) < 0.0 else 0.8 if float(b["arc"]) > 0.6 else 1.0))
			if Items.fam(it) == Clases.C[cl]["arma"]: x *= 1.25
		"arco": x *= float(b["dmg"]) / float(b["cd"]) * (1.0 + 0.7 * (int(b["num"]) - 1)) * (1.0 + 0.12 * int(b["pasa"]))
		"armadura": x = 1.0 + float(b["hp"]) * x / 110.0 + Items.red(it) * 1.8 + float(b.get("vel", 0.0)) * 1.2 + float(b.get("art", 0.0)) * 0.5
		"art": x *= {"alborada": 1.15, "enjambre": 1.1, "semilla": 1.1, "viento": 0.8, "arena": 0.9, "fuelle": 0.85}.get(it["b"], 1.0)
	for id: String in it["e"]: x *= 1.0 + 0.055 * int(it["e"][id])
	if it.has("u"): x *= 1.2
	if it.has("s"):
		var c := int(Items.Arsenal.cuenta(eq).get(it["s"], 0)) if not eq.is_empty() else 0
		if c >= 2: x *= 1.12                        # no rompe un conjunto por poca cosa
	return x

static func sirve(it: Dictionary, cl: String) -> bool:
	match Items.tipo(it):
		"arma": return Items.fam(it) == familia(cl)
		"arco": return Clases.C[cl].has("arco")
	return true

## Pone lo mejor de la mochila. Devuelve los nombres de lo que cambió
static func equipa(d: Dictionary) -> Array:
	var cl: String = Data.pj(d)["clase"]
	var eq: Dictionary = d["equipo"]
	var hecho := []
	for r: String in ["arma", "arco", "armadura"]:
		var m = null; var mv := valor(eq.get(r), cl, eq) * 1.05
		if r == "arma" and eq.get(r) != null and not sirve(eq[r], cl): mv *= 0.8     # llevas un arma que no es la tuya
		for it: Dictionary in d["mochila"]:
			if Items.tipo(it) == r and sirve(it, cl) and valor(it, cl, eq) > mv: m = it; mv = valor(it, cl, eq)
		if m != null: _cambia(d, r, m); hecho.append(Items.nombre(m))
	for vez in 3:                         # artefactos: tres distintos, siempre se quita el más flojo
		var peor := "art1"; var pv := 1e9
		for r: String in ["art1", "art2", "art3"]:
			var v := valor(eq.get(r), cl, eq)
			if v < pv: pv = v; peor = r
		var m = null; var en := ""; var ga := 0.001
		for it: Dictionary in d["mochila"]:
			if Items.tipo(it) != "art": continue
			var donde := peor
			for r: String in ["art1", "art2", "art3"]: if eq.get(r) != null and eq[r]["b"] == it["b"]: donde = r
			var dif := valor(it, cl, eq) - valor(eq.get(donde), cl, eq) * 1.05
			if dif > ga: ga = dif; m = it; en = donde
		if m == null: break
		_cambia(d, en, m); hecho.append(Items.nombre(m))
	return hecho

static func _cambia(d: Dictionary, r: String, it: Dictionary) -> void:
	for i in d["mochila"].size(): if is_same(d["mochila"][i], it): d["mochila"].remove_at(i); break
	if d["equipo"].get(r) != null: d["mochila"].append(d["equipo"][r])
	d["equipo"][r] = it

static func intocable(it: Dictionary) -> bool:
	return it.get("fav", false) or it.has("u") or int(it["r"]) >= 3 or it["e"].values().any(func(x): return int(x) > 0)

## Lo que se puede fundir: ni único, ni del Alba, ni encantado, ni marcado, ni mejor que lo que lleva alguno de tus personajes
static func sobra(d: Dictionary) -> Array:
	var l := []
	for it: Dictionary in d["mochila"]:
		if intocable(it): continue
		var t := Items.tipo(it)
		var hace := false
		for p: Dictionary in d["pjs"]:
			if not sirve(it, p["clase"]): continue
			var rs := ["art1", "art2", "art3"] if t == "art" else [t]
			for r: String in rs: if valor(it, p["clase"]) > valor(p["equipo"].get(r), p["clase"]): hace = true
		if not hace: l.append(it)
	return l

static func funde(d: Dictionary, l: Array) -> Array:
	var ce := 0; var ch := 0
	for it: Dictionary in l:
		var va := Items.fundir(it)
		ce += va[0]; ch += va[1]
		for i in d["mochila"].size(): if is_same(d["mochila"][i], it): d["mochila"].remove_at(i); break
	d["cera"] = int(d["cera"]) + ce; d["chispas"] = int(d["chispas"]) + ch
	Logros.suma(d, "fundidas", l.size())
	return [ce, ch]
