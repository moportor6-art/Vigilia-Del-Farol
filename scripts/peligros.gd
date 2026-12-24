extends Node3D
## 0.4: el terreno también juega. Peligro propio de cada zona, clima y suelo.
## (Sin class_name a propósito: así puede llegar por el actualizador.)

const INFO := {
	"castillo": ["bandada", "Bandada de murciélagos"],
	"templo": ["ejercito", "El ejército se levanta"], "guarida": ["ritual", "El culto recita"], "capilla": ["pleamar", "Sube la marea"], "brasa": ["pleamar", "La lava crece"], "nido": ["ejercito", "Los huevos se abren"],
	"bosque": ["ascuas", "Llueven ascuas"], "marjal": ["charcos", ""], "dunas": ["tormenta", "Tormenta de arena"],
	"cumbre": ["frio", ""], "galerias": ["derrumbe", "El techo cede"], "costa": ["marea", "Sube la marea"],
	"selva": ["esporas", "La selva suelta esporas"], "quemada": ["lava", ""], "cielo": ["rafaga", "¡Ráfaga!"], "fondo": ["aire", ""]}
const CLIMA := {   # color, cantidad, velocidad, tamaño, brillo
	"castillo": ["ff5a6a", 60, Vector3(0.4, -0.6, 0.2), Vector3(0.04, 0.04, 0.04), 2.0],
	"guarida": ["b060ff", 80, Vector3(0.1, 0.5, 0.1), Vector3(0.04, 0.04, 0.04), 2.2], "capilla": ["cfeaf5", 90, Vector3(1.4, -1.2, 0.4), Vector3(0.04, 0.04, 0.04), 0.8],
	"brasa": ["ff7a3a", 150, Vector3(0.5, 1.6, 0.2), Vector3(0.05, 0.05, 0.05), 2.6], "nido": ["d8d8e8", 90, Vector3(0.2, -0.25, 0.1), Vector3(0.12, 0.02, 0.02), 0.5],
	"templo": ["ffcf8a", 70, Vector3(0.7, -0.25, 0.2), Vector3(0.04, 0.04, 0.04), 1.2],
	"bosque": ["ff9a4a", 70, Vector3(0.6, -0.9, 0.2), Vector3(0.05, 0.05, 0.05), 2.0], "marjal": ["9fc4c0", 420, Vector3(1.0, -15.0, 0.0), Vector3(0.018, 0.5, 0.018), 0.4],
	"dunas": ["e8c890", 160, Vector3(6.0, -0.4, 1.0), Vector3(0.09, 0.03, 0.03), 0.3], "cumbre": ["ffffff", 340, Vector3(1.2, -2.4, 0.5), Vector3(0.07, 0.07, 0.07), 0.6],
	"galerias": ["a8a0ff", 80, Vector3(0.1, 0.3, 0.1), Vector3(0.04, 0.04, 0.04), 2.2], "costa": ["cfeaf5", 180, Vector3(3.5, -9.0, 0.6), Vector3(0.018, 0.3, 0.018), 0.4],
	"selva": ["c8f08a", 110, Vector3(0.3, -0.5, 0.2), Vector3(0.05, 0.05, 0.05), 1.6], "quemada": ["ff7a3a", 130, Vector3(0.7, 1.4, 0.2), Vector3(0.05, 0.05, 0.05), 2.4], "cielo": ["ffffff", 90, Vector3(4.0, -0.3, 0.8), Vector3(0.14, 0.05, 0.05), 0.6],
	"fondo": ["bfefff", 150, Vector3(0.1, 1.6, 0.1), Vector3(0.06, 0.06, 0.06), 1.0]}

var g            # la partida
var tipo := ""
var reloj := 25.0
var fuerza := 0.0          # 0..1 intensidad del suceso
var dura := 0.0
var caidas: Array = []     # {p, r, t, d, n}
var celdas := {}           # celda -> {n, p, r}
var viento := Vector2.ZERO
var ola: MeshInstance3D
var ola_d := Vector2.ZERO
var ola_x := 0.0
var ola_golpe := false
var frio := 0.0
var nube: GPUParticles3D
var tic := 0.0
var aviso := false
var nubes: Array = []
const Bes := preload("res://scripts/bestias.gd")

func _ready() -> void:
	tipo = INFO[g.zona][0]
	var c: Array = CLIMA[g.zona]
	nube = GPUParticles3D.new()
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = Vector3(17, 5, 15)
	pm.gravity = Vector3.ZERO
	var v: Vector3 = c[2]
	pm.direction = v.normalized()
	pm.spread = 8.0
	pm.initial_velocity_min = v.length() * 0.8
	pm.initial_velocity_max = v.length() * 1.2
	var bm := BoxMesh.new()
	bm.size = c[3]
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(c[0])
	m.emission_enabled = true
	m.emission = Color(c[0])
	m.emission_energy_multiplier = c[4]
	bm.material = m
	nube.process_material = pm
	nube.draw_pass_1 = bm
	nube.amount = maxi(1, int(c[1] * float(Data.aj["particulas"])))
	nube.emitting = float(Data.aj["particulas"]) > 0.0
	nube.lifetime = clampf(11.0 / maxf(1.0, absf(v.y)), 0.8, 4.5)
	nube.preprocess = nube.lifetime
	nube.local_coords = false
	nube.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	nube.visibility_aabb = AABB(Vector3(-40, -20, -40), Vector3(80, 40, 80))
	add_child(nube)

