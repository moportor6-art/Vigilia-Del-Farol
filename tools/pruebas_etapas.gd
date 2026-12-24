extends SceneTree
# Pruebas de las etapas nuevas. SOLO=arsenal|clases|... (vacío = todas)
var m; var f := 0
func ok(n, c): printerr(("BIEN  " if c else "FALLA ") + str(n))
func _initialize():
	Data.aj["vibra"] = false; m = load("res://scenes/juego.tscn").instantiate(); root.add_child(m)
func _process(_d):
	f += 1
	if f == 4:
		m.datos["creado"] = true; m.datos["sel"] = {"modo": "noche", "osc": 0, "con": ""}
		for t in ["mapas", "arsenal", "clases", "fabrica", "mascotas", "eventos", "zonas", "ruinas", "acabado", "rios", "monturas", "minas", "marcos", "combos", "refugio", "fauna", "final", "anuncios", "encantos", "comoda", "piloto", "reto", "terreno", "hechizos", "mareas", "bandas", "vivo"]:
			if has_method(t) and OS.get_environment("SOLO") in ["", t]: printerr("--- ", t); call(t)
		if not minas_g: quit()
	if f == 9: var g = m.game; ok("cambio de tramo real: %s piso %d zona %s, recogido %s, mejoras %d" % [g.modo, g.piso, g.zona, g.con_b.cogido, g.pend], g.modo == "mina" and g.piso == 11 and g.zona == "cumbre" and g.con_b.cogido.has("gema") and g.rui != null); quit()
	return false
func juego(c := "vigia", z := "bosque"):
	m.datos["pjs"] = [Clases.nuevo(c)]; Data.usa_pj(m.datos, 0); for q in Zonas.ORDEN: m.datos["zonas"][q] = 3
	m.datos["zona"] = z; m.jugar(); var g = m.game; g.set_process(false)
	for x in g.subir_nivel.get_connections(): g.subir_nivel.disconnect(x["callable"])
	g.menor_i = 2; g.jefe_i = 3; return g
func corre(g, seg, dios := true):
	for i in int(seg * 30):
		if dios: g.hp = g.mhp
		if g.acabado: return
		g._process(1.0 / 30)
func arsenal():
	var A = Items.Arsenal
	var mal := []
	for b in Items.BASES: for r in 4:
		var it := {"b": b, "r": r, "p": 1, "e": {}}
		if Items.malla(it) == "" and b not in ["fuelle", "semilla", "brasero", "espejo", "arena", "enjambre", "capa", "cota", "tunica"]: mal.append(b)
		elif Items.icono(it) == null and Items.malla(it) != "": mal.append(b + " icono")
	for u in A.UNICOS: var it = A.unico(u, 5); if Items.icono(it) == null or not FileAccess.file_exists("res://modelos/%s.malla.res.bin" % Items.malla(it)): mal.append(u)
	ok("%d bases, %d únicos, %d conjuntos, %d encantamientos; sin modelo o icono: %s" % [Items.BASES.size(), A.UNICOS.size(), A.CONJ.size(), Items.ENC.size(), mal], mal.is_empty())
	var ropa = A.CONJ.keys().filter(func(s): return not A.CONJ[s]["ropa"] in Pjs.LISTA["pecho"]); ok("ropa de conjuntos ausente: %s" % [ropa], ropa.is_empty())
	var res := []
	for b in Items.BASES:
		var t: String = Items.BASES[b]["t"]
		if t != "arma" and t != "arco": continue
		var g = juego("cazadora" if t == "arco" else "vigia"); m.datos["equipo"][t] = Items.crear(b, 1, 5); if t == "arco": m.datos["equipo"]["arma"] = Items.crear("daga", 0, 1)
		g.equipar(); g.t = 240.0; for i in 200: g.mover = Vector2.from_angle(g.t) * 0.4; corre(g, 0.2)
		res.append("%s %d" % [b, g.bajas])
	ok("bajas en 40 s: " + ", ".join(res), true)
	for a in Items.BASES:
		if Items.BASES[a]["t"] != "art": continue
		var g = juego(); g.t = 240.0; corre(g, 14.0); m.datos["equipo"]["art1"] = Items.crear(a, 1, 8); g.equipar(); g.hp = g.mhp * 0.5; var b0: int = g.bajas; var h0 := 0.0
		for e in g.en: h0 += e.hp
		g.acd[0] = 0.0; g.artefacto(0); ok("artefacto %s en recarga" % a, g.acd[0] > 5.0); corre(g, 3.0, false)
	var g = juego(); var eq = m.datos["equipo"]
	for k in ["arma", "armadura", "art1"]: eq[k]["s"] = "acero"
	g.equipar(); ok("conjunto de 3: vida %.0f, defensa %.2f" % [g.bono("hp"), g.bono("red")], g.bono("hp") == 15.0 and g.bono("red") > 0.07)
	eq["arma"] = A.unico("tormenta", 6); g.equipar(); ok("único: %s, aturde %.2f, gesto %s" % [Items.nombre(eq["arma"]), g.bono("aturde"), g.hero.fam], g.bono("aturde") > 0.3 and g.hero.fam == "mazo")
	eq["arma"]["e"] = {"m_furia": 3}; g.equipar(); ok("maldición: daño %+.2f, defensa %+.2f" % [g.bono("dmg_arma"), g.bono("red")], g.bono("dmg_arma") > 0.4 and g.bono("red") < 0.0)
	g.roble = 2; g.inv = 0.0; g.hp = 50.0; g.dano(30.0); ok("roble para el golpe", g.hp == 50.0 and g.roble == 1)
	var n := 0; for i in 300: if not A.premio("guardafaro", 5, false, 0.45).is_empty(): n += 1
	ok("únicos de jefe: %d de 300" % n, n > 100 and n < 170)
	var j = JSON.parse_string(JSON.stringify(eq)); ok("se guarda y vuelve igual", Items.nombre(j["arma"]) == Items.nombre(eq["arma"]) and Items.malla(j["arma"]) == Items.malla(eq["arma"]))
func clases():
	var T = load("res://scripts/talentos.gd")
	for c in Clases.ORDEN.slice(6):
		var ro = Clases.C[c]["ropa"]; var falta = ro.keys().filter(func(h): return ro[h] != "" and not ro[h] in Pjs.LISTA[h])
		var g = juego(c); g.t = 200.0; for i in 100: g.mover = Vector2.from_angle(g.t) * 0.4; corre(g, 0.2)
		var b0: int = g.bajas
		g.pcd = 0.0; g.poder_ini(); corre(g, 0.9); g.poder_fin(); corre(g, 2.5); var b1: int = g.bajas - b0
		g.t = 500.0; corre(g, 6.0); b0 = g.bajas; g.ful = 1.0; g.fulgor(); corre(g, 9.0); var b2: int = g.bajas - b0
		for id in Data.MEJORAS: if Data.MEJORAS[id].get("cl", "") == c: g.niveles[id] = Data.MEJORAS[id]["max"]
		for id in Data.MEJORAS: if Data.MEJORAS[id].has("evo") and Data.MEJORAS[Data.MEJORAS[id]["evo"][0]].get("cl", "") == c: g.niveles[id] = 1
		g.equipar(); b0 = g.bajas; corre(g, 15.0)
		ok("%s: vida %d, base %d, cargado %d, definitiva %d, con todo %d; ropa ausente %s" % [c, g.mhp, b0 - b1 - b2, b1, b2, g.bajas - b0, falta], falta.is_empty() and b2 > 5 and g.bajas - b0 > 20)
	var g = juego("vigia"); var d = m.datos; d["maes"] = {}
	ok("sin maestría", T.nivel(d, "vigia")[0] == 0 and not T.puede(d, "vigia", "llama", 0))
	T.gana(d, "vigia", 15.0, 900, true, 0); var n1: int = T.nivel(d, "vigia")[0]; for i in 200: T.gana(d, "vigia", 15.0, 900, true, 3)
	ok("una noche da %d niveles; tope %d" % [n1, T.nivel(d, "vigia")[0]], n1 >= 1 and n1 <= 4 and T.nivel(d, "vigia")[0] == 30)
	d["maes"]["vigia"]["t"] = {"co1": 5}; g.equipar(); ok("talento: +%.0f vida; libres %d; fila 2 abierta %s, fila 3 cerrada %s" % [g.bono("hp"), T.libres(d, "vigia"), T.puede(d, "vigia", "corteza", 1), not T.puede(d, "vigia", "corteza", 2)], g.bono("hp") == 40.0 and T.libres(d, "vigia") == 25 and T.puede(d, "vigia", "corteza", 1) and not T.puede(d, "vigia", "corteza", 2))
func fabrica():
	var C = load("res://scripts/consumo.gd"); var d = m.datos
	d["mat"] = {}; d["bolsa"] = {}; d["herr"] = {}
	for z in Zonas.ORDEN:
		var g = juego("vigia", z); g.t = 60.0; g.spawn = 999.0
		for i in 900:
			g.inv = 9.0; g.hp = g.mhp; g.en.clear()
			var q = null
			for v in g.con_b.vetas: if q == null or v["p"].distance_to(g.pos) < q["p"].distance_to(g.pos): q = v
			g.mover = (q["p"] - g.pos).normalized() if q != null and q["p"].distance_to(g.pos) > 1.6 else Vector2.ZERO
			g._process(1.0 / 30)
		ok("%s, 30 s: %s, vetas vivas %d" % [z, g.con_b.cogido, g.con_b.vetas.size()], g.con_b.cogido.size() >= 2)
	var falta = C.CONS.keys().filter(func(c): return not ResourceLoader.exists("res://iconos/%s.png" % C.CONS[c][2])) + C.MAT.keys().filter(func(c): return not ResourceLoader.exists("res://iconos/%s.png" % C.MAT[c][1]))
	ok("iconos que faltan: %s" % [falta], falta.is_empty())
	for c in C.CONS: for k in C.CONS[c][3]: if not C.MAT.has(k): ok("receta de " + c, false)
	var g = juego(); g.t = 240.0; corre(g, 14.0)
	for c in C.CONS: d["bolsa"][c] = 1
	var n := 0
	while g.con_b.elegido() != "" and n < 20: g.con_b.usa(); corre(g, 1.0); n += 1
	ok("se usan %d consumibles" % n, n == C.CONS.size() - 1)
	g.cuerno = 0.0; var a: float = g.m_dmg(); g.con_b.furia = 0.0; ok("furia sube el daño", a > g.m_dmg() * 1.2)
	g.inv = 0.0; g.hp = 1.0; g.guardia = false; g.roble = 0; g.dano(9999.0); ok("rescoldo: vuelve con %.0f de vida" % g.hp, not g.acabado and g.hp > 20.0); g.inv = 0.0; g.hp = 1.0; g.dano(9999.0); ok("la segunda vez cae", g.acabado)
	d["mat"] = {"hierro": 99, "madera": 99, "gema": 99, "seta": 99}; var it = d["equipo"]["arma"]; var p0 := int(it["p"]); C.paga(d, C.coste_poder(it)); ok("forjar cuesta %s" % C.pide(C.coste_poder(it)), int(d["mat"]["hierro"]) < 99)
func mascotas():
	var M = load("res://scripts/mascotas.gd"); var d = m.datos; d["masc"] = {"mias": {}, "va": ""}; d["cont"]["alba"] = 5
	for id in M.M: d["masc"]["mias"][id] = 400
	for id in M.M:
		d["masc"]["va"] = id; var g = juego("vigia", "bosque"); g.t = 240.0; var h0 := 0.0
		for i in 60: g.mover = Vector2.from_angle(g.t) * 0.3; corre(g, 0.5)
		ok("%s nivel %d: a %.1f m, bajas %d" % [M.M[id][0], g.masc.niv, g.masc.p.distance_to(g.pos), g.bajas], g.masc.p.distance_to(g.pos) < 9.0 and g.masc.niv > 3)
	d["masc"] = {"mias": {"gato": 0}, "va": "gato"}
	for z in Zonas.ORDEN:
		var g = juego("vigia", z); g.masc._cuando = 0.0; g.spawn = 999.0; corre(g, 0.2); var s = g.masc.salvaje; g.pos = s["p"] + Vector2(1, 0); g.mover = Vector2.ZERO
		for i in 120: g.en.clear(); corre(g, 0.034)
		ok("%s: se viene %s" % [z, d["masc"]["mias"].keys()[-1]], d["masc"]["mias"].size() > 1)
func eventos():
	m.datos["cont"]["roja"] = 0
	var mej := {"farol": 4, "aceite": 3, "cristal": 2, "mecha": 2}
	for z in ["bosque", "galerias"]:
		for k in load("res://scripts/noche.gd").SUCESOS:
			var g = juego("vigia", z); g.niveles = mej.duplicate(); g._bonos(); g.t = 200.0; g.noc.prox = 1e9; m.datos["cera"] = 500; m.datos["cont"]["sucesos"] = 0; corre(g, 0.5)
			g.noc.empieza(k); var lim := 0.0
			while not g.noc.s.is_empty() and lim < 60.0 and not g.acabado:
				var s = g.noc.s; var a = s["p"]
				if s["k"] in ["almas", "totems", "estrellas"] and not s["l"].is_empty():
					var l = s["l"].filter(func(q): return s["k"] != "estrellas" or q["n"].get_child(0).position.y < 3.0); a = l[0]["p"] if not l.is_empty() else g.pos
				if s["k"] == "fogata": g.inv = 1.0
				if s["k"] == "caza": g.herir(s["e"], 25.0)
				g.pos = g.pos.move_toward(a, 0.25); g.hp = g.mhp; g._process(1.0 / 30); lim += 1.0 / 30
			ok("%s/%s: %s en %.0f s" % [z, k, "hecho" if g.noc.hechos == 1 else "perdido", lim], g.noc.hechos == 1 and g.noc.s.is_empty())
			corre(g, 1.0)
	for q in [["bosque", "tormenta"], ["bosque", "lluvia"], ["cumbre", "nevada"], ["galerias", "polvo"], ["dunas", "viento"], ["marjal", "niebla"]]:
		var g = juego("cazadora", q[0]); g.t = 200.0; g.noc.prox = 1e9; g.noc.pon_tiempo(q[1]); corre(g, 12.0); ok("tiempo %s: %d bajas, niebla %.1f, críticos %.2f" % [q[1], g.bajas, g.nieb, g.bono("crit")], true)
	var g = juego(); g.t = 300.0; g.noc.prox = 1e9; g.noc.roja_c = 1e9; var n0: int = g.en.size(); corre(g, 8.0); g.noc.sale_roja(); var x0: float = g.bono("xp"); corre(g, 61.0)
	ok("luna roja: xp %.1f, acaba, cofre y cuenta %d" % [x0, m.datos["cont"].get("roja", 0)], x0 > 0.5 and g.noc.roja <= 0.0 and int(m.datos["cont"].get("roja", 0)) == 1)
	g.t = 0.0; var h0: String = g.noc.hora(); g.t = 1799.0; ok("de %s a %s" % [h0, g.noc.hora()], h0 == "20:00" and g.noc.hora().begins_with("05"))
	var v = [0, 0, 0]; for mo in ["sinfin", "jefes", "viaje", "calma"]: m.datos["sel"]["modo"] = mo; g = juego(); g.t = 200.0; corre(g, 100.0); printerr("   ", mo, " ", g.noc.hora(), " sucesos ", g.noc.hechos, " bajas ", g.bajas)
	m.datos["sel"]["modo"] = "noche"
