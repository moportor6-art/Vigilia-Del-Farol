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
		for t in ["mapas", "arsenal", "clases", "fabrica", "mascotas", "eventos", "zonas", "ruinas", "acabado", "rios", "monturas", "minas", "marcos", "combos", "refugio", "fauna", "final", "anuncios", "encantos", "comoda", "piloto", "reto", "terreno", "hechizos", "mareas", "bandas", "vivo", "largo", "aldea", "av", "paseo", "avbot", "duo", "obra", "temp", "guia", "botones", "tec", "cobro"]:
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
func largo():
	var L = load("res://scripts/largo.gd"); var T = load("res://scripts/talentos.gd"); var P = load("res://scripts/pausada.gd")
	var d: Dictionary = m.datos
	# bonos
	d.erase("largo"); var g = juego("vigia"); quieto(g); var b0: Dictionary = g.bo.duplicate(); var h0: float = g.mhp
	T.de(d, "vigia")["xp"] = 999999; ok("maestría 30 y renacer", T.nivel(d, "vigia")[0] == 30 and L.renace(d, "vigia") and T.nivel(d, "vigia")[0] == 0 and T.libres(d, "vigia") == 3)
	L.de(d)["seg"]["vigia"] = "raizal"; L.de(d)["post"]["vigia"] = "pesada"; g = juego("vigia"); quieto(g)
	ok("bonos: daño %.2f -> %.2f, vida %.0f -> %.0f, segunda %s" % [b0.get("dmg_arma", 0.0), g.bono("dmg_arma"), h0, g.mhp, g.cl2], g.bono("dmg_arma") > float(b0.get("dmg_arma", 0.0)) + 0.18 and g.mhp > h0 and g.cl2 == "raizal")
	var sal := {}; for i in 300: for x in g.opciones(): sal[x] = 1
	ok("salen mejoras de la segunda clase", sal.has("abono") and sal.has("drena") and not sal.has("ponzona"))
	# armas de cada segunda clase funcionan en otra
	for c in Clases.ORDEN:
		if c == "vigia": continue
		L.de(d)["seg"]["vigia"] = c; g = juego("vigia"); quieto(g); g.t = 200.0; var ar := []
		for x in Data.MEJORAS: if Data.MEJORAS[x].get("cl", "") == c and Data.MEJORAS[x].has("arma"): g.niveles[x] = 5; ar.append(x)
		for i in 8: g.crear(g.z["esp"]["andar"][0], g.pos + Vector2.from_angle(i) * 3.0, 400.0)
		anda(g, 9.0); var no: Array = ar.filter(func(x): return float(g.hecho.get(x, 0.0)) <= 0.0 and x not in ["aura_v", "reguero", "brotes_a"])
		if not no.is_empty(): ok("segunda %s: sin daño %s" % [c, no], false)
	ok("armas heredadas de once clases", true); L.de(d)["seg"].clear(); L.de(d)["post"].clear()
	# cetro
	g = juego("raizal"); quieto(g); g.t = 200.0; g.niveles["drena"] = 7; g.niveles["aura_v"] = 7; g.niveles["e_drena"] = 1; g.niveles["e_aura_v"] = 1
	for i in 6: g.crear(g.z["esp"]["andar"][0], g.pos + Vector2.from_angle(i) * 3.0, 300.0)
	g.mal.pon("maldita"); anda(g, 6.0); ok("rayo y aura: %.0f y %.0f, hilos %d, males %d" % [g.hecho.get("drena", 0.0), g.hecho.get("aura_v", 0.0), g.hez.hilos.size(), g.mal.l.size()], g.hecho.get("drena", 0.0) > 100 and g.hecho.get("aura_v", 0.0) > 50 and g.mal.l.is_empty())
	# males
	g = juego("vigia"); quieto(g); g.t = 200.0; for k in g.mal.M: g.mal.pon(k)
	g.mal.tick(0.01); var c0: Array = [g.mal.l.size(), g.hero.visible, g._listo("farol", 9.0, 1.0)]; anda(g, 10.0); ok("males: %s y se pasan %d, se ve %s" % [c0, g.mal.l.size(), g.hero.visible], c0 == [4, false, false] and g.mal.l.is_empty() and g.hero.visible)
	# desafío: igual dos veces, guardado, cierre
	var q1: Dictionary = L.desafio(); ok("desafío estable %s" % q1, q1 == L.desafio() and q1 != L.desafio(q1["n"] + 1))
	m.jugar_dia("diario"); g = m.game; g.set_process(false); anda(g, 3.0); var s1: int = m.world.seed_; var cl1: String = g.cl; g.t = 300.0; g.bajas = 400
	ok("desafío con %s en %s, clima %s, dura %.0f" % [g.cl, g.zona, g.noc.tiempo, g.dur], g.cl == q1["cl"] and g.zona == q1["zona"] and g.dur == 720.0 and s1 == q1["seed"] and g.noc.tiempo == q1["tiempo"])
	ok("se guarda y se retoma", P.guarda(m) and P.retoma(m) == "" and m.game.esp == "diario" and m.game.cl == cl1); g = m.game; g.set_process(false); anda(g, 0.5)
	var vi: int = int(d["victorias"]); var r: Dictionary = m.guardar_partida(true); ok("cierre %s" % [r["lineas"]], int(L.de(d)["dia"]["p"]) > 400 and int(d["victorias"]) == vi and L.de(d)["hist"].size() > 0)
	# señor
	for n in 10:
		var se: Dictionary = L.senor(L.semana() * 7 + n); m._limpiar(se["zona"]); g = m.game; g.esp = "duelo"; g.dia_n = se["n"]; g.modo = "jefes"; m._empieza(); g.set_process(false); g.xp = -99999
		for i in 120: g.hp = g.mhp; g._process(1.0 / 30)
		var ha: bool = g.jefe != null; var at: Array = g.jefe.atr if ha else []; var vv: float = g.jefe.mhp if ha else 0.0
		for i in 200: if ha and not g.acabado: g.herir(g.jefe, 1e6); g.hp = g.mhp; g._process(1.0 / 30)
		if not (ha and g.acabado and not at.is_empty()): ok("señor %d en %s: %s %s vida %.0f" % [n, se["zona"], ha, at, vv], false)
	ok("diez señores del día", true)
	m.jugar_dia("duelo"); g = m.game; g.set_process(false); for i in 100: g.hp = g.mhp; g._process(1.0 / 30)
	g.t = 60.0; for i in 200: if not g.acabado: g.herir(g.jefe, 1e6); g._process(1.0 / 30)
	r = m.guardar_partida(true); ok("rango %s con %d puntos. %s" % [L.RANGOS[L.rango(d)][0], L.pts_sem(d), r["lineas"]], L.rango(d) >= 1)
	d["largo"]["visto"] = Time.get_unix_time_from_system() - 36000.0; L.abre(d); g = juego("vigia"); ok("descanso %.0f s, xp %.2f" % [d["largo"]["desc"], g.bono("xp")], absf(d["largo"]["desc"] - 720.0) < 5.0 and g.bono("xp") >= 0.5)
	var t := JSON.stringify(d); var d2: Dictionary = JSON.parse_string(t); ok("sobrevive al guardado", L.ren(d2, "vigia") == 1 and L.rango(d2) == L.rango(d))
	P.borra()