func hay_charco(p: Vector2) -> bool:
	if tipo != "charcos": return false
	for k: Vector2i in celdas:
		if celdas[k]["p"].distance_to(p) < celdas[k]["r"]: return true
	return false

## Cuánto frena el terreno a la heroína
func freno() -> float:
	if tipo == "charcos" and hay_charco(g.pos): return 0.62
	if tipo == "frio" and frio >= 1.0: return 0.75
	if g.obs.en_lava(g.pos) or tipo == "lava" and _en_celda(g.pos): return 0.6
	return 1.0

func paso(d: float) -> void:
	nube.position = Vector3(g.pos.x, 6.0, g.pos.y)
	reloj -= d * (1.8 if g.osc >= 9 else 1.0)
	viento = Vector2.ZERO
	match tipo:
		"ascuas", "derrumbe": _lluvia(d)
		"charcos": _sembrar(13.0, 0.5, d)
		"tormenta": _tormenta(d)
		"frio", "aire": _frio(d)
		"esporas": _esporas(d)
		"lava": _lava(d)
		"rafaga": _rafaga(d)
		"marea": _marea(d)
		"bandada": _bandada(d)
		"ejercito": _ejercito(d)
		"ritual": _ritual(d)
		"pleamar": _pleamar(d)
	for c: Dictionary in caidas:
		c["t"] -= d
		if c["n"] != null: c["n"].position.y = maxf(0.0, c["t"] * 13.0)
		if c["t"] <= 0.0: _impacto(c)
	caidas = caidas.filter(func(c): return c["t"] > 0.0)

func _anuncia() -> void:
	g.aviso.emit(INFO[g.zona][1])

func caer(p: Vector2, r: float, t: float, d: float, roca := false) -> void:
	g.fx(3, p, r, t, Color("ff2f3c"))
	var n = null
	if roca or tipo == "ascuas":
		n = g._mi(Art.archivo("d_roca1") if roca else Art.prop("proy"), Art.mat(Art.SH_BODY))
		if not roca: n.scale = Vector3.ONE * 2.6
		n.position = Vector3(p.x, t * 13.0, p.y)
		add_child(n)
	caidas.append({"p": p, "r": r, "t": t, "d": d, "n": n})

func _impacto(c: Dictionary) -> void:
	g.fx(0, c["p"], c["r"] * 1.25, 0.35, Color("ffa860"))
	g.sfx.play("estallido", 0.12)
	g.sac = maxf(g.sac, 0.12)
	if g.duo != null: g.duo.tambien(c["p"], c["r"], c["d"])
	if c["p"].distance_to(g.pos) < c["r"] and (g.duo == null or g.duo.en_pie(g.duo.yo())): g.causa = "terreno"; g.dano_suelo(c["d"])
	for e in g.cerca(c["p"], c["r"]):
		if not (e.b.has("jefe") or e.b.has("menor")): g.herir(e, c["d"] * 2.5)
	if c["n"] != null: c["n"].queue_free()

func _lluvia(d: float) -> void:
	if reloj <= 0.0 and dura <= 0.0:
		dura = 9.0
		_anuncia()
	if dura > 0.0:
		dura -= d
		tic -= d
		if tic <= 0.0:
			tic = 0.55 if tipo == "ascuas" else 0.8
			var roca := tipo == "derrumbe"
			caer(g.pos + Vector2.from_angle(randf() * TAU) * randf_range(0.0, 6.5), 2.0 if roca else 1.6, 1.15, (17.0 if roca else 13.0) * (1.0 + g.tt() / 900.0), roca)
		if dura <= 0.0: reloj = randf_range(32.0, 48.0)

## Reparte charcos u hogueras por el mapa; siempre en los mismos sitios
func _sembrar(cel: float, prob: float, _d: float) -> void:
	var c := Vector2i(floori(g.pos.x / cel), floori(g.pos.y / cel))
	for x in range(c.x - 2, c.x + 3):
		for y in range(c.y - 2, c.y + 3):
			var k := Vector2i(x, y)
			if celdas.has(k): continue
			var r := RandomNumberGenerator.new()
			r.seed = hash(Vector3i(x, y, g.world.seed_ + 77))
			var hay := r.randf() < prob
			var p := Vector2(x + r.randf_range(0.25, 0.75), y + r.randf_range(0.25, 0.75)) * cel
			var rad := r.randf_range(2.0, 3.6)
			var n: Node3D = null
			if hay and p.length() > 5.0 and absf(g.world.y(p)) < 0.1 and absf(g.world.y(p + Vector2(rad, 0))) < 0.1 and absf(g.world.y(p - Vector2(rad, 0))) < 0.1 and absf(g.world.y(p + Vector2(0, rad))) < 0.1 and absf(g.world.y(p - Vector2(0, rad))) < 0.1 or (tipo in ["frio", "aire"] and k == Vector2i.ZERO):
				n = _charco(rad) if tipo in ["charcos", "lava"] else _hoguera()
				n.position = Vector3(p.x, g.world.ras(p), p.y)
				add_child(n)
			celdas[k] = {"n": n, "p": p if n != null else Vector2(1e6, 1e6), "r": rad}
	for k: Vector2i in celdas.keys():
		if maxi(absi(k.x - c.x), absi(k.y - c.y)) > 3:
			if celdas[k]["n"] != null: celdas[k]["n"].queue_free()
			celdas.erase(k)