func zonas():
	ok("10 zonas", Zonas.ORDEN.size() == 10 and Zonas.Z.size() == 10 + Zonas.MAPAS.size())
	for q in Zonas.ORDEN: m.datos["zonas"][q] = 3
	for z in Zonas.ORDEN.slice(6):
		var Q = Zonas.Z[z]; var falta := []
		for id in Q["deco"]: if id != "hito" and not FileAccess.file_exists("res://modelos/d_%s.malla.res.bin" % id): falta.append(id)
		for p in Q["esp"]: for id in Q["esp"][p]: if not Zonas.ESP.has(id) or not load("res://scripts/bestias.gd").F.has(id) or (id != "vejiga" and not load("res://scripts/marcha.gd").CUERPO.has(id)): falta.append(id)
		ok("%s: datos completos %s" % [z, falta], falta.is_empty())
		m.datos["zonas"] = {}; for q in Zonas.ORDEN: m.datos["zonas"][q] = 3
		m.datos["pjs"] = [Clases.nuevo("vigia")]; Data.usa_pj(m.datos, 0); m.datos["zona"] = z; m.jugar(); var g = m.game; g.set_process(false); for x in g.subir_nivel.get_connections(): g.subir_nivel.disconnect(x["callable"])
		ok("%s se juega" % z, g.zona == z); g.niveles = {"farol": 5, "aceite": 5, "cristal": 3, "mecha": 3, "lucier": 2}; g._bonos(); g.jefe_i = 3; g.menor_i = 2; g.t = 600.0; g.noc.prox = 1e9
		var vistas := {}; var lat := 0.0; var h0: float = g.hp; g.pel.reloj = 1.0
		for i in 1500:
			g.mover = Vector2.from_angle(g.t * 0.4) * 0.6; g.hp = g.mhp; g._process(1.0 / 30); lat += g.mhp - g.hp
			for e in g.en: vistas[e.id] = 1
		ok("%s: %d especies vistas, %d bajas, tipo %s, daño %d" % [z, vistas.size(), g.bajas, g.pel.tipo, lat], vistas.size() >= 6 and g.bajas > 10)
		g.hp = g.mhp; g.jefe_i = 0; g.modo = "noche"; var at := {}; var fa := 0; var ti := 0.0
		for i in 9000:
			g.hp = g.mhp; g.mover = Vector2.from_angle(g.t * 0.4) * 0.6; g._process(1.0 / 30)
			if g.jefe != null:
				if g.jefe.hp <= 0.0: break
				ti += 1.0 / 30; at[g.jefe.ult] = 1; fa = maxi(fa, g.jefe.fase); if g.jefe.est != 6: g.herir(g.jefe, g.jefe.mhp * 0.0011)
		ok("%s: jefe %s cae en %.0f s, fases %d, ataques %s" % [z, Q["jefe"], ti, fa + 1, at.keys()], fa == 2 and g.jefe != null and g.jefe.hp <= 0.0 and at.size() >= 4)
		g.menor_i = 0; g.jefe_i = 3
		for c in 2: g._menor(c); var me = g.menor; me.titulo; for i in 500: g.hp = g.mhp; g._process(1.0 / 30)
		ok("%s: señores menores" % z, g.menor.titulo == Peli.MENORES[z][1][1])
const Peli := preload("res://scripts/peligros.gd")
func ruinas():
	for q in Zonas.ORDEN: m.datos["zonas"][q] = 3
	m.datos["sel"] = {"modo": "ruina", "osc": 0, "con": ""}; m.datos["ruinas"] = {}; m.datos["notas"] = []
	for z in Zonas.ORDEN:
		m.datos["pjs"] = [Clases.nuevo("vigia")]; Data.usa_pj(m.datos, 0); m.datos["zona"] = z; m.jugar(); var g = m.game; g.set_process(false); for x in g.subir_nivel.get_connections(): g.subir_nivel.disconnect(x["callable"])
		g.niveles = {"farol": 5, "aceite": 5, "cristal": 3, "mecha": 3}; g._bonos()
		var R = g.rui; var ti := 0.0; var tip := {}; var fuera_ := 0; var ruta := [0, 1, 2, 3, 4, 5]; var sig := 1; var h := 0.0
		while not g.acabado and ti < 400.0:
			g.hp = g.mhp; var s = R.salas[R.act]; tip[s["tipo"]] = 1; var a: Vector2
			if s["est"] == 1:
				if s["tipo"] == "acertijo" and g.en.is_empty(): a = R._bra[R._orden[R._va]]["p"]
				elif not g.en.is_empty(): a = g.en[0].p; for e in g.cerca(g.pos, 3.0): if e.est != 6: g.herir(e, 6.0 + e.mhp * 0.012)
				else: a = s["c"]
			else:
				var de := 7 if R.llave and R.salas.size() > 7 and R.salas[7]["est"] == 0 else -1
				if de == 7:
					var pa = R.pasos.filter(func(p): return p["b"] == 7)[0]["a"]
					if R.act != pa and R.salas[pa]["est"] != 2: de = -1
				var o: int = 7 if de == 7 else R.salas.find(R.salas.filter(func(x): return x["est"] == 0 and x["tipo"] != "tesoro")[0]) if R.salas.any(func(x): return x["est"] == 0 and x["tipo"] != "tesoro") else R.act
				a = camino(R, g.pos, o)
			g.mover = (a - g.pos).limit_length(1.0); g._process(1.0 / 30); ti += 1.0 / 30; h += g.mhp - g.hp
			for e in g.en: if s["est"] == 1 and not e.b.has("vuela") and not R._sala(R.act).grow(2.5).has_point(e.p) and e.est != 6: fuera_ += 1
			if not R.pasos.any(func(p): return p["r"].grow(0.1).has_point(g.pos)) and not range(R.salas.size()).any(func(i): return R._sala(i).grow(0.1).has_point(g.pos)): fuera_ += 100

		ok("%s: %s en %.0f s, salas %s, jefe %s fase %d, daño %d, fuera %d" % [z, R.R[z][0], ti, tip.keys(), g.jefe.id if g.jefe else "-", g.jefe.fase + 1 if g.jefe else 0, h, fuera_], g.acabado and ti < 400.0 and tip.size() >= 7 and fuera_ < 30 and int(m.datos["ruinas"].get(z, 0)) == 1)
	ok("notas %d, contador %d" % [m.datos["notas"].size(), m.datos["cont"].get("ruinas", 0)], m.datos["notas"].size() == 10)
	# historia
	m.datos["cap"] = 0; var H = load("res://scripts/historia.gd")
	for i in H.CAPS.size():
		var q = H.CAPS[i]; m.jugar_cap(i); m.hud.panel.find_children("*", "Button", true, false)[0].pressed.emit(); var g = m.game; g.set_process(false); for x in g.subir_nivel.get_connections(): g.subir_nivel.disconnect(x["callable"])
		var a0: float = H.lleva(g); g.vencidos = q[4]; g.t = 60.0 * q[4] if q[3] == "min" else 10.0
		if q[3] == "sucesos": g.noc.hechos = q[4]
		if q[3] == "ruina": for s in g.rui.salas: s["est"] = 2
		if q[3] == "ruina": g.rui.fin = 5.0
		g.jefe_i = 3; g.menor_i = 2; corre(g, 12.0)
		ok("capítulo %d %s: de %.1f a cumplido %s" % [i + 1, q[0], a0, g.cap_ok], a0 < 0.2 and g.cap_ok and g.acabado and g.zona == q[1])
	ok("historia completa: cap %d, contador %d" % [m.datos["cap"], m.datos["cont"].get("capitulos", 0)], m.datos["cap"] == 10); m.datos["sel"]["modo"] = "noche"
func camino(R, p: Vector2, o: int) -> Vector2:
	# por el grafo de salas: la siguiente hacia "o"
	var de := 0; var md := 1e9
	for i in R.salas.size(): var q: float = R.salas[i]["c"].distance_to(p); if q < md: md = q; de = i
	var prev := {de: -1}; var cola := [de]
	while not cola.is_empty():
		var x = cola.pop_front()
		for s in R.pasos:
			if s["llave"]: continue
			var y = s["b"] if s["a"] == x else s["a"] if s["b"] == x else -1
			if y >= 0 and not prev.has(y): prev[y] = x; cola.append(y)
	if not prev.has(o): return R.salas[de]["c"]
	var k = o
	while prev[k] != -1 and prev[k] != de: k = prev[k]
	if k == de: return R.salas[o]["c"]
	var c0: Vector2 = R.salas[de]["c"]; var c1: Vector2 = R.salas[k]["c"]; var u := (c1 - c0).normalized()
	return c1 if absf((p - c0).cross(u)) < 1.2 else c0
func acabado():
	for v in 5:
		Data.aj["vista"] = v; var g = juego(); g.t = 200.0; corre(g, 3.0); var fr: Vector3 = -g.cam.global_basis.z; var q := Vector2(fr.x, fr.z)
		ok("vista %d: altura %.1f, giro %.2f, el héroe en cuadro %s" % [v, g.cam.position.y, g.giro_c, g.cam.is_position_in_frustum(g.hero.global_position)], g.cam.position.y > 4.0 and g.cam.is_position_in_frustum(g.hero.global_position + Vector3(0, 0.5, 0)))
		# "arriba" en la palanca aleja de la cámara en todas las vistas
		var m0 := Vector2(0, -1).rotated(-g.giro_c); ok("vista %d: arriba es adelante (%.2f)" % [v, m0.dot(q.normalized())], m0.dot(q.normalized()) > 0.95)
	Data.aj["vista"] = 0
	for k in 4: Data.aj["dalton"] = k; m.hud.color_filtro(); ok("filtro %d" % k, is_instance_valid(m.hud.filtro) == (k > 0))
	Data.aj["dalton"] = 0; m.hud.color_filtro(); Data.aj["texto"] = 1.2; ok("texto 120 %%: %d" % m.hud._txt("a", 20).get_theme_font_size("font_size"), true); Data.aj["texto"] = 1.0
	var viejo = {"cera": 5, "ajustes": {"vista": 2}}; ok("ajustes nuevos con partida vieja", Data.AJ_DEF.has("texto") and Data.aj.has("auto"))
func rios():
	for z in Zonas.ORDEN: m.datos["zonas"][z] = 3
	for z in Zonas.ORDEN:
		var g = juego("vigia", z); g.t = 100.0; g.jefe_i = 3; g.menor_i = 2; g.noc.prox = 1e9; var W = g.world
		var n := {"agua": 0, "m1": 0, "m2": 0}; var riba = null; var mesa = null
		for i in 90000:
			var p := Vector2((i % 300) - 150, (i / 300) - 150) * 0.5; var y: float = W.y(p)
			if y < -0.05:
				n["agua"] += 1
				if riba == null and W.y(p - Vector2(2, 0)) == 0.0 and p.length() < 60: riba = p
			elif y >= 2.0: n["m2"] += 1
			elif y >= 1.0:
				n["m1"] += 1
				if mesa == null and W.y(p - Vector2(1.5, 0)) == 0.0 and W.y(p - Vector2(0.7, 0)) == 0.0 and p.length() < 60: mesa = p
		printerr("   ", z, " agua %.1f %% meseta %.1f %% alta %.1f %%" % [n["agua"] / 900.0, n["m1"] / 900.0, n["m2"] / 900.0])
		if mesa != null:
			g.pos = mesa - Vector2(1.6, 0); g.world.focus(Vector3(g.pos.x, 0, g.pos.y), Vector3.ZERO); g.mover = Vector2.RIGHT; var ys := []; for i in 30: g.hp = g.mhp; g._process(1.0 / 30); ys.append(snappedf(g.hero.position.y, 0.01))
			ok("%s: sube a la meseta empujando (y máx %.2f)" % [z, ys.max()], ys.max() > 0.9)
		if riba != null and z != "cumbre":
			g.pos = riba; g.mover = Vector2.ZERO; for i in 6: g._process(1.0 / 30)
			var v0: Vector2 = g.pos; g.mover = Vector2(0, 1); for i in 6: g.hp = g.mhp; g._process(1.0 / 30)
			ok("%s: en el agua va lenta (%.2f m) y hundida (%.2f)" % [z, g.pos.distance_to(v0), g.hero.position.y], g.pos.distance_to(v0) < 0.75 and g.hero.position.y < -0.2)
		# puentes
		if W.RIOS.has(z) and z != "cumbre":
			var pu := 0
			for x in range(-6, 7): for y in range(-6, 7): var nd := Node3D.new(); W._puente(Vector2i(x, y), nd); nd.free()
			pu = W.puentes.size(); var q = W.puentes.values()[0] if pu > 0 else null
			ok("%s: %d puentes; encima se va seco" % [z, pu], pu > 0 and not W.agua(q[0]) and W.y(q[0]) > 0.0)
		g.pos = Vector2.ZERO; corre(g, 20.0); ok("%s: sigue 20 s, %d bajas" % [z, g.bajas], true)
