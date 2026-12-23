extends SceneTree
# Heroína en varios clips: CLIPS=a,b,c (cada fila un clip, columnas: quieta, fases) ARMA=malla SAL=png LADO=1 de perfil
var f := 0
func _initialize():
	var w := Node3D.new(); root.add_child(w)
	var e := WorldEnvironment.new(); e.environment = Environment.new(); e.environment.background_mode = Environment.BG_COLOR; e.environment.background_color = Color("56657a")
	e.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.environment.ambient_light_color = Color.WHITE; e.environment.ambient_light_energy = 0.7; w.add_child(e)
	var s := DirectionalLight3D.new(); s.rotation_degrees = Vector3(-50, 200, 0); w.add_child(s)
	var l := OS.get_environment("CLIPS").split(","); var fa := [0.0, 0.9, 1.3, 1.7, 2.0, 2.4]
	for i in l.size():
		var q := l[i].split(":"); var b: String = q[0]     # base:clip[:arco]
		for j in fa.size():
			var h: Node3D = load("res://scripts/heroe.gd").new(); w.add_child(h)
			var it := {"b": b, "r": int(OS.get_environment("R")) if OS.get_environment("R") != "" else 1, "p": 1, "e": {}, "of": []}; var ar: String = q[2] if q.size() > 2 else ""
			h.base = b; h.tira = "arco" if ar != "" else ""; h.postura = h.Golpes.ARMA[b][0]
			h.vestir(Clases.nuevo("vigia")["asp"], Art.archivo(Items.malla(it)), Art.archivo(Items.malla({"b": ar if ar != "" else "arco_corto", "r": 0})), Art.mat(Art.SH_BODY))
			for k in 20: h.paso(0.05, 0.0, 0.0)
			if q[1] != "" : h.lanza_clip(q[1], Vector2(0, -1), 9.0, ar != ""); h.cx = fa[j]; h.paso(0.0, 0.0, 0.0)
			h.position = Vector3((j - 2.5) * 2.6, -(i - (l.size() - 1) / 2.0) * 2.5 - 0.8, 0); h.rotation.y = PI * (0.5 if OS.get_environment("LADO") != "" else 0.8)
			if j == 0: var t := Label3D.new(); t.text = l[i]; t.font_size = 40; t.position = h.position + Vector3(-0.2, -0.35, 2); w.add_child(t)
	var cam := Camera3D.new(); cam.projection = Camera3D.PROJECTION_ORTHOGONAL; cam.size = l.size() * 2.5; w.add_child(cam); cam.look_at_from_position(Vector3(0, 3, 12), Vector3.ZERO); cam.current = true
func _process(_d):
	f += 1
	if f == 4: root.get_texture().get_image().save_png(OS.get_environment("SAL")); quit()
	return false
