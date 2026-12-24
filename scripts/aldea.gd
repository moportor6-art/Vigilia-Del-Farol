extends RefCounted
## 1.9: el Refugio crece en diez niveles y abre compañeros, expediciones, corral, pozo y Gran Farol.
const Rec3 := preload("res://scripts/recetas.gd")
const Con3 := preload("res://scripts/consumo.gd")
const Mas3 := preload("res://scripts/mascotas.gd")
const Comp3 := preload("res://scripts/companero.gd")
const TOPE := 10
## nivel -> [qué abre, materiales, cera]
const N := {
	2: ["Carro de expediciones: manda a un vecino por materiales", {"madera": 12, "piedra": 8}, 150],
	3: ["Corral: tus mascotas pasean y dejan cosas", {"madera": 20, "hierba": 12}, 250],
	4: ["Mesón: dos compañeros a sueldo", {"madera": 20, "piedra": 20, "hierro": 6}, 400],
	5: ["Cinco surcos más en el huerto y Yara en el mesón", {"madera": 24, "hierba": 24, "savia": 6}, 550],
	6: ["Segundo carro de expediciones", {"madera": 30, "hierro": 14}, 750],
	7: ["Dos compañeros más en el mesón", {"piedra": 34, "hierro": 18, "gema": 4}, 1000],
	8: ["Pozo de los deseos: un favor para la próxima noche", {"piedra": 44, "perla": 6, "gema": 6}, 1300],
	9: ["Tercer carro y Vela en el mesón", {"madera": 50, "hierro": 26, "cobalto": 6}, 1700],
	10: ["Gran Farol: +4 % de daño y +20 de vida en todas tus noches", {"hierro": 34, "gema": 16, "esencia": 10}, 2500]}
const SITIO := {"tablon": Vector2(3.8, -2.0), "carro": Vector2(6.0, 7.6), "corral": Vector2(-17.0, 1.6), "meson": Vector2(8.6, 0.6), "pozo": Vector2(-6.0, 9.6), "farol": Vector2(2.2, -5.4)}
const HORAS := [1, 4, 8]
const DESEO := {"filo": ["Que no se me resista nada", "+8 % de daño", {"dmg_arma": 0.08, "dmg_arco": 0.08}], "piel": ["Volver entera", "+30 de vida y 4 % de defensa", {"hp": 30.0, "red": 0.04}],
	"suerte": ["Encontrar algo bueno", "+30 % de botín", {"suerte": 0.3}], "saber": ["Aprender deprisa", "+18 % de experiencia", {"xp": 0.18}]}
var r                       # el Refugio
var ref: Dictionary
var bich := []              # mascotas del corral
var nod := []

static func niv(d: Dictionary) -> int: return clampi(int(d["ref"].get("niv", 1)), 1, TOPE) if d.get("ref") is Dictionary else 1
static func carros(n: int) -> int: return 3 if n >= 9 else 2 if n >= 6 else 1 if n >= 2 else 0
## Lo que suma a la noche: Gran Farol y deseo del pozo
static func suma(d: Dictionary, bo: Dictionary, des: String) -> void:
	var l := []
	if niv(d) >= 10: l.append({"dmg_arma": 0.04, "dmg_arco": 0.04, "hp": 20.0})
	if DESEO.has(des): l.append(DESEO[des][2])
	for q: Dictionary in l: for k: String in q: bo[k] = float(bo.get(k, 0.0)) + float(q[k])

func _init(refu) -> void:
	r = refu; ref = r.ref
	for q: Array in [["niv", 1], ["exp", []], ["comp", ""], ["deseo", ""], ["des_dia", 0], ["corral", 0]]: if not ref.has(q[0]): ref[q[0]] = q[1]
	while ref["huerto"].size() < 15: ref["huerto"].append({"c": "", "e": 0})
	pinta()

func n() -> int: return int(ref["niv"])