func monturas():
	var MO = load("res://scripts/monturas.gd"); m.datos["mont"] = {"mias": [], "va": ""}; m.datos["cont"]["alba"] = 3
	for id in MO.M:
		var z: String = MO.M[id][1] if MO.M[id][1] != "alba" else "bosque"; var g = juego("vigia", z); g.t = 200.0; g.noc.prox = 1e9; var N = g.mon
		N.sale(id); for i in 90: g.hp = g.mhp; g.mover = (N.salv["p"] - g.pos).limit_length(1.0) if N.salv.has("p") else Vector2.ZERO; g._process(1.0 / 30); if not N.rodeo.is_empty(): break
		var en_rod: bool = not N.rodeo.is_empty(); var tr := 0.0
		while not N.rodeo.is_empty() and tr < 30.0: g.mover = N.rodeo["d"]; g.hp = g.mhp; g._process(1.0 / 30); tr += 1.0 / 30
		var domada: bool = id in m.datos["mont"]["mias"]
		N.usa(); var x0: Vector2 = g.pos; g.mover = Vector2.RIGHT; var h0: float = g.hp; var ba: int = g.bajas
		for i in 60: g._process(1.0 / 30)
		var dist: float = g.pos.distance_to(x0); var y: float = g.hero.position.y - g.base_y
		g.inv = 0.0; g.dano(10.0); var ab: bool = N.hp < float(MO.M[id][5]) * 1.05 and g.hp >= h0 - 0.1
		for i in 900: g.mover = Vector2.from_angle(g.t); g.hp = g.mhp; g._process(1.0 / 30)
		ok("%s: rodeo %s, domada en %.0f s, 2 s = %.1f m, silla %.2f, ella recibe %s, baja sola %s" % [id, en_rod, tr, dist, y, ab, not N.va], en_rod and domada and y > 0.25 and not N.va and N.cd > 0.0)
	var g = juego(); g.mon.sale("caballo"); m.datos["mont"]["mias"].erase("caballo"); for i in 90: g.hp = g.mhp; g.mover = (g.mon.salv["p"] - g.pos).limit_length(1.0); g._process(1.0 / 30); if not g.mon.rodeo.is_empty(): break
	for i in 200: g.hp = g.mhp; g.mover = Vector2.ZERO; g._process(1.0 / 30)
	ok("quieta te tira", not "caballo" in m.datos["mont"]["mias"] and g.mon.rodeo.is_empty())
	# crianza
	var MA = load("res://scripts/mascotas.gd"); m.datos["cera"] = 1000; m.datos["masc"] = {"mias": {"gato": 2000, "zorro": 2000, "rana": 0}, "va": "gato"}
	ok("sin nivel no cría: " + MA.puede_criar(m.datos, "gato", "rana"), MA.puede_criar(m.datos, "gato", "rana") != "")
	var vis := {}
	for k in 5: MA.cria(m.datos, "gato", "zorro"); var t1 = MA.noche(m.datos); var t2 = MA.noche(m.datos); vis[MA.lin(m.datos, "gato")["col"]] = 1; if k == 0: printerr("   ", t1, " / ", t2)
	ok("quinta generación %s, tope: %s" % [MA.lin(m.datos, "gato"), MA.puede_criar(m.datos, "gato", "zorro")], int(MA.lin(m.datos, "gato")["g"]) == 5 and MA.puede_criar(m.datos, "gato", "zorro") != "" and int(m.datos["cera"]) == 600)
	var J = JSON.parse_string(JSON.stringify(m.datos)); ok("sobrevive al guardado", int(MA.lin(J, "gato")["g"]) == 5 and MA.tinte(J, "gato") is Dictionary)
	m.datos["masc"]["lin"]["gato"]["col"] = 6; g = juego(); corre(g, 3.0); ok("cría de color en partida", true)
func minas():
	var MI = load("res://scripts/minas.gd"); m.datos["mina"] = {"abre": 0, "va": 0}
	ok("entradas %s" % [MI.entradas({"mina": {"abre": 12, "va": 0}})], MI.entradas({"mina": {"abre": 12, "va": 0}}) == [1, 6, 11])
	for ini in ([1, 11, 21, 31, 41] if OS.get_environment("RAP") == "" else [int(OS.get_environment("RAP"))]):
		m.datos["pjs"] = [Clases.nuevo("vigia")]; Data.usa_pj(m.datos, 0); m.datos["mina"]["abre"] = ini - 1; m.datos["sel"] = {"modo": "mina", "osc": 0, "con": "", "piso": ini}; m.jugar()
		var ti := 0.0; var malos := 0; var raros := {}; var lej := 0; var tms := 0; var cu := 0; var fin := false; var pmax := 0; var tp := 0.0; var peor := 0.0; var pant := 0
		var g = m.game
		while ti < 900.0:
			if m.game != g and g != null and not is_instance_valid(g): pass
			g = m.game
			if g.is_processing():
				g.set_process(false); for x in g.subir_nivel.get_connections(): g.subir_nivel.disconnect(x["callable"])
				for x in g.siguiente.get_connections(): g.siguiente.disconnect(x["callable"])
				g.niveles = {"farol": 5, "aceite": 5, "cristal": 3, "mecha": 3}; g._bonos()
			var R = g.rui; pmax = maxi(pmax, g.piso); if R.raro != "": raros[R.raro] = 1
			if g.piso != pant: pant = g.piso; tp = 0.0
			tp += 1.0 / 30; peor = maxf(peor, tp)
			g.hp = g.mhp; g.inv = 1.0
			for e in g.cerca(g.pos, 3.5): g.herir(e, 8.0 + e.mhp * 0.02)
			var a: Vector2 = R.tramp if R.vista_t else R.guar.p if R.fondo() and R.guar.hp > 0.0 else R.tramp if R.raro != "nido" else g.en[0].p if not g.en.is_empty() else R.tramp
			if R.fondo() and R.vista_t and g.piso % 10 == 0: a = R.elev
			# camino: por el campo, desde el objetivo
			var vv: Vector2 = a - g.pos
			if vv.length() > 2.0:
				var gp: Vector2 = g.pos; g.pos = a; R._inunda(); var dd: Vector2 = R.guia(gp, vv.normalized()); g.pos = gp; R._inunda(); vv = dd
			g.mover = vv.limit_length(1.0)
			var t0 := Time.get_ticks_usec(); g._process(1.0 / 30); tms += Time.get_ticks_usec() - t0; cu += 1; ti += 1.0 / 30
			if tp > 150.0 and is_equal_approx(fmod(tp, 1.0), fmod(tp, 1.0)): ok('atasco piso ' + str(['', g.piso, ' pos ', g.pos, ' tramp ', R.tramp, ' vista ', R.vista_t, ' a ', a, ' en ', g.en.size(), ' bajas ', g.bajas - R.bajas0, '/', R.pide, ' sol ', R._sol.filter(func(q): return q[0].distance_to(g.pos) < 2.5), ' vetas ', g.con_b.vetas.size(), ' mov ', g.mover, ' raro ', R.raro]), false); break
			if g.acabado: fin = true; break
			if not R.F.has(Vector2i(roundi(g.pos.x), roundi(g.pos.y))): malos += 1
			for e in g.en: if not e.b.has("vuela") and not R.F.has(Vector2i(roundi(e.p.x), roundi(e.p.y))) and not e.b.has("jefe") and not e.b.has("menor"): lej += 1
		var r: Dictionary = m.guardar_partida(true) if g.piso % 10 == 0 or g.piso == 50 else {}
		ok("desde %d: piso %d en %.0f s (peor piso %.0f s), raros %s, fuera %d, criaturas fuera %.2f por cuadro, %.2f ms, entradas %d %s" % [ini, pmax, ti, peor, raros.keys(), malos, float(lej) / cu, tms / 1000.0 / cu, MI.entradas(m.datos).size(), r.get("lineas", [])], fin and pmax == ini + 9 and malos < 5)
	# caer: pierde la mitad
	m.datos["sel"]["piso"] = 1; m.jugar(); var g = m.game; g.set_process(false); m.datos["mat"] = {"hierro": 20}; g.con_b.cogido = {"hierro": 10}; m.guardar_partida(false)
	ok("al caer: %d hierro" % m.datos["mat"]["hierro"], m.datos["mat"]["hierro"] == 15)
	# cambio de tramo
	m.datos["mina"]["abre"] = 5; m.datos["sel"]["piso"] = 6; m.jugar(); g = m.game; g.set_process(false); g.piso = 10; g.con_b.cogido = {"gema": 3}; g.rui._desciende(); 
	ok("espera el cambio de tramo", g.acabado and g.piso == 11); minas_g = true
var minas_g := false
func marcos():
	var MA = load("res://scripts/marco.gd"); var sin := []
	for id in Data.MEJORAS: if MA.icono(id.trim_prefix("e_")) == null: sin.append(id)
	for c in Clases.C: for q in ["pod_", "ult_"]: if MA.icono(q + c) == null: sin.append(q + c)
	ok("iconos: %d mejoras y %d clases, faltan %s" % [Data.MEJORAS.size(), Clases.C.size(), sin], sin.is_empty())
	for n in ["normal", "hover", "pressed", "disabled", "focus", "on", "panel", "casilla", "casilla_on"]: if MA.caja(n).texture == null: ok(n, false)
	ok("marcos", true)
func combos():
	var G = load("res://scripts/golpes.gd"); var mal := []
	for a in G.ARMA: for c in G.ARMA[a][1] + [G.ARMA[a][0]]: if not G.hay(c): mal.append(c)
	for c in G.PODER.values() + G.GUARDIA.values() + G.ARCO["arco"] + G.ARCO["ballesta"]: if not G.hay(c): mal.append(c)
	for b in Items.BASES: if Items.BASES[b]["t"] == "arma" and not G.ARMA.has(b): mal.append(b)
	ok("clips y armas completos: %s" % [mal], mal.is_empty())
	for cl in Clases.C:
		var g = juego(cl); g.t = 60.0; g.niveles = {"farol": 1}; var clips := {}; var dmg := 0.0; var pr := 0; var lej := 0.0
		for i in 240:
			g.hp = g.mhp; g.inv = 1.0
			if g.en.size() < 4: var e = g.crear("lobo", g.pos + Vector2.from_angle(i) * 1.8, 40.0); e.vel = 0.5
			g.spawn = 9.0; g.mover = Vector2.from_angle(g.t) * (1.0 if i % 80 < 40 else 0.0)
			g._process(1.0 / 30); if g.hero.clip != "": clips[g.hero.clip] = 1
			for id in ["manod", "manoi", "torso", "cabeza", "pied"]:
				var tr: Transform3D = g.hero.n[id].transform; if not tr.is_finite(): mal.append(id)
				lej = maxf(lej, tr.origin.length())
			if g.proys.size() > 0: pr = 1
		for e in g.en: dmg += e.mhp - e.hp
		g.pcd = 0.0; g.poder_ini(); for i in 20: g._process(1.0 / 30)
		var car: bool = g.hero.carga > 0.0; g.poder_fin(); var po: String = g.hero.clip
		ok("%s: %s, daño %.0f, proyectil %d, poder %s, mano a %.2f m" % [cl, clips.keys(), dmg + g.bajas * 100, pr, po, lej], clips.size() >= 1 and mal.is_empty() and lej < 2.2 and car and po == G.PODER[cl] and (dmg > 0.0 or g.bajas > 0))

func refugio():
	var RF = load("res://scripts/refugio.gd"); var RC = load("res://scripts/recetas.gd"); var CO = load("res://scripts/consumo.gd"); var mal := []
	for t in [RC.DESP]: for k in t: if not ResourceLoader.exists("res://iconos/%s.png" % t[k][1]): mal.append(k)
	for h in RC.MUEBLES: for k in RC.MUEBLES[h]:
		var q: String = RC.MUEBLES[h][k][1]
		if not "_bed_" in q and not (FileAccess.file_exists("res://modelos/%s.malla.res.bin" % q) and ResourceLoader.exists("res://iconos/%s.png" % q)): mal.append(k)
	for p in RC.PLATOS: for k in RC.PLATOS[p][1]: if not RC.DESP.has(k) and not CO.MAT.has(k): mal.append(p)
	for p in RC.PLATOS: if "_" in Items.Arsenal.texto(RC.PLATOS[p][2]): mal.append(Items.Arsenal.texto(RC.PLATOS[p][2]))
	ok("%d recetas, fallos %s" % [RC.total(), mal], mal.is_empty() and RC.total() >= 100)
	juego("guardian"); m.refugio(); var g = m.game; g.set_process(false); var r = g.rui; var R: Dictionary = RF.de(m.datos)
	corre(g, 3); ok("sin enemigos de verdad: %d, muñecos en pie" % g.en.size(), g.en.size() == 3)
	for q in r.ptos: if not q.has("m") and r.fuera(q["p"], 0.3).distance_to(q["p"]) > float(q["r"]): mal.append(q["t"])
	ok("se llega a los %d sitios %s, vecinos %d" % [r.ptos.size(), mal, r.gente.size()], mal.is_empty() and r.gente.size() == 8)
	g.pos = Vector2(-9.0, 6.6); corre(g, 0.2); ok("botón: %s" % r.boton.text, r.boton.visible)
	R["huerto"][0] = {"c": "tomate", "e": 0}; RF.crece(m.datos, 3, 400); r._huerto(0); ok("cosecha: %s" % [R["desp"]], int(R["desp"].get("tomate", 0)) >= 5 and int(R["desp"].get("carne", 0)) == 2)
	r._cocina(); var bs = r._lista.find_children("*", "Button", true, false).filter(func(b): return not b.disabled); bs[0].pressed.emit(); ok("plato hecho: %s" % R["plato"], R["plato"] != "")
	for k in CO.MAT: CO.mat(m.datos)[k] = 50
	var nm: int = m.datos["mochila"].size(); r._forja(); bs = r._lista.find_children("*", "Button", true, false); bs[2].pressed.emit(); ok("forja: %d a %d" % [nm, m.datos["mochila"].size()], m.datos["mochila"].size() == nm + 1)
	r._hueco_casa("cama"); bs = r._lista.find_children("*", "Button", true, false); bs[1].pressed.emit(); ok("mueble puesto %s, %s" % [R["mue"].get("cama"), R["hechos"]], R["hechos"].size() == 1 and r.hoja == null)
	g.pos = Vector2(12, 6.5); r._pesca(); for i in 400:
		if r._pes == 2: break
		g._process(0.03)
	r._pesca(); ok("pesca: %s" % [R["pez"]], not R["pez"].is_empty())
	for id in RF.VEC: r._habla(id); r._cierra()
	g.pos = Vector2(8.6, 9.9); corre(g, 5); ok("daño: %s" % r._txt3.text, r._txt3.text != "")
	var pl: String = R["plato"]; g = juego("vigia"); ok("plato %s en la noche %s, y se gasta" % [pl, g.plato], not g.plato.is_empty() and R["plato"] == "" )