func aldea():
	var d: Dictionary = m.datos; var A = load("res://scripts/aldea.gd"); var K = load("res://scripts/companero.gd"); var P = load("res://scripts/pausada.gd")
	d.erase("ref"); for z in Zonas.ORDEN: d["zonas"][z] = 3
	for k in load("res://scripts/mascotas.gd").M.keys().slice(0, 9): load("res://scripts/mascotas.gd").de(d)["mias"][k] = 100
	d["cera"] = 999999; var Co = load("res://scripts/consumo.gd"); for k in Co.MAT: Co.mat(d)[k] = 9999
	m.refugio(); var g = m.game; g.set_process(false); var r = g.rui; r.set_process(false)
	for i in 9:
		r.al.sube(); for k in 5: g._process(1.0 / 30); r._process(1.0 / 30)
	ok("refugio a nivel %d, %d mascotas, %d puntos, huerto %d" % [r.al.n(), r.al.bich.size(), r.ptos.size(), d["ref"]["huerto"].size()], r.al.n() == 10 and r.al.bich.size() == 8 and d["ref"]["huerto"].size() == 15)
	var ma := []
	for q in r.ptos:                 # a todo se llega andando
		var p: Vector2 = q["p"]; var lib := false
		for k in 24:
			var a: Vector2 = p + Vector2.from_angle(TAU * k / 24.0) * (float(q["r"]) - 0.25)
			if r.F.has(Vector2i(a.round())) and g.world.push_out(a, 0.4).distance_to(a) < 0.3: lib = true; break
		if not lib: ma.append(q["t"] + str(p))
	ok("sitios sin acceso: %s" % [ma], ma.is_empty())
	for f in ["tablon", "meson", "pozo", "corral", "expediciones"]: r.al.call(f); ok("pantalla %s con %d filas" % [f, r._lista.get_child_count()], r._lista.get_child_count() > 0); r._cierra()
	r.al.manda("nela", "bosque", 8); r.al.manda("teo", "cumbre", 1); r.al.manda("iria", "costa", 4); r.al.manda("bruno", "costa", 4)
	var e = d["ref"]["exp"][0]; r.al.recoge(e); var an: int = d["ref"]["exp"].size(); e["fin"] = 0; r.al.recoge(e); ok("expediciones: tope 3 (%d), antes de tiempo no, luego sí (%d)" % [an, d["ref"]["exp"].size()], an == 3 and d["ref"]["exp"].size() == 2)
	var p0 := {}; for k in r.gente: p0[k] = r.gente[k].position
	g.pos = Vector2(20, 0); for i in 30 * 60: r._process(1.0 / 30)
	var mov: Array = r.gente.keys().filter(func(k): return r.gente[k].position.distance_to(p0[k]) > 0.3); var lej: float = 0.0; for k in r.gente: lej = maxf(lej, r.gente[k].position.distance_to(p0[k]))
	ok("pasean %s, como mucho a %.1f m" % [mov, lej], mov.size() >= 2 and lej < 7.0)
	# compañeros
	for k in K.C:
		d["ref"]["comp"] = k; d["ref"]["deseo"] = "filo"; g = juego("vigia"); quieto(g); g.t = 200.0; g.niveles.clear(); g.w = Items.BASES["daga"]
		if k == "yara": g.hp = g.mhp * 0.4
		for i in 10: g.crear(g.z["esp"]["andar"][0], g.pos + Vector2.from_angle(i) * 4.0, 9.0)
		for i in 300: g.spawn = 9.0; g.hp = maxf(g.hp, 20.0); g.xp = -9999; g._process(1.0 / 30)
		var x: float = g.hecho.get("companero", 0.0); if x < (30.0 if k == "yara" else 60.0) or g.comp == null: ok("%s hace %.0f" % [k, x], false)
	ok("seis compañeros pelean; deseo %.2f y farol" % g.bono("dmg_arma"), g.bono("dmg_arma") >= 0.12)
	g.comp.hp = -5.0; g.comp.tick(0.1); g.t = 1.0; var ca: float = g.comp.cae; for i in 30 * 20: g.comp.tick(1.0 / 30)
	ok("cae %.0f s y se levanta" % ca, ca > 10.0 and g.comp.cae <= 0.0)
	var gu: bool = P.guarda(m) and P.retoma(m) == ""; g = m.game; g.set_process(false); ok("retoma con compañero y deseo '%s'" % g.deseo, gu and g.comp != null and g.deseo == "filo")
	g.t = 400.0; m.guardar_partida(false); ok("solo vale una noche", d["ref"]["comp"] == "" and d["ref"]["deseo"] == "")
	# consejos
	d["cons"] = []; var vi := []; g = juego("vigia"); quieto(g); g.t = 100.0; g.suceso.connect(func(a, _b): vi.append(a)); g.hp = 10.0; g.ful = 1.0; g.tis_cd = 0.0; g.crear_jefe(1.0)
	for i in 60: g.cons.tick(1.0)
	ok("consejos: %s" % [d["cons"]], d["cons"].size() >= 3 and d["cons"].size() < 9); var n0: int = d["cons"].size(); for i in 60: g.cons.tick(1.0)
	ok("no repite", d["cons"].size() == n0); P.borra()

func paseo():
	m.datos.erase("av"); m.aventura(); var g = m.game; g.set_process(false); g.av.manual = false; var l := []; g.hp = g.mhp
	for i in 30 * 90:
		g.hp = g.mhp; g.xp = -9999; g.pos.x += 5.0 / 30; g.mover = Vector2(1, 0); var u := Time.get_ticks_usec(); g._process(1.0 / 30); l.append((Time.get_ticks_usec() - u) / 1000.0)
	l.sort(); ok("paseo de 90 s hasta %s (%.0f m): media %.1f ms, p99 %.0f, peor %.0f" % [g.zona, g.pos.x, l[l.size() / 2], l[int(l.size() * 0.99)], l[-1]], g.pos.x > 120.0)
func avbot():
	for c in ["vigia", "cazadora", "farolero"]:
		m.datos.erase("av"); m.datos["pjs"] = [Clases.nuevo(c)]; Data.usa_pj(m.datos, 0); Data.aj["av_auto"] = true; m.aventura(); var g = m.game; g.set_process(false); var ca := 0; var u0: float = 1e9; var l := []; g.pos = g.av._aldea("bosque")["p"] + Vector2(28, 0)
		for i in 30 * 60 * 10:
			var o = g.mas_cerca(g.pos, 34.0); var h := Vector2.ZERO
			if o != null: h = (o.p - g.pos); h = h.normalized() if h.length() > (5.0 if g.eq.get("arco") != null else 1.6) else -h.normalized() * 0.4
			else: h = (g.av._aldea("bosque")["p"] + Vector2.from_angle(i * 0.0007) * 45.0 - g.pos).normalized()
			if g.hp < g.mhp * 0.4: g.tisana()
			g.mover = h; var p0: Vector2 = g.pos; g._process(1.0 / 30)
			if p0.distance_to(g.pos) > 15.0: ca += 1; g.pos = g.av._aldea("bosque")["p"] + Vector2(28, 0)
			if g.pend > 0: g.pend -= 1; g.elegir(g.opciones()[0])
			if i % 3600 == 3599: l.append(g.niv)
		ok("%s: niveles cada 2 min %s, bajas %d, caídas %d" % [c, l, g.bajas, ca], l[-1] > 5)
