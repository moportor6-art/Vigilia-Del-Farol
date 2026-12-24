extends SceneTree
# Partidas simuladas para comparar dificultad. N=cuántas ZONA=... EQP=poder del equipo. Imprime minuto de muerte, daño recibido y ms por paso
var f := 0; var m
func _initialize(): m = load("res://scenes/juego.tscn").instantiate(); root.add_child(m)
func _process(_d):
	f += 1
	if f == 3: corre()
	return false
func corre():
	var zona := OS.get_environment("ZONA"); var tot := 0.0; var tk := 0; var ps := 0; var l := []; var peor := 0; var baj := 0
	for q in Zonas.ORDEN: m.datos["zonas"][q] = 3
	m.datos["zona"] = zona; Data.aj["vibra"] = false
	var HASTA := float(OS.get_environment("HASTA")) if OS.get_environment("HASTA") != "" else 1800.0
	var pi := int(OS.get_environment("PISO")); var pil := []
	if pi > 0: m.datos["mina"] = {"abre": 49, "va": 0}; m.datos["sel"] = {"modo": "mina", "osc": 0, "con": "", "piso": pi}
	if OS.get_environment("FINAL") == "1": m.datos["sel"] = {"modo": "final", "osc": 0, "con": ""}; m.datos["cap"] = 10
	if OS.get_environment("OSC") != "": m.datos["osc"] = {zona: 10}; m.datos["sel"] = {"modo": "noche", "osc": int(OS.get_environment("OSC")), "con": ""}
	var p := int(OS.get_environment("EQP"))
	var cla := OS.get_environment("CLASE") if OS.get_environment("CLASE") != "" else "vigia"
	m.datos["pjs"] = [Clases.nuevo(cla)]; Data.usa_pj(m.datos, 0)
	for s in int(OS.get_environment("N")):
		seed(100 + s); m.jugar(); var g = m.game; g.set_process(false); g.subir_nivel.disconnect(m.hud.ver_nivel)
		g.subir_nivel.connect(func(): var o = g.opciones(); if o.size(): g.elegir(o[randi() % o.size()]))
		var AUT := OS.get_environment("AUTO") == "1"; Data.aj["au_on"] = OS.get_environment("AUTO") in ["1", "2"]
		for k in ["au_tis", "au_bolsa", "au_def", "au_art"]: Data.aj[k] = AUT
		Data.aj["au_eq"] = false; Data.aj["au_est"] = int(OS.get_environment("EST"))
		for k in ["arma", "arco", "armadura"]: if m.datos["equipo"][k] != null: m.datos["equipo"][k]["p"] = p
		g.equipar(); g.hp = g.mhp
		if OS.get_environment("SINP") == "1": g.pel.tipo = ""
		while g.t < HASTA and not g.acabado:
			var h := Vector2.from_angle(g.t * 0.45) * 0.55
			for e in g.cerca(g.pos, 3.2): h += (g.pos - e.p).normalized() * 0.5
			if pi > 0:
				var R = g.rui; var a: Vector2 = R.tramp if R.vista_t or not R.fondo() else R.guar.p + Vector2.from_angle(g.t) * 2.5
				for v in g.con_b.vetas: if not R.vista_t and v["p"].distance_to(g.pos) < 6.0: a = v["p"]
				var gp: Vector2 = g.pos; var ca = R.campo; R.campo = {}; g.pos = a; R._inunda(); g.pos = gp
				var u2: Vector2 = R.guia(gp, (a - gp).normalized()); R.campo = ca; h = u2 * (0.9 if gp.distance_to(a) > 0.6 else 0.2) + (h - Vector2.from_angle(g.t * 0.45) * 0.55) * 0.5
			for o in g.orbes: if o[0].distance_to(g.pos) < 7.0: h += (o[0] - g.pos).normalized() * 0.12
			var MP = g.world.mapa
			if MP != null and MP.tipo_liq == 2:                    # el bot no se mete en la lava
				var q0: Vector2 = h.normalized() if h.length() > 0.05 else Vector2.RIGHT
				var me := -1.0; var bu := q0
				for k in 16:
					var u := q0.rotated(TAU * k / 16.0); var v := 0.0
					for r in [0.8, 1.6, 2.6, 4.0]: v += 1.0 if MP.liq(g.pos + u * r) == 0 and MP.libre(g.pos + u * r) else -2.0
					v += u.dot(q0) * 0.9
					if v > me: me = v; bu = u
				h = bu * maxf(h.length(), 0.6)
			g.mover = h.limit_length(1.0)
			if g.hp < g.mhp * 0.55 and not AUT: g.tisana()
			if g.hp < g.mhp * 0.7 and g.carga < 0.0: g.esquivar()
			if not AUT: g.fulgor()
			if g.carga >= 0.8: g.poder_fin()
			elif g.carga < 0.0 and g.pcd <= 0.0 and g.cerca(g.pos, 4.5).size() >= 2: g.poder_ini()
			if not AUT and g.cerca(g.pos, 5.0).size() > 5: for i in 3: g.artefacto(i)
			var t0 := Time.get_ticks_usec(); g._process(1.0 / 30); var u := Time.get_ticks_usec() - t0
			tk += u; ps += 1
			if ps % 200 == 0: await process_frame
			if g.en.size() > 150: peor = maxi(peor, u)
			if g.acabado or g.t >= HASTA: printerr("   %.1f min nivel %d hirió: %s" % [g.t / 60.0, g.niv, ", ".join(g.dolor.keys().map(func(k): return "%s %d" % [k, g.dolor[k]]))])
		baj += g.bajas; pil.append(g.piso); l.append(snappedf(g.t / 60.0, 0.1)); tot += g.t
		if OS.get_environment("FINAL") == "1": printerr("forma ", g.rui.va, " ganada ", g.hp > 0.0)
	l.sort(); printerr({"1": "AUTO ", "2": "solo mejoras "}.get(OS.get_environment("AUTO"), "azar "), "bajas media %d" % (baj / l.size()))
	if pi > 0: printerr("desde piso %d llega a %s" % [pi, pil])
	printerr("%s %s poder %d: media %.1f min, mediana %.1f %s ms/paso %.2f peor(>150) %.1f" % [cla, zona, p, tot / 60.0 / l.size(), l[l.size() / 2], l, tk / 1000.0 / ps, peor / 1000.0])
	quit()
