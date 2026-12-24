extends SceneTree
# Prueba 0.5 y 0.55. SOLO=pantallas|logica
var m; var f := 0; var paso := 0; var cola := []
func ok(n, c): printerr(("BIEN  " if c else "FALLA ") + str(n))
func foto(n): root.get_texture().get_image().save_png("/tmp/s/p5_%s.png" % n)
func bot(t, exacto := false):
	if not is_instance_valid(m.hud.panel): return null
	for b in m.hud.panel.find_children("*", "Button", true, false):
		if b.is_queued_for_deletion() or not b.is_visible_in_tree(): continue
		if (b.text == t if exacto else b.text.begins_with(t)): return b
	return null
func pulsa(t):
	var b = bot(t); ok("botón " + t, b != null and not b.disabled)
	if b: b.pressed.emit()
func _initialize():
	# partida vieja: debe conservar equipo y progreso
	if OS.get_environment("SOLO") == "pantallas":
		var v := {"cera": 321, "mejor": 640.0, "bajas": 2500, "victorias": 2, "taller": {"dano": 2}, "mochila": [], "chispas": 4, "zonas": {"bosque": 2}, "zona": "bosque", "equipo": Items.inicial()}
		v["equipo"]["arma"] = Items.crear("mazo", 2, 7)
		var a := FileAccess.open("user://vigilia.json", FileAccess.WRITE); a.store_string(JSON.stringify(v)); a.close()
	m = load("res://scenes/juego.tscn").instantiate(); root.add_child(m)
func _process(_d):
	f += 1
	if OS.get_environment("SOLO") == "logica":
		if f == 3: logica(); quit()
		return false
	match f:
		4:
			ok("partida vieja: mazo y poder", m.datos["equipo"]["arma"]["b"] == "mazo" and int(m.datos["equipo"]["arma"]["p"]) == 7 and int(m.datos["cera"]) >= 321)
			ok("abre el creador la primera vez", m.hud.panel.get_child(0).get_script().resource_path.ends_with("creador.gd"))
			ok("farolero abierto (jefe del bosque), campanera no", Clases.abierta(m.datos, "farolero") and not Clases.abierta(m.datos, "campanera"))
		20: foto("clase"); pulsa("Cuerpo")
		22: foto("cuerpo"); pulsa("Cara")
		40: foto("cara"); pulsa("Pelo"); pulsa(">")
		44: foto("pelo"); pulsa("Ropa")
		60: foto("ropa"); pulsa("Nombre")
		63: foto("otros"); pulsa("Al azar")
		80: foto("azar"); pulsa("Listo")
		84: ok("vuelve al menú", m.hud.en_menu); foto("menu"); pulsa("Personajes")
		86: pulsa("Crear otro")
		88:
			m.hud.panel.get_child(0)._clase("farolero"); 
		100: ok("nuevo con bastón", m.datos["equipo"]["arma"]["b"] == "baston"); foto("farolero"); pulsa("Listo")
		103: foto("lista"); ok("2 personajes", m.datos["pjs"].size() == 2); m.hud.panel.get_child(0).find_children("*", "Button", true, false)[0].pressed.emit()
		105: ok("cada uno su equipo", m.datos["equipo"]["arma"]["b"] == "mazo"); pulsa("Volver")
		107: pulsa("Misiones y logros")
		109: foto("misiones"); pulsa("Logros")
		111: foto("logros"); pulsa("Estadísticas")
		113: foto("estad"); pulsa("Volver")
		115: pulsa("Salir a la noche")
		118: foto("mapa"); pulsa("Viaje")
		120: pulsa("Noche sin fin"); m.datos["osc"]["bosque"] = 3; m.hud.ver_mapa()
		122: bot("+", true).pressed.emit()
		124: ok("oscuridad 1", int(m.datos["sel"]["osc"]) == 1); foto("mapa2"); m.hud.ver_mapa(); 
		126: load("res://scripts/pausada.gd").borra(); bot("Salir a la noche").pressed.emit()
		130: ok("arranca sin fin con oscuridad", m.game.modo == "sinfin" and m.game.osc == 1 and m.game.t < 1.0)
		140:
			m.game.niveles["halo"] = 7; m.game.niveles["abrigo"] = 1; m.game.niveles["farol"] = 3
			var o = m.game.opciones(); ok("ofrece evolución", "e_halo" in o); m.hud.ver_nivel()
		143: foto("nivel"); OS.delay_msec(400); m.hud.panel.find_children("*", "Button", true, false)[0].pressed.emit()
		146: ok("evolucionó", m.game.lv("e_halo") == 1); m.hud.tactil = true; m.game.poder_ini()
		156: foto("partida"); m.game.poder_fin(); ok("golpe cargado en recarga", m.game.pcd > 0.0)
		160: m.game.hp = 0.0; m.game._acabar(false)
	if f > 160 and f % 10 == 0 and bot("Volver al menú") != null: foto("fin"); pulsa("Volver al menú"); ok("menú tras morir", m.game.demo); quit()
	if f > 900: ok("pantalla final", false); quit()
	return false