func av():
	var d: Dictionary = m.datos; d.erase("av"); var A = load("res://scripts/aventura.gd"); m.aventura(); var g = m.game; g.set_process(false); var a = g.av; a.manual = false
	ok("arranca en %s con %d sitios, %d sendas" % [g.zona, a.sit.size(), g.world.sendas.size()], g.zona == "bosque" and a.sit.size() == 51)
	# cada tierra sale en su sitio y se llega andando por las sendas
	var ma := []
	for z in A.T: if g.world.bioma(a._aldea(z)["p"]) != z: ma.append(z)
	var fu := []; for q in a.sit: if g.world.bioma(q["p"]) != q["z"] and q["k"] in ["senor", "campo"]: fu.append(q["i"])
	ok("aldeas fuera de su tierra %s; sitios en otra %s" % [ma, fu], ma.is_empty() and fu.is_empty())
	var jun := []; for i in a.sit.size(): for k in range(i + 1, a.sit.size()): if a.sit[i]["p"].distance_to(a.sit[k]["p"]) < a.sit[i]["r"] + a.sit[k]["r"] - 2.0: jun.append(a.sit[i]["i"] + "/" + a.sit[k]["i"])
	ok("sitios encimados %s" % [jun], jun.is_empty())
	g.hp = g.mhp; g.xp = -99999
	# caminata: por cada tierra 20 s, con todo cargado
	var tot := {}
	for z in A.T:
		var q = a._aldea(z); g.pos = q["p"] + Vector2(30, 6); var t0 := Time.get_ticks_msec(); var mx := 0.0; var vi := 0; var al := 0
		for i in 30 * 20:
			g.hp = g.mhp; g.mover = Vector2.from_angle(i * 0.004); var u := Time.get_ticks_usec(); g._process(1.0 / 30); mx = maxf(mx, (Time.get_ticks_usec() - u) / 1000.0)
			vi = maxi(vi, g.en.filter(func(e): return e.b.has("av")).size()); al = maxi(al, g.en.filter(func(e): return e.b.has("av") and not e.b["av"]).size())
		tot[z] = [g.zona, vi, al, int((Time.get_ticks_msec() - t0) / 600.0), int(mx)]
		if g.zona != z or vi < 6: ok("%s: %s" % [z, tot[z]], false)
	ok("tierra: [zona, vivas, te ven, ms de media, ms el peor] %s" % tot, true)
	# aldea segura y casas que paran
	g.pos = a._aldea("bosque")["p"] + Vector2(0, 3); anda(g, 1.0); var ch := 0; for s in a._sol: if g.world.push_out(s[0], 0.4).distance_to(s[0]) > float(s[1]): ch += 1
	ok("aldea hecha: %d topes, %d puntos" % [a._sol.size(), a.ptos.size()], ch >= 12 and a.ptos.size() >= 6)
	for f in [["_farol", "bosque"], ["_tienda", "dunas"], ["_tablon", "bosque"]]: a.call(f[0], f[1]); ok("pantalla %s: %d filas" % [f[0], a._lista.get_child_count()], a._lista.get_child_count() > 0); a._cierra()
	# encargos: aceptar, cumplir y cobrar
	a.d["enc"].clear(); d["cera"] = 100; for z in A.T: for q in a.ofertas(z): if a.texto(q) == "" or a.paga(q) < 20: ok("oferta rara %s" % q, false)
	var q0: Dictionary = a.ofertas("bosque")[0]; a.d["enc"].append(q0); for i in q0["n"]: var e = g.crear("lobo", Vector2.ZERO, 1.0) if false else null; a.cae({"id": q0["id"]})
	ok("encargo %s listo %s" % [a.texto(q0), a.listo(q0, "bosque")], a.listo(q0, "bosque")); a.cobra(q0, "bosque"); ok("cobrado: %d de cera" % d["cera"], int(d["cera"]) > 140 and a.d["enc"].is_empty())
	a.d["enc"] = [{"k": "carta", "z": "dunas", "de": "bosque", "n": 1, "v": 0, "id_": "x"}, {"k": "senor", "z": "bosque", "n": 1, "v": 0, "id_": "y"}, {"k": "campo", "z": "bosque", "n": 1, "v": 0, "id_": "w"}]; ok("guía: %s" % a.guia(), a.guia()["p"].distance_to(a._aldea("dunas")["p"]) < 1.0)
	# campamentos en las diez
	for z in A.T:
		var c = a.sit.filter(func(q): return q["k"] == "campo" and q["z"] == z)[0]; a.d["camp"].clear(); a.viaja(z); anda(g, 3.0); g.pos = c["p"] + Vector2(0, 20); g.mover = Vector2.ZERO; g.oculto = 9.0; anda(g, 2.0); g.oculto = 0.0
		if a._camp.is_empty(): ok("%s sin campamento (%s, cola %d)" % [z, g.zona, a.cola.size()], false); continue
		var b = a._camp["b"]; var n: int = b["m"].size(); for i in 60: for x in b["m"].duplicate(): g.herir(x, 1e7)
		anda(g, 0.5); if n < 6 or not a.d["camp"].has(c["i"]): ok("%s campamento %d" % [z, n], false)
	ok("diez campamentos", true)
	# señores
	for z in A.T:
		var s = a.sit.filter(func(q): return q["k"] == "senor" and q["z"] == z)[0]; a.viaja(z); g.pos = s["p"] + Vector2(0, 5); a._cerca_al = Vector2(1e5, 0); anda(g, 0.3); a._senor(s); anda(g, 3.0); var v: float = g.jefe.mhp if g.jefe != null else 0.0
		for i in 200: if g.jefe != null and g.jefe.hp > 0.0: g.herir(g.jefe, 1e7); g._process(1.0 / 30)
		anda(g, 0.3); tot[z] = int(v); if not a.d["senor"].has(z): ok("%s: señor no cuenta, vida %.0f" % [z, v], false)
		if m.get_tree().paused: m.get_tree().paused = false
	ok("diez señores, vida %s" % tot, a.d["senor"].size() == 10)
	# caer y seguir
	a.viaja("bosque"); g.pos = a._aldea("bosque")["p"] + Vector2(60, 0); g.hp = 1.0; g.inv = 0.0; g.xp = 0; g.dano(999.0); ok("despierta en la aldea: %.0f m, vida %.0f, viva %s" % [g.pos.distance_to(a._aldea("bosque")["p"]), g.hp, not g.acabado], g.pos.distance_to(a._aldea("bosque")["p"]) < 5.0 and g.hp > 1.0 and not g.acabado)
	# guardar y volver
	g.niv = 12; g.niveles["halo"] = 3; a.guarda(); m.menu(); var d2 = JSON.parse_string(JSON.stringify(d)); m.datos = d2; m.aventura(); g = m.game; g.set_process(false); ok("vuelve igual: nivel %d, halo %d, señores %d" % [g.niv, g.lv("halo"), g.av.d["senor"].size()], g.niv == 12 and g.lv("halo") == 3 and g.av.d["senor"].size() == 10)
	m.sala("ruina", "bosque"); g = m.game; g.set_process(false); anda(g, 1.0); ok("baja a la ruina con nivel %d y halo %d" % [g.niv, g.lv("halo")], g.niv == 12 and g.lv("halo") == 3 and g.av_vuelta and g.rui != null)
	m.sala("mina", "galerias"); g = m.game; g.set_process(false); anda(g, 1.0); ok("baja a la mina", g.rui != null and g.modo == "mina")
	m.aventura(); g = m.game; g.set_process(false); g.av.manual = true; g.en.clear(); var e2 = g.crear(g.z["esp"]["andar"][0], g.pos + Vector2(1.2, 0), 500.0); g.mover = Vector2.ZERO; g.niveles = {"farol": 3}
	var h0: float = e2.hp; anda(g, 1.5)
	var h1: float = e2.hp; g.av.pide = true; anda(g, 2.0)
	ok("a mano: quieta %.0f, golpeando %.0f" % [h0 - h1, h1 - e2.hp], (h0 - h1) * 2.0 < h1 - e2.hp)
	var ti := Time.get_ticks_msec(); g.av._img = null; g.av.imagen(); ok("mapa en %d ms" % (Time.get_ticks_msec() - ti), true)