func _charco(rad: float, lava := false) -> Node3D:
	if lava or tipo == "lava": return _poza(rad)
	var pl := PlaneMesh.new()
	pl.size = Vector2.ONE * rad * 2.1
	var s := Shader.new()
	s.code = """shader_type spatial;
render_mode specular_disabled, shadows_disabled;
varying vec3 w;
void vertex(){ w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment(){
	vec2 q = (floor(UV * 18.0) + 0.5) / 9.0 - 1.0;            // borde de cubos
	float r = length(q) + 0.09 * sin(atan(q.y, q.x) * 5.0 + w.x * 0.0);
	if (r > 0.94) discard;
	vec2 c = floor(w.xz * 4.0);
	float o = sin(c.x * 0.9 + TIME * 1.6) * sin(c.y * 1.1 - TIME * 1.2);
	ALBEDO = mix(vec3(0.03, 0.10, 0.09), vec3(0.10, 0.24, 0.20), 0.5 + 0.5 * o);
	EMISSION = ALBEDO * 0.35;
	ALPHA = 0.86;
}"""
	var m := ShaderMaterial.new()
	m.shader = s
	var i: MeshInstance3D = g._mi(pl, m)
	i.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var n := Node3D.new()
	i.position.y = 0.05
	n.add_child(i)
	return n

## Poza de lava redonda, con el mismo dibujo que los ríos
static var _sh_poza: Shader
func _poza(rad: float) -> Node3D:
	if _sh_poza == null:
		_sh_poza = Shader.new()
		var c: String = g.world.SH_LAVA
		c = c.replace("varying vec3 wp; varying float ori;", "varying vec3 wp;").replace("ori = COLOR.r; VERTEX.y += 0.03 * sin(TIME * 0.9 + wp.x * 0.7 + wp.z);", "")
		c = c.replace("void fragment(){", "void fragment(){ vec2 q = (floor(UV * 20.0) + 0.5) / 10.0 - 1.0; float rr = length(q) + 0.07 * sin(atan(q.y, q.x) * 5.0); if (rr > 0.95) discard; float ori = smoothstep(0.72, 0.9, rr);")
		_sh_poza.code = c
	var pl := PlaneMesh.new(); pl.size = Vector2.ONE * rad * 2.1
	var m := ShaderMaterial.new(); m.shader = _sh_poza
	var i: MeshInstance3D = g._mi(pl, m)
	i.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	i.position.y = 0.05
	var n := Node3D.new(); n.add_child(i)
	return n

func _hoguera() -> Node3D:
	var n := Node3D.new()
	if tipo == "aire":                # géiser de burbujas
		var cr: MeshInstance3D = g._mi(Art.archivo("d_alga4"), Art.mat(Art.SH_BODY))
		cr.scale = Vector3.ONE * 2.2
		n.add_child(cr)
		var ps := GPUParticles3D.new()
		var pm := ParticleProcessMaterial.new()
		pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE; pm.emission_sphere_radius = 0.9
		pm.direction = Vector3.UP; pm.spread = 6.0; pm.gravity = Vector3.ZERO
		pm.initial_velocity_min = 1.6; pm.initial_velocity_max = 2.8
		var bm := BoxMesh.new(); bm.size = Vector3.ONE * 0.13
		var mt := StandardMaterial3D.new(); mt.albedo_color = Color("d8f8ff"); mt.emission_enabled = true; mt.emission = Color("8fe6ff"); bm.material = mt
		ps.process_material = pm; ps.draw_pass_1 = bm; ps.amount = 26; ps.lifetime = 1.8
		n.add_child(ps)
		var lu := OmniLight3D.new(); lu.light_color = Color("8fe6ff"); lu.light_energy = 1.8; lu.omni_range = 7.0; lu.position.y = 1.6
		n.add_child(lu)
		var di: MeshInstance3D = g._disco(2, Color(0.25, 0.5, 0.6, 0.6), 4.6); di.position.y = 0.08
		n.add_child(di)
		return n
	n.add_child(g._mi(Art.archivo("x_b_campfire_lit"), Art.mat(Art.SH_BODY)))
	var l := OmniLight3D.new()
	l.light_color = Color("ff9a4a"); l.light_energy = 2.6; l.omni_range = 8.0; l.position.y = 1.6
	n.add_child(l)
	var a: MeshInstance3D = g._disco(2, Color("ff8a3a"), 4.6)
	a.position.y = 0.08
	n.add_child(a)
	return n