func corre(g, seg, dios := true) -> void:
	var fin: float = g.t + seg
	while g.t < fin and not g.acabado:
		g.mover = Vector2.from_angle(g.t * 0.5) * 0.7
		if dios: g.hp = g.mhp
		g._process(1.0 / 30)
func prepara() -> Object:
	var g = m.game; g.set_process(false)
	if g.subir_nivel.is_connected(m.hud.ver_nivel): g.subir_nivel.disconnect(m.hud.ver_nivel)
	if g.fin.is_connected(m.hud.ver_fin): g.fin.disconnect(m.hud.ver_fin)
	g.subir_nivel.connect(func(): var o = g.opciones(); if o.size(): g.elegir(o[randi() % o.size()]))
	return g
func logica() -> void:
	for q in Zonas.ORDEN: m.datos["zonas"][q] = 3; m.datos["osc"][q] = 10
	m.datos["creado"] = true; m.datos["cont"]["max_bajas"] = 900
	for c in Clases.ORDEN:
		m.datos["pjs"] = [Clases.nuevo(c)]; Data.usa_pj(m.datos, 0); m.datos["sel"] = {"modo": "noche", "osc": 0, "con": ""}
		m.jugar(); var g = prepara(); g.t = 240.0; g.jefe_i = 0; g.menor_i = 2
		for i in 25: for id in Data.MEJORAS: if Data.MEJORAS[id].get("cl", "") == c and g.lv(id) < Data.MEJORAS[id]["max"]: g.elegir(id); break
		corre(g, 20.0)
		var v0 := 0.0; for e in g.en: v0 += e.hp
		var b0: int = g.bajas
		for k in 3: g.poder_ini(); corre(g, 0.9); g.poder_fin(); corre(g, 0.4); g.pcd = 0.0
		var b1: int = g.bajas
		g.ful = 1.0; g.fulgor(); ok("%s: definitiva gasta la carga" % c, g.ful == 0.0)
		corre(g, 9.0)
		ok("%s: vida %d, cargado +%d bajas, definitiva +%d bajas" % [c, g.mhp, b1 - b0, g.bajas - b1], g.bajas > b1)
	m.datos["pjs"] = [Clases.nuevo("vigia")]; Data.usa_pj(m.datos, 0)
	seis()
	# evoluciones
	m.jugar(); var g = prepara()
	for id in Data.MEJORAS: if Data.MEJORAS[id].has("evo") and not Data.MEJORAS[Data.MEJORAS[id]["evo"][0]].has("cl"): g.niveles[Data.MEJORAS[id]["evo"][0]] = 7; g.niveles[Data.MEJORAS[id]["evo"][1]] = 1; g.elegir(id)
	g.t = 500.0; g.jefe_i = 1; corre(g, 40.0); ok("6 evoluciones juntas, bajas %d" % g.bajas, g.bajas > 30)
	# modos
	m.datos["sel"] = {"modo": "calma", "osc": 0, "con": ""}; m.jugar(); g = prepara(); g.t = 400.0
	for i in 300: g.inv = 0.0; g.dano(50.0)
	ok("paseo: no mueres", not g.acabado and g.hp >= 1.0); g.t = 1500.0; corre(g, 320.0); ok("paseo: acaba al alba sin jefes", g.acabado and g.jefe == null)
	m.datos["sel"] = {"modo": "jefes", "osc": 10, "con": "duras"}; m.jugar(); g = prepara(); var ti := 0.0
	while not g.acabado and ti < 1900.0:
		corre(g, 1.0); ti += 1.0
		for e in g.en: if (e.b.has("jefe") or e.b.has("menor")) and e.est != 6: g.herir(e, e.mhp * 0.3)
	ok("asalto: 6 señores y fin (%d s, con oscuridad 10)" % ti, g.acabado and g.asalto == 6)
	var c0 := int(m.datos["cera"]); var r = m.guardar_partida(true); ok("contrato cobrado %s" % [r["lineas"]], r["lineas"].any(func(x): return x.begins_with("Contrato")) and int(m.datos["cera"]) > c0)
	m.datos["sel"] = {"modo": "sinfin", "osc": 9, "con": ""}; m.jugar(); g = prepara(); g.t = 1855.0; g.jefe_i = 3; g.menor_i = 2; g.inv = 1e9; corre(g, 330.0)
	ok("sin fin: siguen saliendo jefes, %d" % g.jefe_i, g.jefe_i >= 5 and not g.acabado)
	m.datos["sel"] = {"modo": "viaje", "osc": 2, "con": ""}; m.jugar(); var vis := []
	for et in 10:
		g = prepara(); vis.append(g.zona); g.elegir("aceite") if g.lv("aceite") < 5 else null
		var n0: int = g.niv; ti = 0.0
		while not g.acabado and ti < 400.0:
			corre(g, 1.0); ti += 1.0
			if g.jefe != null and g.jefe.hp > 0.0 and g.jefe.est != 6: g.herir(g.jefe, g.jefe.mhp * 0.4)
		if et < 9: await_diferido(); 
	ok("viaje por %s" % [vis], vis == Zonas.ORDEN and m.game.lv("aceite") >= 5)
	m.datos["sel"] = {"modo": "noche", "osc": 3, "con": ""}; m.jugar(); g = prepara(); g.t = 1795.0; g.jefe_i = 3; g.menor_i = 2; g.vencidos = 3; corre(g, 10.0); m.datos["osc"]["bosque"] = 3
	ok("alba", g.acabado); r = m.guardar_partida(true)
	ok("abre oscuridad 4, retos %s" % [m.datos["retos"]["bosque"]], int(m.datos["osc"]["bosque"]) == 4 and m.datos["retos"]["bosque"].size() == 4); printerr(r)
	ok("logros %d de %d, títulos %s" % [m.datos["logros"].size(), Logros.todos().size(), m.datos["titulos"]], Logros.todos().size() > 120)
	var ids := {}; for q in Logros.todos(): ids[q["id"]] = 1
	ok("ids únicos", ids.size() == Logros.todos().size())
	var res := Data.respaldo(m.datos); ok("respaldo con todo (%d letras)" % res.length(), Data.leer_respaldo(res) != null)
	Data.save_store(m.datos); var d2 := Data.save_load(); ok("recarga: equipo del personaje enlazado", is_same(d2["equipo"], d2["pjs"][0]["equipo"]))
