extends SceneTree
# Las 12 clases de frente y de espaldas. SAL=png ; HACE=gesto en bucle opcional
var f := 0; var W: Node3D
func _initialize():
	var w := Node3D.new(); root.add_child(w); W = w
	var e := WorldEnvironment.new(); e.environment = Environment.new(); e.environment.background_mode = Environment.BG_COLOR; e.environment.background_color = Color("56657a")
	e.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.environment.ambient_light_color = Color.WHITE; e.environment.ambient_light_energy = 0.7; w.add_child(e)
	var s := DirectionalLight3D.new(); s.rotation_degrees = Vector3(-50, 200, 0); w.add_child(s)
	var i := 0
	for c: String in Clases.ORDEN:
		for l in 2:
			var h: Node3D = load("res://scripts/heroe.gd").new(); w.add_child(h)
			var q: Dictionary = Clases.nuevo(c); var eq: Dictionary = q["equipo"]
			if not Clases.C[c].has("arco"): eq["arco"] = null
			h.base = eq["arma"]["b"]; h.postura = h.Golpes.ARMA[h.base][0]; h.con_escudo = c == "guardian"
			h.tira = "" if eq.get("arco") == null else "ballesta" if "ballesta" in eq["arco"]["b"] else "arco"
			h.vestir(q["asp"], Art.archivo(Items.malla(eq["arma"])), Art.archivo(Items.malla(eq["arco"] if eq.get("arco") != null else {"b": "arco_corto", "r": 0})), Art.mat(Art.SH_BODY))
			h.hace = OS.get_environment("HACE") if l == 0 or OS.get_environment("G2") == "" else OS.get_environment("G2")
			if OS.get_environment("GUARDIA") != "": h.guardia = true
			h.position = Vector3((i % 6 - 2.5) * 2.5 + (l - 0.5) * 1.15, 2.1 - (i / 6) * 2.9 - l * 0.0, 0); h.set_meta("r", PI * (0.85 if l == 0 else -0.15))
		var t := Label3D.new(); t.text = c; t.font_size = 40; t.position = Vector3((i % 6 - 2.5) * 2.5, 1.75 - (i / 6) * 2.9, 2); w.add_child(t)
		i += 1
	var cam := Camera3D.new(); cam.projection = Camera3D.PROJECTION_ORTHOGONAL; cam.size = 6.4; w.add_child(cam); cam.look_at_from_position(Vector3(0, 4, 12), Vector3(0, 1.3, 0)); cam.current = true
func _process(_d):
	f += 1
	if f == 1:
		for x in W.get_children():
			if x.has_method("paso"):
				for k in 30: x.paso(0.05, float(OS.get_environment("VEL")), 0.0)
				x.rotation.y = x.get_meta("r")
	if f == 4: root.get_texture().get_image().save_png(OS.get_environment("SAL")); quit()
	return false
