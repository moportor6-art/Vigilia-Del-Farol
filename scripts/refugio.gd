extends "res://scripts/minas.gd"
## 0.992: Refugio del Alba. Un claro donde siempre amanece: casa propia, huerto, pesca, vecinos, cocina, forja y muñecos.
## (Sin class_name: llega por el actualizador.)

const Rec := preload("res://scripts/recetas.gd")
const Consumo2 := preload("res://scripts/consumo.gd")
const Heroe2 := preload("res://scripts/heroe.gd")
const RX := 25.0
const RY := 17.0
const EST := Vector2(15.0, 5.5)      # estanque
const ER := 5.2
## vecino -> [nombre, sitio, zonas vencidas para que llegue, gesto, clase cuya ropa lleva, frases]
const VEC := {
	"nela": ["Nela, hortelana", Vector2(-9.0, 5.0), 0, "habla", "raizal", ["Aquí la tierra no guarda rencor. Planta algo y sal: cuando vuelvas habrá crecido.", "Los rábanos son para impacientes. La calabaza, para quien piensa volver.", "Cada alba que ves le sienta bien al huerto."]],
	"marga": ["Marga, cocinera", Vector2(0.0, -8.6), 0, "", "campanera", ["Con el estómago vacío la noche pesa el doble. Siéntate.", "Un plato por noche. Si comes dos te duermes, y ya sabes qué pasa.", "Tráeme pescado de Teo y verás lo que es cenar."]],
	"sol": ["Abuela Sol", Vector2(3.4, 1.6), 0, "sienta", "vigia", ["Yo vigilé cuarenta noches. En la cuarenta y una apareció este claro.", "El farol no espanta a nadie, criatura. Solo te recuerda por dónde ibas.", "Toma. A mi edad la cera ya no hace falta."]],
	"iria": ["Iria, carpintera", Vector2(-4.6, -3.0), 1, "", "lenador", ["Una casa sin mesa es un pasillo. Dime qué te falta.", "La madera de ceniza cruje cuando se acercan. La uso en las puertas.", "Si me traes perlas te hago una cama de las buenas."]],
	"bruno": ["Bruno, herrero", Vector2(11.0, -4.4), 1, "", "guardian", ["Lo que forjo sale como sale. A veces, muy bien.", "No me pidas dos iguales. Yo tampoco soy el mismo de ayer.", "El hierro negro canta distinto. Escucha."]],
	"teo": ["Teo, pescador", Vector2(9.0, 9.6), 2, "", "boticaria", ["Cuando se hunda el corcho, tira. Ni antes ni después.", "Una vez saqué un marlín de aquí. Nadie me cree.", "Tres peces menudos por una gema. Yo sé a quién se las compro."]],
	"ona": ["Ona, música", Vector2(-2.6, 2.8), 2, "laud", "cazadora", ["Esta la aprendí de un búho ciego.", "Si bailas mal, baila más fuerte.", "Las criaturas se callan un poco cuando toco. Un poco."]],
	"fermin": ["Fermín, guardabosque", Vector2(3.0, 11.4), 3, "", "ballestero", ["Pégales sin miedo, son de paja. Te digo lo que haces por segundo.", "Yo entreno con el lado malo. Por si acaso.", "¿Ves ese muñeco? Lleva mi cara. Fue idea de Ona."]]}

const Aldea := preload("res://scripts/aldea.gd")
var al
var pas := {}                # vecinos que pasean: {m, t}
var d: Dictionary
var ref: Dictionary
var ptos := []               # {p, r, t, fn}
var gente := {}
var ui: CanvasLayer
var boton: Button
var hoja: Control
var hud
var main
var _hu := []               # nodos del huerto
var _mu := {}               # nodos de muebles
var _pes := 0               # 0 nada, 1 espera, 2 pica
var _pt := 0.0
var _cor: MeshInstance3D
var _mun := []
var _dps := []
var _txt3: Label3D
var _nota := 0.0
var _cual := {}

static func de(dd: Dictionary) -> Dictionary:
	if not dd.get("ref") is Dictionary: dd["ref"] = {}
	var r: Dictionary = dd["ref"]
	for q: Array in [["huerto", []], ["desp", {}], ["mue", {}], ["hechos", []], ["plato", ""], ["albas", 0], ["pez", {}], ["frase", {}], ["dia", 0], ["manz", 3], ["miel", 2]]:
		if not r.has(q[0]): r[q[0]] = q[1]
	while r["huerto"].size() < 10: r["huerto"].append({"c": "", "e": 0})
	return r
## Cada noche que termina cuenta un alba (dos si llegaste al final) y deja carne según las bajas
static func crece(dd: Dictionary, n: int, bajas: int) -> void:
	var r := de(dd)
	r["albas"] = int(r["albas"]) + n
	if n > 0: r["comp"] = ""; r["deseo"] = ""         # valían para una noche
	for q: Dictionary in r["huerto"]: if q["c"] != "": q["e"] = int(q["e"]) + n
	r["manz"] = mini(6, int(r["manz"]) + n); r["miel"] = mini(4, int(r["miel"]) + n)
	var c := mini(4, bajas / 150)
	if c > 0: r["desp"]["carne"] = int(r["desp"].get("carne", 0)) + c
static func bono_plato(dd: Dictionary) -> Dictionary:
	var p: String = de(dd)["plato"]
	return Rec.PLATOS[p][2] if Rec.PLATOS.has(p) else {}
static func vencidas(dd: Dictionary) -> int:
	var n := 0
	for z in dd["zonas"]: if int(dd["zonas"][z]) > 0: n += 1
	return n