func _frio(d: float) -> void:
	_sembrar(17.0, 0.62, d)
	var calor := false
	for k: Vector2i in celdas:
		if celdas[k]["p"].distance_to(g.pos) < 4.6: calor = true
	for z: Dictionary in g.zonas:
		if tipo == "frio" and z["p"].distance_to(g.pos) < 3.4: calor = true      # el brasero también calienta
	frio = clampf(frio + (-0.4 if calor and tipo == "aire" else -0.28 if calor else (1.0 - 0.12 * g.enc("armadura", "respira")) / 42.0) * d, 0.0, 1.0)
	if frio >= 1.0:
		tic -= d
		if tic <= 0.0:
			tic = 1.0
			g.helada(g.mhp * 0.025)
		if not aviso:
			aviso = true
			g.aviso.emit("Busca una hoguera" if tipo == "frio" else "Busca burbujas: te falta aire")
	elif frio < 0.6: aviso = false

func _en_celda(p: Vector2) -> bool:
	for k: Vector2i in celdas:
		if celdas[k]["p"].distance_to(p) < celdas[k]["r"] * 0.92: return true
	return false

## Selva: nubes de esporas que envenenan y frenan
func _esporas(d: float) -> void:
	if reloj <= 0.0 and dura <= 0.0:
		dura = 10.0
		_anuncia()
	if dura > 0.0:
		dura -= d; tic -= d
		if tic <= 0.0:
			tic = 0.9
			var p: Vector2 = g.pos + Vector2.from_angle(randf() * TAU) * randf_range(0.0, 7.0)
			var n: MeshInstance3D = g._disco(2, Color("a8f05a"), 2.1)
			n.position = Vector3(p.x, 0.1 + g.world.ras(p), p.y); add_child(n)
			nubes.append({"p": p, "t": 6.5, "n": n, "c": 0.0})
		if dura <= 0.0: reloj = randf_range(30.0, 44.0)
	for q: Dictionary in nubes:
		q["t"] -= d; q["c"] -= d
		q["n"].scale = Vector3.ONE * 2.1 * minf(1.0, (6.5 - q["t"]) * 1.2)
		if q["t"] < 5.6 and q["p"].distance_to(g.pos) < 2.0:
			g.frenada = maxf(g.frenada, 0.2)
			if q["c"] <= 0.0: q["c"] = 0.8; g.helada(5.0 * (1.0 + g.tt() / 900.0))
		if q["t"] <= 0.0: q["n"].queue_free()
	nubes = nubes.filter(func(q): return q["t"] > 0.0)

## Tierra Quemada: charcas de lava fijas. Queman a quien las pisa, seas tú o sean ellas
func _lava(d: float) -> void:
	_sembrar(14.0, 0.5, d)
	tic -= d
	if tic > 0.0: return
	tic = 0.5
	if _en_celda(g.pos): g.causa = "terreno"; g.dano_suelo(9.0 * (1.0 + g.tt() / 900.0))
	for e in g.en:
		if e.p.distance_squared_to(g.pos) < 200.0 and not e.b.has("vuela") and not e.b.has("ataques") and Bes.factor(e.id, "fuego") >= 1.0 and _en_celda(e.p): g._quema(e, 5.0 + g.niv, 2.5)

## Islas del Cielo: el viento te empuja unos segundos
## El templo despierta a su ejército: se marca el suelo en formación y de cada marca sale un soldado. Pisarlas a tiempo las sella
var _marcas := []          # [sitio, falta]
## La Guarida: un círculo de seis golpes a tu alrededor y otro en el centro. Hay que salir; luego acuden los cascarones
func _ritual(d: float) -> void:
	if dura > 0.0:
		dura -= d
		if dura <= 0.0:
			for i in 3 + int(g.tt() / 420.0):
				if g.en.size() < 280: g.crear("husk", ola_d + Vector2.from_angle(TAU * i / 3.0) * 1.5, 1.0 + g.tt() / 400.0)
	if reloj > 0.0: return
	reloj = randf_range(22.0, 34.0)
	if g.t < 60.0: return
	_anuncia(); g.sfx.play("piedra")
	ola_d = g.pos; dura = 2.1
	var f: float = 1.0 + g.tt() / 900.0
	for i in 6: caer(g.pos + Vector2.from_angle(TAU * i / 6.0) * 3.5, 1.5, 1.5 + 0.08 * i, 15.0 * f)
	caer(g.pos, 2.2, 2.1, 22.0 * f)
	for i in 6: g.fx(0, g.pos + Vector2.from_angle(TAU * i / 6.0) * 3.5, 1.4, 1.4, Color("b060ff"))

## Capilla y Corazón de Brasa: el agua o la lava desbordan la orilla unos segundos
func _pleamar(d: float) -> void:
	var M = g.world.mapa
	if M == null: return
	if reloj <= 0.0 and dura <= 0.0 and g.t > 40.0:
		dura = 12.0; _anuncia(); g.sfx.play("agua")
	if dura > 0.0:
		dura -= d
		var alto := 4.0 if tipo_lava() else 4.2
		M.sube(alto * smoothstep(0.0, 1.0, clampf(minf(12.0 - dura, dura) / 3.5, 0.0, 1.0)))
		if dura <= 0.0: M.sube(0.0); reloj = randf_range(26.0, 38.0)
func tipo_lava() -> bool: return g.zona == "brasa"

