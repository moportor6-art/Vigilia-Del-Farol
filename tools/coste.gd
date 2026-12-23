extends SceneTree
# ms de lógica con 300 criaturas vivas, por función
var f := 0; var m
func _initialize(): m = load("res://scenes/juego.tscn").instantiate(); root.add_child(m)
func _process(_d):
	f += 1
	if f != 3: return false
	for q in Zonas.ORDEN: m.datos["zonas"][q] = 3
	m.datos["zona"] = "bosque"; seed(7); m.jugar(); var g = m.game; g.set_process(false); g.subir_nivel.disconnect(m.hud.ver_nivel)
	g.t = 640.0; g.jefe_i = 3; g.menor_i = 2
	while g.en.size() < 300: g.hp = g.mhp; g.mover = Vector2.from_angle(g.t * 0.4); g._process(1.0 / 30)
	for fn in ["_criaturas", "_dibujar", "_armas", "_proyectiles"]:
		var t := Time.get_ticks_usec()
		for i in 60: g.par += 1; g.hp = g.mhp; g.call(fn, 0.0166)
		printerr("  %s %.2f ms (%d)" % [fn, (Time.get_ticks_usec() - t) / 60000.0, g.en.size()])
	var enc := 0; var par := 0; var hond := 0.0
	for a in g.en:
		for b in g.en:
			if a == b: continue
			var m2: float = a.r + b.r; var q: float = a.p.distance_to(b.p)
			if q < m2 * 0.6: enc += 1; break
	printerr("  encimadas (más del 40 %%): %d de %d" % [enc, g.en.size()])
	quit()
	return false