func duo():
	for c in Clases.ORDEN:
		m._limpiar("bosque"); var g = m.game; g.modo = "noche"; g.duo_pj = Clases.nuevo(c, "Dos"); m._empieza(); g.set_process(false); quieto(g); g.t = 120.0; g.niveles.clear(); g.w = Items.BASES["daga"]
		var ar := ["farol"]; for x in Data.MEJORAS: if Data.MEJORAS[x].get("cl", "") == c and Data.MEJORAS[x].has("arma"): g.duo.B["niveles"][x] = 4; ar.append(x)
		g.duo.B["pos"] = g.pos + Vector2(8, 0); for i in 10: g.crear(g.z["esp"]["andar"][0], g.duo.B["pos"] + Vector2.from_angle(i) * 3.0, 60.0)
		var h1: float = g.hp; var h2: float = g.duo.B["hp"]; for i in 30 * 8:
			g.duo.B["hp"] = maxf(g.duo.B["hp"], 20.0); g.spawn = 9.0; g.xp = -9999; if i == 60: g.duo.boton("poder"); 
			if i == 90: g.duo.boton("poder", false); g.duo.B["ful"] = 1.0; g.duo.boton("fulgor")
			g.duo.remoto = true; g.duo.mueve(Vector2.from_angle(i * 0.05), false); g._process(1.0 / 30)
		var su := 0.0; for k in g.duo.B["hecho"]: su += g.duo.B["hecho"][k]
		if su < 100.0 or g.duo.dentro or g.cl == c and c != "vigia": ok("%s de segunda: daño %.0f %s" % [c, su, g.duo.B["hecho"]], false)
	ok("doce clases de segunda jugadora", true)
	m._limpiar("bosque"); var gn = m.game; gn.modo = "noche"; gn.duo_pj = Clases.nuevo("vigia", "Dos"); m._empieza(); gn.set_process(false); var c0: float = gn.noc.cam_t; for i in 30: gn._process(1.0 / 30)
	ok("la noche pasa una vez: %.2f s en 1 s" % (c0 - gn.noc.cam_t), absf(c0 - gn.noc.cam_t - 1.0) < 0.1)
	m._limpiar("bosque"); var g = m.game; g.modo = "noche"; g.duo_pj = Clases.nuevo("cazadora", "Dos"); m._empieza(); g.set_process(false); quieto(g); g.t = 120.0
	g.duo.B["pos"] = g.pos + Vector2(10, 0); for i in 8: g.crear(g.z["esp"]["andar"][0], g.pos + Vector2(-3, i), 500.0); g.crear(g.z["esp"]["andar"][0], g.duo.B["pos"] + Vector2(3, i), 500.0)
	g.duo.remoto = true; anda(g, 1.0); var a: int = g.en.filter(func(e): return e.qui == 0).size(); ok("se reparten: %d y %d" % [a, g.en.size() - a], a >= 5 and g.en.size() - a >= 5)
	g.duo.con(1, func(): g.inv = 0.0; g.dano(9999.0)); ok("cae la segunda y sigue: caída %s, acabado %s" % [g.duo.caida, g.acabado], not g.duo.en_pie(1) and not g.acabado)
	g.en.clear(); g.pos = g.duo.B["pos"] + Vector2(1, 0); anda(g, 3.4); ok("la levantas: vida %.0f" % g.duo.B["hp"], g.duo.en_pie(1) and g.duo.B["hp"] > 10.0)
	g.inv = 0.0; g.dano(9999.0); var c1: bool = not g.acabado and not g.duo.en_pie(0); g.duo.con(1, func(): g.inv = 0.0; g.dano(9999.0)); ok("si caen las dos, se acaba", c1 and g.acabado)
	m._limpiar("bosque"); g = m.game; g.modo = "noche"; g.duo_pj = Clases.nuevo("farolero", "Dos"); m._empieza(); g.set_process(false); quieto(g); g.duo.remoto = false; g.duo.B["pend"] = 0; g.pend = 0; g.xp = g.xp_sig(); g._process(1.0 / 30)
	var p1: bool = m.get_tree().paused and not g.duo.dentro; if g.eligiendo: g.elegir("iman"); m.hud._elegida()
	g._process(1.0 / 30); var p2: bool = m.get_tree().paused and g.duo.dentro; if g.eligiendo: g.elegir("mecha"); m.hud._elegida()
	ok("cada una elige: %s %s; primera %s segunda %s" % [p1, p2, g.niveles, g.duo.B["niveles"]], p1 and p2 and g.niveles.has("iman") and g.duo.B["niveles"].has("mecha") and not g.duo.dentro)
	var t0 := Time.get_ticks_usec(); for i in 200: g.duo.cambia()
	ok("cambio de papeles %.0f µs" % ((Time.get_ticks_usec() - t0) / 200.0), true)
	for z in ["quemada", "cielo", "costa", "castillo", "brasa"]:
		if not Zonas.hay(z): continue
		m._limpiar(z); g = m.game; g.modo = "noche"; g.duo_pj = Clases.nuevo("lancera", "Dos"); m._empieza(); g.set_process(false); g.t = 470.0; g.duo.remoto = true
		for i in 30 * 25: g.hp = g.mhp; g.duo.B["hp"] = g.duo.B["mhp"]; g.xp = -9999; g.pend = 0; g.duo.B["pend"] = 0; g.duo.mueve(Vector2.from_angle(i * 0.02), false); g.mover = Vector2.from_angle(-i * 0.02); g._process(1.0 / 30)
		if g.duo.dentro or g.duo.B["pos"].distance_to(g.pos) > 20.0: ok("%s a dos: %.0f m" % [z, g.duo.B["pos"].distance_to(g.pos)], false)
	ok("cinco tierras a dos con jefe", true)
	var R = load("res://scripts/red.gd"); var mal2 := 0; var bas := [null, 3, -1e300, NAN, INF, "", "x", "../../x", [], {}, [1], {"b": "zzz"}, {"b": "espada", "r": "a", "p": [], "e": {"filo": 1e9, 3: 4}, "u": "no", "id": -9}, true, Vector2.ZERO]
	for i in 3000:
		var p: Dictionary = Clases.nuevo(Clases.ORDEN.pick_random()).duplicate(true); p["maes"] = {}
		for _j in 4:
			var d = [p, p["asp"], p["equipo"]].pick_random()
			if d is Dictionary and not d.is_empty(): var be2 = bas.pick_random(); d[d.keys().pick_random()] = be2.duplicate(true) if be2 is Dictionary or be2 is Array else be2
			if not p.get("asp") is Dictionary or not p.get("equipo") is Dictionary: break
		var q: Dictionary = R.limpio(p)
		if not q.is_empty() and (not Clases.C.has(q["clase"]) or not Items.BASES.has(q["equipo"]["arma"]["b"])): mal2 += 1
		if not q.is_empty() and i % 60 == 0: m._limpiar("bosque"); m.game.modo = "noche"; q["maes"] = R.maestria({q["clase"]: {"t": {"a": "b", 3: 4, "zz": 9e9}}}, q["clase"]); m.game.duo_pj = q; m._empieza(); m.game.set_process(false); m.game._process(0.03)
	ok("personajes estropeados que llegan de fuera: %d malos" % mal2, mal2 == 0)

