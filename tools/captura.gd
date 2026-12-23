extends SceneTree
# Prueba: VIG_T = segundos simulados antes de la foto, VIG_OUT = png, VIG_FASE = menu|juego|nivel
var m: Node
var fr := 0
func _initialize():
	m = load("res://scenes/juego.tscn").instantiate()
	root.add_child(m)
func _process(_d):
	fr += 1
	var fase := OS.get_environment("VIG_FASE")
	if fr == 1 and OS.get_environment("VIG_ZONA") != "":
		for q in Zonas.ORDEN: m.datos["zonas"][q] = 3
		m.datos["zona"] = OS.get_environment("VIG_ZONA")
	if fr == 3 and fase == "mapa": m.hud.ver_mapa()
	if fr == 3 and fase == "taller": m.hud.ver_taller()
	if fr == 3 and fase == "ajustes": m.hud.ver_ajustes()
	if fr == 3 and fase == "equipo":
		seed(5)
		m.datos["chispas"] = 6; m.datos["mochila"] = []
		for i in 17: m.datos["mochila"].append(Items.azar(4 + i % 5, 2, true))
		m.hud.ver_equipo()
		var e = m.hud.panel.get_child(1); e.sel = m.datos["mochila"].filter(func(x): return Items.tipo(x) == "arma")[0]; e.pintar()
	if fr == 3 and fase in ["juego", "nivel"]:
		m.jugar()
		m.set_meta("bot", 1)
		var g = m.game
		g.set_process(false)
		m.hud.g.subir_nivel.disconnect(m.hud.ver_nivel)
		g.subir_nivel.connect(func(): var o = g.opciones(); if o.size(): g.elegir(o[0]))
		if OS.get_environment("VIG_EQ") != "":
			var l := OS.get_environment("VIG_EQ").split(",")
			for i in 6: m.datos["equipo"][Items.RANURAS[i]] = Items.crear(l[i], 3 if l[i] not in ["brasero"] else 1, int(l[6]))
			for k in ["arma", "arco", "armadura"]:
				for id in m.datos["equipo"][k]["of"]: m.datos["equipo"][k]["e"][id] = 2
			g.equipar(); g.hp = g.mhp
		var bot0: int = m.datos["mochila"].size()
		var hasta := float(OS.get_environment("VIG_T"))
		var ini := Time.get_ticks_msec()
		var pico := 0
		if OS.get_environment("VIG_DESDE") != "":
			g.t = float(OS.get_environment("VIG_DESDE"))
			while g.jefe_i < 3 and Data.JEFES[g.jefe_i][0] < g.t: g.jefe_i += 1
			while g.menor_i < 2 and [170.0, 450.0][g.menor_i] < g.t: g.menor_i += 1
			for i in int(g.t / 22): g.elegir(g.opciones()[0]); g.niv += 1
		var pas := 0
		while g.t < hasta and not g.acabado:
			var h := Vector2.from_angle(g.t * 0.45) * 0.55
			for e in g.cerca(g.pos, 3.2): h += (g.pos - e.p).normalized() * 0.5
			for o in g.orbes: 
				if o[0].distance_to(g.pos) < 7.0: h += (o[0] - g.pos).normalized() * 0.12
			g.mover = h.limit_length(1.0)
			if g.hp < g.mhp * 0.55: g.tisana()
			if g.hp < g.mhp * 0.7: g.esquivar()
			g.fulgor()
			if g.cerca(g.pos, 5.0).size() > 5: for i in 3: g.artefacto(i)
			for x in g.extras: if x[1].distance_to(g.pos) < 12.0: g.mover = (x[1] - g.pos).normalized()
			if OS.get_environment("VIG_DIOS") != "": g.hp = g.mhp
			g._process(1.0 / 30)
			pas += 1
			pico = maxi(pico, g.en.size())
		printerr("t=%.0f nivel=%d bajas=%d hp=%.0f/%.0f pico=%d fin=%s ms/paso=%.2f %s" % [g.t, g.niv, g.bajas, g.hp, g.mhp, pico, g.acabado, float(Time.get_ticks_msec() - ini) / maxi(1, pas), g.niveles])
		printerr("  botín +%d chispas=%d poder=%.1f" % [m.datos["mochila"].size() - bot0, m.datos["chispas"], Items.poder(m.datos["equipo"])])
		if OS.get_environment("VIG_ATQ") != "":
			for i in 90: g.hp = g.mhp; g._process(1.0 / 30)
			var j = g.jefe if g.jefe != null else g.menor
			j.est = 0; j.p = g.pos + Vector2(4.5, -3.0); j.b["ataques"] = [OS.get_environment("VIG_ATQ")]; j.cd = 0.0
		if OS.get_environment("VIG_PEL") != "": g.pel.reloj = 0.0; g.pel.dura = 0.0
		if OS.get_environment("VIG_FIN") != "":
			for i in int(30 * float(OS.get_environment("VIG_FIN"))): g.hp = g.mhp; g.mover = Vector2.from_angle(g.t) * 0.4; g._process(1.0 / 30)
		if fase == "nivel":
			g.set_process(true)
			m.hud.ver_nivel()
	if OS.get_environment("VIG_SINHUD") != "": m.hud.lienzo.visible = false
	if fr == 12:
		if OS.get_environment("VIG_OUT") != "":
			root.get_texture().get_image().save_png(OS.get_environment("VIG_OUT"))
		quit()
	return false