## Lo que se ve según el nivel
func pinta() -> void:
	for x: Node in nod: x.queue_free()
	nod.clear(); bich.clear()
	r.ptos = r.ptos.filter(func(q): return not q.has("al"))
	var sol0: Array = r._sol.filter(func(q): return q.size() < 3); r._sol.clear(); r._sol.append_array(sol0)
	var s := SITIO
	_x("x_o_sign_basic", s["tablon"], 1.5, 0.3); _pto(s["tablon"], 1.7, "Mejorar el Refugio", tablon)
	if n() >= 2:
		for i in carros(n()): _carro(s["carro"] + [Vector2.ZERO, Vector2(-3.0, 0.4), Vector2(-0.4, -3.0)][i])
		_x("x_o_furniture_crate_1", s["carro"] + Vector2(-1.4, 0.7), 1.0, 0.4); _pto(s["carro"], 2.3, "Expediciones", expediciones)
	if n() >= 3: _corral()
	if n() >= 4:
		var m: Vector2 = s["meson"]
		_x("x_o_furniture_diningtable_wood_woodland_round", m, 1.1, 0.8); _x("x_o_furniture_barrel", m + Vector2(1.6, -0.6), 1.0, 0.45); _x("x_o_furniture_hanging_sign_0", m + Vector2(-1.2, -1.2), 1.0, 0.0)
		r._luz(m, Color("ffb060"), 1.2, 6.0); _pto(m, 2.0, "Mesón: contratar", meson)
	if n() >= 8: _x("x_o_furniture_fountain_arabic", s["pozo"], 0.9, 1.1); _pto(s["pozo"], 2.1, "Pedir un deseo", pozo)
	if n() >= 10:
		var f := _x("x_b_sea_lantern", s["farol"], 1.6, 0.8); f.position.y = 1.7
		_x("x_o_furniture_street_lamp_0", s["farol"], 1.5, 0.0); r._luz(s["farol"], Color("ffd890"), 4.0, 16.0)
	for i in range(10, 15):
		while r._hu.size() <= i: r._hu.append(null)
		if n() >= 5: r._planta(i); r.ptos.append({"p": r._surco(i), "r": 1.05, "t": "", "fn": r._huerto.bind(i), "h": i, "al": 1})

## Viene en tres trozos y medio ancho: la otra mitad, en espejo
func _carro(c: Vector2) -> void:
	var z := -1.1
	for k: String in ["head", "middle", "tail"]:
		var no := _x("x_o_furniture_handcart_wood_%s_half" % k, c, 0.9)
		var a: AABB = no.mesh.get_aabb()
		no.position = Vector3(c.x - a.end.x * 0.9, 0.0, c.y + z - a.position.z * 0.9)
		var es := _x("x_o_furniture_handcart_wood_%s_half" % k, c, 0.9)
		es.position = Vector3(c.x + a.end.x * 0.9, 0.0, no.position.z); es.scale.x = -0.9
		z += a.size.z * 0.9
	_choca(c, 0.9)

func _x(id: String, p: Vector2, s := 1.0, rad := 0.0, rot := 0.0) -> MeshInstance3D:
	var no: MeshInstance3D = r._x(id, p, s, 0.0, rot); nod.append(no)
	if rad > 0.0: _choca(p, rad)
	return no
func _choca(p: Vector2, rad: float) -> void: r._sol.append([p, rad, "al"])
func _pto(p: Vector2, rad: float, t: String, fn: Callable) -> void: r.ptos.append({"p": p, "r": rad, "t": t, "fn": fn, "al": 1})

func _corral() -> void:
	var c: Vector2 = SITIO["corral"]
	for i in 7: for q: float in [-2.6, 2.6]: _x("x_o_farms_fence_%d" % (i % 6), c + Vector2(-3.3 + i * 1.1, q), 1.0, 0.0)
	for i in 5: for q: float in [-3.8, 3.8]: if q < 0 or i != 2: _x("x_o_farms_fence_%d" % (i % 6), c + Vector2(q, -2.1 + i * 1.05), 1.0, 0.0, PI / 2)
	_x("x_o_hay_hay", c + Vector2(-2.6, -1.6), 0.9)
	_pto(c + Vector2(4.0, 0), 2.0, "Dar de comer", corral)
	var l: Array = Mas3.de(r.d)["mias"].keys().filter(func(k): return Mas3.M.has(k)); l.shuffle()
	for k: String in l.slice(0, 8):
		var me: ArrayMesh = Art.archivo(k); var pa: Dictionary = preload("res://scripts/marcha.gd").de(k); pa.merge(Mas3.tinte(r.d, k), true)
		var mm: MultiMesh = r.g._mm(me, Art.mat(Art.SH_BODY, pa), 1, true); mm.visible_instance_count = 1
		bich.append({"id": k, "mm": mm, "p": c + Vector2(randf_range(-2.5, 2.5), randf_range(-1.7, 1.7)), "m": c, "rot": randf() * TAU, "ph": 0.0, "cam": 0.0, "t": randf() * 4.0, "z": preload("res://scripts/marcha.gd").paso_real(k, 3.0), "s": float(Mas3.M[k][5])})

