extends SceneTree
# Daño por segundo de cada arma, sola, a nivel 1, 4 y 7, entre criaturas normales que persiguen. Alimenta scripts/auto.gd
var m; var f := 0
func _process(_d):
	f += 1
	if f == 3: m = load("res://scenes/juego.tscn").instantiate(); root.add_child(m)
	if f == 6: mide(); quit()
	return false
func mide():
	for q in Zonas.ORDEN: m.datos["zonas"][q] = 3
	m.datos["creado"] = true; m.datos["sel"] = {"modo": "noche", "osc": 0, "con": ""}; m.datos["zona"] = "bosque"
	for id in Data.MEJORAS:
		var me = Data.MEJORAS[id]
		if not me.has("arma"): continue
		var c: String = me.get("cl", "vigia") if not me.has("para") else me["para"][0]
		var o := []
		for n in [1, 4, 7]:
			var su := 0.0
			for rep in 3:
				seed(rep); m.datos["pjs"] = [Clases.nuevo(c)]; Data.usa_pj(m.datos, 0); m.jugar(); var g = m.game; g.set_process(false); g.pel.tipo = ""; g.jefe_i = 3; g.menor_i = 9; g.noc.prox = 1e9
				g.niveles = {id: n}; g._bonos(); g.t = 240.0; g.hecho = {}
				for i in 30 * 25:
					g.hp = g.mhp; g.spawn = 9.0; g.tis_cd = 9.0
					while g.en.size() < 22: var e = g.crear(g.z["esp"]["andar"][0], g.pos + Vector2.from_angle(randf() * TAU) * randf_range(7, 11), 1.0); e.hp = 300.0; e.mhp = 300.0
					g.mover = Vector2.from_angle(g.t * 0.45) * 0.55; g._process(1.0 / 30); g.pend = 0; g.niv = 5
				su += float(g.hecho.get("arma" if id == "farol" else id, 0.0)) / 25.0 / g.m_dmg() / 3.0
			o.append(snappedf(su, 0.1))
		printerr('	"%s": %s,' % [id, o])