func _ready() -> void:
	d = g.datos; ref = de(d); main = g.get_parent(); hud = main.hud
	for x in range(-int(RX), int(RX) + 1):
		for y in range(-int(RY), int(RY) + 1):
			var p := Vector2(x, y)
			if Vector2(x / RX, y / RY).length() < 0.97 + 0.03 * sin(x * 0.9 + y * 0.5) and p.distance_to(EST) > ER: F[Vector2i(x, y)] = 0
	for x in range(8, 13): for y in [6, 7]: F[Vector2i(x, y)] = 0       # muelle
	_tierra()
	_casa(Rect2i(-17, -11, 10, 8), -12, Color("7a5236"), Color("a8805a"))
	_casa(Rect2i(-4, -14, 9, 7), 0, Color("6a5a50"), Color("9a7a54"))
	_casa(Rect2i(8, -12, 9, 7), 12, Color("5a5a66"), Color("77706a"))
	_cosas()
	for i in 10: _hu.append(null); _planta(i)
	for h: String in Rec.MUEBLES: _mueble(h)
	_vecinos()
	_interfaz()
	al = Aldea.new(self)
	g.pos = Vector2(0, 5.0)
	g.con = ""; g.modo = "refugio"
	for i in 3:
		var e = g.crear("muneco", Vector2(6.0 + i * 2.6, 12.0 - i * 0.8), 1.0); e.p0 = e.p; e.hp = 1e9; e.mhp = 1e9; e.dmg = 0.0
		_mun.append(e)
	_txt3 = Label3D.new(); _txt3.font_size = 64; _txt3.pixel_size = 0.008; _txt3.billboard = BaseMaterial3D.BILLBOARD_ENABLED; _txt3.position = Vector3(8.6, 3.5, 11.2); _txt3.outline_size = 14; add_child(_txt3)
	g.suceso.emit("Refugio del Alba", "Aquí nadie te ataca")

# ---------- Terreno ----------
func _tierra() -> void:
	var a := Art.new(5)
	var ve := [Color("6f8a48"), Color("7c9650"), Color("668244"), Color("8a9a58")].map(func(c): return Art.rgb(c.to_html(false)))
	var ca := Art.rgb("a3865c"); var ar := Art.rgb("c8b080")
	for x in range(-44, 45):
		for y in range(-34, 31):
			var p := Vector2(x, y); var h := float(hash(Vector2i(x, y)) % 100) / 100.0
			var l := p.distance_to(EST)
			if l < ER - 0.6: continue
			var c: Color = ve[int(h * 3.99)]
			var cam := minf(absf(p.x - sin(p.y * 0.3) * 1.2) + (0.0 if p.y > -8 and p.y < 18 else 9.0), absf(p.y + 1.5 - sin(p.x * 0.25)) + (0.0 if p.x > -13 and p.x < 12 else 9.0))
			if cam < 1.3 + h * 0.5: c = ca.lerp(c, 0.25 * h)
			if l < ER + 1.4: c = ar.lerp(c, clampf((l - ER) / 1.4, 0.0, 1.0) * h)
			c = c * (0.86 + 0.2 * h); c.a = 0.0
			a.cara(Vector3(x - 0.5, -1.0 - (0.05 if h > 0.8 else 0.0), y - 0.5), Vector3i.UP, Vector3.ONE, c)
			if l < ER + 0.9:
				for q: Vector3i in [Vector3i(1, 0, 0), Vector3i(-1, 0, 0), Vector3i(0, 0, 1), Vector3i(0, 0, -1)]: a.cara(Vector3(x - 0.5, -1.6, y - 0.5), q, Vector3(1, 1.6, 1), ar * Color(0.6, 0.6, 0.6, 0))
	var mi := MeshInstance3D.new(); mi.mesh = a.mesh(); mi.material_override = Art.mat(Art.SH_PROP, {"fijo": true}); add_child(mi)
	var w := Art.new(6)
	for x in range(-12, 13):
		for y in range(-12, 13):
			var p := Vector2(x, y) * 0.5
			if p.length() < ER + 0.3: w.cara(Vector3(EST.x + p.x - 0.25, -0.75, EST.y + p.y - 0.25), Vector3i.UP, Vector3(0.5, 0.5, 0.5), Color(1.0 if p.length() > ER - 0.7 else 0.0, 0, 0))
	var sh := Shader.new(); sh.code = g.world.SH_RIO
	var m := ShaderMaterial.new(); m.shader = sh; m.set_shader_parameter("col", Color("3f8fb0")); m.set_shader_parameter("cielo", Color("6f98b8"))
	var mw := MeshInstance3D.new(); mw.mesh = w.mesh(); mw.material_override = m; add_child(mw)
	var ta := Art.new(7); var ma := Art.rgb("8a6242")
	for x in range(8, 13): for y in [6, 7]: ta.cara(Vector3(x - 0.5, -0.85, y - 0.5), Vector3i.UP, Vector3.ONE, ma * (0.85 + 0.15 * (x % 2)) * Color(1, 1, 1, 0)); ta.cara(Vector3(x - 0.5, -0.1, y - 0.5), Vector3i(0, 0, 1), Vector3(1, 0.25, 1), ma * Color(0.6, 0.6, 0.6, 0))
	var mt := MeshInstance3D.new(); mt.mesh = ta.mesh(); mt.material_override = Art.mat(Art.SH_PROP, {"fijo": true}); add_child(mt)
	# árboles alrededor
	for i in 76:
		var an := TAU * i / 76.0 + randf() * 0.05
		var p := Vector2(cos(an) * (RX + 1.5 + randf() * 6.0), sin(an) * (RY + 1.5 + randf() * 6.0))
		if p.y > RY - 2.0 and absf(p.x) < 22.0: p.y = RY + 1.0; _x("x_o_farms_fence_%d" % (i % 6), p, 1.0, 0.0, 0.0); continue       # delante, solo valla
		_pon(["alamo1", "alamo2", "ocre1", "ocre2", "pino2"][randi() % 5], p, randf_range(0.9, 1.25))
	for i in 90:
		var p := Vector2(randf_range(-RX, RX), randf_range(-RY, RY))
		if F.has(Vector2i(p.round())) and p.distance_to(Vector2.ZERO) > 3.0 and p.y > -2.0: _pon(["pasto1", "pasto2", "flor1", "helecho1"][randi() % 4], p, randf_range(0.7, 1.0))