func obra():
	var O = load("res://scripts/obra.gd"); m.datos["obras"] = []
	m.construir(); var o = m.obra; ok("abre el solar", o != null and o.ui != null)
	for q in ["casa", "faro", "puente"]:
		var c: Dictionary = O.muestra(q); var fu: int = c.keys().filter(func(k): return not O.dentro(k)).size(); var t0 := Time.get_ticks_usec(); var tx: String = O.a_texto(c, [["d_fogata", Vector3i(3, 0, 3), 2]]); var r: Array = O.de_texto(tx)
		var f: ArrayMesh = O.malla(c); ok("%s: %d cubos, %d fuera, código de %d letras, ida y vuelta %.0f ms, %d triángulos" % [q, c.size(), fu, tx.length(), (Time.get_ticks_usec() - t0) / 1000.0, f.get_faces().size() / 3], fu == 0 and r[0] == c and r[1].size() == 1)
	var ma := 0
	for x in ["", "VF1:", "VF1:zzzz", "hola", "VF1:" + Marshalls.raw_to_base64(PackedByteArray([1, 2, 3, 4]).compress(FileAccess.COMPRESSION_DEFLATE)), "VF1:" + "A".repeat(5000)]: if not O.de_texto(x).is_empty(): ma += 1
	ok("códigos rotos aceptados: %d" % ma, ma == 0)
	# poner, quitar, pintar, caja, espejo, deshacer
	var arr: Vector3 = Vector3(0.2, 20, 0.2); var r = o.rayo(arr, Vector3.DOWN); ok("rayo al suelo %s" % [r], r.size() == 2 and r[0].y == -1)
	o.mat = 5; o.usa([r[0], r[0] + r[1]]); var k: Vector3i = r[0] + r[1]; var p1: bool = o.C.get(k) == 5
	r = o.rayo(arr, Vector3.DOWN); o.usa([r[0], r[0] + r[1]]); var p2: bool = o.C.has(k + Vector3i.UP); o.her = "quita"; o.usa([k + Vector3i.UP, k]); var p3: bool = not o.C.has(k + Vector3i.UP)
	o.her = "pinta"; o.mat = 9; o.usa([k, k]); var p4: bool = o.C[k] == 9; o.deshaz(); var p5: bool = o.C[k] == 5; o.deshaz(); var p6: bool = o.C.has(k + Vector3i.UP); o.deshaz(true); o.deshaz(true); var p7: bool = o.C[k] == 9 and o.C.size() == 1
	ok("poner %s apilar %s quitar %s pintar %s deshacer %s %s rehacer %s" % [p1, p2, p3, p4, p5, p6, p7], p1 and p2 and p3 and p4 and p5 and p6 and p7)
	o.her = "caja"; o.espejo = true; o.usa([Vector3i(0, 0, 0), Vector3i(2, 0, 2)]); o.usa([Vector3i(0, 0, 0), Vector3i(4, 3, 4)]); ok("caja con espejo: %d" % o.C.size(), o.C.size() == 1 + 3 * 4 * 3 * 2)
	o.espejo = false; o.her = "ado"; o.usa([Vector3i(10, -1, 10), Vector3i(10, 0, 10)]); var a1: int = o.A.size(); o.deshaz(); var a2: int = o.A.size(); o.deshaz(true); o.her = "quita"; o.usa([Vector3i(10, -1, 10), Vector3i(10, 0, 10)]); ok("adornos %d %d %d" % [a1, a2, o.A.size()], a1 == 1 and a2 == 0 and o.A.size() == 0)
	var falta: Array = O.ADO.keys().filter(func(q): return not q in O.ado_hay()); ok("adornos que no existen: %s" % [falta], falta.is_empty())
	# pasear: subir una escalera de medio metro, no atravesar un muro
	o._todo({}, []); for i in 6: for y in i + 1: for z in range(18, 23): o.C[Vector3i(24 + i, y, z)] = 4
	for y in 8: for z in range(16, 25): o.C[Vector3i(14, y, z)] = 4
	o.pasea(true); o._p = Vector3(0.2, 0, 0.2); o.yaw = 0.0; for i in 90: o.mueve(Vector2.RIGHT, 1.0 / 30)
	var al: float = o._p.y; var mx := al; o._p = Vector3(0.2, 0, 0.2); for i in 90: o.mueve(Vector2.LEFT, 1.0 / 30)
	ok("sube escalones: x llega y baja %.1f; el muro para en %.2f" % [mx, o._p.x], o._p.x > -2.6 and o._p.x < -2.0)
	o._p = Vector3(3.9, 3.02, 0.2); for i in 10: o.mueve(Vector2.ZERO, 1.0 / 30)
	ok("de pie encima: %.2f" % o._p.y, absf(o._p.y - 2.5) < 0.06 or absf(o._p.y - 2.0) < 0.06 or absf(o._p.y - 3.0) < 0.06)
	o._todo(O.muestra("casa"), [["d_fogata", Vector3i(3, 0, 3), 2]]); o.guarda(); m.datos["maqueta"] = 0; m.menu(); ok("al salir vuelve el menú", m.obra == null and m.world.visible)
	m.construir(0); ok("se guarda: %d cubos, %d adornos, %d bytes" % [m.obra.C.size(), m.obra.A.size(), str(m.datos["obras"][0]).length()], m.obra.C == O.muestra("casa") and m.obra.A.size() == 1)
	m.menu(); m.refugio(); var ru = m.game.rui; ok("maqueta en el Refugio", ru.maq)
	var ch: Array = ru._sol.filter(func(q): return q[0] != ru.MAQ and (q[0] as Vector2).distance_to(ru.MAQ) < q[1] + 1.5); var pt: Array = ru.ptos.filter(func(q): return (q["p"] as Vector2).distance_to(ru.MAQ + Vector2(0, 1.6)) < 1.5 + q["r"] and q["t"] != "Entrar en tu obra")
	ok("sitio libre: choca con %d, puntos cerca %s; se pisa %s" % [ch.size(), pt.map(func(q): return q["t"]), ru.F.has(Vector2i(ru.MAQ + Vector2(0, 2.4)))], ch.is_empty() and ru.F.has(Vector2i(ru.MAQ + Vector2(0, 2.4))))
	m.datos["maqueta"] = -1; m.menu()