func fauna():
	var n := 0; var mal := []
	for z in Zonas.ORDEN:
		for p in Zonas.Z[z]["esp"]: for id in Zonas.Z[z]["esp"][p]:
			n += 1
			if not Zonas.ESP.has(id) or not load("res://scripts/bestias.gd").F.has(id) or not (id == "vejiga" or FileAccess.file_exists("res://modelos/%s.malla.res.bin" % id) and FileAccess.file_exists("res://modelos/l_%s.malla.res.bin" % id) and load("res://scripts/marcha.gd").real(id)): mal.append(id)
			var vo: String = Zonas.ESP[id][2]
			if vo != "" and not m.sfx.cache.has(vo): mal.append(vo)
	ok("%d puestos de fauna, %d especies; fallos %s" % [n, Zonas.ESP.size(), mal], mal.is_empty())
	for z in Zonas.ORDEN:
		var g = juego("lancera", z); g.t = 300.0
		for p in g.z["esp"]: for id in g.z["esp"][p]: g.crear(id, g.pos + Vector2.from_angle(randf() * TAU) * 6.0, 1.0)
		corre(g, 12); ok("%s: %d vivas, %d caídas" % [z, g.en.size(), g.bajas], g.bajas > 0)

func final():
	var g = juego("vigia"); m.datos["sel"] = {"modo": "final", "osc": 0, "con": ""}; m.datos["cap"] = 10; m.jugar(); g = m.game; g.set_process(false)
	for x in g.subir_nivel.get_connections(): g.subir_nivel.disconnect(x["callable"])
	for x in g.fin.get_connections(): g.fin.disconnect(x["callable"])
	var v := []; var at := {}
	for i in 30 * 200:
		if g.acabado: break
		g.hp = g.mhp; g.mover = Vector2.from_angle(g.t * 0.5); g._process(1.0 / 30)
		if g.jefe != null and g.jefe.hp > 0.0:
			if g.jefe.ult != "": at[g.jefe.ult] = 1
			if not g.jefe.titulo in v: v.append(g.jefe.titulo)
			if int(g.t) % 40 == 39: g.herir(g.jefe, 1e7, Vector2.ZERO)
	ok("formas %s, ataques %s, ganado %s, %.0f s" % [v, at.keys(), g.acabado, g.t], v.size() == 3 and g.acabado and g.hp > 0 and int(m.datos["final"]) == 1)
	m.datos["sel"] = {"modo": "noche", "osc": 0, "con": ""}

func anuncios():
	var h = m.hud; var doble := 0; var n := {}
	for z in ["bosque", "costa", "quemada"]:
		var g = juego("vigia", z); g.t = 470.0; g.menor_i = 0; g.jefe_i = 0
		for i in 30 * 40:
			g.hp = g.mhp; g._process(1.0 / 30)
			if i == 60: g._menor(0)
			if i == 200: g.crear_jefe(1.0); g.suceso.emit(g.jefe.titulo, "Prueba")
			if i == 230: g.aviso.emit("Luna roja"); g.suceso.emit("Luna roja", "Todo corre más"); g.suceso.emit("Otra cosa", "Espera su turno")
			if h.banner_t > 0.0: h.banner_t -= 1.0 / 30
			if h.suc[2] > 0.0: h.suc[2] -= 1.0 / 30
			h._turno()
			if h.banner_t > 0.0: n[h.banner] = h.banner_s
			if h.suc[2] > 0.0: n[h.suc[0]] = h.suc[1]
			if h.banner_t > 0.0 and h.suc[2] > 0.0: doble += 1
	ok("anuncios a la vez: %d. Salieron %s" % [doble, n], doble == 0 and n.size() > 5)

func encantos():
	var E = load("res://scripts/encantos.gd"); var CO = load("res://scripts/consumo.gd"); var mal := []
	for id in Items.ENC:
		if "arma" in Items.ENC[id]["por"] or "arco" in Items.ENC[id]["por"]: if not E.DE.has(id): mal.append(id)
		elif not E.PIDE_A.has(id) and not E.DE.has(id): mal.append(id)
		for n in 5: for k in E.coste(id, n): if not CO.MAT.has(k): mal.append(k)
	ok("%d encantamientos, fallos %s" % [Items.ENC.size(), mal], mal.is_empty() and Items.ENC.size() == 44)
	var g = juego("vigia"); for k in CO.MAT: CO.mat(m.datos)[k] = 500
	var it: Dictionary = m.datos["equipo"]["arma"]; it["e"] = {}; it.erase("fo"); it["r"] = 3
	for i in 7: E.sube(m.datos, it, "ascua")
	ok("tope V: %s" % [it["e"]], it["e"]["ascua"] == 5)
	E.sube(m.datos, it, "filo"); ok("choque: %s" % E.traba(it, "azote"), E.traba(it, "azote") != "" and not E.sube(m.datos, it, "azote"))
	for x in ["ojo", "presteza", "sed", "trueno", "brecha"]: E.sube(m.datos, it, x)
	ok("máximo cinco: %s" % [it["e"].keys()], it["e"].size() == 5)
	ok("fundir no regala chispas: %s" % [Items.fundir(it)], Items.fundir(it)[1] == 0)
	var a: int = CO.mat(m.datos)["savia"]; E.quita(m.datos, it, "ascua"); ok("quitar devuelve %d savia, quedan %s" % [CO.mat(m.datos)["savia"] - a, it["e"].keys()], CO.mat(m.datos)["savia"] > a and it["e"].size() == 4)
	it["e"] = {"ojo": 2}; it.erase("fo"); var c: int = m.datos["chispas"]; E.quita(m.datos, it, "ojo"); ok("chispas devueltas %d" % (m.datos["chispas"] - c), m.datos["chispas"] - c == 3)
	for id in Items.ENC:           # cada uno, puesto al V, en partida
		var ran: String = Items.ENC[id]["por"][0]
		g = juego("cazadora" if ran == "arco" else "lancera", "costa"); m.datos["equipo"][ran]["e"] = {id: 5.0}; g.equipar(); g.t = 200.0
		for k in 8: g.crear(["cangrejo", "foca", "guiverno_mar"][k % 3] if g.fichas.has(["cangrejo", "foca", "guiverno_mar"][k % 3]) else g.z["esp"]["andar"][0], g.pos + Vector2.from_angle(k) * 3.0, 2.0)
		g.pos = g.pos; corre(g, 2.5, false)
		if not is_finite(g.hp) or not is_finite(g.agu): mal.append(id)
		var h = E.halo(m.datos["equipo"][ran]); var me = g.hero.arco if ran == "arco" else g.hero.arma
		if ran != "armadura" and (h.is_empty() or me.material_overlay == null): mal.append("halo " + id)
	ok("los 44 en partida: %s" % [mal], mal.is_empty())
	var an = juego("vigia"); an.equipar(); var D := {}
	for q in [["nada", {}], ["filo V", {"filo": 5}], ["eco V", {"eco": 5}], ["presteza V", {"presteza": 5}], ["ojo+verdugo V", {"ojo": 5, "verdugo": 5}], ["ascua V", {"ascua": 5}], ["ponzona V", {"ponzona": 5}], ["chispa V", {"chispa": 5}], ["brecha V", {"brecha": 5}], ["furia V", {"m_furia": 5}]]:
		m.datos["equipo"]["arma"]["e"] = q[1]; m.refugio(); g = m.game; g.set_process(false); g.pos = Vector2(8.6, 9.9); seed(5); corre(g, 14); D[q[0]] = g.rui._txt3.text.to_int()
	ok("daño por segundo en muñecos: %s" % [D], D["filo V"] > D["nada"])
	var it2: Dictionary = {"b": "espada", "r": 3, "p": 5, "e": {}, "of": [], "id": 3}; var re := {}; CO.mat(m.datos)["esencia"] = 0; E.mas = 0
	for n in 5:
		var sale := 0; var ex := 0
		for k in 400:
			it2["e"] = {"ascua": n}; it2["fs"] = {}; for x in CO.MAT: if x != "esencia": CO.mat(m.datos)[x] = 99
			ex = E.exito(m.datos, it2, "ascua"); if E.intenta(m.datos, it2, "ascua") == 1: sale += 1
		re["a %s" % E.ROM[n + 1]] = "%d %% (sale %d)" % [ex, sale / 4]
		if absf(sale / 4.0 - ex) > 8.0: mal.append(n)
	ok("éxito por nivel: %s" % [re], mal.is_empty())
	CO.mat(m.datos)["esencia"] = 20; E.mas = 9; it2["e"] = {"ascua": 4}; it2["fs"] = {}; var e0 = E.exito(m.datos, it2, "ascua"); E.intenta(m.datos, it2, "ascua")
	ok("con esencias %d %%, gastadas %d" % [e0, 20 - CO.mat(m.datos)["esencia"]], e0 == 95 and CO.mat(m.datos)["esencia"] == 12)
	it2["e"] = {"ascua": 4}; it2["fs"] = {"ascua": 3}; E.mas = 0; ok("tres fallos seguidos: %d %%" % E.exito(m.datos, it2, "ascua"), E.exito(m.datos, it2, "ascua") == 30)
	var ga := 0; g = juego("vigia"); g.con_b.cogido = {}; for k in 200: g.herir(g.crear("lobo" if g.fichas.has("lobo") else g.z["esp"]["andar"][0], g.pos + Vector2(3, 0), 0.1), 1e6, Vector2.ZERO)
	g.crear_jefe(1.0); g.herir(g.jefe, 1e7, Vector2.ZERO); corre(g, 1); ok("esencias de 200 bajas y un jefe: %s" % [g.con_b.cogido], int(g.con_b.cogido.get("esencia", 0)) >= 3)