const NIDADA := {"templo": ["", "haniwa_soldado", "haniwa_guardia"], "nido": ["d_huevo1", "arana", "viuda"]}
func _ejercito(d: float) -> void:
	var ni: Array = NIDADA.get(g.zona, NIDADA["templo"])
	for q: Array in _marcas:
		q[1] -= d
		if q[3] != null and q[1] <= 0.0: q[3].queue_free()
		if q[1] > 0.0: continue
		if q[0].distance_to(g.pos) < 1.1: g.fx(0, q[0], 1.2, 0.3, Color("ffd76a")); continue
		if g.en.size() < 280: g.crear(q[2], q[0], 1.0 + g.tt() / 400.0)
		if g.ef != null: g.ef.echa("CAVE_DUST", q[0], 5, 0.7, 0.4, 0.3)
	_marcas = _marcas.filter(func(q): return q[1] > 0.0)
	if reloj > 0.0: return
	reloj = randf_range(32.0, 46.0)
	if g.t < 60.0 or g.en.size() > 260: return
	_anuncia(); g.sfx.play("piedra")
	var u := Vector2.from_angle(randf() * TAU)
	var c: Vector2 = g.pos + u * 6.5
	var filas := 2 + int(g.tt() / 420.0)
	for i in filas:
		for j in 4:
			var p: Vector2 = c + u * i * 2.2 + u.orthogonal() * (j - 1.5) * 2.4
			if g.world.mapa != null and not g.world.mapa.libre(p): continue
			var t := 1.6 + 0.35 * i
			g.fx(3, p, 0.9, t, Color("e08a4a") if ni[0] == "" else Color("d8d8f0"))
			var no = null
			if ni[0] != "": no = g._mi(Art.archivo(ni[0]), Art.mat(Art.SH_BODY)); no.position = Vector3(p.x, 0, p.y); add_child(no)
			_marcas.append([p, t, ni[2] if i == filas - 1 and g.t > 420.0 else ni[1], no])

## El castillo suelta a sus murciélagos: cruzan en fila, de un lado a otro
func _bandada(_d: float) -> void:
	if reloj > 0.0: return
	reloj = randf_range(30.0, 45.0)
	if g.t < 60.0 or g.en.size() > 280 or not g.fichas.has("murcielago_rojo"): return
	_anuncia(); g.sfx.play("esquiva")
	var u := Vector2.from_angle(randf() * TAU)
	for i in 7 + int(g.tt() / 300.0):
		var e = g.crear("murcielago_rojo", g.pos + u * (13.0 + i * 0.8) + u.orthogonal() * randf_range(-5, 5), 1.0 + g.tt() / 400.0)
		e.prisa = 5.0

func _rafaga(d: float) -> void:
	if reloj <= 0.0 and dura <= 0.0:
		dura = 6.5
		ola_d = Vector2.from_angle(randf() * TAU)
		_anuncia(); g.sfx.play("esquiva")
	if dura > 0.0:
		dura -= d
		viento = ola_d * 2.9 * minf(1.0, minf(dura, 6.5 - dura) * 1.5)
		tic -= d
		if tic <= 0.0: tic = 0.12; g.fx(1, g.pos + ola_d.orthogonal() * randf_range(-7, 7) - ola_d * randf_range(0, 6), 1.1, 0.3, Color(1, 1, 1, 0.5), atan2(-ola_d.x, -ola_d.y), 0.7)
		if dura <= 0.0: reloj = randf_range(24.0, 36.0)
	nube.speed_scale = 1.0 + 3.0 * viento.length() / 2.9

func _tormenta(d: float) -> void:
	if reloj <= 0.0 and dura <= 0.0:
		dura = 13.0
		ola_d = Vector2.from_angle(randf() * TAU)
		_anuncia()
	dura = maxf(0.0, dura - d)
	fuerza = move_toward(fuerza, 1.0 if dura > 0.0 else 0.0, d * 0.5)
	if dura <= 0.0 and reloj <= 0.0: reloj = randf_range(38.0, 52.0)
	viento = ola_d * 1.7 * fuerza
	nube.speed_scale = 1.0 + fuerza * 2.0
	g.env.fog_depth_begin = lerpf(19.0, 14.0, fuerza) + g.fog_x
	g.env.fog_depth_end = lerpf(40.0, 34.0, fuerza) + g.fog_x
	g.env.fog_light_color = Color(g.z["cielo"]).lerp(Color("7a5a3a"), fuerza)

## Ola larga que cruza el mapa: se salta con la esquiva
func _marea(d: float) -> void:
	if ola == null:
		var b := Art.new(9)
		b.u = 0.4
		b.tube(Vector3(-24, 0.2, 0), Vector3(24, 0.2, 0), 0.75, 0.75, Art.rgb("3f93b0", 0.12))
		b.tube(Vector3(-24, 0.95, -0.2), Vector3(24, 0.95, -0.2), 0.25, 0.25, Art.rgb("e6f6fb", 0.5))
		ola = g._mi(b.mesh(), Art.mat(Art.SH_BODY))
		ola.visible = false
		add_child(ola)
	if reloj <= 0.0 and not ola.visible:
		ola_d = Vector2.from_angle(randf() * TAU)
		ola_x = -21.0
		ola_golpe = false
		ola.visible = true
		ola.set_meta("c", g.pos)
		g.sfx.play("agua")
		_anuncia()
	if ola.visible:
		ola_x += d * 8.5
		var c: Vector2 = ola.get_meta("c")
		var p := c + ola_d * ola_x
		ola.position = Vector3(p.x, 0.12 * sin(ola_x * 2.0), p.y)
		ola.rotation.y = atan2(-ola_d.x, -ola_d.y)
		var q: float = (g.pos - p).dot(ola_d)
		if absf(q) < 0.9 and not ola_golpe and g.esq <= 0.0 and g.alto < 0.7:
			ola_golpe = true
			g.causa = "terreno"; g.dano(16.0 * (1.0 + g.tt() / 900.0))
			g.empuje = ola_d * 13.0
		for e in g.en:
			if absf((e.p - p).dot(ola_d)) < 0.9 and not (e.b.has("jefe") or e.b.has("vuela")):
				e.kb = ola_d * 8.0; e.moj = 5.0
		if ola_x > 21.0:
			ola.visible = false
			reloj = randf_range(24.0, 36.0)

