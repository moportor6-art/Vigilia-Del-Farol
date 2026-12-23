extends SceneTree
# Lámina de personajes. MODO=pelo|som|sets|cab  DESDE=n HOJA=png LADO=px
const COL := 12
var cosas := []; var f := 0; var h; var im: Image; var L := 150; var cam := Camera3D.new()
func _initialize():
	h = load("res://scripts/heroe.gd").new(); root.add_child(h)
	var l := DirectionalLight3D.new(); l.rotation = Vector3(-0.7, 2.6, 0); root.add_child(l)
	var e := WorldEnvironment.new(); e.environment = Environment.new(); e.environment.background_mode = Environment.BG_COLOR
	e.environment.background_color = Color("6b7a88"); e.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.environment.ambient_light_color = Color.WHITE; e.environment.ambient_light_energy = 0.6; root.add_child(e)
	cam.fov = 24; root.add_child(cam)
	var m := OS.get_environment("MODO"); var de := int(OS.get_environment("DESDE"))
	if m == "pelo":
		for x in Piezas.PELO.slice(de, de + 96): var a := Pjs.aspecto(); a["pelo_f"] = x; a["cab"] = int(x[0]); a["cuerpo"] = int(x[1]); a["ojo"] = x.left(2) + "_0"; cosas.append(a)
	if m == "mezcla":
		for x in Piezas.PELO.filter(func(q): return hash(q) % 2 == 0).slice(de, de + 96): var a := Pjs.aspecto(); a["pelo_f"] = x; cosas.append(a)
	if m == "barba":
		for x in Piezas.BARBA + Piezas.ACC: var a := Pjs.aspecto(); a["cab"] = int(x[0]); a["cuerpo"] = int(x[1]); a["ojo"] = x.left(2) + "_0"; a["pelo_f"] = ""; a["barba" if x in Piezas.BARBA and cosas.size() < Piezas.BARBA.size() else "acc"] = x; cosas.append(a)
	if m == "som":
		for x in Piezas.SOMBRERO: 
			for c in [[0, 1], [3, 0], [4, 1]]: var a := Pjs.aspecto(); a["cab"] = c[0]; a["cuerpo"] = c[1]; a["ojo"] = "%d%d_0" % c; a["pelo_f"] = "%d%d_3" % c; a["ropa"]["sombrero"] = x; cosas.append(a)
	if m == "sets":
		for x in Piezas.PECHO:
			var a := Pjs.aspecto(); a["tintes"] = {}; a["ropa"]["pecho"] = x; a["n"] = x
			for k in ["pantalon", "botas", "guantes", "cinturon", "hombreras", "espalda"]:
				var li: Array = {"pantalon": Piezas.PANTALON, "botas": Piezas.BOTAS, "guantes": Piezas.GUANTES, "cinturon": Piezas.CINTURON, "hombreras": Piezas.HOMBRERAS, "espalda": Piezas.ESPALDA}[k]
				if x in li: a["ropa"][k] = x
			cosas.append(a)
	if m == "cab":
		for i in 6: for j in 2: for o in Piezas.OJOS["%d%d" % [i, j]]: var a := Pjs.aspecto(); a["cab"] = i; a["cuerpo"] = j; a["ojo"] = o; a["pelo_f"] = "%d%d_2" % [i, j]; a["piel"] = Pjs.PIEL[(i * 3 + j) % Pjs.PIEL.size()]; cosas.append(a)
	im = Image.create(COL * L, ceili(cosas.size() / float(COL)) * L, false, Image.FORMAT_RGB8)
func _process(_d):
	var i := f / 2
	if i >= cosas.size(): im.save_png(OS.get_environment("HOJA")); quit(); return false
	if f % 2 == 0:
		var eq: Dictionary = Items.inicial(); var c: bool = OS.get_environment("MODO") != "sets"
		h.vestir(cosas[i], Art.archivo("espada0"), Art.archivo("arco_corto0"), Art.mat(Art.SH_BODY)); h.paso(0.01, 0, 0)
		if c: cam.position = Vector3(-1.2, 1.75, -2.8); cam.look_at(Vector3(0, 1.3, 0))
		else: cam.position = Vector3(-1.7, 1.7, -4.2); cam.look_at(Vector3(0, 0.82, 0))
	else:
		var g := root.get_texture().get_image(); g.convert(Image.FORMAT_RGB8); im.blit_rect(g, Rect2i(0, 0, L, L), Vector2i(i % COL * L, i / COL * L))
	f += 1
	return false