func paso(d: float) -> void:
	var c: Vector2 = SITIO["corral"]
	for b: Dictionary in bich:
		b["t"] -= d
		if b["t"] <= 0.0: b["t"] = randf_range(2.0, 7.0); b["m"] = c + Vector2(randf_range(-2.9, 2.9), randf_range(-1.9, 1.9))
		var v: Vector2 = b["m"] - b["p"]; var an := v.length() > 0.15
		if an: b["p"] += v.normalized() * minf(v.length(), 1.3 * d); b["rot"] = lerp_angle(b["rot"], atan2(-v.x, -v.y), minf(1.0, d * 6.0)); b["ph"] += float(b["z"]) / b["s"] * 1.3 * d
		b["cam"] = move_toward(b["cam"], 0.6 if an else 0.0, d * 4.0)
		b["mm"].set_instance_transform(0, Transform3D(Basis(Vector3.UP, b["rot"]).scaled(Vector3.ONE * b["s"]), Vector3(b["p"].x, 0.0, b["p"].y)))
		b["mm"].set_instance_custom_data(0, Color(b["ph"], 0.0, b["cam"], 0.0))

# ---------- Pantallas ----------
func tablon() -> void:
	r._abre("Refugio, nivel %d de %d" % [n(), TOPE], "Cada nivel cambia el claro y abre algo. Los materiales salen de tus noches.")
	for k: int in N:
		var q: Array = N[k]
		var hecho: bool = k <= n(); var toca: bool = k == n() + 1
		r._fila("", "Nivel %d" % k, q[0] + ("" if hecho else ". Pide %s y %d de cera" % [Con3.pide(q[1]), q[2]]), "Hecho" if hecho else "Mejorar" if toca else "Después", toca and Con3.puede(r.d, q[1]) and int(r.d["cera"]) >= int(q[2]), sube)

func sube() -> void:
	if n() >= TOPE: return
	var q: Array = N[n() + 1]
	if not Con3.puede(r.d, q[1]) or int(r.d["cera"]) < int(q[2]): return
	Con3.paga(r.d, q[1]); r.d["cera"] = int(r.d["cera"]) - int(q[2]); ref["niv"] = n() + 1
	Logros.maximo(r.d, "refugio", n())
	r._guarda(); r._cierra(); pinta(); r.g.sfx.play("nivel"); r.g.fx(0, r.g.pos, 6.0, 0.9, Color("ffd890"))
	r.g.suceso.emit("El Refugio sube a nivel %d" % n(), q[0])

func meson() -> void:
	r._abre("Mesón", "Uno por noche. Se paga al contratar y vale para la próxima salida.%s" % ("" if ref["comp"] == "" else " Contratado: %s." % Comp3.C[ref["comp"]][0]))
	for k: String in Comp3.C:
		var q: Array = Comp3.C[k]
		var ab: bool = n() >= int(q[3])
		r._fila("", q[0], q[4] if ab else "Llega con el Refugio a nivel %d" % q[3], "Contratado" if ref["comp"] == k else "%d de cera" % q[2], ab and ref["comp"] == "" and int(r.d["cera"]) >= int(q[2]), func():
			r.d["cera"] = int(r.d["cera"]) - int(q[2]); ref["comp"] = k; r.g.sfx.play("nivel"); r._guarda(); meson())

func pozo() -> void:
	r._abre("Pozo de los deseos", "Un deseo al día. Dura la próxima noche.%s" % ("" if ref["deseo"] == "" else " Pedido: %s." % DESEO[ref["deseo"]][1]))
	for k: String in DESEO:
		r._fila("", DESEO[k][0], DESEO[k][1], "Pedir" if int(ref["des_dia"]) != Logros.hoy() else "Mañana", int(ref["des_dia"]) != Logros.hoy(), func():
			ref["deseo"] = k; ref["des_dia"] = Logros.hoy(); r.g.sfx.play("chapuzon"); r._guarda(); r._cierra())