## Casa sin tejado: se ve lo de dentro desde arriba. La puerta mira al sur
func _casa(r: Rect2i, puerta: int, cm: Color, cs: Color) -> void:
	var a := Art.new(9); var w := Art.rgb(cm.to_html(false)); var s := Art.rgb(cs.to_html(false))
	for x in range(r.position.x, r.end.x):
		for y in range(r.position.y, r.end.y):
			var h := float(hash(Vector2i(x, y)) % 100) / 100.0
			var borde := x == r.position.x or x == r.end.x - 1 or y == r.position.y or y == r.end.y - 1
			var hueco := y == r.end.y - 1 and absi(x - puerta) < 2
			if borde and not hueco:
				F.erase(Vector2i(x, y))
				var alto := 1 if y == r.end.y - 1 else 2 if y > r.end.y - 4 else 3
				for k in alto:
					var c := (w * (0.85 + 0.25 * h) if k > 0 else Art.rgb("77747a") * (0.8 + 0.3 * h)) * (0.72 if k == alto - 1 and k > 0 else 1.0); c.a = 0.0
					for q: Vector3i in Art.DIRS: if q.y >= 0 and (q.y == 0 or k == alto - 1): a.cara(Vector3(x - 0.5, k, y - 0.5), q, Vector3.ONE, c)
			else:
				var c := s * (0.82 + 0.1 * (posmod(y, 2)) + 0.12 * h); c.a = 0.0
				a.cara(Vector3(x - 0.5, -0.94, y - 0.5), Vector3i.UP, Vector3.ONE, c)
	var mi := MeshInstance3D.new(); mi.mesh = a.mesh(); mi.material_override = Art.mat(Art.SH_PROP, {"fijo": true}); add_child(mi)
	_luz(Vector2(r.get_center()), Color("ffc47a"), 1.5, 8.0)

func _x(id: String, p: Vector2, s := 1.0, rad := 0.0, rot := 0.0, y := 0.0) -> MeshInstance3D:
	var n: MeshInstance3D = g._mi(Art.archivo(id), Art.mat(Art.SH_BODY))
	n.position = Vector3(p.x, y, p.y); n.scale = Vector3.ONE * s; n.rotation.y = rot
	add_child(n)
	if rad > 0.0: _sol.append([p, rad])
	return n

## 2.2: la maqueta de tu obra, encima de una mesa de piedra
const Obra := preload("res://scripts/obra.gd")
const MAQ := Vector2(20.0, -2.6)
var maq := false
func _maqueta() -> void:
	var i := int(d.get("maqueta", -1))
	if i < 0 or i > 5 or not Obra.de(d)[i].has("c"): return
	var r: Array = Obra.de_texto(str(d["obras"][i]["c"]))
	if r.is_empty(): return
	var su := {}
	for k: Vector3i in r[0]: su[k] = r[0][k]
	var no := Node3D.new(); no.position = Vector3(MAQ.x, 0.55, MAQ.y); no.scale = Vector3.ONE * 0.13; add_child(no)
	var ba := MeshInstance3D.new(); var bo := BoxMesh.new(); bo.size = Vector3(21.5, 4.2, 21.5); ba.mesh = bo; ba.position.y = -2.1
	var mt := StandardMaterial3D.new(); mt.albedo_color = Color("6a6470"); ba.material_override = mt; no.add_child(ba)
	var m := Obra.malla(su)
	if m != null: no.add_child(g._mi(m, Art.mat(Art.SH_BODY)))
	for q: Array in r[1]:
		var a: MeshInstance3D = g._mi(Art.archivo(q[0]), Art.mat(Art.SH_BODY)); a.position = Obra.pos(q[1]) + Vector3(0.25, 0, 0.25); a.rotation.y = q[2] * PI / 2; no.add_child(a)
	_sol.append([MAQ, 1.5]); maq = true
	ptos.append({"p": MAQ + Vector2(0, 1.6), "r": 1.6, "t": "Entrar en tu obra", "fn": func(): _guarda(); main.construir.call_deferred(i, true)})

