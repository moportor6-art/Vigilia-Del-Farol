extends SceneTree
# Triángulos dibujados con 300 criaturas: Completo, Automático y Simple. Uso: VIG_ZONA=bosque godot -s tools/multitud.gd
var m; var f := 0; var i := 0
const N := ["Simple", "Automático", "Completo"]
func _initialize(): m = load("res://scenes/juego.tscn").instantiate(); root.add_child(m)
func _process(_d):
	f += 1
	if f == 3:
		for q in Zonas.ORDEN: m.datos["zonas"][q] = 3
		m.datos["zona"] = OS.get_environment("VIG_ZONA"); seed(7); m.jugar()
		var g = m.game; g.set_process(false); m.hud.g.subir_nivel.disconnect(m.hud.ver_nivel)
		g.t = 600.0; g.jefe_i = 2; g.menor_i = 2
		while g.en.size() < 300 and g.t < 780.0: g.hp = g.mhp; g._process(1.0 / 30)
		printerr(m.datos["zona"], " criaturas=", g.en.size())
	if f > 3 and (f - 4) % 4 == 0 and i < 3: Data.aj["detalle"] = i
	if f > 3 and (f - 4) % 4 == 0 and i < 3:
		for k in 200: m.game._process(0.0001)
	if f > 3 and (f - 4) % 4 == 3 and i < 3:
		printerr("  %s: %d mil triángulos, %d llamadas" % [N[i], RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME) / 1000, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)])
		printerr("   radio=", m.game.r_det, " completos=", m.game.mms.keys().map(func(q): return m.game.mms[q].visible_instance_count).reduce(func(a, b): return a + b), " esc=", m.game.en.filter(func(e): return e.esc >= 1.3).size())
		root.get_texture().get_image().save_png("/tmp/s/m%d.png" % i); i += 1
		if i == 3: quit()
	return false
