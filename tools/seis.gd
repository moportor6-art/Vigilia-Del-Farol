extends SceneTree
# Fotos de la 0.6: una clase con sus armas. CLASE, SAL
var m; var f := 0
func _initialize():
	m = load("res://scenes/juego.tscn").instantiate(); root.add_child(m)
func _process(_d):
	f += 1
	var g = m.game
	match f:
		3:
			m.datos["pjs"] = [Clases.nuevo(OS.get_environment("CLASE"))]; Data.usa_pj(m.datos, 0); m.jugar(); g = m.game; g.set_process(false)
			g.subir_nivel.disconnect(m.hud.ver_nivel); g.t = 200.0; g.menor_i = 2; g.spawn = 99.0
			for id in Data.MEJORAS:
				if Data.MEJORAS[id].get("cl", "") == g.cl and Data.MEJORAS[id].has("arma"): g.niveles[id] = 5
			for i in 14:
				var e = g.crear(["lobo", "seta", "lobo", "brote"][i % 4], g.pos + Vector2.from_angle(i * 0.9) * (2.2 + i * 0.3), 1.0)
				e.hp = 4000.0; e.mhp = 4000.0
			g.en[0].moj = 9.0; g._congela(g.en[0], 1.0); g._congela(g.en[5], 5.0); g._envenena(g.en[1], 3.0, 3.0); g._sangra(g.en[1], 3.0, 3.0); g.en[2].mar = 3.0; g._quema(g.en[3], 3.0, 3.0); g.en[4].moj = 3.0
			for i in int(OS.get_environment("PASOS")): g.inv = 9.0; g.mover = Vector2.from_angle(i * 0.05) * 0.5; g._process(1.0 / 30)
			if OS.get_environment("CLASE") == "vigia": g.agu = 90.0; g.esq = 0.0; g.saltar(); for i in 7: g._process(1.0 / 30)
			if OS.get_environment("CLASE") == "vigia": g.saltar(); for i in 8: g._process(1.0 / 30)
		12: root.get_texture().get_image().save_png(OS.get_environment("SAL")); quit()
	return false