func _cosas() -> void:
	_x("x_b_campfire_lit", Vector2.ZERO, 1.3, 0.8); _luz(Vector2.ZERO, Color("ff9a4a"), 2.6, 9.0)
	for i in 3: _x("x_o_furniture_logs_wood_bark_middle", Vector2.from_angle(0.6 + i * 2.1) * 2.3, 1.1, 0.0, -0.6 - i * 2.1)
	# cocina
	_x("x_o_crafting_station_cooking_pot", Vector2(-1.6, -11.4), 1.1, 0.6); _x("x_o_furniture_oven_arabic", Vector2(2.6, -12.2), 1.0, 0.7); _x("x_o_furniture_diningtable_wood_woodland_square", Vector2(1.2, -10.0), 1.0, 0.7); _x("x_o_furniture_barrel", Vector2(3.0, -9.0), 1.0, 0.4); _x("x_o_furniture_basket_woven_L", Vector2(-2.8, -9.4), 1.0, 0.3)
	# forja
	_x("x_o_crafting_station_forge", Vector2(12.0, -10.4), 1.0, 1.0); _x("x_o_crafting_station_anvil", Vector2(10.4, -8.2), 1.0, 0.6); _x("x_o_furniture_blacksmith_bellows", Vector2(14.6, -10.0), 1.0, 0.6); _x("x_o_furniture_quench_0", Vector2(14.4, -7.8), 1.0, 0.5); _luz(Vector2(12.0, -10.0), Color("ff7a3a"), 2.0, 6.0)
	# campo
	_x("x_o_farms_fence_gate", Vector2(-9.0, 12.6), 1.0); _x("x_o_beehive_beehive", Vector2(-5.2, 13.0), 1.1, 0.5); _x("x_o_hay_hay", Vector2(-18.6, 5.0), 1.0, 0.7)
	_pon("alamo2", Vector2(-3.2, 10.6), 1.0, 0.5)
	for i in 5: _x("x_o_fruit_apple", Vector2(-3.2, 10.6) + Vector2.from_angle(i * 1.3) * 1.0, 0.9)
	for q: Vector2 in [Vector2(-2.4, -4.8), Vector2(6.6, -3.6), Vector2(-7.0, 1.0), Vector2(7.0, 3.4), Vector2(2.0, 14.6)]:
		_x("x_o_furniture_street_lamp_0", q, 1.0, 0.3); _luz(q, Color("ffc47a"), 1.2, 6.0)
	_x("x_o_sign_basic", Vector2(1.6, 15.4), 1.2, 0.3)
	_maqueta()
	ptos.append({"p": Vector2(0, 15.0), "r": 2.4, "t": "Salir a la noche", "fn": _salir})
	ptos.append({"p": Vector2(-3.2, 10.6), "r": 1.9, "t": "Coger manzanas", "fn": _coge.bind("manz", "manzana")})
	ptos.append({"p": Vector2(-5.2, 13.0), "r": 1.7, "t": "Coger miel", "fn": _coge.bind("miel", "miel")})
	ptos.append({"p": Vector2(12.0, 6.5), "r": 2.2, "t": "Pescar", "fn": _pesca})
	ptos.append({"p": Vector2(-1.6, -11.2), "r": 1.9, "t": "Cocinar", "fn": _cocina})
	ptos.append({"p": Vector2(10.4, -8.0), "r": 1.9, "t": "Forjar", "fn": _forja})
	_x("x_o_wizard_magical_seal", Vector2(14.6, -5.0), 0.7); _x("x_o_furniture_smith_table_0", Vector2(14.6, -5.0), 1.0, 0.6); _x("x_o_wizard_candle", Vector2(14.6, -5.0), 1.0, 0.0, 0.0, 0.9); _luz(Vector2(14.6, -4.4), Color("a65aff"), 2.4, 5.0)
	ptos.append({"p": Vector2(14.6, -4.4), "r": 1.8, "t": "Encantar", "fn": _encanta})
	for i in 10: ptos.append({"p": _surco(i), "r": 1.05, "t": "", "fn": _huerto.bind(i), "h": i})
	for h: String in Rec.MUEBLES: ptos.append({"p": HUECO[h][0], "r": 1.25, "t": "", "fn": _hueco_casa.bind(h), "m": h})

func _surco(i: int) -> Vector2: return Vector2(-17.0 + (i % 5) * 2.0, 7.4 + (i / 5) * 2.2)

# ---------- Casa ----------
const HUECO := {"cama": [Vector2(-15.0, -8.6), 0.0], "mesa": [Vector2(-11.6, -6.6), 0.0], "silla": [Vector2(-9.9, -6.4), 1.57], "armario": [Vector2(-12.6, -9.5), 0.0], "libros": [Vector2(-10.4, -9.5), 0.0], "luz": [Vector2(-8.7, -9.0), 0.0], "planta": [Vector2(-15.2, -5.0), 0.0], "trofeo": [Vector2(-13.8, -9.8), 0.0], "cofre": [Vector2(-8.7, -5.0), 0.0], "rincon": [Vector2(-19.6, -3.0), 0.0]}
const NOMH := {"cama": "cama", "mesa": "mesa", "silla": "silla", "armario": "armario", "libros": "estantería", "luz": "luz", "planta": "planta", "trofeo": "adorno de pared", "cofre": "cofre", "rincon": "pieza del jardín"}
func _mueble(h: String) -> void:
	if _mu.has(h): _mu[h].queue_free()
	_mu.erase(h)
	var id: String = ref["mue"].get(h, "")
	if not Rec.MUEBLES[h].has(id): return
	var n := Node3D.new(); add_child(n); _mu[h] = n
	var m: String = Rec.MUEBLES[h][id][1]
	n.position = Vector3(HUECO[h][0].x, 1.1 if h == "trofeo" else 0.06, HUECO[h][0].y); n.rotation.y = HUECO[h][1]
	var l := [m]
	if "_bed_" in m: l = ["head", "middle", "tail"].map(func(x): return m + "_" + x + ("_half" if "woodland" in m else ""))
	var z := 0.0
	for q: String in l:
		var k: MeshInstance3D = g._mi(Art.archivo(q), Art.mat(Art.SH_BODY)); var a := k.mesh.get_aabb()
		n.add_child(k)
		if l.size() > 1:
			if a.size.x > a.size.z * 1.9 and not "woodland" in m: pass
			k.position.z = z - a.position.z; z += a.size.z
			if "woodland" in m:         # solo viene media cama: la otra mitad, en espejo
				k.position.x = -a.end.x; var o: MeshInstance3D = k.duplicate(); o.rotation.y = PI; o.position = Vector3(a.end.x, 0, k.position.z + a.position.z * 2.0 + a.size.z); n.add_child(o)
	if h == "luz" or id in ["r_hogar"]:
		var lu := OmniLight3D.new(); lu.light_color = Color("ffc070"); lu.light_energy = 1.4; lu.omni_range = 6.0; lu.position.y = 1.4; n.add_child(lu)