# ---------- Ataques de jefes ----------
const ATAQUES := {
	"mente_mayor": ["haz", "anillo", "red", "llamar"], "obispo_mayor": ["anillo", "barrido", "llamar", "haz"], "ascua_madre": ["picado", "aliento", "lluvia", "embiste"], "viuda_reina": ["red", "hundir", "llamar", "embiste"],
	"mariscal": ["pisoton", "embiste", "lluvia", "llamar"],
	"heredera": ["embiste", "barrido", "llamar", "anillo"],
	"ciervo": ["embiste", "pisoton", "anillo"], "madre_lodo": ["aliento", "llamar", "pisoton"], "rey_cantaro": ["lluvia", "hundir", "pisoton"],
	"aliento_blanco": ["aliento", "embiste", "lluvia"], "tejedora": ["red", "hundir", "llamar"], "guardafaro": ["haz", "embiste", "anillo"],
	"hidra": ["aliento", "barrido", "llamar", "pisoton"], "dragon": ["pasada", "picado", "barrido", "aliento", "lluvia"], "guiverno_nube": ["picado", "anillo", "haz", "embiste"], "dagon": ["hundir", "barrido", "haz", "anillo"]}
const MENORES := {
	"castillo": [["arlequin", "Bufón Mayor", 1.7, ["anillo", "embiste"]], ["strigoi", "Strigoi", 1.0, ["embiste", "aliento"]]],
	"guarida": [["brujo", "Maestro de Coro", 1.7, ["anillo", "llamar"]], ["verdugo", "El que Firma", 1.25, ["barrido", "pisoton"]]],
	"capilla": [["sahagin_mago", "Sacristán", 1.9, ["anillo", "aliento"]], ["golem_coral", "Pila Bautismal", 1.35, ["pisoton", "hundir"]]],
	"brasa": [["guardallama", "Maestro Fundidor", 1.8, ["aliento", "embiste"]], ["minotauro", "Yunque", 1.35, ["embiste", "pisoton"]]],
	"nido": [["viuda", "Hilandera", 1.5, ["red", "embiste"]], ["trol_cueva", "El que se Quedó", 1.3, ["pisoton", "lluvia"]]],
	"templo": [["haniwa_guardia", "Portaestandarte", 1.9, ["embiste", "llamar"]], ["golem_barro", "El Molde", 1.4, ["pisoton", "hundir"]]],
	"bosque": [["lobo", "Loba Cenicienta", 2.0, ["embiste", "llamar"]], ["arbolon", "Abuelo Raíz", 1.0, ["pisoton", "lluvia"]]],
	"marjal": [["vibora", "Lengua Azul", 2.1, ["aliento", "embiste"]], ["trol_pantano", "Tragabarro", 1.3, ["pisoton", "lluvia"]]],
	"dunas": [["hiena", "Risa Seca", 2.1, ["embiste", "llamar"]], ["golem_barro", "Primer Cántaro", 1.35, ["pisoton", "hundir"]]],
	"cumbre": [["mamut", "Colmillo Viejo", 1.1, ["embiste", "pisoton"]], ["yeti", "Pisanieves", 1.3, ["lluvia", "pisoton"]]],
	"galerias": [["escarabajo", "Cuerno Negro", 2.0, ["embiste", "hundir"]], ["golem_piedra", "Columna", 1.25, ["pisoton", "lluvia"]]],
	"costa": [["cocodrilo_mar", "Marejada", 1.9, ["embiste", "aliento"]], ["golem_coral", "Arrecife Andante", 1.35, ["anillo", "pisoton"]]],
	"selva": [["tigre", "Raya Muda", 2.0, ["embiste", "llamar"]], ["golem_madera", "Viga Viva", 1.35, ["pisoton", "barrido"]]],
	"quemada": [["sabueso", "Tizón", 2.0, ["embiste", "aliento"]], ["minotauro", "Frente de Hierro", 1.3, ["embiste", "pisoton"]]],
	"cielo": [["roc", "Sombra de Arriba", 1.6, ["picado", "embiste"]], ["ciclope", "Ojo Solo", 1.3, ["haz", "pisoton"]]],
	"fondo": [["akhlut", "Colmillo de Marea", 1.8, ["embiste", "aliento"]], ["guerrero_marea", "Capitán Ahogado", 1.3, ["barrido", "anillo"]]]}
