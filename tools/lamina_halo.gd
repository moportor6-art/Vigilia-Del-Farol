extends SceneTree
# Halos: filas = arma, columnas = nivel. SAL=png
var f := 0; var W: Node3D
func _initialize():
	var w := Node3D.new(); root.add_child(w); W = w; var E = load("res://scripts/encantos.gd")
	var e := WorldEnvironment.new(); e.environment = Environment.new(); e.environment.background_mode = Environment.BG_COLOR; e.environment.background_color = Color("1c2230"); e.environment.glow_enabled = true; e.environment.glow_intensity = 0.7; e.environment.glow_hdr_threshold = 1.1
	e.environment.tonemap_mode = Environment.TONE_MAPPER_ACES; e.environment.tonemap_exposure = 1.25
	e.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.environment.ambient_light_color = Color.WHITE; e.environment.ambient_light_energy = 0.6; w.add_child(e)
	var s := DirectionalLight3D.new(); s.rotation_degrees = Vector3(-50, 200, 0); w.add_child(s)
	var q := [["vigia", "espada", {"ascua": 1}], ["vigia", "espada", {"ascua": 3}], ["vigia", "espada", {"ascua": 5}], ["lancera", "lanza", {}], ["lancera", "lanza", {"escarcha": 3}], ["lancera", "lanza", {"trueno": 5}],
		["lenador", "hacha", {"sangria": 4}], ["campanera", "mazo", {"m_furia": 5}], ["escarcha", "baston", {"escarcha": 5}], ["boticaria", "cetro", {"ponzona": 4}], ["vigia", "katana", {"filo": 5, "ascua": 5, "sed": 5, "ojo": 5, "presteza": 5}], ["cazadora", "arco_largo", {"lluvia": 4}]]
	for i in q.size():
		var h: Node3D = load("res://scripts/heroe.gd").new(); w.add_child(h); var c: String = q[i][0]
		var it := {"b": q[i][1], "r": 2, "p": 9, "e": q[i][2], "of": [], "id": i}; var ar: bool = Items.tipo(it) == "arco"
		h.base = "daga" if ar else q[i][1]; h.postura = h.Golpes.ARMA[h.base][0]; h.tira = "arco" if ar else ""
		h.vestir(Clases.nuevo(c)["asp"], Art.archivo(Items.malla(it) if not ar else "daga0"), Art.archivo(Items.malla(it) if ar else "arco_corto0"), Art.mat(Art.SH_BODY))
		E.pon(h.arco if ar else h.arma, it); h.position = Vector3((i % 6 - 2.5) * 2.5, 1.7 - (i / 6) * 3.1, 0)
		var t := Label3D.new(); t.text = "%s %s" % [q[i][1], q[i][2]] if q[i][2].size() < 3 else "cinco al V"; t.font_size = 26; t.position = h.position + Vector3(0, -0.3, 2); w.add_child(t)
	var cam := Camera3D.new(); cam.projection = Camera3D.PROJECTION_ORTHOGONAL; cam.size = 6.4; w.add_child(cam); cam.look_at_from_position(Vector3(0, 4, 12), Vector3(0, 1.1, 0)); cam.current = true
func _process(_d):
	f += 1
	if f < 30: for x in W.get_children(): if x.has_method("paso"): x.paso(0.05, 0.0, 0.0); x.rotation.y = PI * 0.85
	if f == 40: root.get_texture().get_image().save_png(OS.get_environment("SAL")); quit()
	return false