func _hueco_casa(h: String) -> void:
	_abre("Tu %s" % NOMH[h], "Lo que ya tienes se pone sin gastar nada. Lo demás se lo pides a Iria.")
	if ref["mue"].get(h, "") != "": _fila("", "Dejar vacío", "", "Quitar", true, func(): ref["mue"][h] = ""; _mueble(h); _guarda(); _cierra())
	for id: String in Rec.MUEBLES[h]: _fila_mueble(h, id)

func _fila_mueble(h: String, id: String) -> void:
	var q: Array = Rec.MUEBLES[h][id]
	var mio: bool = id in ref["hechos"]
	var ic: String = q[1] + ("_middle" + ("_half" if "woodland" in q[1] else "") if "_bed_" in q[1] else "")
	_fila(ic, q[0], "Es tuyo" if mio else "Pide %s" % Consumo2.pide(q[2]), "Puesto" if ref["mue"].get(h, "") == id else "Poner" if mio else "Hacer", ref["mue"].get(h, "") != id and (mio or Consumo2.puede(d, q[2])), func():
		if not mio: Consumo2.paga(d, q[2]); ref["hechos"].append(id); Logros.suma(d, "fabricados")
		ref["mue"][h] = id; _mueble(h); _guarda(); _cierra(); g.sfx.play("nivel"))

# ---------- Huerto ----------
func _planta(i: int) -> void:
	if _hu[i] != null: _hu[i].queue_free()
	var n := Node3D.new(); add_child(n); _hu[i] = n
	n.position = Vector3(_surco(i).x, 0, _surco(i).y)
	var a := Art.new(11); var c := Art.rgb("5a3f2c")
	for x in 3: for y in 3: a.cara(Vector3(x * 0.5 - 0.75, -0.42 + 0.04 * ((x + y) % 2), y * 0.5 - 0.75), Vector3i.UP, Vector3(0.5, 0.5, 0.5), c * (0.8 + 0.15 * ((x + y) % 2)) * Color(1, 1, 1, 0))
	var mi := MeshInstance3D.new(); mi.mesh = a.mesh(); mi.material_override = Art.mat(Art.SH_PROP, {"fijo": true}); n.add_child(mi)
	var q: Dictionary = ref["huerto"][i]
	if q["c"] == "": return
	var f: Array = Rec.HUERTO[q["c"]]
	var k := clampf(float(q["e"]) / float(f[1]), 0.0, 1.0)
	var m: String = "x_o_" + f[0][mini(f[0].size() - 1, int(k * (f[0].size() - 1)))]
	for o: Vector2 in [Vector2(-0.35, -0.35), Vector2(0.35, -0.3), Vector2(-0.3, 0.35), Vector2(0.35, 0.35)] if q["c"] != "calabaza" else [Vector2.ZERO]:
		var p: MeshInstance3D = g._mi(Art.archivo(m), Art.mat(Art.SH_BODY)); p.position = Vector3(o.x, 0.08, o.y); p.rotation.y = o.x * 9.0; p.scale = Vector3.ONE * 0.8; n.add_child(p)

func _huerto(i: int) -> void:
	var q: Dictionary = ref["huerto"][i]
	if q["c"] != "":
		var f: Array = Rec.HUERTO[q["c"]]
		if int(q["e"]) < int(f[1]):
			g.numero.emit(Vector3(_surco(i).x, 1.4, _surco(i).y), "Faltan %d" % (int(f[1]) - int(q["e"])), Color("ffe0a0")); return
		_da(q["c"], int(f[2]) + randi() % 2)
		q["c"] = ""; q["e"] = 0
		g.hero.gesto("recoge", 0.7); g.cuenta("cosecha", 1); _planta(i); _guarda(); return
	_abre("Plantar", "Crece un paso con cada noche que termines, y dos si llegas al alba.")
	for c: String in Rec.HUERTO:
		var f: Array = Rec.HUERTO[c]
		var ya: bool = int(ref["albas"]) >= int(f[3])
		_fila(Rec.DESP[c][1], Rec.DESP[c][0], "%d albas. Da %d. Tienes %d" % [f[1], f[2], int(ref["desp"].get(c, 0))] if ya else "Nela te da la semilla cuando lleves %d albas" % f[3], "Plantar", ya, func():
			ref["huerto"][i] = {"c": c, "e": 0}; g.hero.gesto("recoge", 0.7); _planta(i); _guarda(); _cierra())

func _da(c: String, n: int) -> void:
	ref["desp"][c] = int(ref["desp"].get(c, 0)) + n
	g.numero.emit(Vector3(g.pos.x, 2.2, g.pos.y), "+%d %s" % [n, Rec.DESP[c][0]], Color("ffe0a0")); g.sfx.play("ascua", 0.05)

func _coge(k: String, c: String) -> void:
	var n := int(ref[k])
	if n <= 0: g.numero.emit(Vector3(g.pos.x, 2.2, g.pos.y), "Vuelve mañana", Color("b9c3d6")); return
	ref[k] = 0; _da(c, n)
	if k == "manz" and randf() < 0.35: _da("coco", 1)
	g.hero.gesto("recoge", 0.7); _guarda()

# ---------- Pesca ----------
func _pesca() -> void:
	match _pes:
		0:
			_pes = 1; _pt = randf_range(1.6, 4.5)
			_cor = _x("x_b_blood_bomb", Vector2(14.6, 6.2), 0.28, 0.0, 0.0, -0.3)
			g.sfx.play("chapuzon"); g.mira = Vector2(1, 0); g.hero.gesto("lanza", 0.7)
		1: _suelta_cana("Demasiado pronto")
		2:
			var x := randf() * 100.0; var c := "payaso"
			for q: String in Rec.PESCA:
				x -= float(Rec.PESCA[q][0])
				if x <= 0.0: c = q; break
			var t := roundi(lerpf(Rec.PESCA[c][1], Rec.PESCA[c][2], pow(randf(), 1.6)))
			var rec: bool = t > int(ref["pez"].get(c, 0))
			if rec: ref["pez"][c] = t
			_da(c, 1); g.suceso.emit("%s de %d cm" % [Rec.DESP[c][0], t], "Tu mejor marca" if rec else "Tu marca: %d cm" % int(ref["pez"][c]))
			g.sfx.play("nivel"); g.cuenta("peces"); _guarda(); _suelta_cana("")

