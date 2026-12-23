extends SceneTree
# Prueba 0.42: cada sección, cada botón, editor, respaldo, zurdo, palanca fija
var m; var f := 0
func ok(n, c): printerr(("BIEN  " if c else "FALLA ") + n)
func foto(n): root.get_texture().get_image().save_png("/tmp/s/v_%s.png" % n)
func bots(p): return p.find_children("*", "Button", true, false)
func _initialize():
	m = load("res://scenes/juego.tscn").instantiate(); root.add_child(m)
func _process(_d):
	f += 1
	var A = load("res://scripts/ajustes.gd")
	if f == 4: m.hud.ver_ajustes()
	if f >= 6 and f < 6 + A.SEC.size() * 4:
		var i := (f - 6) / 4
		if (f - 6) % 4 == 0:
			for b in bots(m.hud.panel): if b.name == "S_" + A.SEC[i][0]: b.pressed.emit(); break
		if (f - 6) % 4 == 3:
			var a = m.hud.panel.get_child(1); var sc = a.filas.get_parent()
			ok("%s sin deslizar %d/%d" % [A.SEC[i][0], a.filas.size.y, sc.size.y], a.sec == A.SEC[i][0] and a.filas.size.y <= sc.size.y + 1 and a.filas.size.x <= sc.size.x + 1)
			foto(A.SEC[i][0])
	if f == 40:
		var D = Data
		D.perfil(0); m.aplicar(); ok("perfil batería", Engine.max_fps == 30 and not m.sol.shadow_enabled and is_equal_approx(root.scaling_3d_scale, 0.6))
		D.perfil(3); m.aplicar(); ok("perfil PC", Engine.max_fps == 0 and root.msaa_3d == 2 and is_equal_approx(root.scaling_3d_scale, 1.5))
		D.perfil(1); D.aj["v_mus"] = 0.5; m.aplicar()
		m.datos["cera"] = 777
		var c = D.respaldo(m.datos); var d = D.leer_respaldo("  " + c + "\n")
		ok("respaldo ida y vuelta (%d letras)" % c.length(), d != null and int(d["cera"]) == 777 and d["aj"]["v_mus"] == 0.5)
		ok("respaldo dañado se rechaza", D.leer_respaldo("hola") == null and D.leer_respaldo(c.substr(0, c.length() - 40)) == null)
		D.save_store(m.datos); var g = D.save_load(); ok("ajustes guardados", D.aj["v_mus"] == 0.5); m.datos = g
		m.hud.ver_editor()
	if f == 44:
		var e = m.hud.panel.get_child(1); var p0 = m.hud.pieza("tisana")["p"]
		for q in [[p0, true], [p0, false]]:
			var ev := InputEventMouseButton.new(); ev.button_index = 1; ev.position = q[0]; ev.pressed = q[1]
			if q[1]:
				e._gui_input(ev); var mv := InputEventMouseMotion.new(); mv.relative = Vector2(-60, -80); mv.position = p0; e._gui_input(mv)
			else: e._gui_input(ev)
		ok("editor mueve", m.hud.pieza("tisana")["p"].distance_to(p0 + Vector2(-60, -80)) < 1.0 and e.sel == "tisana")
		bots(e).filter(func(b): return b.text == "Tamaño +")[0].pressed.emit(); ok("editor agranda", m.hud.pieza("tisana")["s"] > 1.05)
	if f == 47: foto("editor")
	if f == 48:
		var e = m.hud.panel.get_child(1)
		bots(e).filter(func(b): return b.text.begins_with("Diseño"))[0].pressed.emit(); ok("diseño 2 limpio", m.hud.pieza("tisana")["s"] == 1.0)
		Data.aj["diseno"] = 0; Data.aj["zurdo"] = true; Data.aj["fijo"] = true; Data.aj["ver_fps"] = true
		ok("zurdo refleja", m.hud.pieza("esquiva")["p"].x < 200); m.jugar(); m.hud.tactil = true; m.game.inv = 99.0
	if f == 60:
		var pa = m.hud.pieza("palanca")["p"]
		for q in [[Vector2(700, 500), 3], [pa, 0]]:
			var ev := InputEventScreenTouch.new(); ev.position = q[0]; ev.pressed = true; ev.index = q[1]; root.push_input(ev, true)
			if q[1] == 3: ok("palanca fija ignora lejos", m.hud.stick_id == -99)
		ok("palanca fija agarra", m.hud.stick_id == 0)
	if f == 70: foto("zurdo"); m.hud.ver_pausa()
	if f == 73: bots(m.hud.panel).filter(func(b): return b.text == "Ajustes")[0].pressed.emit()
	if f == 76:
		ok("ajustes en pausa", paused); bots(m.hud.panel).filter(func(b): return b.text == "Volver")[0].pressed.emit(); ok("vuelve a pausa", paused); quit()
	return false