func temp():
	var Te = load("res://scripts/temporada.gd"); var mal := []
	for q in Te.T:
		if not Zonas.ESP.has(q[4]) or not FileAccess.file_exists("res://modelos/%s.malla.res.bin" % q[4]): mal.append(q[4])
		for p in [q[2], q[8]]: if not load("res://scripts/particulas_sh.gd").M.has(p): mal.append(p)
	ok("doce lunas: fallos %s; estelas distintas %d" % [mal, Te.T.map(func(q): return q[2]).reduce(func(a, b): return a if b in a else a + [b], []).size()], mal.is_empty())
	var d: Dictionary = m.datos; d["temp"] = null; var t: Dictionary = Te.de(d, 24000); ok("ocho encargos %s" % [t["mis"].map(func(q): return Logros.texto(q))], t["mis"].size() == 8)
	for i in 21: if i > 0: printerr("   ", i, " ", Te.premio(24011, i)[0])
	d["mochila"].clear(); t["p"] = 1250; var ce: int = d["cera"]; var mo: int = d["mochila"].size(); Te.de(d, 24001); ok("al cambiar de mes se entrega: cera +%d, piezas +%d, estelas %s, avisos %s, puntos %d" % [int(d["cera"]) - ce, d["mochila"].size() - mo, t["ests"], t["avisos"], t["p"]], int(d["cera"]) > ce and t["ests"].size() == 1 and t["p"] == 0 and t["c"] == 0)
	d["temp"] = null; t = Te.de(d); for q in t["mis"]: d["cont"][q["k"]] = int(d["cont"].get(q["k"], 0)) + int(q["meta"])
	var av: Array = Te.revisa(d); ok("encargos cumplidos %d, puntos %d, repite %d" % [av.size(), t["p"], Te.revisa(d).size()], av.size() == 8 and t["p"] == 800)
	while d["mochila"].size() < Items.TOPE: d["mochila"].append(Items.crear("daga", 0, 1))
	t["p"] = 99999; Te.puntos(d, 5); var l: Array = Te.recoge(d); ok("tope y mochila llena: %d premios, puntos %d; otra vez %d" % [l.size(), t["p"], Te.recoge(d).size()], l.size() == 20 and t["p"] == 2000 and d["mochila"].size() == Items.TOPE)
	d["mochila"].clear()
	for i in 12:
		var id: String = Te.T[i][4]; var g = juego("vigia"); quieto(g); g.tem.cuando = 1e9; anda(g, 0.2); g.carga_especie(id, "duro"); var e = g.crear(id, g.pos + Vector2(6, 0), 1.0); anda(g, 1.0)
	var g = juego("lenador"); quieto(g); t["p"] = 0; g.t = 300.0; g.jefe = null; g.tem.cuando = 300.0; anda(g, 0.2); var v = g.tem.vis; var hp0: float = v.hp if v != null else 0.0; anda(g, 2.0)
	if v != null: g.herir(v, 1e9, Vector2.ZERO)
	anda(g, 0.3); ok("visitante %s con %.0f de vida; al caer: puntos %d, cofres %d" % [v.id if v else "-", hp0, t["p"], g.extras.filter(func(x): return x[2] == "cofre").size()], v != null and t["p"] == 40)
	g.t = 1800.0; g.bajas = 1500; g.vencidos = 3; ok("una noche entera: %s" % [Te.noche(d, g, true)], t["p"] > 150 and t["p"] < 400)
	m.menu(); for s in ["ver_temp", "ver_hoy", "ver_duo"]: m.hud.call(s)
	ok("pantallas", true)

func _sigue(g, seg: float, fin: Callable) -> float:      # anda hacia donde dicen las flechas
	var t0: float = g.t
	for i in int(seg * 30):
		g.hp = g.mhp; g.inv = 1.0; g.pend = 0; g.xp = -9999
		g.mover = (g.gui.ir - g.pos).normalized() if not g.gui.q.is_empty() and g.gui.q["p"] != Vector2.INF else Vector2.ZERO
		g._process(1.0 / 30)
		if fin.call(): return g.t - t0
	return -1.0