var redes: Array = []      # {p, t, n}
var haces: Array = []      # {e, n, a, t}

func _espora(p: Vector2, v: Vector2, d: float, frena := false) -> void:
	g.espor.append({"p": p, "v": v, "d": d, "vida": 3.2, "frena": frena})

## Devuelve la velocidad del jefe este paso. est: 0 persigue · 1 avisa · 2 embiste · 3 pisotón · 5 canaliza · 6 bajo tierra
func jefe(e, d: float, dir: Vector2, dist: float) -> Vector2:
	var furia: bool = e.hp < e.mhp * 0.5
	var grande: float = 1.0 if e.b.has("jefe") else 0.72
	var desc: float = (1.3 if furia else 2.5) * (1.0 - 0.18 * e.fase)
	e.t -= d
	if e.b.has("jefe") and e.est != 6 and e.fase < (2 if e.hp < e.mhp * 0.33 else 1 if e.hp < e.mhp * 0.66 else 0): _fase(e, dir)
	match e.est:
		0:
			if e.cd <= 0.0: _elige(e, dir, dist, grande)
			return dir * e.vel * (1.35 if furia else 1.0) if dist > e.r else Vector2.ZERO
		1:
			e.fl = 0.5 + 0.5 * sin(e.t * 30.0)
			e.dir = e.dir.lerp(dir, d * 3.0).normalized()
			if e.t <= 0.0:
				e.est = 2; e.t = 0.85; e.at = 1.0
				g.sfx.play("esquiva")
			return -e.dir * 0.8
		2:
			if e.t <= 0.0:
				e.est = 0; e.cd = desc
				if furia and e.b.has("jefe"):
					for k in 10: _espora(e.p, Vector2.from_angle(TAU * k / 10.0) * 6.5, e.dmg * 0.55)
			g.obs.arrolla(e)
			return e.dir * 15.0
		3:
			if e.t <= 0.0:
				g.sfx.play("pisoton"); g.sac = 0.5 * grande; e.at = 1.0
				g.fx(0, e.p, 6.0 * grande, 0.5, Color("ffb05a")); g.obs.pisa(e)
				if g.duo != null: g.duo.tambien(e.p, 5.2 * grande, e.dmg)
				if dist < 5.2 * grande: g.causa = "Ataques de " + e.titulo; g.dano_suelo(e.dmg)
				e.est = 0; e.cd = desc
		5: _canaliza(e, d, dir, desc)
		6:
			if e.ult == "pasada" and e.t > 0.0:
				var u := clampf((2.5 - e.t - 0.9) / 1.4, 0.0, 1.0)
				e.p = e.p0.lerp(e.dir, u); var r: Vector2 = e.dir - e.p0; e.rot = atan2(-r.x, -r.y); e.ph += d * 9.0
				return Vector2.ZERO
			if e.t <= 0.0:
				e.est = 0; e.cd = desc
				e.p = e.dir                    # aquí dir guarda el punto de salida
				e.dir = dir
				g.sfx.play("pisoton"); g.sac = 0.5
				g.fx(0, e.p, 5.0 * grande, 0.5, Color("ffb05a")); g.obs.pisa(e)
				if g.duo != null: g.duo.tambien(e.p, 3.6 * grande, e.dmg)
				if e.p.distance_to(g.pos) < 3.6 * grande: g.causa = "Ataques de " + e.titulo; g.dano_suelo(e.dmg)
	return Vector2.ZERO

## Cambio de fase: aparta, llama y ataca más seguido
func _fase(e, dir: Vector2) -> void:
	e.fase += 1
	e.est = 0; e.cd = 0.9
	g.empuje = dir * 12.0
	g.sac = 0.7
	g.sfx.play("jefe"); g.sfx.voz(e.b["voz"], true)
	g.fx(0, e.p, 8.0, 0.7, Color("ff6a4a"))
	for k in 14: _espora(e.p, Vector2.from_angle(TAU * k / 14.0) * 5.5, e.dmg * 0.5)
	for k in 5: g.crear(g.z["esp"]["andar"].pick_random(), e.p + Vector2.from_angle(TAU * k / 5.0) * 3.5, 1.0 + g.t / 200.0)
	g.aviso.emit("Fase %d" % (e.fase + 1))