func _suelta_cana(m: String) -> void:
	_pes = 0
	if _cor != null: _cor.queue_free(); _cor = null
	if m != "": g.numero.emit(Vector3(14.0, 1.2, 6.2), m, Color("b9c3d6"))

# ---------- Cocina y forja ----------
func _hay(k: String) -> int: return int(ref["desp"].get(k, 0)) if Rec.DESP.has(k) else int(Consumo2.mat(d).get(k, 0))
func _nom(k: String, n := 2) -> String:
	var t: String = (Rec.DESP[k][0] if Rec.DESP.has(k) else Consumo2.MAT[k][0]).to_lower()
	return t if n > 1 or " " in t else t.trim_suffix("s") if k != "maiz" else t
func _cocina() -> void:
	var pl: String = ref["plato"]
	_abre("Cocina de Marga", "Un plato te dura toda la próxima noche. %s" % ("Tienes hecho: %s." % Rec.PLATOS[pl][0] if pl != "" else "No llevas nada hecho."))
	var ids := Rec.PLATOS.keys()
	var pu := func(id: String) -> bool: return Rec.PLATOS[id][1].keys().all(func(k): return _hay(k) >= int(Rec.PLATOS[id][1][k]))
	ids.sort_custom(func(a, b): return int(pu.call(a)) > int(pu.call(b)))
	for id: String in ids:
		var q: Array = Rec.PLATOS[id]
		_fila(Rec.DESP[q[1].keys()[0]][1] if Rec.DESP.has(q[1].keys()[0]) else Consumo2.MAT[q[1].keys()[0]][1], q[0], "%s.  Pide %s" % [Items.Arsenal.texto(q[2]), ", ".join(q[1].keys().map(func(k): return "%d %s (%d)" % [q[1][k], _nom(k, int(q[1][k])), _hay(k)]))], "Cocinar", pu.call(id), func():
			for k: String in q[1]:
				if Rec.DESP.has(k): ref["desp"][k] = _hay(k) - int(q[1][k])
				else: Consumo2.mat(d)[k] = _hay(k) - int(q[1][k])
			ref["plato"] = id; g.sfx.play("tisana"); g.cuenta("platos"); _guarda(); _cocina())

const Encantos := preload("res://scripts/encantos.gd")
func _encanta() -> void:
	_abre("Mesa de encantar", "Hasta cinco por pieza y cinco niveles. Los del mismo grupo chocan: hay que elegir. Quitar devuelve la mitad. Si falla pierdes los materiales, nunca el nivel.")
	Encantos.pinta(_lista, hud, d, func(hecho := 0):
		if hecho > 0: g.sfx.play("nivel" if hecho == 1 else "bloqueo"); g.equipar(); _guarda()
		_encanta())
func _forja() -> void:
	_abre("Forja de Bruno", "Sale con el poder que llevas puesto. La rareza la decide el fuego.")
	var po := Items.poder(d["equipo"])
	for b: String in Rec.ARMAS:
		var q: Dictionary = Rec.ARMAS[b]
		_fila("a_" + b if Items.dibujo_de(b) != null else Items.malla({"b": b, "r": 1, "p": 5, "e": {}, "id": 0}), Items.BASES[b]["n"], "%s  Pide %s" % [Items.BASES[b]["d"], Consumo2.pide(q)], "Forjar", Consumo2.puede(d, q) and d["mochila"].size() < 24, func():
			Consumo2.paga(d, q)
			var x := randf()
			var it := Items.crear(b, 3 if x < 0.06 else 2 if x < 0.28 else 1 if x < 0.7 else 0, clampi(roundi(po) + 1, 1, 40))
			d["mochila"].append(it); g.sfx.play("bloqueo"); g.botin.emit(it); Logros.suma(d, "fabricados"); _guarda(); _forja())

# ---------- Vecinos ----------
func _vecinos() -> void:
	var n := vencidas(d)
	for id: String in VEC:
		var v: Array = VEC[id]
		if n < int(v[2]): continue
		seed(hash(id) + 5)
		var a := Pjs.aspecto(); Clases.al_azar(a)
		a["ropa"] = Clases.C[v[4]]["ropa"].duplicate(); a["tintes"] = {"pecho": Pjs.TELA.slice(1).pick_random()}; a["ropa"]["sombrero"] = ["straw", "hat", "", "", "", "bandana", "", ""][VEC.keys().find(id)]
		if id == "sol": a["pelo"] = "d8d8e0"; a["alto"] = 0.9
		randomize()
		var h: Node3D = Heroe2.new(); add_child(h)
		h.base = "espada"; h.postura = "pose_sword1"
		h.vestir(a, Art.archivo("espada0"), Art.archivo("arco_corto0"), Art.mat(Art.SH_BODY))
		h.scale = Vector3.ONE * 1.1 * float(a["alto"]); h.position = Vector3(v[1].x, 0, v[1].y)
		gente[id] = h; _sol.append([v[1], 0.45])
		ptos.append({"p": v[1], "r": 2.0, "t": "Hablar con %s" % v[0].split(",")[0], "fn": _habla.bind(id)})