func corral() -> void:
	var mi: Dictionary = Mas3.de(r.d)["mias"]
	var hoy: bool = int(ref["corral"]) == Logros.hoy()
	r._abre("Corral", "%d mascotas viven aquí. Con una comida al día, todas aprenden un poco y te traen algo." % mi.size())
	for c: String in ["zanahoria", "manzana", "carne", "miel"] + Rec3.HUERTO.keys():
		if not Rec3.DESP.has(c) or r._hay(c) <= 0 and c != "manzana": continue
		r._fila(Rec3.DESP[c][1], Rec3.DESP[c][0], "Pide 3. Tienes %d" % r._hay(c), "Mañana" if hoy else "Dar", not hoy and r._hay(c) >= 3 and not mi.is_empty(), func():
			ref["desp"][c] = r._hay(c) - 3; ref["corral"] = Logros.hoy()
			for k: String in mi: mi[k] = int(mi[k]) + 25
			var gan := []
			for i in 1 + mi.size() / 4:
				var m: String = ["madera", "piedra", "hierba", "hierro", "seta", "gema"].pick_random(); var x := 2 + randi() % 3 if m != "gema" else 1
				Con3.mat(r.d)[m] = int(Con3.mat(r.d).get(m, 0)) + x; gan.append("%d de %s" % [x, Con3.MAT[m][0].to_lower()])
			r.g.sfx.play("nivel"); r._guarda(); r._cierra(); r.g.suceso.emit("Contentas", "Te traen " + ", ".join(gan)))

func expediciones() -> void:
	var ah := Time.get_unix_time_from_system()
	r._abre("Expediciones", "Siguen aunque cierres el juego. %d de %d carros fuera." % [ref["exp"].size(), carros(n())])
	for e: Dictionary in ref["exp"].duplicate():
		var fa: int = int(e["fin"]) - int(ah)
		r._fila("", "%s en %s" % [r.VEC[e["v"]][0].split(",")[0], Zonas.Z[e["z"]]["n"]], "Ha vuelto cargada" if fa <= 0 else "Vuelve en %d h %02d min" % [fa / 3600, fa / 60 % 60], "Recoger" if fa <= 0 else "De viaje", fa <= 0, func(): recoge(e); expediciones())
	if ref["exp"].size() >= carros(n()): return
	var fuera: Array = ref["exp"].map(func(e): return e["v"])
	var l: Array = r.gente.keys().filter(func(k): return not k in fuera and k != "sol")
	if l.is_empty(): r._fila("", "No queda nadie libre", "Vence a más jefes para que lleguen vecinos.", "", false, func(): pass); return
	var v: String = l[0]
	for z: String in Zonas.ORDEN:
		if not Zonas.abierta(r.d, z): continue
		var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 10); r._lista.add_child(h)
		var t: Label = r.hud._txt("%s: %s, %s" % [Zonas.Z[z]["n"], Con3.MAT[Con3.ZONA[z]][0].to_lower(), r.VEC[v][0].split(",")[0]], 21); t.size_flags_horizontal = Control.SIZE_EXPAND_FILL; h.add_child(t)
		for ho: int in HORAS: h.add_child(r.hud._bot("%d h" % ho, func(): manda(v, z, ho); expediciones(), 110, 20))

func manda(v: String, z: String, h: int) -> void:
	if ref["exp"].size() >= carros(n()): return
	ref["exp"].append({"v": v, "z": z, "h": h, "fin": int(Time.get_unix_time_from_system()) + h * 3600}); r.g.sfx.play("tierra"); r._guarda()

func recoge(e: Dictionary) -> void:
	if int(e["fin"]) > int(Time.get_unix_time_from_system()) or not e in ref["exp"]: return
	ref["exp"].erase(e)
	var h := int(e["h"]); var ma: Dictionary = Con3.mat(r.d); var gan := {}
	gan[Con3.ZONA[e["z"]]] = 1 + h
	for i in 1 + h / 2: var m: String = ["madera", "piedra", "hierba", "hierro", "seta"].pick_random(); gan[m] = int(gan.get(m, 0)) + 2 + randi() % 3
	if h >= 4: gan["gema"] = int(gan.get("gema", 0)) + h / 4
	if h >= 8 and randf() < 0.4: gan["esencia"] = 1
	for k: String in gan: ma[k] = int(ma.get(k, 0)) + int(gan[k])
	r.d["cera"] = int(r.d["cera"]) + 12 * h; Logros.suma(r.d, "expediciones")
	r.g.sfx.play("nivel"); r._guarda(); r.g.suceso.emit("De vuelta", "%d de cera, " % (12 * h) + ", ".join(gan.keys().map(func(k): return "%d %s" % [gan[k], Con3.MAT[k][0].to_lower()])))