func _elige(e, dir: Vector2, dist: float, grande: float) -> void:
	var l: Array = e.b["ataques"].duplicate()
	if dist > 5.5: l.erase("pisoton")
	if l.size() > 1: l.erase(e.ult)
	var a: String = l.pick_random()
	e.ult = a
	e.dir = dir
	match a:
		"embiste": e.est = 1; e.t = 0.8
		"pisoton":
			e.est = 3; e.t = 0.95
			g.fx(3, e.p, 5.0 * grande, 0.95, Color("ff2f3c"))
		"hundir", "picado":
			e.est = 6; e.t = 1.5
			e.dir = g.pos + g.mover * 1.5
			g.fx(0, e.p, 3.0, 0.4, Color("cfa870"))
			g.fx(3, e.dir, 3.6 * grande, 1.5, Color("ff2f3c"))
		"pasada":                              # sale por un lado, cruza la pantalla y deja una línea de fuego
			var v := Vector2.from_angle(randf() * TAU)
			var c: Vector2 = g.pos + g.mover * 1.5
			e.est = 6; e.t = 2.5; e.p0 = c - v * 15.0; e.dir = c + v * 11.0; e.n = 0
			g.sfx.voz(e.b["voz"], true)
			for k in 10: caer(c + v * (k * 2.4 - 10.8), 1.9, 1.15 + k * 0.11, e.dmg * 0.8)
		_:
			e.est = 5; e.n = 0
			e.t = {"anillo": 1.8, "aliento": 1.9, "llamar": 0.9, "lluvia": 1.2, "red": 1.0, "haz": 4.2, "barrido": 1.6}[a]
			e.sub = 0.35
			if a == "haz":
				var b := BoxMesh.new()
				b.size = Vector3(0.7, 0.5, 13.0)
				var m := StandardMaterial3D.new()
				m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
				m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
				m.albedo_color = Color(1.0, 0.85, 0.5, 0.25)
				var n: MeshInstance3D = g._mi(b, m)
				add_child(n)
				haces.append({"e": e, "n": n, "a": dir.angle() + 1.3, "t": 4.2, "s": -1.0})

func _canaliza(e, d: float, dir: Vector2, desc: float) -> void:
	e.sub -= d
	if e.sub <= 0.0:
		e.n += 1
		e.at = 1.0
		match e.ult:
			"anillo":
				e.sub = 0.6
				var hueco := randf() * TAU
				for k in 18:
					var a := TAU * k / 18.0
					if absf(angle_difference(a, hueco)) > 0.5: _espora(e.p, Vector2.from_angle(a) * 5.5, e.dmg * 0.55)
				g.sfx.play("disparo")
			"aliento":
				e.sub = 0.11
				e.dir = e.dir.lerp(dir, 0.1).normalized()
				_espora(e.p + e.dir * e.r, e.dir.rotated(randf_range(-0.3, 0.3)) * randf_range(7.0, 9.5), e.dmg * 0.4, g.zona == "cumbre")
			"llamar":
				e.sub = 9.0
				g.sfx.voz(e.b["voz"], true)
				for k in 6: g.crear(g.z["esp"]["andar" if k % 2 else "rapido"][0], e.p + Vector2.from_angle(TAU * k / 6.0) * 3.0, 1.0 + g.t / 200.0)
			"lluvia":
				e.sub = 9.0
				for k in 7:
					caer(g.pos + (Vector2.ZERO if k == 0 else Vector2.from_angle(TAU * k / 6.0 + randf()) * randf_range(2.5, 5.5)), 1.9, 1.0 + k * 0.1, e.dmg * 0.8, true)
				if e.id in g.obs.LAVA: for k in 3: g.obs.charco(g.pos + Vector2.from_angle(randf() * TAU) * randf_range(2.8, 5.0), 1.3, 6.0)
			"barrido":                 # una fila de estallidos que avanza hacia ti
				e.sub = 0.5
				var lat: Vector2 = dir.orthogonal()
				for k in 5: caer(e.p + dir * (2.5 + e.n * 2.6) + lat * (k - 2) * 2.3, 1.45, 0.75, e.dmg * 0.75)
				g.sfx.play("disparo")
			"red":
				e.sub = 9.0
				for k in 4:
					var p: Vector2 = g.pos + (Vector2.ZERO if k == 0 else Vector2.from_angle(TAU * k / 3.0) * 3.6)
					var n: MeshInstance3D = g._disco(2, Color("dfe4ff"), 2.0)
					n.position = Vector3(p.x, 0.1 + g.world.ras(p), p.y)
					add_child(n)
					redes.append({"p": p, "t": 6.0, "n": n}); g.obs.red(p)
	if e.t <= 0.0:
		e.est = 0; e.cd = desc

func efectos(d: float) -> void:
	for r: Dictionary in redes:
		r["t"] -= d
		if r["p"].distance_to(g.pos) < 1.9: g.frenada = maxf(g.frenada, 0.25)
		if r["t"] <= 0.0: r["n"].queue_free()
	redes = redes.filter(func(r): return r["t"] > 0.0)
	for h: Dictionary in haces:
		h["t"] -= d
		var viva: bool = h["e"].hp > 0.0 and h["e"].est == 5
		var carga: bool = h["t"] > 3.4              # 0,8 s de aviso sin daño
		if not carga: h["a"] += h["s"] * d * 1.15
		var v := Vector2.from_angle(h["a"])
		var c: Vector2 = h["e"].p + v * 7.0
		h["n"].position = Vector3(c.x, 0.9, c.y)
		h["n"].rotation.y = atan2(-v.x, -v.y)
		(h["n"].mesh.material if h["n"].material_override == null else h["n"].material_override).albedo_color.a = 0.25 if carga else 0.85
		var q: Vector2 = g.pos - h["e"].p
		if not carga and viva and q.dot(v) > 0.0 and q.dot(v) < 13.5 and absf(q.cross(v)) < 0.65: g.causa = "Ataques de " + h["e"].titulo; g.dano(h["e"].dmg * 0.7)
		if not viva or h["t"] <= 0.0:
			h["t"] = 0.0
			h["n"].queue_free()
	haces = haces.filter(func(h): return h["t"] > 0.0)
