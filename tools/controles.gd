extends SceneTree
# Prueba de controles reales: táctil, esquiva, mejora con clic, pausa, muerte y otra partida
var m; var f := 0; var p0
func toca(p, si, i := 0):
	var e := InputEventScreenTouch.new(); e.position = p; e.pressed = si; e.index = i; root.push_input(e, true)
func clic(p):
	for s in [true, false]:
		var e := InputEventMouseButton.new(); e.button_index = MOUSE_BUTTON_LEFT; e.position = p; e.global_position = p; e.pressed = s; root.push_input(e, true)
func bot(t):
	for b in m.hud.panel.find_children("*", "Button", true, false):
		if b.text == t or t == "": return b.get_global_rect().get_center()
	printerr("FALTA BOTON ", t); return Vector2.ZERO
func ok(n, c): printerr(("BIEN  " if c else "FALLA ") + n)
func _initialize():
	m = load("res://scenes/juego.tscn").instantiate(); root.add_child(m)
func _process(_d):
	f += 1
	match f:
		8: clic(bot("Salir a la noche"))
		14: clic(bot("Salir a la noche"))
		20: ok("jugar", m.game != null and not m.game.demo); p0 = m.game.pos; toca(Vector2(200, 500), true)
		21:
			var e := InputEventScreenDrag.new(); e.position = Vector2(290, 500); e.index = 0; root.push_input(e, true)
		50: ok("palanca", m.game.pos.x > p0.x + 0.2); toca(m.hud.botones()[0][0], true, 1); ok("esquiva", m.game.esq > 0.0); toca(Vector2(290, 500), false)
		55: ok("soltar", m.game.mover == Vector2.ZERO); m.game.pend = 1
		65: ok("nivel pausa", paused); clic(bot(""))
		75: ok("mejora elegida", not paused and m.game.niveles.values().reduce(func(a, b): return a + b) == 2); m.hud.ver_pausa()
		80: ok("pausa", paused); clic(bot("Seguir"))
		82: ok("seguir", not paused); m.game.acd[0] = 0.0; toca(m.hud.botones().filter(func(b): return b[2] == "art1")[0][0], true, 2); ok("artefacto", m.game.acd[0] > 1.0)
		83:
			toca(m.hud.botones()[3][0], true, 3); ok("golpe cargado: mantener", m.game.carga >= 0.0); m.game.carga = 0.9; toca(m.hud.botones()[3][0], false, 3); ok("golpe cargado: soltar", m.game.carga < 0.0 and m.game.pcd > 0.0)
			m.datos["mochila"].append(Items.crear("hacha", 2, 5)); m.hud.ver_pausa(); m.hud.ver_equipo()
			var e = m.hud.panel.get_child(1); e.sel = m.datos["mochila"][-1]; e.pintar()
		86: clic(bot("Equipar"))
		88: ok("equipar en pausa", m.datos["equipo"]["arma"]["b"] == "hacha" and m.game.w["n"] == "Hacha"); clic(bot("Volver"))
		89: clic(bot("Seguir"))
		90: ok("volver al juego", not paused); m.game.inv = 0.0; m.game.dano(9999.0)
		91: ok("muerte", m.game.acabado)
	if f > 91 and f < 9000 and is_instance_valid(m.hud.panel) and m.hud.panel.find_children("*", "Button", true, false).size() == 3:
		clic(bot("Otra vigilia")); f = 9000
	if f == 9010: ok("otra partida", not m.game.acabado and m.game.t < 3.0); quit()
	return false
