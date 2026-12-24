extends RefCounted
## 1.4: la noche a medias. Guarda la partida en marcha (tiempo, mejoras, criaturas, botín del suelo, clima…) y la
## retoma igual. Se guarda sola cada poco, al pausar y al minimizar. (Sin class_name: llega por el actualizador.)

const RUTA := "user://noche.dat"
const VER := 1
## Valores sueltos de la partida que se copian tal cual
const SUELTOS := ["zona", "modo", "osc", "con", "piso", "cap", "cap_ok", "etapa", "rutas", "t_ant", "t", "niv", "xp", "bajas", "niveles", "ful", "tis_cd", "pcd", "acd", "sin_tis", "vencidos",
	"jefe_i", "menor_i", "asalto", "asalto_c", "sf_jefe", "media", "plato", "agu", "drop_cd", "pos", "mira", "barajas", "saltos", "destierros", "vetadas", "hecho", "criticos", "golpes", "esp", "dia_n", "prest", "deseo", "av_vuelta"]
const NOCHE := ["luna", "roja", "roja_c", "tiempo", "cam_t", "prox", "bend", "hechos", "ult"]
const BOLSA := ["furia", "piel", "paso_v", "sel", "cogido", "_ya"]
const BICHO := ["id", "p", "hp", "mhp", "vel", "dmg", "r", "esc", "xp", "titulo", "fase", "rot", "ph", "atr"]
const MINA := ["vista_t", "tramp", "bajas0", "pide", "raro", "_gota"]

static func hay() -> bool: return not lee().is_empty()

static func lee() -> Dictionary:
	if not FileAccess.file_exists(RUTA): return {}
	var f := FileAccess.open(RUTA, FileAccess.READ)
	if f == null or f.get_length() < 16: return {}
	var d = f.get_var()
	return d if d is Dictionary and int(d.get("ver", 0)) == VER and d.has("s") else {}

static func borra() -> void:
	if FileAccess.file_exists(RUTA): DirAccess.remove_absolute(RUTA)

## Resumen para el botón del menú
static func resumen(d: Dictionary) -> String:
	var s: Dictionary = d["s"]
	var x := int(float(s["t"]) + float(s["t_ant"]))
	var que: String = "Mina, piso %d" % s["piso"] if s["modo"] == "mina" else Zonas.Z[s["zona"]]["n"]
	return "%s, nivel %d, %d:%02d" % [que, s["niv"], x / 60, x % 60]

static func se_puede(g) -> bool:
	return g != null and is_instance_valid(g) and not g.demo and not g.acabado and g.modo != "refugio" and g.av == null and g.duo == null and g.hp > 0.0 and g.t > 0.5

static func guarda(main) -> bool:
	var g = main.game
	if not se_puede(g): return false
	var d := {"ver": VER, "pj": int(main.datos["pj"]), "clase": Data.pj(main.datos)["clase"], "seed": main.world.seed_, "s": {}, "hp": g.hp, "pend": g.pend + (1 if g.eligiendo else 0)}
	for k: String in SUELTOS: d["s"][k] = g.get(k)
	var bi := []
	for e in g.en:
		if e.hp <= 0.0 or e.fuera or e.b.has("huye") or e.b.has("banda") and g.ban.dormida(e) or e.b.has("eco") or e.b.has("ladrona"): continue
		var q := {}
		for k: String in BICHO: q[k] = e.get(k)
		if not is_same(e.b, g.fichas.get(e.id)):
			q["b"] = e.b.duplicate(); for x: String in ["meta", "banda", "rol", "escudo", "esc0", "a_quien", "suelta"]: q["b"].erase(x)
		if g.ret.bestia != null and is_same(e, g.ret.bestia): q["ley"] = true
		if e == g.jefe: q["es"] = "jefe"
		elif e == g.menor: q["es"] = "menor"
		if g.rui != null and g.modo == "mina" and is_same(e, g.rui.guar): q["guar"] = true
		bi.append(q)
	d["bichos"] = bi
	d["reto"] = g.ret.estado()
	d["rotos"] = g.obs.rotos
	d["orbes"] = g.orbes.map(func(o): return [o[0], o[1], 0.0])
	d["extras"] = g.extras.map(func(x): return x.slice(1))
	if g.con_b != null:
		d["bolsa"] = {}
		for k: String in BOLSA: d["bolsa"][k] = g.con_b.get(k)
	if g.noc != null:
		d["noche"] = {}
		for k: String in NOCHE: d["noche"][k] = g.noc.get(k)
		if not g.noc.s.is_empty(): d["noche"]["prox"] = 6.0      # el suceso a medias no se guarda: sale otro enseguida
	if g.rui != null:
		if g.modo == "mina":
			d["mina"] = {"semilla": g.rui.semilla, "libre": g.rui.elev != Vector2.INF, "vetas": g.con_b.vetas.map(func(v): return v["p"])}
			for k: String in MINA: d["mina"][k] = g.rui.get(k)
		elif g.modo == "ruina": d["ruina"] = {"semilla": g.rui.semilla, "est": g.rui.salas.map(func(s): return s["est"]), "vista": g.rui.salas.map(func(s): return s["vista"]), "act": g.rui.act, "llave": g.rui.llave}
		elif g.modo == "final": d["final"] = {"va": mini(2, g.rui.va + (1 if g.rui.est == 2 else 0))}
	var f := FileAccess.open(RUTA + ".tmp", FileAccess.WRITE)      # primero aparte: si se corta a medias, queda la anterior
	if f == null: return false
	f.store_var(d); f.close()
	return DirAccess.rename_absolute(RUTA + ".tmp", RUTA) == OK