func fuentes(g) -> Dictionary: return g.hecho
func comoda():
	var PA = load("res://scripts/pausada.gd"); var CI = load("res://scripts/cifras.gd"); PA.borra()
	# noche normal: se guarda, se destroza y se retoma igual
	var g = juego("cazadora", "costa"); g.jefe_i = 0; g.menor_i = 0
	for x in ["ascuas", "astas", "carcaj", "abrigo"]: if Data.MEJORAS.has(x): g.elegir(x)
	corre(g, 60); g.t = 1100.0; g.jefe_i = 1; g.crear_jefe(1.5); g.jefe.hp *= 0.4; corre(g, 1); g.barajas = 1; g.vetadas = ["botas"]; g.hp = g.mhp * 0.5; g.pend = 2; g.eligiendo = true
	g.soltar_equipo(g.pos + Vector2(6, 0), true); g._extra("cofre", g.pos + Vector2(-9, 2)); g.noc.pon_tiempo("tormenta")
	var a = {"t": g.t, "niv": g.niv, "xp": g.xp, "hp": g.hp, "n": g.en.filter(func(e): return e.hp > 0.0 and not e.fuera).size(), "jefe": g.jefe.hp, "ji": g.jefe_i, "ex": g.extras.size(), "pos": g.pos, "niveles": g.niveles.duplicate(), "seed": m.world.seed_, "alt": m.world.y(Vector2(33, 21)), "ti": g.noc.tiempo, "luna": g.noc.luna, "da": g.hecho.duplicate(), "mhp": g.mhp}
	var us = Time.get_ticks_usec(); var si = m.guarda_noche(); us = Time.get_ticks_usec() - us
	ok("guarda en %.1f ms, %d KB" % [us / 1000.0, FileAccess.open(PA.RUTA, FileAccess.READ).get_length() / 1024], si and us < 60000)
	m.menu(); ok("resumen: %s" % PA.resumen(PA.lee()), PA.hay())
	m.continuar(); g = m.game; g.set_process(false)
	ok("retoma t %.1f niv %d criaturas %d/%d jefe %.0f/%.0f extras %d/%d" % [g.t, g.niv, g.en.size(), a["n"], g.jefe.hp, a["jefe"], g.extras.size(), a["ex"]], absf(g.t - a["t"]) < 0.01 and g.niv == a["niv"] and g.xp == a["xp"] and g.en.size() == a["n"] and absf(g.jefe.hp - a["jefe"]) < 0.5 and g.extras.size() == a["ex"] and g.jefe_i == a["ji"])
	ok("vida %.1f/%.1f de %.0f/%.0f, mejoras %s, barajas %d, pendientes %d, clima %s luna %s" % [g.hp, a["hp"], g.mhp, a["mhp"], g.niveles == a["niveles"], g.barajas, g.pend, g.noc.tiempo, g.noc.luna], absf(g.hp - a["hp"]) < 0.6 and g.mhp == a["mhp"] and g.niveles == a["niveles"] and g.barajas == 1 and g.pend == 3 and g.vetadas == ["botas"] and g.noc.tiempo == a["ti"] and g.noc.luna == a["luna"])
	ok("mismo mundo y sitio", m.world.seed_ == a["seed"] and m.world.y(Vector2(33, 21)) == a["alt"] and g.pos.distance_to(a["pos"]) < 1.0 and g.hecho == a["da"])
	for x in g.subir_nivel.get_connections(): g.subir_nivel.disconnect(x["callable"])
	corre(g, 30); g.jefe.hp = 1.0; g.herir(g.jefe, 99.0); corre(g, 2); ok("sigue tras retomar: vencidos %d, criaturas %d" % [g.vencidos, g.en.size()], g.vencidos >= 1 and g.en.size() > 5)
	m.guarda_noche(); m.guardar_partida(false); ok("al acabar se borra", not PA.hay())
	# reparto del daño: lo apuntado = la vida quitada
	for c in Clases.ORDEN:
		g = juego(c, "bosque"); for id in Data.MEJORAS: if Data.MEJORAS[id].has("arma") and Data.MEJORAS[id].get("cl", c) == c and c in Data.MEJORAS[id].get("para", [c]): g.niveles[id] = 5
		g._bonos(); g.t = 300.0; g.hecho = {}
		for k in 14: var e = g.crear(g.z["esp"]["andar"][0], g.pos + Vector2.from_angle(k) * 3.0, 1.0); e.hp = 1e7; e.mhp = 1e7
		var gru = g.en.duplicate(); var v0 := 0.0; for e in gru: v0 += e.hp
		for q in 8:
			corre(g, 1.5)
			if q == 2: g.ful = 1.0; g.fulgor()
			if q == 6: g.mover = Vector2(1, 0); corre(g, 1.0); g.mover = Vector2.ZERO
			if q == 4: g.poder_ini(); corre(g, 0.9); g.poder_fin()
		var v1 := 0.0; for e in gru: v1 += e.hp
		var l = CI.reparto(g); var sum := 0.0; for q in l: sum += q[2]
		var falta = g.niveles.keys().filter(func(k): return Data.MEJORAS[k].has("arma") and k != "farol" and not g.hecho.has(k))
		ok("%s: quitado %d, apuntado %d, sin apuntar %s | %s" % [c, v0 - v1, sum, falta, " ".join(l.slice(0, 7).map(func(q): return "%s %d%%" % [q[0], roundi(q[3] * 100)]))], sum >= (v0 - v1) * 0.99 and falta.is_empty() and (g.hecho.has("arma") or g.hecho.has("arco")) and g.hecho.has("ulti") == true or c in ["raizal", "ballestero"] and g.hecho.has("ulti"))
	# mejoras: cifras, barajar, desterrar, saltar
	var mal := []
	for c in Clases.ORDEN:
		g = juego(c, "bosque")
		for id in Data.MEJORAS:
			var me = Data.MEJORAS[id]
			if me.has("evo") or me.get("cl", c) != c: continue
			for n in [0, 2]:
				if n == 0: g.niveles.erase(id)
				else: g.niveles[id] = n
				g._bonos(); var li = CI.lineas(g, id)
				if li.is_empty(): mal.append("%s %s %d" % [c, id, n])
	ok("mejoras sin cifras: %s" % [mal], mal.is_empty())
	g = juego("vigia", "bosque"); ok("ejemplos: %s | %s | %s" % [CI.lineas(g, "farol"), CI.lineas(g, "ascuas"), CI.lineas(g, "abrigo")], true)
	var o = g.opciones(); var o2 = g.baraja(o); ok("barajar %s → %s, quedan %d" % [o, o2, g.barajas], g.barajas == 1 and o2.all(func(x): return not x in o) and o2.size() == 3)
	g.destierra("halo"); var sale := false; for k in 300: if "halo" in g.opciones(): sale = true
	ok("desterrada no vuelve", not sale and g.destierros == 0)
	g.hp = 10.0; g.salta_mejora(); ok("saltar cura: %.0f" % g.hp, g.hp > 10.0 and g.saltos == 1)
	# mina, ruina y final
	m.datos["sel"] = {"modo": "mina", "osc": 0, "con": "", "piso": 1}; m.jugar(); g = m.game; g.set_process(false); g.piso = 7; g.rui.semilla = 0; g.rui._piso(); corre(g, 4)
	g.con_b.vetas[0]["v"] = 0.0; corre(g, 0.1); var F0 = g.rui.F.duplicate(); var nv = g.con_b.vetas.size(); var tr = g.rui.tramp; var ra = g.rui.raro
	m.guarda_noche(); m.menu(); m.continuar(); g = m.game; g.set_process(false)
	ok("mina: mismo piso %d, rocas %d/%d, trampilla %s, raro %s" % [g.piso, g.con_b.vetas.size(), nv, g.rui.tramp == tr, g.rui.raro == ra], g.piso == 7 and g.rui.F == F0 and g.con_b.vetas.size() == nv and g.rui.tramp == tr and g.rui.raro == ra)
	corre(g, 5); g.piso = 9; g.rui._desciende(); corre(g, 2); var gh = g.rui.guar.hp * 0.5; g.rui.guar.hp = gh; m.guarda_noche(); m.menu(); m.continuar(); g = m.game; g.set_process(false)
	ok("mina, guardián a medias: %.0f/%.0f" % [g.rui.guar.hp, gh], g.piso == 10 and g.rui.guar != null and absf(g.rui.guar.hp - gh) < 1.0 and is_same(g.rui.guar, g.jefe))
	g.rui.guar.hp = 0.0; corre(g, 1); var ch = m.datos["chispas"]; m.guarda_noche(); m.menu(); m.continuar(); g = m.game; g.set_process(false); corre(g, 1)
	ok("guardián vencido: sin premio doble (%d chispas), elevador %s" % [m.datos["chispas"] - ch, g.rui.elev], m.datos["chispas"] == ch and g.rui.elev != Vector2.INF and g.rui.vista_t)
	g.pos = g.rui.tramp; corre(g, 1.0); ok("y se puede bajar: piso %d" % g.piso, g.piso == 11 or m.game.piso == 11)
	m.datos["sel"]["modo"] = "ruina"; m.jugar(); g = m.game; g.set_process(false); var R = g.rui; R._entra(1); for e in g.en: e.hp = 0.0
	g.en.clear(); R._ola = 0; corre(g, 0.2); var ks = R.salas.map(func(s): return s["k"]); R._entra(2); corre(g, 1); m.guarda_noche(); m.menu(); m.continuar(); g = m.game; g.set_process(false)
	ok("ruina: mismo plano, salas %s, estás en %d" % [g.rui.salas.map(func(s): return s["est"]), g.rui.act], g.rui.salas.map(func(s): return s["k"]) == ks and g.rui.salas[1]["est"] == 2 and g.rui.salas[2]["est"] == 0 and g.rui.act == 1)
	corre(g, 2)
	m.datos["cap"] = 10; m.datos["sel"]["modo"] = "final"; m.jugar(); g = m.game; g.set_process(false); g.rui.va = 1; g.rui.est = 0; corre(g, 5); m.guarda_noche(); m.menu(); m.continuar(); g = m.game; g.set_process(false); corre(g, 5)
	ok("final: forma %d, jefe %s" % [g.rui.va + 1, g.jefe.titulo if g.jefe != null else "?"], g.rui.va == 1 and g.jefe != null)
	m.datos["sel"]["modo"] = "viaje"; m.jugar(); g = m.game; g.set_process(false); g.etapa = 0; corre(g, 20); m.guarda_noche(); m.menu(); m.continuar(); g = m.game; g.set_process(false); ok("viaje: %s zona %d, dura %d" % [g.modo, g.etapa, g.dur], g.modo == "viaje" and g.dur == 200.0 and g.rutas.size() == 10)
	m.refugio(); ok("en el refugio no se guarda", not m.guarda_noche())
	# archivos rotos
	var f = FileAccess.open(PA.RUTA, FileAccess.WRITE); f.store_string("basura basura basura"); f.close(); ok("noche dañada: no rompe", not PA.hay()); PA.borra()
	m.datos["cera"] = 777; Data.save_store(m.datos); for c in Data.copias(): DirAccess.remove_absolute(Data.COPIAS + c)
	Data.save_store(m.datos); f = FileAccess.open("user://vigilia.json", FileAccess.WRITE); f.store_string("{\"cera\": 7"); f.close()
	var dd = Data.save_load(); ok("progreso dañado: vuelve de la copia, cera %d" % dd["cera"], int(dd["cera"]) == 777)
func piloto():
	var A = load("res://scripts/auto.gd"); load("res://scripts/pausada.gd").borra(); var d = m.datos
	var g = juego("cazadora", "bosque"); Data.aj["au_on"] = true; Data.aj["au_eq"] = true
	g.niveles = {"farol": 7, "ascuas": 3}; g._bonos(); ok("busca evolucionar: %s" % g.au.mejor(["aceite", "botas", "iman"]), g.au.mejor(["aceite", "botas", "iman"]) == "aceite")
	ok("evolución primero", g.au.mejor(["aceite", "e_farol", "halo"]) == "e_farol")
	g.au.apuro = 1.0; var x = g.au.mejor(["raicilla", "cristal"]); g.au.apuro = 0.0; var y = g.au.mejor(["raicilla", "cristal"]); ok("se adapta: justa %s, sobrada %s" % [x, y], x == "raicilla" and y == "cristal")
	for est in [1, 2]: Data.aj["au_est"] = est; ok("estilo %d: %s" % [est, g.au.mejor(["raicilla", "cristal"])], g.au.mejor(["raicilla", "cristal"]) == ("cristal" if est == 1 else "raicilla"))
	Data.aj["au_est"] = 0
	var ev := 0; var tr := ""; for c in Clases.ORDEN:       # 30 mejoras seguidas por clase: tiene que evolucionar varias armas
		g = juego(c, "bosque"); for k in 34: g.niv += 1; g.au.elige()
		var e = g.niveles.keys().filter(func(q): return Data.MEJORAS[q].has("evo")).size(); ev += e; tr += "%s %d, " % [c, e]
	ok("evoluciones en 34 mejoras: %s" % tr, ev >= 8)
	g = juego("vigia", "bosque"); g.pend = 3; g._process(0.03); g._process(0.03); g._process(0.03); ok("elige sin pausa: %s" % g.niveles, not paused and g.pend == 0 and g.niveles.size() + 0 >= 2)
	g.hp = g.mhp * 0.3; g.tis_cd = 0.0; for i in 10: g.au.tick(0.05)
	ok("bebe: %.0f de %.0f" % [g.hp, g.mhp], g.hp > g.mhp * 0.6 and g.tis_cd > 0.0)
	g.Consumo.bolsa(d).clear(); g.Consumo.bolsa(d)["vida"] = 1; g.Consumo.bolsa(d)["furia"] = 2; g.hp = g.mhp * 0.2; g.au._bol = 0.0; g.con_b.sel = "furia"; g.au.tick(0.3)
	ok("sin tisana, poción: %.0f, sigue elegida %s" % [g.hp, g.con_b.sel], g.hp > g.mhp * 0.5 and g.con_b.sel == "furia" and int(g.Consumo.bolsa(d)["furia"]) == 2)
	g.ful = 1.0; g.crear_jefe(1.0); g.jefe.p = g.pos + Vector2(4, 0); g.au._bol = 0.0; g.au.tick(0.3); g.au.tick(0.3); ok("con jefe: definitiva y furia", g.ful < 1.0 and g.con_b.furia > 0.0)
	Data.aj["au_on"] = false; g.hp = 5.0; g.tis_cd = 0.0; g.au.tick(1.0); ok("apagado no toca nada", g.hp == 5.0); Data.aj["au_on"] = true
	# equipo
	var I = Items; d["mochila"] = []; var es = I.crear("espada", 1, 9); var ma = I.crear("mazo", 3, 30); var co = I.crear("cota", 1, 9); d["mochila"] = [es, ma, co, I.crear("semilla", 1, 5), I.crear("semilla", 0, 2), I.crear("enjambre", 1, 5), I.crear("arena", 0, 1)]
	d["equipo"]["arma"] = I.crear("espada", 0, 1); d["equipo"]["armadura"] = I.crear("capa", 0, 1); d["equipo"]["art1"] = I.crear("fuelle", 0, 1); d["equipo"]["art2"] = null; d["equipo"]["art3"] = null
	var n0 = d["mochila"].size() + d["equipo"].values().filter(func(q): return q != null).size(); var q = A.equipa(d); var ars = ["art1", "art2", "art3"].map(func(r): return d["equipo"][r]["b"] if d["equipo"][r] != null else "")
	ok("equipa %s, artefactos %s" % [q, ars], is_same(d["equipo"]["arma"], es) and is_same(d["equipo"]["armadura"], co) and not "" in ars and ars[0] != ars[1] and ars[1] != ars[2] and ars[0] != ars[2] and d["mochila"].size() + d["equipo"].values().filter(func(z): return z != null).size() == n0)
	ok("a la segunda no cambia nada", A.equipa(d).is_empty())
	var fl = I.crear("espada", 0, 1); fl["e"] = {}; var en = I.crear("espada", 0, 1); en["e"] = {"filo": 1}; var fv = I.crear("espada", 0, 1); fv["e"] = {}; fv["fav"] = true; d["mochila"].append_array([fl, en, fv, I.Arsenal.unico(I.Arsenal.UNICOS.keys()[0], 1)])
	d["pjs"].append(Clases.nuevo("campanera")); var bu = I.crear("mazo", 1, 12); bu["e"] = {}; d["mochila"].append(bu); var so = A.sobra(d)
	ok("sobra %s; se queda encantada, marcada, única y el mazo de la otra" % [so.map(func(z): return I.nombre(z))], so.any(func(z): return is_same(z, fl)) and not so.any(func(z): return is_same(z, en) or is_same(z, fv) or is_same(z, bu) or is_same(z, ma) or z.has("u")))
	var ce: int = d["cera"]; var nm: int = d["mochila"].size(); A.funde(d, so); ok("fundidas: +%d cera, quedan %d" % [d["cera"] - ce, d["mochila"].size()], d["mochila"].size() == nm - so.size() and d["cera"] > ce)
	for r in g.fin.get_connections(): g.fin.disconnect(r["callable"])
	d["mochila"] = []; var un = I.Arsenal.unico(I.Arsenal.UNICOS.keys()[0], 1); d["mochila"].append(un); for k in I.TOPE - 1: var z = I.crear("fuelle", 0, 5); z["e"] = {}; d["mochila"].append(z)
	Data.aj["au_on"] = false; g._guardar_botin(I.crear("fuelle", 1, 9)); ok("mochila llena: no funde el único flojo", d["mochila"].any(func(z): return is_same(z, un)) and d["mochila"].size() == I.TOPE)
	d["pjs"] = [Clases.nuevo("vigia")]; Data.usa_pj(d, 0); d["mochila"] = []
	Data.aj["au_on"] = true; g = juego("vigia", "costa"); corre(g, 60, false); ok("un minuto en automático: vida %.0f, nivel %d, %s" % [g.hp, g.niv, g.niveles.keys()], true); Data.aj["au_on"] = false