func guia():
	# respuesta del golpe a mano: del toque al daño, con el brazo recién usado y tras un descanso
	for b in ["espada", "hacha", "mazo", "daga"]:
		m.datos["pjs"] = [Clases.nuevo("vigia")]; Data.usa_pj(m.datos, 0); m.datos["equipo"]["arma"] = Items.crear(b, 0, 1); m.datos["av"] = {}; Data.aj["av_auto"] = false; Data.aj["au_on"] = false; m.aventura()
		var g = m.game; g.set_process(false); g.niveles = {"farol": 1}; for i in 20: g._process(1.0 / 60)
		var tj := []
		for des in [2.0, 0.0]:
			g.en.clear(); g.cds["farol"] = float(g.w["cd"]) if des > 0.0 else 0.0
			for i in int(des * 60): g._process(1.0 / 60)
			g.en.clear(); var e = g.crear("lobo", g.pos + Vector2(0, -1.2), 500.0); e.vel = 0.0; var h: float = e.hp; g.mira = Vector2(0, -1); var n := 0
			g.av.pide = true; g._process(1.0 / 60); g.av.pide = false; n = 1
			while e.hp >= h and n < 200: g._process(1.0 / 60); n += 1
			tj.append(n * 1000 / 60)
		# tocar justo después de pegar: sale solo en cuanto el brazo vuelve
		var e2 = g.crear("lobo", g.pos + Vector2(0, -1.2), 500.0); e2.vel = 0.0; var ce: float = g.cds["farol"]; var go: int = g.paso_c; g.cds["farol"] = 0.5; g.av.pide = true; g._process(1.0 / 60); g.av.pide = false; var k := 0; while g.paso_c == go and k < 90: g._process(1.0 / 60); k += 1
		ok("%s: del toque al daño %d ms descansado, %d ms sin espera; toque guardado sale a los %d ms (faltaban 500)" % [b, tj[0], tj[1], k * 1000 / 60], tj[0] < 200 and tj[1] < 200 and k < 36)
	m.datos["pjs"] = [Clases.nuevo("cazadora")]; Data.usa_pj(m.datos, 0); m.datos["av"] = {}; m.aventura(); var gc = m.game; gc.set_process(false); for i in 60: gc._process(1.0 / 60)
	gc.en.clear(); gc.crear("lobo", gc.pos + Vector2(0, -8), 500.0).vel = 0.0; gc.proys.clear(); gc.cds["arco"] = 0.3; gc.av.pide = true; gc._process(1.0 / 60); gc.av.pide = false; var kk := 0; while gc.proys.is_empty() and kk < 90: gc._process(1.0 / 60); kk += 1
	ok("cazadora: la flecha sale a los %d ms (faltaban 300)" % (kk * 1000 / 60), kk < 24)
	# aventura
	m.datos["pjs"] = [Clases.nuevo("vigia")]; Data.usa_pj(m.datos, 0); m.datos["av"] = {}; m.aventura(); var g = m.game; g.set_process(false); g._process(0.03); var a = g.av; a.d["ald"] = {}
	var q: Dictionary = a.guia(); ok("al empezar: %s" % q["t"], q["p"] != Vector2.INF)
	a.d["ald"] = {"bosque": 1}; g.niv = 1; q = a.guia(); ok("con aldea: %s" % q["t"], q["c"] == "meta")
	a.d["senor"] = {"bosque": 1}; ok("nivel corto: %s" % a.guia()["t"], "conviene" in a.guia()["t"])
	g.pos = a._aldea("bosque")["p"] + Vector2(3, 0); a.d["enc"] = [{"k": "carta", "z": "marjal", "de": "bosque", "n": 1, "v": 0, "id_": "x"}]; var ti: float = _sigue(g, 200.0, func(): return g.pos.distance_to(a._aldea("marjal")["p"]) < 10.0)
	if ti < 0.0: printerr("   parada en ", g.pos, " a ", g.pos.distance_to(a._aldea("marjal")["p"]), " m; rumbo ", g.gui.ir - g.pos, " alto ", g.world.y(g.pos), " topes ", g.world.push_out(g.pos + (g.gui.ir - g.pos).normalized() * 0.3, 0.4) - g.pos, " obs ", g.obs.fuera(g.pos + (g.gui.ir - g.pos).normalized() * 0.3, 0.35) - g.pos)
	ok("siguiendo el halo llega a Juncal en %.0f s, zona %s, halo visible %s" % [ti, g.zona, g.gui.visible], ti > 0.0)
	a.d["enc"] = [{"k": "mata", "z": g.zona, "id": "rana", "n": 5, "v": 5, "id_": "y"}]; ok("cobrar: %s" % a.guia()["t"], a.guia()["c"] == "cobro")
	a.d["marca"] = [g.pos.x + 30.0, g.pos.y]; ok("marca %s" % a.guia()["t"], a.guia()["c"] == "marca"); ti = _sigue(g, 40.0, func(): return not a.d.has("marca")); ok("llega a la marca en %.0f s y se quita" % ti, ti > 0.0)
	m.hud.ver_mundo(); m.get_tree().paused = false
	for z in Zonas.ORDEN: a.d["senor"][z] = 1
	a.d["enc"] = []; ok("todo hecho: %s" % [a.guia()], a.guia().is_empty())
	# ruinas: seguir las flechas y vaciar salas
	for z in ["bosque", "cumbre", "galerias"]:
		m._limpiar(z); g = m.game; g.modo = "ruina"; m._empieza(); g.set_process(false); var r = g.rui; var ord := []; var atas := 0
		for paso in 9:
			ti = _sigue(g, 40.0, func(): return r.salas[r.act]["est"] == 1 or r.salas.filter(func(s): return s["est"] == 0).is_empty() or r.act != (ord[-1] if not ord.is_empty() else 0) and r.salas[r.act]["est"] == 2)
			if ti < 0.0: atas += 1; break
			ord.append(r.act)
			if r.salas[r.act]["tipo"] == "guardia" and r.salas[r.act]["est"] == 1: r.llave = true
			if r.salas[r.act]["tipo"] == "jefe": break
			if r.salas[r.act]["est"] == 1: for e in g.en: e.hp = 0.0; e.fuera = true
			if r.salas[r.act]["est"] == 1: g.menor = null; r._ola = 0; r._hecha()
			g.en.clear()
		ok("ruina de %s: salas %s de %d" % [z, ord.map(func(i): return r.salas[i]["tipo"]), r.salas.size()], atas == 0 and ord.size() == r.salas.size() - 1)
	for pi in [3, 12, 27]:
		m.datos["sel"] = {"modo": "mina", "osc": 0, "con": ""}; m._limpiar(m.game.Minas.VETA[m.game.Minas.tramo(pi)][0]); g = m.game; g.modo = "mina"; g.piso = pi; g.etapa = g.Minas.tramo(pi); g.rutas = g.Minas.VETA.map(func(x): return x[0]); m._empieza(); g.set_process(false); g.rui.pide = 0; g.rui.raro = ""; g._process(0.03); for i in 30: g._process(0.03)
		if not g.rui.vista_t: g.rui._descubre()
		var di: float = g.pos.distance_to(g.rui.tramp); ti = _sigue(g, 90.0, func(): return g.pos.distance_to(g.rui.tramp) < 2.0 or g.rui.fin >= 0.0 or m.game != g)
		ok("mina, piso %d: a %.0f m de la trampilla, %.0f s" % [pi, di, ti], ti > 0.0)
	m.datos["sel"] = {"modo": "noche", "osc": 0, "con": ""}
	m._limpiar("castillo"); g = m.game; g.modo = "noche"; m._empieza(); g.set_process(false); quieto(g); g._process(0.03); g.crear_jefe(1.0); g.jefe.p = g.world.mapa.sitio(g.pos + Vector2(-45, -40)); g.jefe.vel = 0.0; var jp: Vector2 = g.jefe.p
	var pe := 0; for i in 40: var u := Time.get_ticks_usec(); g.gui.tick(0.03); pe = maxi(pe, Time.get_ticks_usec() - u)
	ti = _sigue(g, 80.0, func(): g.jefe.p = jp; g.jefe.est = 0; g.jefe.t = 0.0; return g.pos.distance_to(jp) < 13.0); ok("castillo: al jefe entre muros en %.0f s (%.0f m); peor cuenta %.1f ms" % [ti, jp.length(), pe / 1000.0], ti > 0.0)

func botones():
	Data.diseno().clear(); Data.aj["zurdo"] = false; Data.aj["av_auto"] = false; var mal := []
	for av in [false, true]:
		m.datos["pjs"] = [Clases.nuevo("lenador")]; Data.usa_pj(m.datos, 0); m.datos["av"] = {}
		if av: m.aventura()
		else: juego("lenador")
		var l := []; for id in ["esquiva", "tisana", "fulgor", "poder", "salto", "guardia", "art1", "art2", "art3", "bolsa", "cambia", "monta"] + (["golpe"] if av else []): l.append([id, m.hud.pieza(id)])
		for i in l.size(): for j in range(i + 1, l.size()): if l[i][1]["p"].distance_to(l[j][1]["p"]) < l[i][1]["r"] + l[j][1]["r"] - 1.0: mal.append([av, l[i][0], l[j][0], snappedf(l[i][1]["r"] + l[j][1]["r"] - l[i][1]["p"].distance_to(l[j][1]["p"]), 0.1)])
	ok("botones encimados: %s" % [mal], mal.is_empty())
	var sin := []; for b in Items.BASES: if Items.BASES[b]["t"] in ["art", "armadura"] and Items.dibujo_de(b) == null: sin.append(b)
	for k in Data.MEJORAS: if load("res://scripts/marco.gd").icono(k.trim_prefix("e_")) == null: sin.append(k)
	for c in Clases.C: for q in ["pod_", "ult_"]: if load("res://scripts/marco.gd").icono(q + c) == null: sin.append(q + c)
	ok("cosas sin icono: %s" % [sin], sin.is_empty())