## Devuelve "" si ha ido bien, o por qué no
static func retoma(main) -> String:
	var d := lee()
	if d.is_empty(): return "No hay ninguna noche guardada"
	var s: Dictionary = d["s"]
	var pjs: Array = main.datos["pjs"]
	var i := int(d["pj"])
	if i >= pjs.size() or pjs[i]["clase"] != d["clase"]:
		i = -1
		for k in pjs.size(): if pjs[k]["clase"] == d["clase"]: i = k; break
	if i < 0: borra(); return "El personaje de esa noche ya no existe"
	if i != int(main.datos["pj"]): Data.usa_pj(main.datos, i)
	main.semilla = int(d["seed"])
	main._limpiar(s["zona"])
	main.semilla = -1
	var g = main.game
	for k: String in ["modo", "osc", "con", "piso", "cap", "etapa", "rutas", "esp", "dia_n", "prest"]: if s.has(k): g.set(k, s[k])
	if not g.prest.is_empty(): g.taller = {}
	g.previo = {"niveles": s["niveles"], "hp": d["hp"]}
	g.vuelve = d
	main._plato = s["plato"]
	main._empieza()
	return ""

## La llama la partida al final de su _ready
static func pon(g, d: Dictionary) -> void:
	var s: Dictionary = d["s"]
	for k: String in SUELTOS: if s.has(k): g.set(k, s[k])
	g.cap_ok = false
	g.pend = int(d["pend"])
	for x: Array in g.ret.aros: x[1].queue_free()
	g.ret.aros.clear()
	if d.has("reto"): g.ret.pon(d["reto"])
	g._bonos()
	g.hp = clampf(float(d["hp"]), 1.0, g.mhp)
	if g.modo == "viaje": g.dur = 200.0
	if g.con_b != null: for k: String in d.get("bolsa", {}): g.con_b.set(k, d["bolsa"][k])
	if g.noc != null and d.has("noche"):
		for k: String in d["noche"]: g.noc.set(k, d["noche"][k])
		var ti: String = g.noc.tiempo
		g.noc.tiempo = "claro"
		if ti != "claro": g.noc.pon_tiempo(ti)
		g._bonos()
	g.obs.rotos = d.get("rotos", {})
	if g.world.rui == null: g.obs.limpia()
	for e in g.en: g.cnts[e.id] = int(g.cnts.get(e.id, 1)) - 1
	g.en.clear(); g.jefe = null; g.menor = null
	for x: Array in g.extras: x[0].queue_free()
	g.extras.clear()
	if d.has("mina"): _mina(g, d["mina"])
	if d.has("ruina"): _ruina(g, d["ruina"])
	if d.has("final"): g.rui.va = d["final"]["va"]; g.rui.est = 0; g.rui.tt_ = 3.0; g.pos = Vector2(0, 9.0)
	else:
		for q: Dictionary in d["bichos"]:
			if d.has("ruina"): break                 # en la ruina, la sala a medias empieza de nuevo
			if not g.fichas.has(q["id"]): continue
			var e = g.crear(q["id"], q["p"], 1.0)
			if q.has("b"): e.b = q["b"]
			for k: String in BICHO: e.set(k, q[k])
			e.cd = randf_range(1.5, 3.0)
			if q.has("es"): g.set(q["es"], e)
			if q.has("guar"): g.rui.guar = e
			if q.has("ley"): g.ret.bestia = e
			e.cupo = e.mhp * 0.07; g.ret.aro(e)
	g.orbes = []
	for o: Array in d["orbes"]: g.orbes.append([o[0], o[1], 0.0])
	for x: Array in d["extras"]:
		if x[1] == "equipo": g.soltar_equipo(x[0], true, x[2])
		elif x[1] != "": g._extra(x[1], x[0])
	g.pos = g.world.push_out(g.pos, 0.4)
	g.inv = 3.0                    # un respiro al volver
	if g.jefe != null: g.sfx.pista.call_deferred("m_jefe2" if g.jefe_i >= 3 else "m_jefe")

static func _mina(g, q: Dictionary) -> void:
	var r = g.rui
	for k: String in MINA: if q.has(k): r.set(k, q[k])
	r.vista_t = false
	for v: Dictionary in g.con_b.vetas.duplicate():       # las rocas que ya picaste no vuelven
		if not q["vetas"].any(func(p): return p.distance_to(v["p"]) < 0.05): v["n"].queue_free(); g.con_b.vetas.erase(v)
	r.guar = null
	if q["libre"]: r._libre(false)
	elif q["vista_t"]: r._descubre()

static func _ruina(g, q: Dictionary) -> void:
	var r = g.rui
	for i in mini(r.salas.size(), q["est"].size()):
		r.salas[i]["est"] = 2 if int(q["est"][i]) == 2 else 0
		r.salas[i]["vista"] = q["vista"][i]
		if r.salas[i]["tipo"] == "tesoro" and int(q["est"][i]) == 2 and is_instance_valid(r.salas[i]["cofre"]): r.salas[i]["cofre"].queue_free()
	r.llave = q["llave"]
	r.act = int(q["act"])
	if r.salas[r.act]["est"] != 2:               # estabas peleando: vuelves a la puerta de antes
		var ant := 0
		for p: Dictionary in r.pasos: if p["b"] == r.act: ant = p["a"]
		r.act = ant
	g.pos = r.salas[r.act]["c"] + (Vector2.ZERO if r.salas[r.act]["tipo"] != "jefe" else Vector2(0, 3))
	if r.salas.filter(func(s): return s["tipo"] == "jefe")[0]["est"] == 2: r.fin = 7.0