func _habla(id: String) -> void:
	var v: Array = VEC[id]
	var k := int(ref["frase"].get(id, 0)); ref["frase"][id] = k + 1
	_abre(v[0], "«%s»" % v[5][k % v[5].size()])
	match id:
		"nela": _fila("x_o_carrot_5", "El huerto", "Llevas %d albas. %s" % [int(ref["albas"]), "Cada cultivo pide las suyas."], "Entendido", true, _cierra)
		"marga": _fila("x_o_crafting_station_cooking_pot", "Cocinar", "36 platos. Uno por noche.", "Ver platos", true, _cocina)
		"iria": for h: String in Rec.MUEBLES: _fila("", NOMH[h].capitalize(), "%d modelos" % Rec.MUEBLES[h].size(), "Ver", true, _hueco_casa.bind(h))
		"bruno": _fila("x_o_crafting_station_anvil", "Forjar", "22 armas y armaduras.", "Ver", true, _forja); _fila("", "Encantar", "44 encantamientos para lo que llevas puesto.", "Ver", true, _encanta)
		"sol":
			var hoy := int(Time.get_unix_time_from_system() / 86400.0)
			_fila("", "Un regalo al día", "60 de cera y dos gemas", "Gracias" if int(ref["dia"]) != hoy else "Mañana más", int(ref["dia"]) != hoy, func():
				ref["dia"] = hoy; d["cera"] = int(d["cera"]) + 60; Consumo2.mat(d)["gema"] = int(Consumo2.mat(d).get("gema", 0)) + 2; g.sfx.play("nivel"); _guarda(); _cierra())
		"teo": for c: String in Rec.PESCA:
			var pide: int = {"payaso": 3, "pirana": 2, "lucio": 1, "marlin": 1}[c]; var da: int = {"payaso": 1, "pirana": 1, "lucio": 2, "marlin": 6}[c]
			_fila(Rec.DESP[c][1], "%s: tienes %d" % [Rec.DESP[c][0], _hay(c)], "Tu marca: %d cm" % int(ref["pez"].get(c, 0)), "%d por %d gema%s" % [pide, da, "s" if da > 1 else ""], _hay(c) >= pide, func():
				ref["desp"][c] = _hay(c) - pide; Consumo2.mat(d)["gema"] = int(Consumo2.mat(d).get("gema", 0)) + da; _guarda(); _habla(id))
		"ona": for q: Array in [["laud", "Laúd"], ["flauta", "Flauta"], ["tambor", "Tambor"], ["baila", "Baile"], ["sienta", "Sentarse"]]:
			_fila("", q[1], "Hazlo tú también", "Vamos", true, func(): _yo = q[0]; _cierra())
		"fermin": _fila("x_b_training_dummy", "Muñecos", "Cuentan tu daño por segundo. Aquí no gastas nada.", "Entendido", true, _cierra)

var _yo := ""

# ---------- Pantallas ----------
func _interfaz() -> void:
	ui = CanvasLayer.new(); ui.layer = 5; add_child(ui)
	boton = hud._bot("", func(): if not _cual.is_empty(): _cual["fn"].call(), 330, 26)
	boton.focus_mode = Control.FOCUS_NONE
	boton.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM); boton.offset_left = -330; boton.offset_right = 0; boton.offset_top = -150; boton.offset_bottom = -88
	boton.visible = false; boton.theme = hud.raiz.theme; ui.add_child(boton)

func _unhandled_input(ev: InputEvent) -> void:
	if hoja != null:
		if ev.is_action_pressed("ui_cancel"): _cierra(); get_viewport().set_input_as_handled()
		return
	if boton.visible and (ev is InputEventKey and ev.pressed and not ev.echo and ev.physical_keycode in [KEY_B, KEY_ENTER] or ev is InputEventJoypadButton and ev.pressed and ev.button_index == JOY_BUTTON_LEFT_STICK):
		_cual["fn"].call(); get_viewport().set_input_as_handled()

var _lista: VBoxContainer
func _abre(t: String, sub: String) -> void:
	if hoja != null: hoja.queue_free()
	hud.soltar(); g.set_process(false); boton.visible = false
	hoja = Control.new(); hoja.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); hoja.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST; hoja.theme = hud.raiz.theme; ui.add_child(hoja)
	var f := ColorRect.new(); f.color = Color(0.03, 0.05, 0.09, 0.8); f.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); hoja.add_child(f)
	var v := VBoxContainer.new(); hoja.add_child(v); v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	v.offset_left = 70; v.offset_right = -70; v.offset_top = 22; v.offset_bottom = -20; v.add_theme_constant_override("separation", 10)
	var h := HBoxContainer.new(); v.add_child(h)
	var ti: Label = hud._txt(t, 40, Hud.LLAMA, true); ti.size_flags_horizontal = Control.SIZE_EXPAND_FILL; h.add_child(ti)
	var b: Button = hud._bot("Cerrar", _cierra, 170, 24); h.add_child(b)
	var s: Label = hud._txt(sub, 22, Hud.PAPEL); s.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; v.add_child(s)
	var sc := ScrollContainer.new(); sc.size_flags_vertical = Control.SIZE_EXPAND_FILL; sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; v.add_child(sc)
	_lista = VBoxContainer.new(); _lista.size_flags_horizontal = Control.SIZE_EXPAND_FILL; _lista.add_theme_constant_override("separation", 8); sc.add_child(_lista)
	b.grab_focus.call_deferred()

func _fila(ic: String, t: String, sub: String, bo: String, puede: bool, fn: Callable) -> void:
	var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 14); _lista.add_child(h)
	if ic != "" and ResourceLoader.exists("res://iconos/%s.png" % ic):
		var r := TextureRect.new(); r.texture = load("res://iconos/%s.png" % ic); r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED; r.custom_minimum_size = Vector2(58, 58); h.add_child(r)
	var c := VBoxContainer.new(); c.size_flags_horizontal = Control.SIZE_EXPAND_FILL; h.add_child(c)
	c.add_child(hud._txt(t, 23, Hud.LLAMA))
	if sub != "":
		var s: Label = hud._txt(sub, 18, Color("b9c3d6")); s.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; c.add_child(s)
	var b: Button = hud._bot(bo, fn, 220, 21); b.disabled = not puede; h.add_child(b)