func tec():
	var Te = load("res://scripts/tecnicas.gd"); var fa := []; var ic := []
	for k in Te.T:
		for v in (["1", "2"] if "@" in Te.T[k][4] else [""]): if not load("res://scripts/golpes.gd").hay(Te.T[k][4].replace("@", v)): fa.append(k + v)
		if load("res://scripts/marco.gd").icono("tec_" + k) == null: ic.append(k)
	ok("%d técnicas; animaciones que faltan %s, iconos %s" % [Te.T.size(), fa, ic], fa.is_empty() and ic.is_empty())
	ok("dominio: %s bajas" % [range(1, 11).map(func(n): return Te.pide(n))], true)
	var arma := {"hacha": "hacha", "mazo": "mazo", "arco": "daga"}; var tab := {}
	for k in [""] + Te.T.keys():
		var f: String = Te.T[k][2] if k != "" else ""
		for fam in ([f] if f != "" else ["hacha", "mazo", "arco"]):
			var cls: String = {"hacha": "lenador", "mazo": "campanera", "arco": "cazadora"}[fam]; var res := []
			for modo in ["grupo", "una"]:
				seed(7); m.datos["pjs"] = [Clases.nuevo(cls)]; Data.usa_pj(m.datos, 0); m.datos["tec"] = {"xp": {fam: 99999}, "c": {}, "r": {}}; m.datos["equipo"]["arma"] = Items.crear(arma[fam], 0, 3); m.datos["equipo"]["arma"].erase("s")
				if fam == "arco": m.datos["equipo"]["arco"] = Items.crear("arco_corto", 0, 3); m.datos["equipo"]["arco"].erase("s")
				if k != "": Te.elige(m.datos, cls, fam, Te.T[k][3], k)
				var z := "bosque"; for q in Zonas.ORDEN: m.datos["zonas"][q] = 3
				m._limpiar(z); var g = m.game; g.modo = "noche"; m._empieza(); g.set_process(false); quieto(g); g.t = 400.0; g._process(0.03); g.en.clear(); g.niveles = {"farol": 1}; g.niv = 10
				if k != "" and (g.tec.c if Te.T[k][3] == "c" else g.tec.ra if fam == "arco" else g.tec.r) != k: ok("no se pone " + k, false)
				var su := 0.0; var l := []; var vm: float = 1e6
				for i in 30 * 24:
					if i % 90 == 0:
						g.en.clear(); l = []
						for j in (12 if modo == "grupo" else 1): var e = g.crear("lobo", g.pos + Vector2(0, -2.6) + (Vector2.from_angle(j) * 0.5 * sqrt(j)), 1.0); e.hp = vm; e.mhp = vm; e.vel = 0.0; e.esc = 1.0; l.append(e)
					var an := 0.0; for e in l: an += e.hp
					g.hp = g.mhp; g.inv = 1.0; g.xp = -99999; g.pend = 0; g.spawn = 9.0; g.mira = Vector2(0, -1)
					if g.pcd <= 0.0 and g.carga < 0.0: g.poder_ini()
					if g.carga >= 1.0: g.poder_fin()
					g._process(1.0 / 30); for e in l: an -= maxf(0.0, e.hp)
					su += an
				su = 0.0
				for h in g.hecho: if h != "mascota": su += g.hecho[h]          # el contador del juego, que no se engaña si se curan
				res.append(su / 24.0)
			tab[k if k != "" else "CLASE " + fam] = res
	for k in tab: var f: String = Te.T[k][2] if Te.T.has(k) else k.substr(6); var b: Array = tab["CLASE " + f]; printerr("   %-14s grupo %5.0f (%.2f)   una %5.0f (%.2f)" % [k, tab[k][0], tab[k][0] / b[0], tab[k][1], tab[k][1] / b[1]])
	# dominio al matar, técnica cerrada, cambio de arma, remoto
	m.datos["pjs"] = [Clases.nuevo("lenador")]; Data.usa_pj(m.datos, 0); m.datos["equipo"]["arma"] = Items.crear("hacha", 0, 1); m.datos["tec"] = {"xp": {"hacha": 59}, "c": {"lenador.hacha": "lacera"}, "r": {}}
	var g = juego("lenador"); m.datos["equipo"]["arma"] = Items.crear("hacha", 0, 1); g.equipar(); ok("cerrada no se pone: '%s', espera %.1f" % [g.tec.c, g.pmax], g.tec.c == "" and g.pmax > 7.0)
	var e = g.crear("lobo", g.pos + Vector2(1, 0), 1.0); g.herir(e, 1e9); ok("dominio %d tras 60 bajas" % Te.nivel(m.datos, "hacha"), Te.nivel(m.datos, "hacha") == 2)
	Te.elige(m.datos, "lenador", "hacha", "c", "fiera"); g.equipar(); ok("fiera puesta: %s, espera %.1f, postura %s" % [g.tec.c, g.pmax, g.hero.poder_c], g.tec.c == "fiera" and g.pmax == 6.0)
	m.datos["equipo"]["arma"] = Items.crear("espada", 0, 1); g.equipar(); ok("con espada vuelve a la de clase: '%s'" % g.tec.c, g.tec.c == "")
	var R = load("res://scripts/red.gd"); ok("por la red solo pasa lo válido: %s" % [R.tecnicas({"c": {"lenador.hacha": "fiera", "x": "y", "lenador.mazo": 3}, "r": 5}, "lenador")], R.tecnicas({"c": {"lenador.hacha": "fiera", "lenador.mazo": 3}}, "lenador")["c"].size() == 1)
	m._limpiar("bosque"); g = m.game; g.modo = "noche"; var p2 = Clases.nuevo("lenador", "Dos"); p2["equipo"]["arma"] = Items.crear("hacha", 0, 1); g.duo_pj = p2; m._empieza(); ok("la segunda, en la misma pantalla: '%s'" % g.duo.B["tec"].c, g.duo.B["tec"].c == "fiera" and g.tec.c == "")


func cobro():
	var Co = Logros.Cobro; var d: Dictionary = m.datos
	d["temp"] = null; d["logros"] = {}; d["titulos"] = []; d["porc"] = []; d["mis"] = {}; Logros.renueva(d); d["cont"]["bajas"] = 0; Logros.revisa(d); Co.cobra(d); d["titulos"] = []
	var ce: int = d["cera"]; var ch: int = d["chispas"]; ok("sin nada pendiente: %d" % Co.cuantos(d), Co.cuantos(d) == 0)
	for x in d["mis"]["dia"]: d["cont"][x["k"]] = int(d["cont"].get(x["k"], 0)) + int(x["meta"])
	d["cont"]["bajas"] = 1000000; d["temp"]["p"] = 350; var av: Array = Logros.revisa(d)
	ok("al cumplir no paga aún: %s; avisa «%s»" % [Co.resumen(d), av[0][1]], int(d["cera"]) == ce and Co.cuantos(d) > 5 and d["titulos"].is_empty())
	var su := 0; for q in d["porc"]: su += int(q["cera"])
	var g2: Dictionary = JSON.parse_string(JSON.stringify(d)); ok("sobrevive a guardar y cargar: %d" % Co.cuantos(g2), Co.cuantos(g2) == Co.cuantos(d)); Co.cobra(g2)
	var n0: int = Logros.revisa(d).size(); var t: String = Co.cobra(d); ok("cobra: %s" % t, int(d["cera"]) >= ce + su and int(d["chispas"]) > ch and not d["titulos"].is_empty() and Co.cuantos(d) == 0 and n0 == 0)
	ce = d["cera"]; ok("dos veces no: '%s'" % Co.cobra(d), int(d["cera"]) == ce)
	for gano in [true, false]:
		for pen in [true, false]:
			m.datos["porc"] = []; var g = juego("vigia"); quieto(g); g.t = 30.0; Logros.revisa(m.datos); Co.cobra(m.datos)
			if pen: Co.apunta(m.datos, "x", 77, 2, "")
			ce = m.datos["cera"]; g.acabado = true; m.hud._fin(gano, {"cera": 0, "lineas": ["a", "b", "c", "d", "e"]})
			var bo: Array = m.hud.panel.find_children("*", "Button", true, false).filter(func(b): return b.text == "Cobrar todo"); if not bo.is_empty(): bo[0].pressed.emit(); bo[0].pressed.emit()
			ok("%s, %s: botón %s, cera +%d" % ["gana" if gano else "pierde", "con premios" if pen else "sin premios", not bo.is_empty(), int(m.datos["cera"]) - ce], bo.is_empty() != pen and int(m.datos["cera"]) - ce == (77 if pen else 0))
	m.menu(); m.hud.ver_registro(); ok("registro", true)
