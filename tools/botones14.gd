extends SceneTree
# Pulsa los botones de la 1.4 como un jugador
var m; var f := 0; var ops := []
func ok(n, c): printerr(("BIEN  " if c else "FALLA ") + str(n))
func bs(): return m.hud.panel.find_children("*", "Button", true, false).filter(func(b): return not b.is_queued_for_deletion())
func p(t):
	var l = bs().filter(func(b): return b.text.begins_with(t))
	if l.is_empty(): ok("falta el botón " + t, false)
	else: l[0].pressed.emit()
func _process(_d):
	f += 1
	match f:
		3: m = load("res://scenes/juego.tscn").instantiate(); root.add_child(m); m.datos["creado"] = true; load("res://scripts/pausada.gd").borra(); m.datos["sel"] = {"modo": "noche", "osc": 0, "con": ""}
		8: m.jugar(); m.set_meta("bot", 1)
		12: m.game.set_process(false); m.game.t = 90.0; m.hud.ver_nivel(); OS.delay_msec(400); ok("en pausa, eligiendo", paused and m.game.eligiendo and bs().size() == 6); p("Barajar")
		14: OS.delay_msec(400); ok("barajó: quedan %d" % m.game.barajas, m.game.barajas == 1 and bs().size() == 6); p("Desterrar")
		16: root.get_texture().get_image().save_png("/tmp/f14/quita.png"); bs()[0].pressed.emit()
		18: OS.delay_msec(400); ok("desterró %s, sigue eligiendo, cartas %d" % [m.game.vetadas, bs().size()], m.game.vetadas.size() == 1 and paused and bs().size() == 6 and bs()[5].disabled); Data.aj["confirma"] = true; m.hud.tactil = true; bs()[1].pressed.emit()
		19: ok("un toque no elige", m.game.niveles.size() == 1 and paused); bs()[1].pressed.emit()
		21: ok("el segundo sí: %s" % m.game.niveles, m.game.niveles.size() == 2 and not paused and not m.game.eligiendo); m.hud.ver_nivel()
		22: bs()[0].pressed.emit(); ok("toque inmediato ignorado", paused); OS.delay_msec(400); p("Saltar")
		24: ok("saltó", m.game.saltos == 1 and not paused); m.hud.ver_pausa()
		26: root.get_texture().get_image().save_png("/tmp/f14/pausa2.png"); p("Guardar y salir")
		29: ok("en el menú con Continuar", m.game.demo and bs()[0].text.begins_with("Continuar")); p("Continuar")
		33: ok("de vuelta: t %.0f, vetadas %s, sin pausa" % [m.game.t, m.game.vetadas], m.game.t >= 90.0 and m.game.vetadas.size() == 1 and not paused and not m.game.demo); m.hud.ver_pausa()
		35: p("Abandonar"); ok("abandonar pregunta", paused); p("¿Terminar")
		38: ok("abandonada: sin Continuar", m.game.demo and not bs()[0].text.begins_with("Continuar")); quit()
	return false
