extends SceneTree
# Hoja de poses del héroe, para revisar el movimiento: paso, tajo, disparo, voltereta. HOJA=png
var f := 0; var h; var imgs := []; var cam := Camera3D.new()
const D := 1.0 / 30
var q := [] ; var sim := 0.0
func _initialize():
	var Z = load("res://scripts/heroe.gd"); h = Z.new(); root.add_child(h)
	h.scale = Vector3.ONE * 1.18
	var ropa: String = OS.get_environment("ROPA") if OS.get_environment("ROPA") != "" else "capa"
	var eq: Dictionary = Data.save_load()["equipo"]
	h.vestir(Clases.nuevo("vigia")["asp"], Art.archivo(Items.malla(eq["arma"])), Art.archivo(Items.malla(eq["arco"] if eq["arco"] != null else {"b": "arco_corto", "r": 0})), Art.mat(Art.SH_BODY))
	var l := DirectionalLight3D.new(); l.rotation = Vector3(-0.9, 0.5, 0); l.shadow_enabled = true; root.add_child(l)
	var e := WorldEnvironment.new(); e.environment = Environment.new(); e.environment.background_mode = Environment.BG_COLOR
	e.environment.background_color = Color("5b6a58"); e.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.environment.ambient_light_color = Color.WHITE; e.environment.ambient_light_energy = 0.5; root.add_child(e)
	var s := MeshInstance3D.new(); s.mesh = PlaneMesh.new(); s.mesh.size = Vector2(9, 9); root.add_child(s)
	cam.fov = 30; root.add_child(cam)
	for a in (OS.get_environment("POSES") if OS.get_environment("POSES") != "" else "corre,tajo,tiro,rueda,espalda").split(","):
		for i in 6: q.append([a, i])
func _process(_d):
	var i := f / 2
	if i >= q.size():
		var o := Image.create(6 * 300, q.size() / 6 * 300, false, Image.FORMAT_RGB8)
		for k in imgs.size(): o.blit_rect(imgs[k], Rect2i(0, 0, 300, 300), Vector2i(k % 6 * 300, k / 6 * 300))
		o.save_png(OS.get_environment("HOJA")); quit(); return false
	var a: String = q[i][0]; var k: int = q[i][1]
	if f % 2 == 0:
		cam.position = Vector3(-4.6, 2.9, -2.6) if a != "espalda" else Vector3(1.6, 4.4, 4.2)
		cam.look_at(Vector3(0, 0.8, 0))
		if k == 0:
			h.final = 0; h.fin_t = 0.0; h.bebe = 1.0; h.alza = 1.0; h.dolor = 1.0
			if a in ["mazo", "daga", "hacha"]: h.fam = a; h.arma.mesh = Art.archivo(Items.malla(Items.crear(a, 0, 1)))
			elif h.fam != "espada": h.fam = "espada"; h.arma.mesh = Art.archivo(Items.malla(Items.crear("espada", 0, 1)))
			h.golpe = 1.0; h.tiro = 1.0; h.rueda = 0.0
			for z in 40: h.paso(D, 5.5 if a in ["corre", "espalda"] else 0.0, 0.0)
			h.guardia = a == "guardia"; h.planea = a == "capa"; h.aire = 0.0; h.rota = a == "rota"
			if a == "tajo2": h.cadena = 2; h.atacar(Vector2(0, -1), false)
			if a == "tajo3": h.cadena = 3; h.atacar(Vector2(0, -1), false)
			if a == "bebe": h.bebe = 0.0
			if a == "alza": h.alza = 0.0
			if a == "dolor": h.dolor = 0.0
			if a == "gana": h.final = 1
			if a == "cae": h.final = -1
			if a in ["mazo", "daga", "hacha"]: h.atacar(Vector2(0, -1), a == "hacha")
			if a == "tajo": h.atacar(Vector2(0, -1), false)
			if a == "tiro": h.disparar(Vector2(-0.6, -1))
		if a == "salto": h.aire = [0.3, 0.8, 1.2, 1.1, 0.6, 0.0][k]; h.sube = [6.0, 4.0, 1.0, -2.0, -5.0, 0.0][k]
		if a == "capa": h.aire = 1.0; h.sube = -1.0
		if a == "rueda": h.rueda = 1.0 - (k + 0.5) / 6.0; h.paso(0.03, 0, 0)
		else: h.paso({"guardia": 0.04, "capa": 0.07, "salto": 0.06, "rota": 0.08, "tajo2": 0.05, "tajo3": 0.05, "corre": 0.066, "espalda": 0.066, "tajo": 0.05, "tiro": 0.065, "mazo": 0.06, "daga": 0.055, "hacha": 0.07, "bebe": 0.12, "alza": 0.1, "dolor": 0.05, "gana": 0.11, "cae": 0.16}[a], 5.5 if a in ["corre", "espalda"] else 0.0, 0.0)
	else:
		var g := root.get_texture().get_image(); g.convert(Image.FORMAT_RGB8); imgs.append(g)
	f += 1
	return false