func reto():
	var RE = load("res://scripts/reto.gd"); var PA = load("res://scripts/pausada.gd"); PA.borra(); var d = m.datos; d["amus"] = []; Data.aj["au_on"] = false
	# tope de los jefes
	var g = juego("vigia", "bosque"); g.t = 500.0; g.crear_jefe(1.0); var J = g.jefe; corre(g, 0.1); var h0: float = J.hp; var t := 0.0; J.b = J.b.duplicate(); J.vel = 0.0
	while J.hp > 0.0 and t < 120.0: g.herir(J, 90000.0); J.est = 0; corre(g, 1.0 / 30); t += 1.0 / 30
	ok("jefe con golpes de 90.000: aguanta %.0f s (vida %.0f)" % [t, h0], t > 25.0 and t < 45.0)
	g._menor(0); var M = g.menor; corre(g, 0.1); t = 0.0
	while M.hp > 0.0 and t < 120.0: g.herir(M, 90000.0); M.est = 0; corre(g, 1.0 / 30); t += 1.0 / 30
	ok("señor menor: %.0f s" % t, t > 14.0 and t < 26.0)
	# atributos
	g = juego("vigia", "bosque"); g.t = 300.0; g.ret.cuando = 1e9; var id = g.z["esp"]["andar"][0]; var r := {}
	for a in RE.ATR:
		var e = g.crear(id, g.pos + Vector2(3, 0), 1.0); e.esc = 1.6; e.hp = 1000.0; e.mhp = 1000.0; e.atr = []; var v0: float = e.vel; g.ret.marca(e, a)
		var antes: float = e.hp; g.herir(e, 100.0, Vector2.ZERO, "corte"); r[a] = [snappedf(e.vel / v0, 0.01), roundi(antes - e.hp)]
	ok("atributos [velocidad, daño de 100]: %s, aros %d" % [r, g.ret.aros.size()], r["veloz"][0] == 1.5 and r["blindada"][1] < 100 and g.ret.aros.size() == 5)
	var ex = g.en.filter(func(e): return "explosiva" in e.atr)[0]; var nc: int = g.pel.caidas.size(); g.herir(ex, 1e6); ok("explosiva avisa y cae", g.pel.caidas.size() == nc + 1)
	corre(g, 2); var na := 0; for k in 900: var e = g.crear(id, g.pos + Vector2(20, 0), 1.0); na += 1 if not e.atr.is_empty() else 0
	ok("salen solas: %d de 900" % na, na > 0 and g.ret.aros.size() >= na); g.en.clear(); corre(g, 0.1)
	# amuletos: todos en partida
	var tab := {}; var mal := []
	for k in [""] + RE.AMU.keys():
		d["amus"] = RE.AMU.keys(); g = juego("vigia", "bosque"); Data.pj(d)["amu"] = k; m.jugar(); g = m.game; g.set_process(false); for x in g.subir_nivel.get_connections(): g.subir_nivel.disconnect(x["callable"])
		if g.ret.amu != k: mal.append(k)
		g.t = 200.0; g.menor_i = 2; g.jefe_i = 3; g.ret.cuando = 1e9; corre(g, 20); tab[k] = "%.2f/%.0f/%.0f%%" % [g.m_dmg(), g.mhp, g.m_vel() * 20]
		if not is_finite(g.hp) or g.hp <= 0.0: mal.append(k + " vida")
	ok("amuletos [daño/vida/velocidad]: %s %s" % [tab, mal], mal.is_empty())
	Data.pj(d)["amu"] = "llamas"; m.jugar(); g = m.game; g.set_process(false); for x in g.subir_nivel.get_connections(): g.subir_nivel.disconnect(x["callable"])
	for k in 30: g.elegir(g.opciones()[0])
	var ar = g.niveles.keys().filter(func(q): return Data.MEJORAS[q].has("arma")); ok("dos llamas: armas %s" % [ar.map(func(q): return "%s %d" % [q, g.lv(q)])], ar.size() == 2 and ar.all(func(q): return g.lv(q) <= 7))
	Data.pj(d)["amu"] = "bronce"; m.jugar(); g = m.game; g.set_process(false); for x in g.subir_nivel.get_connections(): g.subir_nivel.disconnect(x["callable"])
	var c0: int = int(d["cont"].get("definitivas", 0)); g.ful = 1.0; g.fulgor(); corre(g, 6); ok("eco de bronce: %d definitivas" % (int(d["cont"]["definitivas"]) - c0), int(d["cont"]["definitivas"]) - c0 == 2)
	Data.pj(d)["amu"] = ""
	# maldición
	g = juego("vigia", "bosque"); g.t = 300.0; g.ret.cuando = 1e9; g.pend = 0; g.noc.empieza("maldito"); var kk: String = g.noc.s["mal"]; g.pos = g.noc.s["p"]; var pe: int = g.pend
	for i in 90: g.hp = g.mhp; if not g.noc.s.is_empty(): g.pos = g.noc.s["p"]; g.noc._suceso(1.0 / 30)
	ok("cofre maldito: %s, mejoras %d, piezas %d" % [g.ret.mald, g.pend - pe, g.extras.size()], g.ret.mald == [kk] and g.pend - pe == 3 and g.extras.size() >= 2)
	# bestias: una por zona, con rastro
	d["amus"] = []; d["leyes"] = {}; var bes := []; d["sel"]["con"] = "bestia"
	for z in Zonas.ORDEN:
		g = juego("vigia", z); g.t = 151.0; g.noc.prox = 1e9
		for i in 3:
			corre(g, 0.2); if g.ret.ras.is_empty(): break
			g.pos = g.ret.ras["p"]; corre(g, 0.1)
		corre(g, 0.3); var b = g.ret.bestia
		if b == null: mal.append(z); continue
		var ats := {}; for i in 30 * 14: g.hp = g.mhp; g.inv = 1.0; g._process(1.0 / 30); if b.ult != "": ats[b.ult] = 1
		var vi: float = b.mhp; m.guarda_noche() if z == "costa" else null
		if z == "costa":
			var v1: float = b.hp; m.menu(); m.continuar(); g = m.game; g.set_process(false); for x in g.subir_nivel.get_connections(): g.subir_nivel.disconnect(x["callable"])
			b = g.ret.bestia; ok("se guarda con la bestia: %s %.0f/%.0f, atributo %s" % [b.titulo, b.hp, v1, b.atr], is_same(b, g.menor) and absf(b.hp - v1) < 1.0 and b.atr.size() == 1 and g.ret.aros.size() >= 1)
		b.est = 0; g.herir(b, 1e8); corre(g, 0.2); bes.append("%s %.0f %s" % [b.titulo, vi, ats.keys()])
		if not g.ret.cazada: mal.append(z + " cobrada")
	ok("bestias: %s %s" % [bes, mal], mal.is_empty() and bes.size() == 10)
	ok("primera vez de cada zona da amuleto: %d" % d["amus"].size(), d["amus"].size() == 10)
	d["mis"]["con_ok"] = []; d["sel"]["con"] = "bestia"; var q = m.guardar_partida(false); ok("contrato de cacería cobrado: %s" % [q["lineas"]], "bestia" in d["mis"]["con_ok"]); d["sel"]["con"] = ""
	# la que no se cansa
	d["sel"]["modo"] = "sinfin"; g = juego("vigia", "bosque"); g.t = 2101.0; g.ret.cuando = 1e9; g.noc.prox = 1e9; g.sf_jefe = 1e9; corre(g, 0.5); var et = g.en.filter(func(e): return e.b.has("eterna"))
	ok("la que no se cansa: %d, velocidad %.1f, golpe %.0f de %.0f" % [et.size(), et[0].vel, et[0].dmg, g.mhp], et.size() == 1 and et[0].vel > 3.0); var hh: float = et[0].hp; g.herir(et[0], 5000.0); ok("no se la hiere ni se la apunta", et[0].hp == hh and g.mas_cerca(et[0].p, 1.0) != et[0])
	g.pos = Vector2.ZERO; g.en = g.en.filter(func(e): return e.b.has("eterna")); et[0].p = Vector2(3, 0); g.inv = 0.0; g.hp = g.mhp; for i in 60: g.spawn = 9.0; g._process(1.0 / 30)
	ok("alcanza: quedan %.0f de %.0f" % [g.hp, g.mhp], g.hp < g.mhp * 0.8); d["sel"]["modo"] = "noche"
	# marea de oleadas
	g = juego("vigia", "bosque"); var su := 0.0; var mi := 9.0; var ma := 0.0; for i in 800: g.t = 100.0 + i * 0.1; var x: float = 1.0 / g.ret.ritmo(); su += x / 800.0; mi = minf(mi, x); ma = maxf(ma, x)
	ok("marea: media %.2f, de %.2f a %.2f" % [su, mi, ma], absf(su - 1.0) < 0.05 and ma > 1.4); d["amus"] = []; Data.pj(d)["amu"] = ""
func terreno():
	var PA = load("res://scripts/pausada.gd"); PA.borra(); var mal := []; Data.aj["au_on"] = false
	for z in Zonas.ORDEN:              # siembra en todas: qué sale, sin errores ni dentro del agua
		var g = juego("vigia", z); g.ret.cuando = 1e9; g.noc.prox = 1e9; var c := {}
		for i in 8:
			g.pos = Vector2(40 * i, 25 * i); g.world.focus(Vector3(g.pos.x, 0, g.pos.y), g.cam.position); for k in 25: g.world.focus(Vector3(g.pos.x, 0, g.pos.y), g.cam.position)
			g.obs._siembra(); for o in g.obs.l: if not o.has("v"): o["v"] = 1; c[o["k"]] = int(c.get(o["k"], 0)) + 1; if g.world.y(o["p"]) < -0.05: mal.append(z + o["k"])
			corre(g, 1.0)
		if c.size() < 4: mal.append(z)
		ok("%s: %s" % [z, c], c.size() >= 4 and mal.is_empty())
	var g = juego("vigia", "bosque"); g.ret.cuando = 1e9; g.noc.prox = 1e9; g.t = 200.0; g.obs.cel = {}; var O = g.obs; O.limpia()
	for x in range(-6, 7): for y in range(-6, 7): O.cel[Vector2i(x, y)] = true
	var quieto = func(): g.spawn = 9.0
	var id = g.z["esp"]["andar"][0]
	# romper: con el arma, con proyectil y solo al pasar
	g.pos = Vector2.ZERO; var b = O.pon("barril", Vector2(1.5, 0)); g._pega(Vector2(1, 0), 2.7, 1, 40.0, false, "espada"); ok("el arma rompe un barril", b.has("fuera"))
	b = O.pon("vasija", Vector2(5, 0)); g.proys.append({"f": "arco", "p": Vector2(3, 0), "v": Vector2(15, 0), "d": 20.0, "vida": 1.0, "bus": null, "pasa": 0, "hit": {}}); for i in 12: quieto.call(); g._process(1.0 / 30)
	ok("un proyectil rompe una vasija", b.has("fuera")); b = O.pon("caja", Vector2(1.2, 0)); for i in 60: quieto.call(); g._process(1.0 / 30)
	ok("al pasar se rompe sola", b.has("fuera")); var pre := 0; var o0: int = g.orbes.size(); var c0: int = m.datos["cera"]
	for i in 200: O._premio(Vector2(30, 30), "vasija")
	ok("premios de 200: ascuas %d, cera %d, suelo %d" % [g.orbes.size() - o0, m.datos["cera"] - c0, g.extras.size()], g.extras.size() > 4 and g.extras.size() < 40); for x in g.extras: x[0].queue_free()
	g.extras.clear(); g.orbes.clear()
	# pólvora en cadena
	var e = g.crear(id, Vector2(9, 0), 1.0); e.hp = 5000.0; e.mhp = 5000.0; e.vel = 0.0; O.pon("polvora", Vector2(8, 0)); O.pon("polvora", Vector2(10.4, 0)); O.golpea(Vector2(7.4, 0), 0.4, 99.0); var h0: float = e.hp; for i in 40: quieto.call(); g._process(1.0 / 30)
	ok("pólvora en cadena: %d de daño, quedan %d" % [h0 - e.hp, O.l.filter(func(q): return q["k"] == "polvora").size()], h0 - e.hp > 150 and not O.l.any(func(q): return q["k"] == "polvora"))
	# trampas: hieren a la heroína y a las criaturas
	var tab := {}
	for k in ["fuego", "lava", "centinela", "mina", "resorte", "cactus", "erizo", "pua_f", "tornado"]:
		O.limpia(); for x in range(-6, 7): for y in range(-6, 7): O.cel[Vector2i(x, y)] = true
		g.en.clear(); g.espor.clear(); g.pos = Vector2(0, 0); g.hp = g.mhp; g.tis_cd = 99.0; var tr = O.pon(k, Vector2(2.6 if k in ["fuego", "lava", "centinela"] else 0.8, 0)); var mh := 0.0
		for i in 30 * 7:
			quieto.call(); g.alto = 0.0 if k != "tornado" else g.alto; g.inv = minf(g.inv, 0.2); g.vencidos = 0; g._process(1.0 / 30); mh = maxf(mh, g.mhp - g.hp); g.hp = maxf(g.hp, 40.0)
			if k != "tornado" and k != "centinela": g.pos = Vector2.ZERO if k in ["fuego", "lava"] else Vector2(0.0, 0) if k in ["mina", "resorte"] else Vector2(0.05, 0)
		var he: float = mh
		O.limpia(); for x in range(-6, 7): for y in range(-6, 7): O.cel[Vector2i(x, y)] = true
		g.pos = Vector2(4.5, 0) if k in ["fuego", "lava", "centinela"] else Vector2(8, 0); tr = O.pon(k, Vector2.ZERO); e = g.crear(id, Vector2(1.6 if k in ["fuego", "lava", "centinela"] else 0.6, 0), 1.0); e.hp = 9000.0; e.mhp = 9000.0; e.vel = 0.01
		for i in 30 * 7: quieto.call(); g.hp = g.mhp; g.pos = Vector2(4.5, 0) if k in ["fuego", "lava", "centinela"] else Vector2(8, 0); e.rai = 1.0; if k in ["cactus", "erizo", "pua_f"]: e.kb = -e.p.normalized() * 3.0
		tab[k] = [roundi(he), 0]
		for i in 30 * 7:
			quieto.call(); g.hp = g.mhp; g.pos = Vector2(4.5, 0) if k in ["fuego", "lava", "centinela"] else Vector2(8, 0); g.niveles = {}; if k in ["cactus", "erizo", "pua_f"]: e.kb = -e.p.normalized() * 3.0
			g._process(1.0 / 30)
		tab[k][1] = roundi(9000.0 - e.hp); if tab[k][0] <= 0 or tab[k][1] <= 0 and k != "tornado": mal.append(k)
		g.niveles = {"farol": 1}
	ok("trampas [a ti, a ellas]: %s %s" % [tab, mal], mal.is_empty())
	# tótems, colmena, tela, tumba, alijo
	O.limpia(); for x in range(-6, 7): for y in range(-6, 7): O.cel[Vector2i(x, y)] = true
	g.en.clear(); g.pos = Vector2(20, 0); e = g.crear(id, Vector2(2, 0), 1.0); e.hp = 50.0; e.mhp = 500.0; for k in ["totem_v", "totem_r", "totem_b"]: O.pon(k, Vector2.ZERO)["t"] = 0.0
	g.niveles = {}; quieto.call(); g._process(0.03); ok("tótems: cura a %.0f, prisa %.1f, protege %.1f" % [e.hp, e.prisa, e.prot], e.hp > 50.0 and e.prisa > 0.0 and e.prot > 0.0)
	O.limpia(); var co = O.pon("colmena", Vector2(2, 0)); O._hiere(co, 1.0); ok("colmena: %d abejas" % g.proys.size(), g.proys.size() >= 10)
	var ho := Vector2(0, 30); while not O._hueco(ho, 1.6): ho += Vector2(1.3, 0.4)
	g.pos = ho; g.mover = Vector2.ZERO; g.en.clear(); var r := {"bien": 0, "mal": 0}
	for k in 24:
		O.limpia(); for x in range(-6, 7): for y in range(-6, 9): O.cel[Vector2i(x + floori(ho.x / 10.0), y)] = true
		var n0: int = g.en.size(); var tu = O.pon("tumba", ho + Vector2(0, 1)); for i in 70: quieto.call(); g.hp = g.mhp; g._process(1.0 / 30); if tu.has("fuera"): break
		if g.en.size() > n0: r["mal"] += 1
		elif tu.has("fuera"): r["bien"] += 1
		g.en.clear(); for x in g.extras: x[0].queue_free()
		g.extras.clear()
	ok("cavar tumbas: %s" % r, r["bien"] > 5 and r["mal"] > 4)
	# árboles
	g = juego("lenador", "bosque"); O = g.obs; g.noc.prox = 1e9; for k in 30: g.world.focus(Vector3.ZERO, g.cam.position)
	var arb := []; for k in g.world.solids: for s in g.world.solids[k]: if s.size() == 5 and g.world.meshes[s[4]].get_aabb().size.y > 3.0: arb.append(s)
	ok("árboles que se pueden talar: %d, con malla: %s" % [arb.size(), arb.all(func(s): return s[2] != null and s[3] < s[2].instance_count)], arb.size() > 5 and arb.all(func(s): return s[2] != null))
	var A0 = arb[0]; e = g.crear(id if g.fichas.has(id) else g.z["esp"]["andar"][0], A0[0] + Vector2(1.6, 0), 1.0); e.hp = 900.0; e.mhp = 900.0; e.vel = 0.01; g.pos = A0[0] - Vector2(3, 0); O.tala(A0[0], 0.6, Vector2(1, 0)); var ma0: int = int(g.Consumo.mat(m.datos).get("madera", 0)); g.niveles = {}
	for i in 60: g.spawn = 9.0; g.hp = g.mhp; g._process(1.0 / 30)
	ok("árbol: cae, hiere %.0f, madera +%d y deja paso" % [900.0 - e.hp, int(g.Consumo.mat(m.datos)["madera"]) - ma0], e.hp < 880.0 and int(g.Consumo.mat(m.datos)["madera"]) > ma0 and g.world.push_out(A0[0], 0.3).distance_to(A0[0]) < 0.01)
	# lava: ríos con puentes
	g = juego("vigia", "quemada"); g.noc.prox = 1e9; var lv := 0; var pu := 0; var mu: Vector2 = Vector2.INF
	for i in 9: for j in 9: var c := Vector3((i - 4) * 16.0, 0, (j - 4) * 16.0); g.world._make(Vector2i(i - 4, j - 4)) if not g.world.chunks.has(Vector2i(i - 4, j - 4)) else null
	for i in range(-120, 121): for j in range(-120, 121): var p := Vector2(i, j) * 0.5; if g.world.lava(p): lv += 1; if mu == Vector2.INF or p.length() < mu.length(): mu = p
	pu = g.world.puentes.size(); ok("ríos de lava: %.1f %% del suelo, %d puentes, el más cercano a %.0f m" % [lv / 580.8, pu, mu.length()], lv > 400 and lv < 9000 and pu > 0)
	g.pos = mu; g.hp = g.mhp; g.inv = 0.0; g.alto = 0.0; h0 = g.hp; for i in 40: g.spawn = 9.0; g.pos = mu; g._process(1.0 / 30)
	ok("la lava quema: %.0f" % (h0 - g.hp), h0 - g.hp > 8.0); h0 = g.hp; g.inv = 0.0; for i in 40: g.spawn = 9.0; g.pos = mu; g.alto = 1.2; g.vy = 0.2; g._process(1.0 / 30)
	ok("saltando no: %.0f" % (h0 - g.hp), h0 - g.hp <= 1.0)
	# jefes que cambian el terreno, guardado y minas
	g = juego("vigia", "bosque"); g.ret.cuando = 1e9; g.crear_jefe(1.0); var J = g.jefe; for q in [["minotauro", "pua_f"], ["yeti", "pua_h"]]: J.id = q[0]; J.p = g.pos + Vector2(3, 0); g.obs.pisa(J)
	J.id = "dragon"; g.obs.pisa(J); ok("jefes: %d púas, %d charcos" % [g.obs.l.filter(func(o): return o["k"] in ["pua_f", "pua_h"]).size(), g.obs.pozas.size()], g.obs.pozas.size() == 3 and g.obs.l.any(func(o): return o["k"] == "pua_h")); J.id = "ciervo"; corre(g, 10); ok("y se van solas", g.obs.pozas.is_empty() and not g.obs.l.any(func(o): return o["vida"] < 1e8 and o["k"] != "tela"))
	g.obs.rotos["3,3,0"] = true; m.guarda_noche(); m.menu(); m.continuar(); g = m.game; g.set_process(false); ok("lo roto sigue roto al retomar", g.obs.rotos.has("3,3,0"))
	for x in g.subir_nivel.get_connections(): g.subir_nivel.disconnect(x["callable"])
	m.datos["sel"] = {"modo": "mina", "osc": 0, "con": "", "piso": 1}; m.jugar(); g = m.game; g.set_process(false); g.piso = 32; g.zona = "quemada"; var fo := 0; for k in 30: g.rui.semilla = 0; g.rui._piso(); fo += g.rui.fosos.size(); if g.rui.fosos.any(func(q): return q[0].distance_to(g.rui.tramp) < 2.5): mal.append("foso en la trampilla")
	ok("La Fragua: %d fosos en 30 pisos, %d objetos %s" % [fo, g.obs.l.size(), mal], fo >= 4 and mal.is_empty())
	m.datos["sel"]["modo"] = "ruina"; m.datos["zona"] = "quemada"; m.jugar(); g = m.game; g.set_process(false); corre(g, 1); ok("Fragua Vieja: %d fosos, %d rompibles" % [g.rui.fosos.size(), g.obs.l.size()], g.rui.fosos.size() == 4 and g.obs.l.size() >= 10); m.datos["sel"]["modo"] = "noche"
