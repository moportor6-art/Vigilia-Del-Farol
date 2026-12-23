extends SceneTree
var m; var f := 0
func _process(_d):
	f += 1
	if f == 3: m = load("res://scenes/juego.tscn").instantiate(); root.add_child(m)
	if f == 8:
		var d = m.datos; var u = root.get_node("Updater")
		printerr("ENSAYO version=", u.current_version(), " url=", u.base_url, " equipo=", d["equipo"], " mochila=", d["mochila"].size())
		d["creado"] = true; d["sel"] = {"modo": "noche", "osc": 0, "con": ""}; m.jugar()
	if f == 12: m.game.t = 200.0; m.game.inv = 99.0; m.game.poder_ini()
	if f == 60: printerr("ENSAYO t=", m.game.t, " criaturas=", m.game.en.size(), " clase=", m.game.cl, " vida=", m.game.mhp); quit()
	return false