func await_diferido() -> void:
	# el cambio de zona es diferido; aquí se fuerza
	var v = m.game
	if v.acabado:
		var p := {"niveles": v.niveles.duplicate(), "niv": v.niv, "xp": v.xp, "bajas": v.bajas, "ful": v.ful, "etapa": v.etapa + 1, "rutas": v.rutas, "t_ant": v.t_ant + v.t, "sin_tis": v.sin_tis, "vencidos": v.vencidos, "hp": v.hp}
		m._limpiar(p["rutas"][p["etapa"]]); m.game.modo = "viaje"; m.game.osc = 2; m.game.previo = p; m.game.etapa = p["etapa"]; m._empieza()

func seis() -> void:
	# 0.6
	for c in Clases.ORDEN:
		m.datos["pjs"] = [Clases.nuevo(c)]; m.datos["pjs"][0]["equipo"]["arco"] = Items.crear("arco_corto", 1, 3); Data.usa_pj(m.datos, 0); m.jugar(); var h = prepara(); h.t = 200.0; h.menor_i = 2
		var fl := false; var fin: float = h.t + 25.0; var bm := 0
		while h.t < fin:
			h.hp = h.mhp; h.mover = Vector2.from_angle(h.t * 0.5) * 0.5; h._process(1.0 / 30)
			for q in h.proys: if not q.get("f", "") in ["entorno", "burbujas", "orbe_h", "hojas", "meteoro"] and (q.has("arco") or not q.has("ar") and h.lv("ascuas") + h.lv("astas") == 0): fl = true      # las abejas de una colmena no cuentan
		ok("%s: %s, 25 s con %d bajas" % [c, "dispara flechas" if fl else "sin proyectiles", h.bajas], fl == (c in ["cazadora", "ballestero"]) and h.bajas > 2)
		for id in Data.MEJORAS: if Data.MEJORAS[id].get("cl", "") == c and Data.MEJORAS[id].has("arma"): h.niveles[id] = 7
		for id in Data.MEJORAS: if Data.MEJORAS[id].has("evo") and h.lv(Data.MEJORAS[id]["evo"][0]) == 7 and Data.MEJORAS[Data.MEJORAS[id]["evo"][0]].has("cl"): h.niveles[id] = 1
		bm = h.bajas; h.t = 400.0; h.jefe_i = 3; corre(h, 20.0); ok("%s: armas de clase %s, +%d bajas" % [c, h.niveles.keys(), h.bajas - bm], h.bajas - bm > 10)
	m.datos["pjs"] = [Clases.nuevo("vigia")]; Data.usa_pj(m.datos, 0); m.jugar(); var k = prepara()
	k.spawn = 999.0; k.en.clear(); k.mover = Vector2.RIGHT
	k.agu = 100.0; k.corre = true; for i in 30: k.corre = true; k._process(1.0 / 30)
	ok("correr gasta aguante (%.0f)" % k.agu, k.agu < 90.0); k.corre = false
	k.agu = 100.0; k.mover = Vector2.ZERO; k.saltar(); var alt := 0.0; var na := 0
	for i in 30: k._process(1.0 / 30); alt = maxf(alt, k.alto); if k.alto > 0.0: na += 1
	ok("salto %.1f m, %d pasos" % [alt, na], alt > 0.9 and k.alto == 0.0)
	k.saltar(); for i in 8: k._process(1.0 / 30)
	k.saltar(); var nb := 0; for i in 90: k._process(1.0 / 30); if k.alto > 0.0: nb += 1
	ok("capa: %d pasos en el aire" % nb, nb > na + 8)
	var e = k.crear("lobo", k.pos + Vector2(1.0, 0), 5.0); k.inv = 0.0; k.hp = 100.0; k.agu = 100.0
	k.cubrir(true); k.dano(20.0, e); ok("parada: sin daño, aturde, contragolpe", k.hp == 100.0 and e.atu > 1.0 and k.contra > 0.0)
	k.g_t = 1.0; k.inv = 0.0; k.dano(20.0, e); ok("guardia: daño %.1f, aguante %.0f" % [100.0 - k.hp, k.agu], k.hp > 94.0 and k.hp < 100.0)
	k.agu = 5.0; k.inv = 0.0; k.dano(60.0, e); ok("guardia rota", k.rota > 0.0 and not k.guardia)
	k.inv = 0.0; k.alto = 1.0; var h0: float = k.hp; k.dano_suelo(30.0); ok("saltando no te da el pisotón", k.hp == h0); k.alto = 0.0
	e.hp = 9999.0; e.moj = 3.0; k._congela(e, 0.4); ok("mojada + hielo congela", e.fri[0] >= 1.0 and e.atu > 1.0)
	var e2 = k.crear("lobo", e.p + Vector2(1.2, 0), 50.0); k._criaturas(0.01); var v2: float = e2.hp; k.eq["arma"] = Items.crear("mazo", 0, 1); k._toque(e, 20.0, Vector2.ZERO, "arma"); ok("mazo rompe el hielo y salpica", e2.hp < v2 and e.fri[0] == 0.0)
	e.moj = 0.0; k._envenena(e, 10.0, 3.0); k.expl.clear(); k._quema(e, 5.0, 2.0); ok("veneno + fuego estalla", k.expl.size() == 1 and e.ven[0] == 0.0)
	seed(3); var a1 := 0.0; var a2 := 0.0; for i in 200: e.hp = 9999.0; e.mar = 0.0; k.herir(e, 10.0, Vector2.ZERO, "corte"); a1 += 9999.0 - e.hp; e.hp = 9999.0; k.herir(e, 10.0, Vector2.ZERO, "hielo"); a2 += 9999.0 - e.hp
	ok("lobo: corte %.1f, hielo %.1f" % [a1 / 200.0, a2 / 200.0], a1 > a2 * 1.7)
	for z in Zonas.ORDEN: for p in Zonas.Z[z]["esp"]: for id in Zonas.Z[z]["esp"][p]: if not load("res://scripts/bestias.gd").F.has(id): ok("ficha de " + id, false)