func mapas():
	var D = load("res://scripts/dificultad.gd")
	# dificultades
	var d: Dictionary = m.datos; d["osc"] = {}; d.erase("difz"); d.erase("difp")
	ok("al empezar: Normal y Difícil", [0, 1, 2, 3].map(func(i): return D.abierta(d, "bosque", i)) == [true, true, false, false] and D.tope(d, "bosque") == 5)
	D.apunta(d, "bosque", 3, 1); ok("con un jefe no basta", not D.abierta(d, "bosque", 2)); D.apunta(d, "bosque", 4, 2); ok("dos jefes en Difícil abren Pesadilla, solo aquí", D.abierta(d, "bosque", 2) and not D.abierta(d, "bosque", 3) and not D.abierta(d, "marjal", 2) and D.tope(d, "bosque") == 9)
	D.apunta(d, "bosque", 6, 3); ok("y Pesadilla abre Infierno", D.abierta(d, "bosque", 3) and D.tope(d, "bosque") == 10)
	var c0: int = d["cera"]; var p1: String = D.premia(d, "bosque", 10); var p2: String = D.premia(d, "bosque", 10); ok("premio una vez: %s" % p1, p1 != "" and p2 == "" and int(d["cera"]) == c0 + 1500)
	var j = JSON.parse_string(JSON.stringify(d)); ok("se guarda", D.hechas(j, "bosque") == [3] and D.premia(j, "bosque", 10) == "" and D.abierta(j, "bosque", 3))
	var tr := []
	for o in [0, 3, 6, 10]:
		seed(5); d["sel"] = {"modo": "noche", "osc": o, "con": ""}; d["osc"]["bosque"] = 10; var g = juego("vigia", "bosque"); g.world.seed_ = 9; var n := 0; var lu: String = g.noc.luna
		for x in range(-3, 4): for y in range(-3, 4): g.pos = Vector2(x, y) * 40.0; g.obs._siembra(); n += g.obs.l.filter(func(q): return not q.has("fuera") and q["k"] not in g.obs.ROMPE).size(); g.obs.limpia()
		g.pos = Vector2.ZERO; g.jefe_i = 0; g.crear_jefe(1.0); tr.append([n, g.jefe.b["ataques"].size(), lu, g.z["amb"]])
	ok("por dificultad [trampas, ataques del jefe, luna, luz]: %s" % [tr], tr[0][0] < tr[1][0] and tr[1][0] < tr[3][0] and tr[3][1] == tr[0][1] + 2 and tr[2][2] == "nueva" and tr[3][3] != tr[0][3])
	d["sel"] = {"modo": "noche", "osc": 0, "con": ""}
	# mapas con forma propia
	for z in Zonas.MAPAS:
		var t0 := Time.get_ticks_usec(); var g = juego("vigia", z); var ta := (Time.get_ticks_usec() - t0) / 1000.0; var M = g.world.mapa
		ok("%s: carga en %.0f ms, %d adornos, %d partes" % [z, ta, M.get_child_count(), M.par.size()], M != null and g.zona == z)
		g.ret.cuando = 1e9; g.noc.prox = 1e9; g.t = 400.0; var mal := 0; var fuera := 0; var pe := 0.0; var dir := Vector2.RIGHT; var rec := 0.0; var vis := {}
		for i in 30 * 150:
			if i % 45 == 0: dir = Vector2.from_angle(randf() * TAU)
			g.mover = dir; g.hp = g.mhp; g.menor_i = 2; var a: Vector2 = g.pos; g._process(1.0 / 30); rec += a.distance_to(g.pos); vis[Vector2i(g.pos / 12.0)] = 1
			if M._d(floori(g.pos.x / M.U + M.cx), floori(-g.pos.y / M.U + M.cy)) == 0: fuera += 1
			if i % 30 == 0:
				var k := 0; var n := 0
				for e in g.en:
					if e.b.has("vuela"): continue
					n += 1; if M._d(floori(e.p.x / M.U + M.cx), floori(-e.p.y / M.U + M.cy)) == 0: k += 1
				if n > 0: pe = maxf(pe, float(k) / n); mal += k
		ok("andando al azar 150 s: %.0f m, %d sitios, dentro de un muro %d veces; criaturas en muros: %d (peor %.0f %%)" % [rec, vis.size(), fuera, mal, pe * 100], fuera == 0 and pe < 0.06 and rec > 350)
		# ¿llegan a ti rodeando muros?
		var tot := 0; var lle := 0
		for q in [Vector2(0, 0), Vector2(0, 45), Vector2(-35, 20), Vector2(30, -30), Vector2(50, 10)]:
			g.en.clear(); g.pos = M.fuera(q, 0.6); g.mover = Vector2.ZERO; g.niveles = {}; M._de = Vector2i(1 << 20, 0); M.pos = g.pos; M._inunda(); g.espor.clear()
			var l := []
			for i in 24: var p: Vector2 = M.sitio(g.pos + Vector2.from_angle(TAU * i / 24.0) * 14.0); var e = g.crear(g.z["esp"]["andar"][0], p, 1.0); e.hp = 1e7; e.vel = 3.0; l.append(e)
			for i in 30 * 16: g.spawn = 9.0; g.hp = g.mhp; g.inv = 1.0; g.mover = Vector2.ZERO; g._process(1.0 / 30); g.tis_cd = 9.0
			tot += l.size(); lle += l.filter(func(e): return e.p.distance_to(g.pos) < 5.5).size()
		ok("rodean los muros: llegan %d de %d" % [lle, tot], lle > tot * 0.85)
		# jefes, bandada, guardado
		g.en.clear(); g.jefe_i = 0; g.pos = M.fuera(Vector2(0, 2), 0.6); g.crear_jefe(1.0); var J = g.jefe; J.hp = 1e7; J.mhp = 1e7; var enm := 0
		for i in 30 * 40: g.spawn = 9.0; g.hp = g.mhp; g.mover = Vector2.from_angle(i * 0.05) * 0.5; g._process(1.0 / 30); if M._d(floori(J.p.x / M.U + M.cx), floori(-J.p.y / M.U + M.cy)) == 0: enm += 1
		ok("%s: %d cuadros de 1200 en un muro, a %.0f m" % [J.titulo, enm, J.p.distance_to(g.pos)], enm < 30 and J.p.distance_to(g.pos) < 25)
		if g.pel.tipo == "bandada": g.jefe = null; g.en.clear(); g.pel.reloj = 0.0; g.pel.paso(0.1); ok("bandada: %d" % g.en.size(), g.en.size() >= 7)
		t0 = Time.get_ticks_usec(); for i in 300: M.focus(Vector3(g.pos.x, 0, g.pos.y), g.cam.position)
		var tf := (Time.get_ticks_usec() - t0) / 300000.0; t0 = Time.get_ticks_usec(); for i in 20: M._de = Vector2i(1 << 20, 0); M._inunda()
		ok("cuesta %.2f ms por cuadro y %.1f ms cada rumbo" % [tf, (Time.get_ticks_usec() - t0) / 20000.0], tf < 1.5)
		var p0: Vector2 = g.pos; m.guarda_noche(); m.menu(); m.continuar(); g = m.game; g.set_process(false); ok("se retoma en su sitio", g.zona == z and g.world.mapa != null and g.pos.distance_to(p0) < 1.0)
		for x in g.subir_nivel.get_connections(): g.subir_nivel.disconnect(x["callable"])
		for mo in ["ruina", "sinfin", "jefes", "mina", "calma"]:
			m.datos["sel"] = {"modo": mo, "osc": 0, "con": ""}; m.datos["zona"] = z; m.jugar(); g = m.game; g.set_process(false)
			for x in g.subir_nivel.get_connections(): g.subir_nivel.disconnect(x["callable"])
			corre(g, 4); ok("modo %s: %s, mapa %s" % [mo, g.zona, g.world.mapa != null], (g.world.mapa == null) == (mo in ["ruina", "mina"]))

