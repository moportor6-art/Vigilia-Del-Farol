extends SceneTree
# Todas las partículas a la vez. SAL=png
var f := 0; var par
func _initialize():
	var w := Node3D.new(); root.add_child(w)
	var e := WorldEnvironment.new(); e.environment = Environment.new(); e.environment.background_mode = Environment.BG_COLOR; e.environment.background_color = Color("2a3040"); w.add_child(e)
	par = load("res://scripts/particulas.gd").new(); w.add_child(par); par.dens = 1.0
	var l: Array = par.P.M.keys()
	for j in l.size():
		var c := Vector3((j % 9 - 4) * 4.6, 0, (j / 9 - 2.5) * 4.6)
		par.echa(l[j], c, 38, 1.2, 0.5, Vector3(0, 1.2, 0), 0.7)
		var t := Label3D.new(); t.text = l[j]; t.font_size = 60; t.position = c + Vector3(0, 0, 2.0); t.rotation_degrees.x = -60; w.add_child(t)
	par.reloj = float(OS.get_environment("T")) if OS.get_environment("T") != "" else 0.5
	var cam := Camera3D.new(); cam.projection = Camera3D.PROJECTION_ORTHOGONAL; cam.size = 27; w.add_child(cam); cam.look_at_from_position(Vector3(0, 30, 17), Vector3.ZERO); cam.current = true
func _process(_d):
	f += 1; par.tick(0.0)
	if f == 5: root.get_texture().get_image().save_png(OS.get_environment("SAL")); quit()
	return false