func _cierra() -> void:
	if hoja != null: hoja.queue_free(); hoja = null
	g.set_process(true)
func _guarda() -> void: Data.save_store(d)
func _salir() -> void: _guarda(); main.menu.call_deferred(); main.hud.ver_mapa.call_deferred()

func meta() -> Vector2: return Vector2.INF
func hechas() -> int: return 0

func _process(dt: float) -> void:
	if al != null: al.paso(dt)
	for id: String in gente:
		var h: Node3D = gente[id]
		if VEC[id][3] in ["", "habla"] and _pasea(id, h, dt): continue
		var lej: float = Vector2(h.position.x, h.position.z).distance_to(g.pos)
		var ang: float = atan2(-(g.pos.x - h.position.x), -(g.pos.y - h.position.z))
		var ge: String = VEC[id][3]
		h.hace = "habla" if lej < 2.6 and not ge in ["laud", "sienta"] else ge if ge != "habla" else ""
		h.paso(dt, 0.0, ang if lej < 5.0 or ge != "" else PI)
		h.arma.visible = false; h.farol.visible = false
	_nota -= dt
	if gente.has("ona") and _nota <= 0.0 and g.pos.distance_to(VEC["ona"][1]) < 11.0 and hoja == null: _nota = 1.0; g.sfx.play(_yo if _yo in ["laud", "flauta", "tambor"] else "laud", 0.3)

## Cada tanto dan una vuelta y vuelven a lo suyo. Si te acercas, se paran a esperarte
func _pasea(id: String, h: Node3D, dt: float) -> bool:
	var p := Vector2(h.position.x, h.position.z)
	if not pas.has(id): pas[id] = {"m": p, "t": randf_range(6.0, 24.0), "c": VEC[id][1]}
	var q: Dictionary = pas[id]
	q["t"] -= dt
	if q["t"] <= 0.0:
		q["t"] = randf_range(9.0, 26.0)
		var a: Vector2 = q["c"] + Vector2.from_angle(randf() * TAU) * randf_range(1.5, 4.0)
		q["m"] = q["c"] if randf() < 0.4 or not F.has(Vector2i(a.round())) or a.length() < 2.0 else a
	var v: Vector2 = q["m"] - p
	if v.length() < 0.12 or p.distance_to(g.pos) < 2.8: return false
	var np: Vector2 = p + v.normalized() * minf(v.length(), 1.25 * dt)
	if not F.has(Vector2i(np.round())) or _sol.any(func(s): return s[0].distance_to(np) < float(s[1]) + 0.25 and not s[0].is_equal_approx(q.get("s", VEC[id][1]))): q["m"] = p; return false
	for s: Array in _sol: if s[0].is_equal_approx(q.get("s", VEC[id][1])) and is_equal_approx(float(s[1]), 0.45): s[0] = np; break
	q["s"] = np
	for t: Dictionary in ptos: if t["t"] == "Hablar con %s" % VEC[id][0].split(",")[0]: t["p"] = np
	h.position = Vector3(np.x, 0, np.y); h.hace = ""; h.paso(dt, 1.25, atan2(-v.x, -v.y)); h.arma.visible = false; h.farol.visible = false
	return true

func paso(dt: float) -> void:
	g.hp = g.mhp
	if g.mover.length() > 0.1: _yo = ""
	if _yo != "": g.hero.hace = _yo
	# muñecos
	var s := 0.0
	for e in _mun: s += e.mhp - e.hp; e.hp = e.mhp; e.atu = 1.0; e.p = e.p0; e.va = Vector2.ZERO
	_dps.append([g.t, s])
	while not _dps.is_empty() and g.t - _dps[0][0] > 4.0: _dps.pop_front()
	var tot := 0.0
	for q: Array in _dps: tot += q[1]
	_txt3.text = "%d por segundo" % roundi(tot / 4.0) if tot > 0.0 else ""
	if _pes == 1:
		_pt -= dt; _cor.position.y = -0.3 + 0.04 * sin(g.t * 3.0)
		if _pt <= 0.0: _pes = 2; _pt = 0.9; g.sfx.play("chapuzon"); g.fx(3, Vector2(14.6, 6.2), 0.8, 0.5, Color("bfe8ff"))
	elif _pes == 2:
		_pt -= dt; _cor.position.y = -0.62
		if _pt <= 0.0: _suelta_cana("Se escapó")
	if _pes > 0 and g.pos.distance_to(Vector2(12.0, 6.5)) > 2.6: _suelta_cana("")
	# lo que hay a mano
	_cual = {}; var mej := 99.0
	for q: Dictionary in ptos:
		var l: float = q["p"].distance_to(g.pos) - float(q["r"])
		if l < 0.0 and l < mej: mej = l; _cual = q
	boton.visible = not _cual.is_empty() and hoja == null
	if boton.visible:
		var t: String = _cual["t"]
		if _cual.has("h"):
			var q: Dictionary = ref["huerto"][_cual["h"]]
			t = "Plantar" if q["c"] == "" else "Cosechar" if int(q["e"]) >= int(Rec.HUERTO[q["c"]][1]) else "%s: faltan %d" % [Rec.DESP[q["c"]][0], int(Rec.HUERTO[q["c"]][1]) - int(q["e"])]
		elif _cual.has("m"): t = "Cambiar %s" % NOMH[_cual["m"]]
		elif _cual["t"] == "Pescar": t = ["Pescar", "Espera…", "¡Tira!"][_pes]
		boton.text = t