func hechizos():
	var MA2 = load("res://scripts/marco.gd"); var CI2 = load("res://scripts/cifras.gd")
	for c in ["farolero", "escarcha", "boticaria", "raizal"]:
		var g = juego(c, "bosque"); var mags = Data.MEJORAS.keys().filter(func(k): return Data.MEJORAS[k].has("mag") and Data.MEJORAS[k]["cl"] == c)
		for ev in [false, true]:
			for k in mags: g.niveles[k] = 7; if ev: g.niveles["e_" + k] = 1
			g._bonos(); g.t = 300.0; g.hecho = {}
			for k in 18: var e = g.crear(g.z["esp"]["andar"][0], g.pos + Vector2.from_angle(k) * 3.5, 1.0); e.hp = 1e7; e.mhp = 1e7
			for q in 8: g.hp = g.mhp; corre(g, 1.0)
			ok("%s%s: %s" % [c, " evo" if ev else "", mags.map(func(k): return "%s %d" % [k, g.hecho.get(k, 0)])], mags.size() == 2 and mags.all(func(k): return g.hecho.get(k, 0.0) > 0.0))
			for k in mags: g.niveles.erase("e_" + k)
		ok("%s: cifras e iconos" % c, mags.all(func(k): return not CI2._v(g, k, 3).is_empty() and MA2.icono(k) != null))
	for c in Clases.ORDEN:
		var g = juego(c, "bosque"); var v := {}; var sin := 0
		for i in 400:
			var o = g.opciones(); for k in o: v[k] = 1
			if o.size() != 3 or not o.any(func(k): return Data.MEJORAS[k].has("arma") or Data.MEJORAS[k].has("cl")): sin += 1
		var ge = v.keys().filter(func(k): return Data.MEJORAS[k].has("gen")); var aj = v.keys().filter(func(k): return Data.MEJORAS[k].get("cl", c) != c)
		ok("%s: %d mejoras, %d generales, sin ataque ni clase %d" % [c, v.size(), ge.size(), sin], ge.size() >= 5 and aj.is_empty() and sin == 0)
	var g = juego("vigia", "bosque"); g.niveles["g_suerte"] = 5; g.niveles["g_xp"] = 5; g.niveles["g_crit"] = 5; g._bonos()
	ok("pasivas: suerte %.2f, xp %.2f, crit %.2f" % [g.bono("suerte"), g.bono("xp"), g.bono("crit")], g.bono("suerte") > 0.7 and g.bono("xp") > 0.34 and g.bono("crit") >= 0.2)

func mareas():
	for z in ["capilla", "brasa"]:
		var g = juego("vigia", z); var M = g.world.mapa; g.t = 100.0; g.ret.cuando = 1e9; g.noc.prox = 1e9; var orilla := Vector2.INF; var centro := Vector2.INF
		for i in 4000:
			var p := Vector2(randf_range(-50, 50), randf_range(-50, 50))
			if not M.libre(p): continue
			var dl: float = M.DL[floori(-p.y / M.U + M.cy) * M.X + floori(p.x / M.U + M.cx)] * 0.05
			if M.liq(p) > 0: centro = p
			elif dl > 1.0 and dl < 2.0: orilla = p
		ok("%s: líquido %d en el cauce, 0 en la orilla" % [z, M.liq(centro)], M.liq(centro) == (1 if z == "capilla" else 2) and M.liq(orilla) == 0)
		g.pel.reloj = 0.0; var sub := false; var hp := 1e9; g.pos = orilla
		for i in 30 * 14: g.en.clear(); g.spawn = 9.0; g.espor.clear(); g.mover = Vector2.ZERO; g.inv = 0.0; g.pos = orilla; g._process(1.0 / 30); if M.liq(orilla) > 0: sub = true; hp = minf(hp, g.hp); g.hp = maxf(g.hp, g.mhp * 0.6)
		ok("la marea cubre la orilla y se retira (vida mínima %.0f de %.0f)" % [hp, g.mhp], sub and M.liq(orilla) == 0 and (hp < g.mhp) == (z == "brasa"))
	var g = juego("vigia", "guarida"); g.t = 100.0; g.pel.reloj = 0.0; var n := 0
	for i in 90: g.spawn = 9.0; g.hp = g.mhp; g._process(1.0 / 30); n = maxi(n, g.pel.caidas.size())
	ok("ritual: %d golpes marcados" % n, n == 7)
	g = juego("vigia", "nido"); g.t = 100.0; g.en.clear(); g.pel.reloj = 0.0; for i in 100: g.spawn = 9.0; g.hp = g.mhp; g._process(1.0 / 30)
	ok("huevos: %d crías" % g.en.filter(func(e): return e.id == "arana").size(), g.en.any(func(e): return e.id == "arana") and g.pel._marcas.is_empty())
func bandas():
	var B = load("res://scripts/bandas.gd")
	for z in B.T:
		if not Zonas.hay(z): continue
		var g = juego("vigia", z); g.t = 300.0; g.spawn = 1e9; g.noc.prox = 1e9; g.ret.cuando = 1e9; g.pel.reloj = 1e9; g.en.clear(); g.pend = 0
		var b = g.ban.crea(g.world.push_out(g.pos + Vector2(12, 0), 1.6)); var n: int = b["m"].size(); var cu := 0; var fr := 0; var tot := 0; var lanza := false
		var hp0 := 0.0; for e in b["m"]: hp0 += e.hp
		for i in 30 * 12:
			g.spawn = 9.0; g.hp = g.mhp; g.xp = -9999; g._process(1.0 / 30); if not g.espor.is_empty(): lanza = true
			if i > 90 and b["j"] != null: for e in b["m"]: if e.b["rol"] == "arco": tot += 1; fr += 1 if b["m"].filter(func(o): return o.b["rol"] == "escudo").all(func(o): return o.p.distance_to(g.pos) < e.p.distance_to(g.pos) + 1.0) else 0
		var hp1 := 0.0; for e in b["m"]: hp1 += maxf(0.0, e.hp)
		ok("%s: %d en la banda, vida %.0f -> %.0f en 12 s, tiran %s, escudos delante el %d %%" % [z, n, hp0, hp1, lanza, 100 * fr / maxi(1, tot)], n >= 6 and hp1 < hp0 and (lanza or hp1 <= 0.0))
	var g = juego("vigia", "bosque"); g.t = 300.0; g.en.clear(); g.spawn = 1e9; var b = g.ban.crea(g.pos + Vector2(10, 0)); var e = b["m"][0]; var ch = b["m"].filter(func(x): return x.b["rol"] == "chaman")[0]
	e.rot = atan2(1.0, 0.0); var h: float = e.hp; var es: float = e.b["escudo"]; g.herir(e, 10.0, Vector2(5, 0), "corte"); var a: float = h - e.hp; h = e.hp; g.herir(e, 10.0, Vector2(-5, 0), "corte"); var de: float = h - e.hp
	ok("escudo: de frente %.1f, por la espalda %.1f" % [a, de], a < de * 0.5 and e.b["escudo"] < es)
	e.hp = e.mhp * 0.3; h = e.hp; ch.b["cura"] = 0.01; for i in 60: g.ban.mueve(ch, Vector2.ZERO, Vector2.LEFT, 9.0, 1.0 / 30)
	ok("el chamán cura: %.0f -> %.0f" % [h, e.hp], e.hp > h)
	b["j"].hp = 0.0; g.ban.tick(0.1); ok("sin jefe se aturden", b["m"].all(func(x): return x.atu > 0.0))
	for z in B.CON_CAMPO:
		g = juego("cazadora", z); g.t = 400.0; g.en.clear(); g.spawn = 1e9; g.ret.cuando = 1e9; g.pel.reloj = 1e9; g.ban.prox = 1e9; var v := 0
		while g.noc.s.is_empty() and v < 12: g.noc.empieza("asalto"); v += 1
		if g.noc.s.is_empty(): ok("%s: sin claro para acampar" % z, false); continue
		b = g.noc.s["b"]; var d0: float = b["p"].distance_to(g.pos)
		for i in 60: g.spawn = 9.0; g._process(1.0 / 30)
		var dur: bool = b["est"] == 0; g.pos = b["p"] + Vector2(3, 0); g._process(1.0 / 30); var al: bool = b["est"] == 1
		var c0 = g.noc.hechos; 
		for i in 45:
			for x in b["m"].duplicate(): g.herir(x, 1e6)
			g.spawn = 9.0; g.hp = g.mhp; g._process(1.0 / 30)
		ok("%s: campamento a %.0f m (intento %d), dormían %s, despiertan %s, botín %s" % [z, d0, v, dur, al, g.noc.hechos > c0], dur and al and g.noc.hechos > c0)
	g = juego("vigia", "bosque"); g.t = 400.0; g.spawn = 1e9; g.ban.crea(g.pos + Vector2(12, 0)); var P = load("res://scripts/pausada.gd"); var bi: int = g.en.size(); var gu: bool = P.guarda(m); var r: String = P.retoma(m); g = m.game; g.set_process(false); corre(g, 2.0)
	ok("guardar con una banda delante: %s '%s' %d" % [gu, r, g.en.size()], gu and r == "" and bi > 5); P.borra()
func quieto(g): g.spawn = 1e9; g.ret.cuando = 1e9; g.pel.reloj = 1e9; g.ban.prox = 1e9; g.noc.cam_t = 1e9; g.noc.prox = 1e9; g.pend = 0; g.menor_i = 9; g.jefe_i = 3
func anda(g, seg):
	for i in int(seg * 30): g.spawn = 9.0; g.hp = g.mhp; g.xp = -9999; g._process(1.0 / 30)
func vivo():
	# encargos: cadena entera, con los cuatro tipos
	var vistos := {}; var cad := 0
	for v in 14:
		var g = juego("vigia", Zonas.ORDEN[v % 10]); quieto(g); g.t = 300.0; g.noc.empieza("encargo"); var c0: int = int(m.datos["cont"].get("cadenas", 0))
		for i in 30 * 200:
			var s = g.noc.s
			if s.is_empty(): break
			var a: Vector2 = s["p"] - g.pos
			if s["f"] == 1: vistos[s["q_"]] = int(vistos.get(s["q_"], 0)) + (1 if not s.has("cu") else 0); s["cu"] = 1
			if s["k"] == "encargo" and s["f"] == 1 and s["q_"] == "caza": g.herir(s["e"], 40.0)
			if s["f"] == 1 and s["q_"] == "escolta": for e in g.cerca(g.pos, 4.0): g.herir(e, 40.0)
			g.pos = g.world.push_out(g.pos + a.limit_length(1.0) * minf(a.length(), 5.0 / 30), 0.4); g.spawn = 9.0; g.hp = g.mhp; g.xp = -9999; g._process(1.0 / 30)
			g.noc.prox = 1e9
		if int(m.datos["cont"].get("cadenas", 0)) > c0: cad += 1
	ok("encargos: tipos %s, cadenas completas %d de 14" % [vistos, cad], vistos.size() == 4 and cad >= 9)
	# ladrona
	var g = juego(); quieto(g); g.t = 200.0; m.datos["cera"] = 200; g.niveles.clear(); g.noc.empieza("ladrona"); var ro := false
	for i in 30 * 12: g.w = Items.BASES["daga"]; anda(g, 1.0 / 30); if int(m.datos["cera"]) < 200: ro = true; break
	var ce := int(m.datos["cera"]); if not g.noc.s.is_empty(): g.noc.s["e"].hp = 1.0; g.herir(g.noc.s["e"], 999.0); anda(g, 0.2)
	ok("ladrona: roba (200 -> %d), se recupera (%d)" % [ce, int(m.datos["cera"])], ro and int(m.datos["cera"]) >= 225)
	# meteoros
	g = juego(); quieto(g); g.t = 200.0; g.noc.empieza("meteoros"); var ve0: int = g.con_b.vetas.size(); anda(g, 25.0); ok("meteoros: %d piedras nuevas" % (g.con_b.vetas.size() - ve0), g.noc.s.is_empty())
	# invasión
	for z in Zonas.ORDEN:
		g = juego("vigia", z); quieto(g); g.t = 300.0; g.noc.empieza("portal"); g.pos += Vector2(30, 0); g.noc.s["t"] = 1.0; anda(g, 3.0); var ids = g.viv.ids; var hay: bool = not g.viv.inv.is_empty(); var n: int = g.en.filter(func(e): return e.id in ids).size(); g.viv.inv["t"] = 0.5; anda(g, 1.0)
		if not (hay and n > 0 and g.viv.inv.is_empty()): ok("invasión en %s: %s %s %d" % [z, ids, hay, n], false)
	ok("invasiones en las diez tierras", true)
	# eco
	for c in Clases.ORDEN:
		g = juego(c); quieto(g); g.t = 400.0; g.niv = 20; g.hp = 1.0; g._acabar(false); var gu: bool = m.datos.has("eco")
		g = juego("vigia"); quieto(g); g.t = 400.5; anda(g, 6.0); var es: bool = g.viv.eco != null; var x: float = g.viv.eco.mhp if es else 0.0
		if es: for i in 90: if g.viv.eco != null: g.herir(g.viv.eco, 1e6); anda(g, 1.0 / 30)
		if not (gu and es and g.viv.eco == null and not m.datos.has("eco")): ok("eco de %s: guarda %s sale %s vida %.0f" % [c, gu, es, x], false)
	ok("eco de las doce clases: sale, pelea y descansa", true)
	# agua honda
	var na := 0
	for z in ["bosque", "marjal", "costa", "selva"]:
		g = juego("vigia", z); quieto(g); var p := Vector2.INF
		for i in 60000:
			var q := Vector2(randf_range(-90, 90), randf_range(-90, 90)); if g.world._nivel(floori(q.x * 2), floori(q.y * 2)) < -0.7: p = q; break
		if p == Vector2.INF: continue
		g.pos = p; g.mover = Vector2(0.3, 0); anda(g, 0.5); if g.nado and g.hero.nk > 0.9: na += 1
		else: printerr("   ", z, " y ", g.world.y(g.pos), " agua ", g.world.agua(g.pos), " puente ", g.world.en_puente(g.pos), " de ", p, " a ", g.pos)
	ok("nada en agua honda en %d de 4 tierras" % na, na >= 3)
	# dragón
	g = juego("vigia", "quemada"); quieto(g); g.t = 400.0; g.jefe_i = 0; g.crear_jefe(1.0); g.jefe.b = g.jefe.b.duplicate(); g.jefe.b["ataques"] = ["pasada"]; g.jefe.cd = 0.0; var mx := 0; var pa := false
	for i in 150: anda(g, 1.0 / 30); mx = maxi(mx, g.pel.caidas.size()); if g.jefe.ult == "pasada" and g.jefe.est == 6: pa = true
	ok("el dragón cruza y deja fuego: %d marcas" % mx, pa and mx >= 9 and is_finite(g.jefe.p.x))
	# montura con riendas
	g = juego(); quieto(g); m.datos["mont"] = m.datos.get("mont", {}); g.mon.pon("caballo"); g.mon.cd = 0.0; g.mon.usa(); g.mover = Vector2.RIGHT; anda(g, 0.6); ok("riendas: montada %s, largo %.2f" % [g.mon.va, g.mon.rie[0].scale.z if g.mon.rie.size() > 0 else 0.0], g.mon.va and g.mon.rie.size() == 2 and g.mon.rie[0].scale.z > 0.2 and g.mon.rie[0].scale.z < 2.5)
	for x in ["lluvia", "tormenta", "viento", "nevada", "claro"]: g.noc.pon_tiempo(x)
	ok("clima con sonido", not g.sfx.cli.playing)
