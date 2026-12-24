extends SceneTree
# Dos procesos en la misma máquina. ROL=host|une, VIA=wifi|URL del servidor. Lo lanza tools/red.sh
var m; var f := 0; var t := 0.0; var h := OS.get_environment("ROL") == "host"; var el := 0; var pet := 0; var dif := 0.0; var maxd := 0.0; var fin := false; var by := 0; var mal := 0; var dibu := false
func di(x): printerr("[%s %.1f] %s" % ["manda" if h else "dibuja", t, x])
func _initialize():
	Data.aj["vibra"] = false; m = load("res://scenes/juego.tscn").instantiate(); root.add_child(m)
func _process(d):
	f += 1; t += d
	if f == 5:
		m.datos["creado"] = true; m.datos["sel"] = {"modo": "noche", "osc": 1, "con": ""}; for q in Zonas.ORDEN: m.datos["zonas"][q] = 3
		m.datos["pjs"] = [Clases.nuevo("farolero" if h else "cazadora", "Alda" if h else "Bruno")]; Data.usa_pj(m.datos, 0); m.datos["zona"] = OS.get_environment("ZONA") if OS.has_environment("ZONA") else "bosque"
		m.set_meta("bot", true); m.red.cambia.connect(func(x): di("estado: " + x))
		var via := OS.get_environment("VIA")
		if via != "wifi": m.red.url = via
		if h: (m.red.abre_wifi if via == "wifi" else m.red.abre_codigo).call()
	if f > 5 and not h and m.red.modo == "" and not fin and pet == 0 and t > 2.0:
		pet = 1
		if OS.get_environment("VIA") == "wifi": m.red.busca()
		else: m.red.entra_codigo(FileAccess.get_file_as_string("/tmp/codigo.txt").strip_edges())
	if not h and m.red.modo == "busca" and not m.red.lista.is_empty(): di("salas vistas: %s" % m.red.lista); m.red.entra_wifi("127.0.0.1")
	if h and m.red.codigo != "" and not dibu: dibu = true; FileAccess.open("/tmp/codigo.txt", FileAccess.WRITE).store_string(m.red.codigo)
	var g = m.game
	if g == null or g.demo or g.duo == null: 
		if t > 170.0: quit()
		return false
	if h and pet == 0: pet = 1; g.t = float(OS.get_environment("T")) if OS.has_environment("T") else 100.0; g.taller = {}; g.fin.connect(func(w): di("fin %s" % w); fin = true)
	if not h and pet == 1: pet = 2; g.fin.connect(func(w): di("fin recibido %s" % w); fin = true)
	if g.eligiendo and (h and m.red.carta.is_empty() or not h and not m.red.carta.is_empty()):
		var ops = g.opciones() if h else m.red.carta; el += 1
		if not h and el == 2: g.baraja(ops); return false
		if ops.is_empty(): g.eligiendo = false; paused = false
		else: g.elegir(ops[0]); m.red.carta = [] if not h else m.red.carta; m.hud._elegida()
	g.mover = Vector2.from_angle(t * (0.5 if h else -0.7))
	if not h and f % 90 == 0: g.poder_ini(); g.fulgor()
	if not h and f % 90 == 45: g.poder_fin(); g.esquivar()
	if h: g.hp = g.mhp if t < 60.0 else g.hp; g.duo.B["hp"] = g.duo.B["mhp"] if t < 60.0 else g.duo.B["hp"]
	if int(t) != int(t - d) and int(t) % 10 == 0:
		di("t %.0f niv %d bajas %d pos1 %s pos2 %s en %d nodos %s proy %d vida %.0f/%.0f niveles %s la otra %s elegidas %d jefe %s" % [g.t, g.niv, g.bajas, g.duo.p(0 if h else 1).snapped(Vector2.ONE * 0.1), g.duo.p(1 if h else 0).snapped(Vector2.ONE * 0.1), g.en.size(), g.duo.red.esp._nodos.size() if not h and m.red.esp else m.red.esp._ids.size() if m.red.esp else -1, g.proys.size(), g.hp, g.mhp, (g.duo.B if h else {"niveles": g.niveles})["niveles"], (g.duo.B if not h else {"niveles": g.niveles})["niveles"], el, g.jefe.titulo if g.jefe else "-"])
		if h and t > 62.0 and t < 90.0: for i in 2: g.duo.con(i, func(): g.inv = 0.0; g.dano(9999.0))
	if OS.has_environment("FOTO") and not h and int(t) == int(OS.get_environment("FOTO")) and mal == 0: mal = 1; root.get_texture().get_image().save_png("/tmp/red.png")
	if not h and m.red.esp and t > 5.0: var de: float = g.pos.distance_to(m.red.esp._va[0][1]); dif += de; maxd = maxf(maxd, de); by += 1
	if fin and t > 70.0 or t > 100.0: di("desvío medio %.2f m, peor %.2f; foto cada %.0f ms; bytes/s %s" % [dif / maxf(1.0, by), maxd, 0.0 if not m.red.esp else m.red.esp._int * 1000.0, m.red.get("enviado")]); di("final: acabado %s, pantalla %s" % [g.acabado, m.hud.panel != null]); quit()
	return false
